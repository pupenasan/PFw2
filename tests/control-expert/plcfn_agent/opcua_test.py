"""Run PLCFN agent test 1 through a direct OPC UA session (no MCP)."""
from __future__ import annotations

import argparse
import asyncio
from datetime import datetime, timezone
import json
import os
from pathlib import Path
import time
from urllib.parse import urlsplit


REPORT_FIELDS = (
    'REVISION', 'ACK_ID', 'REQ_ERROR', 'RUN_ID', 'TEST_ID', 'STATE',
    'STEP', 'ERROR_ID', 'EXPECTED', 'ACTUAL', 'CHECKS', 'SEQUENCE_ERRORS',
)
CONTROL_FIELDS = ('REQ_ID', 'CMD', 'TEST_CODE')


class TestError(RuntimeError):
    pass


def code_value(value):
    """Accept decimal, Python hex or IEC hex in configuration."""
    if isinstance(value, str):
        value = int(value[3:].replace('_', ''), 16) if value.startswith('16#') else int(value, 0)
    if isinstance(value, bool) or not isinstance(value, int) or not 0 < value <= 65535:
        raise TestError('test_code must be a nonzero UINT')
    if value in (1, 0x7007):
        raise TestError('0001 and 7007 have application effects and cannot be used here')
    return value


class UaLink:
    def __init__(self, client, mapping, ua, snapshot_mode='revision'):
        self.client = client
        self.ua = ua
        if snapshot_mode not in ('revision', 'retained'):
            raise TestError('snapshot_mode must be revision or retained')
        self.snapshot_mode = snapshot_mode
        self.previous_payload = None
        required = [f'CTRL.{x}' for x in CONTROL_FIELDS] + [f'REPORT.{x}' for x in REPORT_FIELDS]
        missing = set(required) - set(mapping)
        if missing:
            raise TestError(f'Missing NodeIds: {sorted(missing)}')
        ids = [mapping[x] for x in required]
        if len(set(ids)) != len(ids):
            raise TestError('Each field must have its own NodeId')
        self.nodes = {x: client.get_node(mapping[x]) for x in required}

    async def read(self, names):
        values = await self.client.read_attributes([self.nodes[x] for x in names])
        result = []
        for name, dv in zip(names, values):
            if not dv.StatusCode.is_good():
                raise TestError(f'{name}: OPC quality {dv.StatusCode}')
            value = None if dv.Value is None else dv.Value.Value
            if isinstance(value, bool) or not isinstance(value, int):
                raise TestError(f'{name}: expected an integer, received {type(value).__name__}')
            result.append(value)
        return result

    async def write(self, name, value, expected_type):
        node = self.nodes[name]
        kind = await node.read_data_type_as_variant_type()
        if kind != expected_type:
            raise TestError(f'{name}: expected UA {expected_type.name}, received {kind.name}')
        # Write a typed Value only; do not send timestamps/status to Server Expert.
        await node.write_value(self.ua.DataValue(self.ua.Variant(value, kind)))

    async def snapshot(self):
        """Return a report bracketed by equal, even revision reads."""
        if self.snapshot_mode == 'retained':
            # Idle/terminal reports are immutable until the next accepted request.
            # Compare two complete reads across the poll interval; never use this
            # as an atomic snapshot of live per-cycle measurements.
            values = await self.read([f'REPORT.{x}' for x in REPORT_FIELDS])
            report = dict(zip(REPORT_FIELDS, values))
            payload = tuple(report[x] for x in REPORT_FIELDS if x != 'REVISION')
            matched = payload == self.previous_payload
            self.previous_payload = payload
            return report if matched else None
        before, = await self.read(['REPORT.REVISION'])
        if before % 2:
            return None
        values = await self.read([f'REPORT.{x}' for x in REPORT_FIELDS])
        after, = await self.read(['REPORT.REVISION'])
        report = dict(zip(REPORT_FIELDS, values))
        if before == after == report['REVISION'] and after % 2 == 0:
            return report
        return None


