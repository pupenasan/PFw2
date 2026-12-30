# Individual procedural-component verification

[English](procedural_components_en.md) | [Українська](procedural_components_uk.md)

> **Deferred.** The [procedural control contract](../proc/README_EN.md) is under review. These checks apply to the examples described here.

## Purpose and status

Verify data, handlers, packing and processing order of components in the [entity inventory](../proc/program_entities_en.md). This is a plan, not an execution report. No PLC/simulator checks were run while writing the documentation. ST examples reproduce/adapt the checked basis; verify compilation on the selected platform.

## Conditions and recording

Create an isolated test program with two phases, two paths and two routes with distinct IDs. Use simulated CM with controlled states and separately observed commands. Service time/components in an explicit order. Do not connect the test program to physical outputs.

Before each independent scenario, retain an initial snapshot and set known commands, time and owners. Record before/after state, input condition, cycle number, function result, outputs and changed IN_OUT data. Do not invent a success criterion for returns unassigned in code: inspect data changes and record contract limitations.

## Phases and exchange

Table 1. Phase-component checks.

| Component | Actions | Criterion and assessment |
| --- | --- | --- |
| Phase, PROC_CFG, containers | Run two instances with different data; change one command | Other memory/HMI unchanged; CM commands follow bindings |
| STAPRC | Traverse every state; separately check pause/hold | Flags match STEP1 after the engine; WRK/NOTWRK are not complements |
| CMDPRC.ACK | Test a program request, HMI command, controller acknowledgment, matching and unrelated areas, and group acknowledgment of the owning equipment separately | An unrelated area has no effect. Otherwise verify acknowledgment of built-in and application causes, clearing of ACK after processing and no repeat without a new request |
| CMDPRC | Apply pulse/held requests before/after the engine | Identify consumption, clearing and repeated action; wrong order does not lose upper-level requests |
| PRMPRC | Test below, at and above each limit | No automatic STOP/HOLD. Only the earlier example clears errors in IDLE |
| PROC_MACH | For each timing error return to IDLE without acknowledgment, then issue `16#2004`. Separately acknowledge an active TMAX overrun in RUNNING | In IDLE the error persists until acknowledged. An active cause remains visible in STA.ALM and HMI bit 10 after re-evaluation. Acknowledgment triggers no transition or timer reset |
| PROC_MACH | Normal cycle, pause, hold, STOP, ABORT, RESET; simultaneous commands | Compare with actual transition table; record desired-contract deviations separately |
| PROC_MACH | In RUNNING enable minimum time checking, set T_STEP1 below TMIN, clear TMINERR and issue STOP and CMPLT together. Repeat in HELD | Both cases select STOPPING. The rejected command does not set TMINERR |
| PROC_MACH: ABORT | Set large T_STEP2 before ABORT; withhold completion | Record old-time effect on ABORTING and actual CM state; automaton completion does not prove CM stop |
| PROC_HMI | Apply all common codes and application route selection | Commands read before clearing; documented distinction between HMI code 1 and program START |
| PRC_PARA4 | Apply valid/invalid values and change during execution | Check phase-specific rules, units/application time; type alone is not a validator |
| PROC_TRANS_A | COND/NEXT 0/1 in every mode; targets 0, 1 and another state | CMDNEXT output, STEP1/STEP2/time changes follow contract; nominal UINT is not transition evidence |
| PROC_TRANS_A, direct transition | In `AUTO` with `COND = TRUE` test `13003 → 3000` and `4001 → 2001` separately without other commands | Before the engine call, `STEP1/STEP2` is `3/3000` and `2/2001` respectively, with `T_STEP2 = 0`. After `PROC_MACH` verify `STA.PAUSING` and `STA.RUNNING` respectively and confirm that the target step is retained |
| STAPRC_TO_DWORD | Toggle each flag and compare word | Check 0…15; assign no high-bit contract without platform verification |

For PROC_MACH, also check first scan, reinitialization with nonzero time, seconds quantization, HMI before increment and arithmetic boundaries. The [integration plan](procedural_control_en.md) details known deviations.

## Passive models and allocation

Table 2. Route-component checks.

