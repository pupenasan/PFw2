# Importing the PLCFN test agent into Control Expert

[English](README_EN.md) | [Українська](README.md)

> **Example scope.** The parameterized `PLCFN` and global `SYS.PLCCFG` belong to the earlier implementation. Its tests do not validate [separate task and coordinator services](../../../../runtime/plcfn_en.md) with AREA.

Version 0.01 dated 2026-11-25. The initial file was prepared for manual import, after which the author made corrections. Live verification and source-equivalence status are stated below. Earlier PLCFN scaffold build results do not apply to this FB.

**Later update dated 2026-11-25:** the author corrected and connected the agent in the application. The first live command test through a direct Python OPC UA client returned PASS: RUN_ID=1, CHECKS=6, STEP1=5, ERROR_ID=0, SEQUENCE_ERRORS=0. This verifies the author's corrected DFB, not equivalence of all source files to the current project. STEP was changed to STEP1 in the export too; a complete reverse export of the other corrections is still unavailable. [Report and verification limits](validation_en.md).

## Contents and connection

Import [PLCFN_TEST_AGENT.xst](PLCFN_TEST_AGENT.xst). It contains DDTs `TEST_AGENT_CTRL`, `TEST_AGENT_REPORT`, `TEST_AGENT_DATA`, DFB `PLCFN_TEST_AGENT` and globals `PFW_TEST_AGENT`, `PFWTEST`. Existing `PLC_CFG` and `PLC_HMI` are not redefined; `PLC_CFG.CMDHMI` and `PLC_HMI.CMD` must be UINT. The old PLCFN import need not be imported again.

The DFB has three ST sections in this order: `Control`, `Test_Command`, `Publish`. Check the order after import; `Publish` must run last. Separate `.st` files are the sources of these sections, not extra MAST sections.

At the beginning of MAST, **before the single normal PLCFN call**:

```pascal
PFW_TEST_AGENT(ENABLE := TRUE, PHASE := 0,
    PLC := PLC, HMI := PLCHMI,
    CTRL := PFWTEST.CTRL, REPORT := PFWTEST.REPORT);
```

At the end of MAST, after equipment and aggregation:

```pascal
PFW_TEST_AGENT(ENABLE := TRUE, PHASE := 1,
    PLC := PLC, HMI := PLCHMI,
    CTRL := PFWTEST.CTRL, REPORT := PFWTEST.REPORT);
```

If working variables have different names, change the actual `PLC`/`PLCHMI` bindings. The agent does not call PLCFN itself. Both calls must execute in one task, on the same structures, without conditional skipping. To disable the agent, pass `ENABLE := FALSE` at both points while retaining the calls. After download, without a request, it writes nothing to PLC/HMI. It can be connected to an already running PLCFN.

## First test: command transport

Test 1 covers the transport part of CE_PLCFN_11. It needs a code **not handled by equipment or other consumers in the particular application**. The agent cannot establish an arbitrary code's neutrality itself. No fixed new code is added to the general command catalog. Values 0, 16#0001 and 16#7007 are rejected.

Before the first run, select a code after checking application consumers. Do not run while other clients/program sources issue commands. A concurrent write invalidates the experiment; it does not prove a PLCFN defect. Before the initial write, the agent also checks HMI.CMD and PLC.CMDHMI are zero; it does not overwrite an occupied channel.

Start through an animation table or OPC UA:

1. Set `PFWTEST.CTRL.TEST_CODE` to the verified neutral code.
2. Set `PFWTEST.CTRL.CMD := 1` to run test 1.
3. **Last**, write a fresh nonzero `PFWTEST.CTRL.REQ_ID` differing from `REPORT.ACK_ID`.
4. Wait for `REPORT.ACK_ID = REQ_ID`; `REQ_ERROR` must be 0.
5. Read `REPORT.STATE`: 2 is PASS, 3 is FAIL. After acceptance, the test spans two complete application passes; success includes `CHECKS=6`, `STEP1=5`.

Before repeating, save the report and write a new REQ_ID. CMD=1 may remain set: another run requires changed REQ_ID. A request during an active test is rejected, not queued. This version has no suite queue, Abort command, timer, result array or automatic progression to unimplemented scenarios.

Table 1. Test-section steps.

| STEP1 | Phase | Action or expectation |
| --- | --- | --- |
| 1 | BEGIN | Check free channel; write TEST_CODE to HMI.CMD |
| 2 | END | HMI.CMD=0, PLC.CMDHMI=TEST_CODE |
| 3 | Next BEGIN | HMI.CMD=0, PLC.CMDHMI=TEST_CODE |
| 4 | Next END | HMI.CMD=0, PLC.CMDHMI=0 |
| 5 | Complete | PASS; no further test writes |

This checks values at two points, not absence of intermediate changes or equipment command execution. The agent writes HMI.CMD only at step 1. On failure it neither clears nor restores command fields: extra writes could conceal the cause. After interrupted execution, inspect the current channel state before repeating.

## Report and errors

REPORT.STATE: 0 not yet run, 1 running, 2 PASS, 3 FAIL. The first FAIL stops the scenario and remains until a new accepted run. On FAIL, `STEP1` retains the failing step; `EXPECTED` and `ACTUAL` contain compared values. This is not a RETAIN protocol: restart/initialization can erase the report.