async def exercise(link, code, poll, evidence):
    async def stable():
        while True:
            report = await link.snapshot()
            if report is not None:
                return report
            await asyncio.sleep(poll)

    baseline = await stable()
    evidence['before'] = baseline
    if baseline['STATE'] == 1:
        raise TestError('PLC agent already running')
    req, = await link.read(['CTRL.REQ_ID'])
    if req != baseline['ACK_ID']:
        raise TestError('A pending CTRL request already exists')

    # Confirm calls are occurring; an old terminal report in a stopped PLC is insufficient.
    while True:
        await asyncio.sleep(poll)
        current = await stable()
        if current['REVISION'] != baseline['REVISION']:
            break
    if current['STATE'] == 1 or current['ACK_ID'] != baseline['ACK_ID']:
        raise TestError('Another client changed the test session')
    if current['SEQUENCE_ERRORS'] != baseline['SEQUENCE_ERRORS']:
        raise TestError('BEGIN/END sequence errors detected before start')
    req_again, = await link.read(['CTRL.REQ_ID'])
    if req_again != req:
        raise TestError('CTRL request changed before start')
    request = (max(req, current['ACK_ID'], current['RUN_ID']) + 1) & 0xFFFFFFFF
    while request in (0, req, current['ACK_ID'], current['RUN_ID']):
        request = (request + 1) & 0xFFFFFFFF
    evidence['request_id'] = request
    evidence['writes_attempted'] = []
    # Data first, trigger last. Never write PLC/HMI or REPORT directly.
    for name, value, kind in [
        ('CTRL.TEST_CODE', code, link.ua.VariantType.UInt16),
        ('CTRL.CMD', 1, link.ua.VariantType.UInt16),
        ('CTRL.REQ_ID', request, link.ua.VariantType.UInt32),
    ]:
        evidence['writes_attempted'].append({'field': name, 'value': value})
        await link.write(name, value, kind)

    while True:
        report = await stable()
        evidence['last_report'] = report
        control_id, = await link.read(['CTRL.REQ_ID'])
        if control_id != request:
            raise TestError('Another client replaced CTRL.REQ_ID')
        if report['SEQUENCE_ERRORS'] != baseline['SEQUENCE_ERRORS']:
            raise TestError('BEGIN/END sequence errors detected during test')
        if report['ACK_ID'] == request:
            if report['REQ_ERROR']:
                raise TestError(f"PLC rejected request: REQ_ERROR={report['REQ_ERROR']}")
            if report['RUN_ID'] != request or report['TEST_ID'] != 1:
                raise TestError('Acknowledged report has a different run/test identity')
            if report['STATE'] == 3:
                evidence['outcome'] = 'FAIL'
                evidence['reason'] = f"PLC test failed: ERROR_ID={report['ERROR_ID']}, STEP={report['STEP']}"
                return 1
            if report['STATE'] == 2:
                if report['ERROR_ID'] != 0 or report['CHECKS'] != 6 or report['STEP'] != 5:
                    raise TestError('PASS report contradicts the test 1 completion contract')
                evidence['outcome'] = 'PASS'
                return 0
            if report['STATE'] != 1:
                raise TestError(f"Unexpected acknowledged state: {report['STATE']}")
        elif report['ACK_ID'] != baseline['ACK_ID']:
            raise TestError('Another request was acknowledged')
        await asyncio.sleep(poll)