| Component | Actions | Criterion and assessment |
| --- | --- | --- |
| PATH_CFG, PATH_STA | Change CM, direction and owner with phases inactive | Passive state updates without equipment commands; readiness, passage, operation and use rights remain distinct |
| PATH_AGGR_INIT | Two cycles with different CM states; deliberately skip/duplicate initialization | Correct cycles retain no stale contribution; incorrect-order effects are visible |
| PATH_AGGREQ_CORE, PATHCONST | For each mask, toggle RMTREADY, RMT/MAN, STRTD/STPD, RDY, ALM/BLCK | EXCL_ALL excludes only named groups; RDY/alarms still contribute |
| ROUTE_AGGR_INIT | Prepare SELECTED/ACTIVE and old alarms | SELECTED/ACTIVE preserved, accumulators restart; an empty composition is not a ready resource |
| ROUTE_AGGREQ_PATH | Two paths, one owned by another route; toggle ESTABLISHED | Foreign OWNER_ID prevents aggregate ALLOCATED; STRTD/OPND account for route establishment |
| PATH_CAN_ALLOCATE | Zero, free, same and foreign owner | Availability matrix respected; data unchanged |
| PATH_ALLOCATE | First request, renewal, competing route | Only permitted owner/timestamp updated; conflict preserves rights; ALLOCATED updated separately |
| PATH_ALLOC_CTRL | Before/at/after timeout; zero owner | Strict boundary reproduced; specified commands/requests/steps cleared, not arbitrary memory |
| ROUTE_ALLOC_PATH | Enumerate ACTIVE/CANALLOC and actual PATH availability | Call conditions/BOOL follow description; FALSE is not a distinct reason code |
| PATH_TIME_UPDATE | Zero/nonzero T_PREV, STEP=0, nonzero step change, accumulation limit | Correct reset rule; step changes require explicit reset; overflow tested separately |
| PATH_TO_HMI | Toggle every published flag; prefill word with ones | Bits 0…20 follow mapping, 21…31 clear; CANALLOC absent; FALSE return is not failure |

For two routes, test concurrent need for one shared path, stopped renewal, call order and partial allocation of a multipath set. Atomicity/fair arbitration requires separate criteria and mechanisms; a simple single-path test does not establish them.

## Sequencers, cycle and historical elements

Supply slow/missing feedback from specific CM. Check receiver-first startup, source-first shutdown, delays, clearing and phase-state completion. Whole-route aggregation must not create circular waiting among steps not yet performed.

Separately test prevention of unagreed direction changes under active flow, hold on lost ESTABLISHED, external correction and RESTART. For shared transport, reproduce direct use and recirculation: stopping one operation must respect its rights, not a symmetric last-user assumption.

Record cycle timing of command formation, consumption, clearing and phase feedback reads. Check IDLE, terminal states and absence of duplicate instance servicing. Check reserve call/HMI bindings separately from declarations.

For SEQ_TRANS_A, enumerate COND and targets 0, 1 and another step; completion returns only for target 1. This verifies the component, not activity of the residual PATH branch. For PATH_CTRL, document its two automata/timestamps separately from current PATH_TIME_UPDATE accumulation; do not test the mechanisms as interchangeable.

PROC_BUF checks remain limited to its declaration until an exchange protocol is agreed. Distinguish PH_1's timed prototype from technological work. Record PHFN_UNLOAD's empty body instead of inventing an expected process result. Do not connect historical elements to an active application merely to verify documentation.

## Report

Additional phase-policy checks:

- With three sequential phases, simulate a busy final receiver. Check the upstream PAUSING/PAUSED cascade and recovery without adding backward commands between phases.
- For a horizontal dependency, separately check initial waiting, first confirmation and subsequent loss. Mandatory confirmation and the two-aspiration-zone project exception have different initial conditions; do not combine them into one wait.
- For multiple-route phases, test invalid option number, selection changes only in IDLE, prohibited START while busy and automatic permission after resource release without reselection. Compare SELECTED/ACTIVE with IO[1]/IO[2].
- For cleaning command, check allowed RUNNING/PAUSED and ignoring elsewhere. During COMPLETING retain active route/use rights; renewed product must cancel absence dwell. For machine cleaning check ordered “level disappears — closed feedback confirmed,” not an AND of unrelated historical states.
- Test upper-level all-or-nothing route policy with two competing phases: after initial CANALLOC assessment, change path ownership at an allowed cycle position. One PATH_ALLOCATE result does not prove policy for the entire set.
- In STARTING without resource confirmation, check separate waiting-time supervision. Successful TMAX behavior in RUNNING is not a substitute.

Record code version/platform, cycle, initial data, actions, before/after snapshots and conclusion. Distinguish reproduced example behavior from fulfillment of the desired contract. Private installation data remain local; do not claim passing results without actual execution.
