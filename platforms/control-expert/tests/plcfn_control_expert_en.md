# Implementing PLCFN tests in Control Expert

[English](plcfn_control_expert_en.md) | [Українська](plcfn_control_expert_uk.md)

> **Example scope.** The parameterized `PLCFN` and global `SYS.PLCCFG` belong to the earlier implementation. Its tests do not validate [separate task and coordinator services](../../../runtime/plcfn_en.md) with AREA.

## Purpose and status

Working document for sequential discussion and implementation of automatic PLCFN tests on Control Expert. The [PLCFN plan](../../../tests/plcfn_en.md) gives general criteria; this document develops platform execution and result recording.

**Status dated 2026-11-25: initial agent import with a command-transport test prepared.** The [file and instructions](plcfn_agent/README_EN.md) include DDTs, one DFB with common sections and a separate test section, an instance and exchange container. Agent compilation/execution had not yet been checked at this stage. Other scenarios below remain for discussion. The [bench report](control_expert_environment_en.md) establishes only environment preparation and compilation of the earlier PLCFN scaffold.

**Update:** the author corrected and connected the DFB; the first command-transport run through a direct Python OPC UA client returned PASS (RUN_ID=1, 6 checks, no errors). [Report](plcfn_agent/validation_en.md). The complete reverse export has not been reconciled; success does not automatically cover the unreconciled XST or other tests. The retained report was read by repeated payload reads rather than requiring an unchanged per-cycle REVISION.

Current work prepares fragments/imports for the author to insert manually. This document does not initiate VM work. Automatic execution means the program performs the specified actions/checks and retains its conclusion after initial start.

## Proposed organization

### Legacy-test review summary

The [first-version review](../../../tests/plcfn_legacy_review_en.md) covers Unity Pro, MachineStruxure, TIA Portal and PLCnext. Inspected text contains procedures and automatic measurements, but no completed automatic test ready for direct migration. Native Unity Pro/MachineStruxure test sections require complete text exports for final assessment. No ready code has been migrated; old manual checks and defective fragments remain for discussion. The review maps the ten legacy checks to CE_PLCFN scenarios.

### Inside the PLC

Connect one test DFB to the existing application with two MAST calls: BEGIN before PLCFN and END after the rest of the program. Pass PLC_CFG, PLC_HMI and exchange data as INOUT. The agent can observe and perform writes defined by each test. It does not call PLCFN. A dedicated PLCFN instance is needed only when a scenario cannot use the operational context; it is not mandatory for every test.

Each test has its own internal ST section. Common control selects/monitors the test; its section implements steps, stimuli and assertions across BEGIN/END. Version 0.01 implements only one test and has no automatic suite traversal. Connecting to a running program cannot retrospectively check SCN1 or events already missed.

For an ordinary test: prepare data → execute the required call → check results → record the conclusion. Clearing/latency tests use stages before/after the call and the following pass. External clients must not inject values between these actions; PLC code handles short events and same-cycle assertions.

Use the `PFWTEST` CTRL/REPORT container and a separate `PFW_TEST_AGENT` instance rather than many independent globals. This test interface is not added to production PLC_HMI/PLC_CFG. Import instructions define the minimal 0.01 interface; expanded report fields below remain proposals.

A test has a bounded pass count or timeout and ends with a conclusion. Hang detection must not rely solely on the TQ/TQMS under test. PLC execution stopping also requires external timing supervision; an internal program cannot report timeout while not executing.

### External recording

Initially retain PLC results for inspection in an animation table without observing every pass. Next, read terminal results through OPC UA and write a protocol on the engineering PC. PLC-data/exporter formats remain open; proposed file output is JSON with a short Markdown or CSV summary.

Control Expert MCP supports import, compilation and authorized simulator operations; OPC UA MCP handles current values. Initial start may be manual. OPC UA start automation requires permitted writable test nodes; observe mode alone provides no writes. Modbus-mirror workarounds are outside this proposal.

## Run result

Each run needs identity and PLCFN/test/Control Expert versions, CPU/simulator, task periods and experiment conditions. Retain run/test results until an explicit next run; read/save the completed report before replacing it.

Table 1. Proposed per-test result data.

| Data | Purpose |
| --- | --- |
| Test identity | Stable scenario reference, e.g. CE_PLCFN_01 |
| State | Not run, running, PASS, FAIL, SKIP |
| Stage | Current or failing action/assertion |
| Reason code | Violated condition or reason for skipping |
| Expected and actual values | Evidence for diagnosis; representation depends on the check |
| Pass number | When the result or first violation was recorded |
| Additional measurements | Pulse count, duration, error or other required indicators |