Table 2. Request rejection: REQ_ERROR.

| Code | Reason |
| --- | --- |
| 0 | Request accepted |
| 1 | Previous test still running |
| 2 | Unknown control command |
| 3 | Agent disabled or phase sequence violated |
| 4 | No valid test code supplied |

Table 3. FAIL reasons in ERROR_ID.

| Code | Reason |
| --- | --- |
| 10, 11 | HMI.CMD or PLC.CMDHMI respectively occupied before the write |
| 12, 13 | HMI.CMD not cleared or code not published at first END |
| 14, 15 | New incoming command or changed published code at next BEGIN |
| 16, 17 | HMI.CMD or PLC.CMDHMI nonzero at second END |
| 20 | BEGIN/END alternation violated; EXPECTED/ACTUAL contain phases |
| 21 | ENABLE removed during an active test |

SEQUENCE_ERRORS counts phase violations even outside a test. BEGIN after an incorrect call restores alternation. The agent cannot detect absence of both calls itself.

For OPC UA, read REVISION, report fields, then REVISION again. Accept only equal even revision values. The external client writes CTRL only, not local sections or REPORT. Retry reading if no coherent report is obtained. An external timeout is required for PLC stop or absent calls; REVISION also indicates agent progress. REPORT updates twice per cycle, so a slow client may need several attempts. Reidentify the session after full REVISION wrap or reinitialization.

A practical run timed out with this method: REVISION changed faster than sequential UA reads. For a retained terminal result, the client supports `snapshot_mode: "retained"`: two successive reads of all fields with equal contents except REVISION. A fresh request number and RUN_ID check distinguish the previous result; REVISION separately confirms progress before start. This mode was used for the first successful run. It is not an atomic snapshot of live measurements: it needs one controlling client, a retained terminal report and fresh server fields. A future suite needs a separately agreed stable report snapshot; unconditional REVISION increment on every call does not make such a snapshot convenient to read.

## Rebuilding the file

`python build_import.py` builds XST from three ST sources and interface definitions in the generator. Edit those sources, then rebuild XST. XML validation does not replace import, analysis and execution in Control Expert.

## External Python test through OPC UA

[opcua_test.py](opcua_test.py) connects directly through [asyncua](https://opcua-asyncio.readthedocs.io/en/latest/usage/get-started/minimal-client.html), without MCP. It checks read quality, agent progress and absence of another active/pending request; writes TEST_CODE and CMD, then a fresh REQ_ID last. It accepts a report only for that RUN_ID, TEST_ID=1 and acknowledged request. PASS additionally requires ERROR_ID=0, CHECKS=6 and STEP1=5. The client need not observe the intermediate running state because the terminal result remains in the PLC.

Preparation:

1. Install [requirements.txt](requirements.txt) into the selected Python environment: `python -m pip install -r requirements.txt`.
2. Copy the [configuration example](opcua_config.example.json) to a local file. Set the actual endpoint, exact CTRL/REPORT NodeIds, certificates and verified neutral test_code. REPLACE values are placeholders, not actual addresses. Do not publish local configuration, keys or protocols.
3. For Basic256Sha256/SignAndEncrypt, establish server trust in the client certificate. server_certificate contains the trusted server certificate; the client compares it with the session certificate. Application URI must match the client certificate. Certificates are not automatically created or trusted.
4. auth.type can be anonymous, username (username_env/password_env name environment variables) or certificate (certificate/private_key identify user-identity files). User and application certificates have different roles. Resolve relative paths from the configuration directory. Policy None requires explicit selection; there is no automatic downgrade.

Run from the script directory:

```powershell
python opcua_test.py --config "C:\path\local-config.json" --output "C:\path\run-result.json"
```

Paths in the example are illustrative. Exit codes: 0 PASS; 1 PLC-reported FAIL; 2 client error, rejected request or timeout; 130 user interruption. JSON records request identity, initial/last report, write attempts, result and times. output is overwritten, so use distinct filenames for run history. timeout_s bounds connection and the entire experiment. After a network error, the client neither reruns nor clears the command: the PLC may already have executed the request.

One client must own CTRL during the experiment; this interface provides no atomic acquisition among clients. Interpretation requires current, coherent OPC-server data: double REVISION reads do not repair independent field caching. If fields update separately, use a separate snapshot/publication-acknowledgment mechanism; otherwise the conclusion is unreliable. The test confirms the protocol and internal agent conclusion, not independent proof of every internal assertion.

Local client-logic checks:

```powershell
python -m unittest discover -s . -p test_opcua_client.py -v
```

On 2026-11-25, 12 local checks passed: fast completion, write order/types, FAIL, inconsistent PASS, rejection, busy agent, pending request, phase violation, old report, stopped agent and two retained-report cases. These model exchange without an OPC server. Separately, asyncua 2.1.0 was installed in an isolated VM Python environment and the report's live read/run was performed. The complete author-corrected DFB has not yet been reconciled with the repository.

`--observe` and `--browse-report` are read-only: current-report observation and browsing actual REPORT children respectively. Python's STEP key remains logical; configure its NodeId for the actual STEP1 field.
