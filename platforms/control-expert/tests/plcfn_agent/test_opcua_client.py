"""Offline protocol tests; no asyncua dependency, server or PLC required."""
import asyncio
from types import SimpleNamespace
import unittest
from unittest.mock import AsyncMock

from opcua_test import TestError, UaLink, REPORT_FIELDS, CONTROL_FIELDS, code_value, exercise


def report(**changes):
    value = dict(REVISION=2, ACK_ID=8, REQ_ERROR=0, RUN_ID=8, TEST_ID=1,
                 STATE=2, STEP=5, ERROR_ID=0, EXPECTED=0, ACTUAL=0,
                 CHECKS=6, SEQUENCE_ERRORS=0)
    value.update(changes)
    return value


class Link:
    ua = SimpleNamespace(VariantType=SimpleNamespace(UInt16='UINT16', UInt32='UINT32'))

    def __init__(self, final=None, initial=None):
        self.final = final or {}
        self.initial = initial or {}
        self.calls = 0
        self.request = 8
        self.writes = []

    async def snapshot(self):
        self.calls += 1
        if not self.writes:
            return report(REVISION=self.calls * 2, **self.initial)
        return report(REVISION=self.calls * 2, ACK_ID=self.request,
                      RUN_ID=self.request, **self.final)

    async def read(self, names):
        return [self.request]

    async def write(self, name, value, kind):
        self.writes.append((name, value, kind))
        if name == 'CTRL.REQ_ID':
            self.request = value


class ProtocolTests(unittest.IsolatedAsyncioTestCase):
    async def test_retained_report_accepts_changed_revision(self):
        mapping = {f'CTRL.{x}': f'CTRL.{x}' for x in CONTROL_FIELDS}
        mapping.update({f'REPORT.{x}': f'REPORT.{x}' for x in REPORT_FIELDS})
        link = UaLink(SimpleNamespace(get_node=lambda x: x), mapping, None, 'retained')
        a, b = report(REVISION=10), report(REVISION=12)
        link.read = AsyncMock(side_effect=[[a[x] for x in REPORT_FIELDS], [b[x] for x in REPORT_FIELDS]])
        self.assertIsNone(await link.snapshot())
        self.assertEqual(await link.snapshot(), b)

    async def test_retained_report_rejects_changed_payload(self):
        mapping = {f'CTRL.{x}': f'CTRL.{x}' for x in CONTROL_FIELDS}
        mapping.update({f'REPORT.{x}': f'REPORT.{x}' for x in REPORT_FIELDS})
        link = UaLink(SimpleNamespace(get_node=lambda x: x), mapping, None, 'retained')
        values = [report(), report(STATE=3, ERROR_ID=13), report(STATE=3, ERROR_ID=13)]
        link.read = AsyncMock(side_effect=[[a[x] for x in REPORT_FIELDS] for a in values])
        self.assertIsNone(await link.snapshot())
        self.assertIsNone(await link.snapshot())
        self.assertEqual((await link.snapshot())['STATE'], 3)

    async def run_case(self, link):
        evidence = {}
        result = await asyncio.wait_for(exercise(link, 0x1234, 0.001, evidence), 0.2)
        return result, evidence

    async def test_fast_completion_and_trigger_last(self):
        link = Link()
        result, evidence = await self.run_case(link)
        self.assertEqual(result, 0)
        self.assertEqual(evidence['outcome'], 'PASS')
        self.assertEqual(evidence['request_id'], 9)
        self.assertEqual([x[0] for x in link.writes],
                         ['CTRL.TEST_CODE', 'CTRL.CMD', 'CTRL.REQ_ID'])
        self.assertEqual([x[2] for x in link.writes], ['UINT16', 'UINT16', 'UINT32'])

    async def test_plc_fail_is_not_pass(self):
        result, evidence = await self.run_case(Link(final={'STATE': 3, 'ERROR_ID': 13}))
        self.assertEqual(result, 1)
        self.assertEqual(evidence['outcome'], 'FAIL')

    async def test_inconsistent_pass_rejected(self):
        with self.assertRaisesRegex(TestError, 'contradicts'):
            await self.run_case(Link(final={'CHECKS': 5}))

    async def test_rejected_request(self):
        with self.assertRaisesRegex(TestError, 'rejected'):
            await self.run_case(Link(final={'REQ_ERROR': 4}))

    async def test_busy_does_not_write(self):
        link = Link(initial={'STATE': 1})
        with self.assertRaisesRegex(TestError, 'already running'):
            await self.run_case(link)
        self.assertEqual(link.writes, [])

    async def test_pending_request_does_not_write(self):
        link = Link()
        link.request = 9
        with self.assertRaisesRegex(TestError, 'pending'):
            await self.run_case(link)
        self.assertEqual(link.writes, [])

    async def test_sequence_fault_rejected(self):
        with self.assertRaisesRegex(TestError, 'sequence errors'):
            await self.run_case(Link(final={'SEQUENCE_ERRORS': 1}))

    async def test_stale_pass_cannot_satisfy_new_request(self):
        class Stale(Link):
            async def snapshot(self):
                self.calls += 1
                return report(REVISION=self.calls * 2)
        with self.assertRaises(TimeoutError):
            await asyncio.wait_for(exercise(Stale(), 0x1234, 0.001, {}), 0.025)

    async def test_stopped_agent_times_out_before_write(self):
        class Stopped(Link):
            async def snapshot(self):
                return report()
        link = Stopped()
        with self.assertRaises(TimeoutError):
            await asyncio.wait_for(exercise(link, 0x1234, 0.001, {}), 0.025)
        self.assertEqual(link.writes, [])

    def test_code_validation(self):
        self.assertEqual(code_value('16#1234'), 0x1234)
        self.assertEqual(code_value('0x1234'), 0x1234)
        for code in (0, 1, 0x7007, 65536, True):
            with self.assertRaises(TestError):
                code_value(code)


if __name__ == '__main__':
    unittest.main()