Set PASS only after every assertion. SKIP always carries a reason and is not success. Retain the first failure; later normal state does not erase it. Active-scenario timeout produces FAIL with a reason, not indefinite waiting.

Clearing a report does not reinitialize PLCFN memory. Tests requiring a fresh instance must verify that prerequisite; pressing Start again must not produce false PASS.

## Tests for discussion

Table 2. Initial scenarios and possible automation.

| ID | Subject | Proposed execution | Status |
| --- | --- | --- | --- |
| CE_PLCFN_01 | First invocation and SCN1 | Fresh dedicated instance; count SCN1 and check successive calls | For discussion |
| CE_PLCFN_02 | Restart modes | External scenario per restart mode with before/after evidence; power loss needs a separate CPU experiment | For discussion |
| CE_PLCFN_03 | NOW, BCD and fractional time | Compare against an agreed reference and adapter resolution; calendar transitions separately | For discussion |
| CE_PLCFN_04 | TQ and TQM | Check pulse increments, no increments without pulses and boundaries; TQ must wrap | For discussion |
| CE_PLCFN_05 | TQMS source and ownership | Separately check time-base producer and consumer/task-context snapshot | For discussion |
| CE_PLCFN_06 | Pulses and square waves | PLC occurrence counters, duration/period checks; external accuracy reference | For discussion |
| CE_PLCFN_07 | NEWHR and NEWDAY | Controlled calendar conditions; one event in the first minute; RTC preparation separately agreed | For discussion |
| CE_PLCFN_08 | Equipment aggregation | Integrate EQ_TO_PLCSTAT with known contributions and expected totals | For discussion |
| CE_PLCFN_09 | Snapshots and clearing | Set accumulators; check PERM/HMI after the call and a zero following pass | For discussion |
| CE_PLCFN_10 | New alarm groups | Controlled group transitions and repeated calls without new edges; aggregator integration | For discussion |
| CE_PLCFN_11 | Commands | Write CMD once; check transport in both phases. Consumer execution is separate | Transport: one live PASS in the author-corrected project; remainder for discussion |
| CE_PLCFN_12 | Sound requests | Events, latching, reset commands and publication latency; no physical siren | For discussion |
| CE_PLCFN_13 | MAST diagnostics | Compare corresponding system indicators and the agreed maximum lifecycle | For discussion |
| CE_PLCFN_14 | Time-base error | External reference, numeric error and load conditions; simulator/physical CPU separately | For discussion |
| CE_PLCFN_15 | TQMS wraparound | Boundary values in isolated context; check producer and consumer modular difference | For discussion |
| CE_PLCFN_16 | Leave NEWMIN untouched | TRUE/FALSE before first/subsequent calls; values preserved | For discussion |
| CE_PLCFN_17 | Leave NEWSHIFT untouched | Likewise, without implementing shift scheduling in PLCFN | For discussion |
| CE_PLCFN_18 | DSBL replacing ALDIS | Bit-3 publication and clearing; OR of equipment contributions tested separately | For discussion |

Do not duplicate detailed general procedures: aggregation also uses the [EQ_TO_PLCSTAT plan](../../../tests/eq_to_plcstat_en.md). Advance each scenario separately: for discussion → agreed → code prepared → compiled → executed with a report link. PASS/FAIL describes a particular run, not the test forever.

## CE_PLCFN_01 — proposed first-invocation check

**Purpose:** verify that SCN1 is true only on the first call of a fresh instance and remains available after that call.

Proposed scenario:

1. Reserve a separate PLCFN with its own CFG/HMI, never called before this test starts.
2. Call it once per test-section pass for an agreed count, e.g. 10 passes.
3. After each call, assert SCN1 TRUE on the first call and FALSE thereafter. Count TRUE occurrences and record the first occurrence number.
4. PASS only after all passes: TRUE count=1, occurrence number=1, no violations. Otherwise FAIL with call number and expected/actual BOOL.

This test needs neither seconds nor millisecond clock; results can use pass numbers. External supervision is still required for application stopping.

Before coding, agree fresh-instance preparation and rerun procedure. A Start control does not imply private Initialized memory was cleared. Do not add Reset to production PLCFN just for the test. Exact initial TQ/TQM/TQMS and sound-request checks require separately agreed platform lifecycles; this test must not require resetting another task's shared clock.

## Next step

Import/build the initial agent using its instructions. Before an active run, set a verified neutral code unused by equipment in that application. No fixed new command code is agreed or added to the catalog. Record the first execution result; discuss subsequent tests individually. The SCN1 proposal above is not an implemented scenario.
