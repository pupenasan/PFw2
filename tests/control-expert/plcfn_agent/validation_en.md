# First command-test execution through OPC UA

[English](validation_en.md) | [Українська](validation_uk.md)




Date: 2026-11-25. The author imported, corrected and connected the agent to the test program with two calls. Verification used a direct Python client, without MCP, PLC-project changes, application download or client-issued RUN/STOP commands.

## Conditions and result

The client ran on the engineering VM in an isolated Python 3.13 x86 environment with asyncua 2.1.0. The connection used Basic256Sha256/SignAndEncrypt with existing application and user certificates and server-certificate verification. Private keys remained on the VM. REPORT field NodeIds were confirmed by live browsing and returned Good quality.

The client wrote only CTRL.TEST_CODE=16#1234, CTRL.CMD=1 and, last, CTRL.REQ_ID=1. This code was used for a test program in which the author reported only a PLCFN call with no equipment command consumers. It is not a new general PFw2 command.

Table 1. Recorded terminal result.

| Metric | Value |
| --- | --- |
| Request / acknowledgment / RUN_ID | 1 / 1 / 1 |
| TEST_ID | 1 |
| STATE | 2 — PASS |
| STEP1 | 5 — completed |
| CHECKS | 6 |
| REQ_ERROR / ERROR_ID | 0 / 0 |
| SEQUENCE_ERRORS | 0 |
| External client duration, including connection | 3.5 s |

## Integration findings

- The author replaced the reserved name STEP with STEP1. This was confirmed through OPC UA and synchronized with the export sources. Python uses the logical key STEP with a configured NodeId for the actual STEP1 field.
- Reading an unchanged REVISION across UA requests timed out because the agent continuously updates the revision. The client obtained the result in retained mode: rereading unchanged report contents, checking a fresh run number and confirming agent progress before starting. Do not generalize this mechanism to atomic reading of live measurements.

## Limits of the conclusion

PASS applies to one command-transport run and six internal checks in the author's current program. It does not establish equipment command execution, other PLCFN functions, negative scenarios on a real PLC or exact equivalence of the prepared XST and the corrected project. A complete export of the author's changes has not yet been reconciled. The 3.5 s duration describes the external experiment, not the two-cycle scenario inside the PLC.

Raw protocols containing addresses and NodeIds remain in the project's local context. No further active runs were performed after obtaining PASS.
