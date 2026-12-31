# Control Expert implementation example

## Scope and documentation

Use Control Expert 16.4, M580 BME P58 3040 / 04.60 and the local simulator for the new T1/T2 verification work. Keep Machine Expert as the source for the original package. These are platform decisions.

Start with the [implementation plan](https://github.com/pupenasan/PFw2/blob/main/platforms/control-expert/plan_en.md). In a checkout use the local files in `platforms/control-expert/`: `implementation_en.md`, `artifacts_en.md`, `demo_en.md` and `tests/acceptance_en.md`. Follow `runtime/plcfn_en.md` over older exports. The external control-expert skill and MCP/UDE support automated engineering. Remote access and OPC UA configuration stay local. Without a bench report only offline checks.

## Data, handlers and execution

- Use native DDT for object and exchange data. Preserve signedness, widths, array bounds, CFG/HMI separation and object identity semantics; `DWIVAR.V` carries DINT.
- Implement handlers as ST DFBs. Adapt function-style return values to an explicit `RESULT` output when needed; call the DFB as a statement. Do not treat unassigned legacy BOOL returns as operation acknowledgements. Built-in functions remain available without custom EFB development.
- A reusable DFB may sequentially handle several objects only with per-object state, timing and history in the corresponding external data. Initialize scratch values and outputs on every relevant call path. PLCFN has a dedicated MAST service instance.
- Start with a single MAST context, TASK_CFG.ID = 0, one default AREA[0], and separate TASK_HMI and PLC_HMI instances. Use AREA_CFG in TASK_CFG and AREA_HMI in both interfaces. Count alarms by area. Pass the local context explicitly.
- First implement CE01. Run parameterless PLCFN (proposed MAST ST section) before the task-specific TASKFN DFB. PLCFN copies the last completed snapshot out and commands in. TASKFN accepts commands, updates time and diagnostics, publishes local statistics and clears accumulators. Initialize on SCN1, process inputs, application requests, equipment and outputs. Contributions in scan k reach TASK_HMI in k+1 and PLC_HMI in k+2. Multiple areas and multitasking require separate verification.
- Begin with symbolic OPC UA access and Data dictionary. Do not assume memory overlays or inherit fixed `%MW` addresses from older examples.
- Keep native per-component `.xdd`/`.xdb`/`.xst` sources and later assemble an aggregate `lib.xst`. Project hardware, security settings and instance lists are outside the reusable library. Preserve native protected settings when choosing an export/import workflow.

The discrete valve, modulating valve and mixer drive are example types in this platform package, not a mandatory PFw2 LVL2 catalog. Device stays a separate hardware/interface model; do not reintroduce legacy LVL0, dynamic channel mapping or universal CLSID.

## Time adapter and artifact status

The old FAST clock is a candidate time source. Verify its nominal 5 ms period, rollover, drift and restart behavior. TASKFN updates TASK_CFG.TQMS on every task call. A FAST helper does not validate multiple independent equipment tasks.

**Historical evidence only.** The [PLCFN scaffold](https://github.com/pupenasan/PFw2/blob/main/platforms/control-expert/src/README.md), version 0.01, was imported and compiled with zero errors/warnings. That result validates the five DDTs, DFB interface, instance and MAST binding only; the scaffold does not implement service behavior.

The [version 0.02 import package](https://github.com/pupenasan/PFw2/blob/main/platforms/control-expert/import/README.md) contains an initial algorithm and FAST integration. Its compilation and runtime validation are not established by the scaffold build or the command-test result below. Its interval pulses and counters use elapsed TQMS; `NOWns` is zero because calendar resolution is one second, and task maximum follows the system MAST maximum.

The old import still detects calendar hour/day changes, including RTC corrections. The agreed contract permits one `NEWHR`/`NEWDAY` pulse within the first calendar minute of the corresponding period; combining `P60S` with zero calendar minute or hour/minute conditions is the agreed simplification. The import has not yet been updated to that decision. Keep artifact behavior separate from the [PLCFN contract](https://github.com/pupenasan/PFw2/blob/main/runtime/plcfn_uk.md).

## Previous PLCFN test integration

The earlier test-agent design attaches one `PLCFN_TEST_AGENT` DFB to the application, called at BEGIN before PLCFN and END after application/aggregation. It makes no extra PLCFN invocation. `PLC`, `HMI`, `CTRL` and `REPORT` are INOUT, including the deliberate writes of active tests. Each test has its own internal ST section; common sections handle requests, phase order and report publication. An isolated PLCFN instance is needed only where the particular scenario requires one, such as testing the first invocation of a fresh instance. Restarting a runner does not reset private DFB memory or imply a production Reset input.

The initial agent implements command transport, not a suite scheduler or equipment command execution. Its test code defaults to zero, which is rejected; `0001` and `7007` are also rejected. Select a neutral code after checking application consumers rather than adding a new framework command.

The external Python client uses asyncua directly. It writes only CTRL, with REQ_ID last, and validates quality, agent progress, request acknowledgement and run identity. A report field named `STEP1` avoids the reserved name `STEP`; the client's logical key `STEP` maps to the actual field through configuration.

Equal even REVISION reads require coherent, fresh server publication and may time out when revision changes every cycle. The client's retained mode compares unchanged report payload across two reads and requires a fresh acknowledged run ID and agent progress before starting. This mode applies to retained terminal results under single-client ownership; it does not provide atomic live measurements or repair independent server caching. Do not rely on host polling to capture one-scan events or use the tested clock as its own independent reference.

Detailed test criteria, procedures and client configuration belong to [PLCFN tests](https://github.com/pupenasan/PFw2/blob/main/tests/plcfn_uk.md), [Control Expert scenarios](https://github.com/pupenasan/PFw2/blob/main/platforms/control-expert/tests/plcfn_control_expert_uk.md) and the [test-agent instructions](https://github.com/pupenasan/PFw2/blob/main/platforms/control-expert/tests/plcfn_agent/README.md). Read them before executing a test that writes application data.

## Verification limits

Recorded evidence dated 2026-11-25 includes one command-transport run with PASS and six internal checks on a corrected, integrated DFB, plus twelve offline client-protocol tests. The [execution report](https://github.com/pupenasan/PFw2/blob/main/platforms/control-expert/tests/plcfn_agent/validation_uk.md) records the result and its limits. Full reconciliation of the corrected DFB with repository exports remains incomplete. This evidence does not certify the repository XST, equipment consumer actions, other PLCFN services or a complete automatic suite.

The [legacy-test review](https://github.com/pupenasan/PFw2/blob/main/tests/plcfn_legacy_review_uk.md) separates manual procedures, measurement counters and native artifacts whose executable bodies require further export. No legacy executable test has been imported; historical pass notes are not PFw2 runtime evidence.