async def connect_and_test(config, config_dir, evidence, observe=False, browse=False):
    from asyncua import Client, ua
    from asyncua.crypto.security_policies import SecurityPolicyBasic256Sha256

    code = config.get('test_code', 0) if (observe or browse) else code_value(config['test_code'])
    endpoint = config['endpoint']
    if urlsplit(endpoint).username is not None:
        raise TestError('Use auth/env settings rather than credentials in endpoint URL')
    evidence.update(endpoint=endpoint, test_code=code, test_id=1)
    client = Client(endpoint, timeout=float(config.get('request_timeout_s', 3)))
    client.application_uri = config.get('application_uri', 'urn:pfw2:plcfn-test-client')

    def path(value):
        return str((config_dir / value).resolve())

    security = config['security']
    if security['policy'] == 'Basic256Sha256':
        from cryptography import x509
        from cryptography.hazmat.primitives.serialization import Encoding
        trusted = Path(path(security['server_certificate'])).read_bytes()
        cert = x509.load_pem_x509_certificate(trusted) if b'-----BEGIN' in trusted else x509.load_der_x509_certificate(trusted)
        pinned = cert.public_bytes(Encoding.DER)

        async def validate_server(certificate, application):
            if certificate.public_bytes(Encoding.DER) != pinned:
                raise ua.UaStatusCodeError(ua.StatusCodes.BadCertificateUntrusted)

        client.certificate_validator = validate_server
        await client.set_security(
            SecurityPolicyBasic256Sha256,
            certificate=path(security['client_certificate']),
            private_key=path(security['client_key']),
            server_certificate=path(security['server_certificate']),
            mode=ua.MessageSecurityMode.SignAndEncrypt,
        )
    elif security['policy'] != 'None':
        raise TestError('Supported security policies: Basic256Sha256 or explicit None')

    auth = config.get('auth', {'type': 'anonymous'})
    if auth['type'] == 'username':
        client.set_user(os.environ[auth['username_env']])
        client.set_password(os.environ[auth['password_env']])
    elif auth['type'] == 'certificate':
        await client.load_client_certificate(path(auth['certificate']))
        await client.load_private_key(path(auth['private_key']))
    elif auth['type'] != 'anonymous':
        raise TestError('Unknown auth.type')

    poll = float(config.get('poll_s', 0.05))
    if poll <= 0:
        raise TestError('poll_s must be positive')
    async with client:
        if browse:
            parent_id = config['nodes']['REPORT.REVISION'].rsplit('.', 1)[0]
            children = await client.get_node(parent_id).get_children()
            values = await client.read_attributes(children)
            evidence['report_nodes'] = []
            for node, dv in zip(children, values):
                name = await node.read_browse_name()
                evidence['report_nodes'].append({
                    'name': name.Name, 'node_id': node.nodeid.to_string(),
                    'quality': dv.StatusCode.name,
                    'value': None if dv.Value is None else dv.Value.Value,
                })
            evidence['outcome'] = 'BROWSED'
            return 0
        evidence['snapshot_mode'] = config.get('snapshot_mode', 'revision')
        link = UaLink(client, config['nodes'], ua, evidence['snapshot_mode'])
        if observe:
            evidence['controls'] = dict(zip(CONTROL_FIELDS, await link.read(
                [f'CTRL.{x}' for x in CONTROL_FIELDS])))
            while True:
                report = await link.snapshot()
                if report is not None:
                    evidence.update(outcome='OBSERVED', last_report=report)
                    return 0
                await asyncio.sleep(poll)
        return await exercise(link, code, poll, evidence)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--config', type=Path, required=True)
    parser.add_argument('--output', type=Path, required=True, help='JSON result file (overwritten)')
    parser.add_argument('--observe', action='store_true', help='Read agent data without writing or starting a test')
    parser.add_argument('--browse-report', action='store_true', help='List actual REPORT fields without writing')
    args = parser.parse_args()
    evidence = {'started_utc': datetime.now(timezone.utc).isoformat(), 'outcome': 'ERROR'}
    start = time.monotonic()
    exit_code = 2
    try:
        config = json.loads(args.config.read_text(encoding='utf-8-sig'))
        timeout = float(config.get('timeout_s', 15))
        if timeout <= 0:
            raise TestError('timeout_s must be positive')
        exit_code = asyncio.run(asyncio.wait_for(
            connect_and_test(config, args.config.resolve().parent, evidence,
                             args.observe, args.browse_report), timeout))
    except (TimeoutError, asyncio.TimeoutError):
        evidence.update(outcome='TIMEOUT', reason='External deadline expired; PLC result is unconfirmed')
    except KeyboardInterrupt:
        evidence.update(outcome='INTERRUPTED', reason='Client interrupted; PLC test may continue')
        exit_code = 130
    except Exception as error:
        # No credentials or traceback in the protocol.
        evidence.update(outcome='ERROR', reason=f'{type(error).__name__}: {error}')
    evidence['elapsed_s'] = round(time.monotonic() - start, 3)
    evidence['finished_utc'] = datetime.now(timezone.utc).isoformat()
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(evidence, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    print(f"{evidence['outcome']}: {args.output}")
    return exit_code


if __name__ == '__main__':
    raise SystemExit(main())
