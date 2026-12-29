# Control Expert implementation example

## Scope and documentation

This reference describes the initial PFw2 adaptation for Control Expert 16.4 / M580. Its platform choices do not change portable PFw2 contracts or establish compatibility with other controller families and versions.

The documentation repository maintains the [platform decisions](https://github.com/pupenasan/PFw2/blob/main/platforms/control-expert/implementation_uk.md), [implementation plan](https://github.com/pupenasan/PFw2/blob/main/platforms/control-expert/plan_uk.md) and [package overview](https://github.com/pupenasan/PFw2/blob/main/platforms/control-expert/README.md). Use the relevant artifact instructions before importing a component; distinguish prepared source files, compiled components and runtime evidence.

## Data, handlers and execution

- Use native DDT for object and exchange data. Preserve signedness, widths, array bounds, CFG/HMI separation and object identity semantics; `DWIVAR.V` carries DINT.
- Implement handlers as ST DFBs. Adapt function-style return values to an explicit `RESULT` output when needed; call the DFB as a statement. Do not treat unassigned legacy BOOL returns as operation acknowledgements. Built-in functions remain available without custom EFB development.
- A reusable DFB may sequentially handle several objects only with per-object state, timing and history in the corresponding external data. Initialize scratch values and outputs on every relevant call path. PLCFN has a dedicated MAST service instance.
- Pass execution context explicitly to reusable handlers. The initial adaptation has one MAST equipment context; it is not an isolated multi-task/AREA implementation.
- MAST order: PLCFN publishes previous aggregation and clears accumulators; initialize on SCN1; acquire inputs/quality and process input LVL1; form application requests; run LVL2 and current aggregation; process output LVL1 and publish outputs. ACK to an already processed input LVL1 is consumed on its next invocation. Define latency explicitly.
- Begin with symbolic OPC UA access and Data dictionary. Do not assume memory overlays or inherit fixed `%MW` addresses from older examples.
- Keep native per-component `.xdd`/`.xdb`/`.xst` sources and later assemble an aggregate `lib.xst`. Project hardware, security settings and instance lists are outside the reusable library. Preserve native protected settings when choosing an export/import workflow.

The discrete valve, modulating valve and mixer drive are example types in this platform package, not a mandatory PFw2 LVL2 catalog. Device stays a separate hardware/interface model; do not reintroduce legacy LVL0, dynamic channel mapping or universal CLSID.

## Time adapter and artifact status

The initial time adapter uses one FAST owner to increment a private UDINT clock by a configured 5 ms period with explicit rollover handling. PLCFN snapshots it into TQMS once per MAST pass. MAST initialization must not reset FAST-owned time. This is nominal-period integration, not a proven accurate clock. Availability, missed activations, restart behavior, rollover and error require verification against an independent reference. Calendar conversion and MAST diagnostics are separate platform services.

The [PLCFN scaffold](https://github.com/pupenasan/PFw2/blob/main/platforms/control-expert/src/README.md), version 0.01, was imported and compiled with zero errors/warnings. That result validates the five DDTs, DFB interface, instance and MAST binding only; the scaffold does not implement service behavior.

The [version 0.02 import package](https://github.com/pupenasan/PFw2/blob/main/platforms/control-expert/import/README.md) contains an initial algorithm and FAST integration. Its compilation and runtime validation are not established by the scaffold build or the command-test result below. Its interval pulses and counters use elapsed TQMS; `NOWns` is zero because calendar resolution is one second, and task maximum follows the system MAST maximum.

That import still detects calendar hour/day changes, including RTC corrections. The agreed contract permits one `NEWHR`/`NEWDAY` pulse within the first calendar minute of the corresponding period; combining `P60S` with zero calendar minute or hour/minute conditions is the agreed simplification. The import has not yet been updated to that decision. Keep artifact behavior separate from the [PLCFN contract](https://github.com/pupenasan/PFw2/blob/main/runtime/plcfn_uk.md).

## PLCFN test integration

The current test-agent design attaches one `PLCFN_TEST_AGENT` DFB to the application, called at BEGIN before PLCFN and END after application/aggregation. It makes no extra PLCFN invocation. `PLC`, `HMI`, `CTRL` and `REPORT` are INOUT, including the deliberate writes of active tests. Each test has its own internal ST section; common sections handle requests, phase order and report publication. An isolated PLCFN instance is needed only where the particular scenario requires one, such as testing the first invocation of a fresh instance. Restarting a runner does not reset private DFB memory or imply a production Reset input.

The initial agent implements command transport, not a suite scheduler or equipment command execution. Its test code defaults to zero, which is rejected; `0001` and `7007` are also rejected. Select a neutral code after checking application consumers rather than adding a new framework command.

The external Python client uses asyncua directly. It writes only CTRL, with REQ_ID last, and validates quality, agent progress, request acknowledgement and run identity. A report field named `STEP1` avoids the reserved name `STEP`; the client's logical key `STEP` maps to the actual field through configuration.

Equal even REVISION reads require coherent, fresh server publication and may time out when revision changes every cycle. The client's retained mode compares unchanged report payload across two reads and requires a fresh acknowledged run ID and agent progress before starting. This mode applies to retained terminal results under single-client ownership; it does not provide atomic live measurements or repair independent server caching. Do not rely on host polling to capture one-scan events or use the tested clock as its own independent reference.

Detailed test criteria, procedures and client configuration belong to [PLCFN tests](https://github.com/pupenasan/PFw2/blob/main/tests/plcfn_uk.md), [Control Expert scenarios](https://github.com/pupenasan/PFw2/blob/main/platforms/control-expert/tests/plcfn_control_expert_uk.md) and the [test-agent instructions](https://github.com/pupenasan/PFw2/blob/main/platforms/control-expert/tests/plcfn_agent/README.md). Read them before executing a test that writes application data.

## Verification limits

Recorded evidence dated 2026-11-25 includes one command-transport run with PASS and six internal checks on a corrected, integrated DFB, plus twelve offline client-protocol tests. The [execution report](https://github.com/pupenasan/PFw2/blob/main/platforms/control-expert/tests/plcfn_agent/validation_uk.md) records the result and its limits. Full reconciliation of the corrected DFB with repository exports remains incomplete. This evidence does not certify the repository XST, equipment consumer actions, other PLCFN services or a complete automatic suite.

The [legacy-test review](https://github.com/pupenasan/PFw2/blob/main/tests/plcfn_legacy_review_uk.md) separates manual procedures, measurement counters and native artifacts whose executable bodies require further export. No legacy executable test has been imported; historical pass notes are not PFw2 runtime evidence.
