# Procedural Control

## Scope and evidence status

Recipe control and routing are deferred. Treat historical recipes and route examples as implementation context only.

For conceptual comparison with ISA-106, see O. Pupena's 2024 article, https://doi.org/10.15673/atbp.v16i4.3017, and the human bibliography `general/references_UA.md`. Its recommendation is to consider combining ISA-88 tools and ISA-106 practices after reconciling their concepts. Distinguish procedure specifications from implementation, allow non-1:1 mappings, and do not equate the physical Device interpretation with a software CM. Criticism of insufficiently described composable procedures does not establish their prohibition. The article is author analysis, not a PFw2 implementation contract, and creates no FSM ban or mandatory recipe engine. Distinguish early Procedure Requirement Model wording from later Procedure Specification Model wording when discussing particular sources.

Procedural control coordinates technological actions using equipment commands and feedback. The human documentation is `proc/README.md`, with component semantics in `proc/procedure_uk.md`, implementation deviations in `proc/implementation_uk.md`, and detailed tests in `tests/procedural_control_uk.md` in the documentation repository. This reference remains usable without that repository.

The description retains applicable PACFramework concepts and is grounded in static inspection of a PFw2 PLCopen export dated 2026-11-12. It is not a runtime validation report. Historical recipe implementations and current recipe drafts do not establish a universal PFw2 recipe, Batch, EM/Unit, allocation or masterdata contract.

## Framework rules

Equipment phases, operations, unit procedures and process cell procedures share PROC_CFG, PROC_HMI and PROC_MACH, with optional level-specific extensions. This is a design contract, not verified implementation at every level. Equipment membership may be implicit in code. Do not require an extra instance or ID solely to express it. See the equipment responsibility section of `proc/README_EN.md`.

Equipment determines CMD.ENBL per phase and prevents simultaneous incompatible starts even within a single scan. Compatibility is independent of allocation. The project defines the response to loss of permission during execution. STA.PRCACT covers only the equipment's own non-IDLE elements. Elements inherit equipment AREA including AREA[0] for alarms, supported area commands and HMI without PROC_CFG.AREAID. AREA and multitasking remain untested. Prefer the same task as the equipment. Across tasks, ensure consistent data, authorization before command processing and fresh activity data before release.

Each project defines and implements how states and modes propagate between procedural elements at different levels. The `PROC` core does not propagate them automatically.

The `ENCMD_*` flags must reflect the transitions allowed from the current state for the actions assigned to the HMI buttons. For a multifunction button, check the action it performs in that state.

For both program and HMI commands, `START` from `IDLE`, `RESUME` from `PAUSED` and `RESTART` from `HELD` require `CMD.ENBL = TRUE`. In `COMPLETE`, `STOPPED` and `ABORTED`, `RESET` is independent of `CMD.ENBL`. Apply the same rule to `STA.ENCMD_START` based on the current action of HMI button code 1. In `RUNNING`, both program and HMI commands can request `PAUSE` regardless of `CMD.ENBL`. Loss of permission alone does not initiate a pause.

Rank simultaneous commands permitted in the current state from highest to lowest as `ABORT → STOP → HOLD → PAUSE → CMPLT → RESUME/RESTART`. In `PAUSED`, `CMPLT` takes priority over `RESUME`. In `HELD`, it takes priority over `RESTART`. In either case, select `COMPLETING` unless a higher-priority command applies. In the example, the last CMPLT check in HELD can override STOP. ABORT selects ABORTING before CASE, bypassing the HELD branch.

PFw2 also applies the ISA-88 distinction between equipment capabilities and procedures to continuous production work centers (Production Units). For example, line startup, a change of operating regime and shutdown can each be implemented as a procedure without a recipe or batch. This is a PFw2 design choice. COMPLETE applies to the individual procedural element. A line may keep running under basic control after startup completes. The consumer interface determines whether acknowledgment is needed.

**Note.** By default, a delay in COMPLETE triggers an automatic RESET to IDLE. The project defines the delay. If a consumer such as a batch engine must confirm receipt of the result, disable timed reset and wait for RESET after confirmation. The delay does not limit the actions in COMPLETING. STOPPED and ABORTED require RESET. In these states HMI button code 1 requests RESET only. The earlier example engine also accepts program START in ABORTED. This differs from the contract.

By default, `CMPLT` can trigger a transition to `COMPLETING` only from `RUNNING`, `PAUSED` and `HELD`. In `PAUSED` and `HELD`, completion requires no prior `RESUME` or `RESTART`.

The `PROC_MACH` example also allows this transition from `STARTING`, `PAUSING`, `HOLDING` and `RESTARTING`. This can interrupt the current state algorithm, so the developer explicitly defines any such exceptions in the project.

By default, accept `START` only in `IDLE`. In `COMPLETING` and `STOPPING`, it does not interrupt completion or stopping. The developer may explicitly define project-specific exceptions for these two states. The example also accepts programmatic `START` in `COMPLETING` and `STOPPING` and transitions directly to `STARTING`.

Discard any `START` received in `COMPLETE`, even if the delay expires during the same call. A new `START` is required after the transition to `IDLE`.

The human adaptation in `proc/control_model_uk.md` connects equipment roles, material-flow topology, procedural work and program execution. Keep these views distinct. A phase is a lifecycle-bearing technological action; a sequencer is an implementation helper for part of that action and need not have its own PROC_CFG/HMI. A separately managed auxiliary activity may instead warrant an independent phase.

For material-flow applications, the checked approach uses passive PATH/ROUTE models: PATH is a static unambiguous segment, ROUTE a selected ordered composition. Aggregators observe CM states independently of phase activity. The phase selects a route and requests its use, establishes directions and commands CM through route sequencers or its special logic. Do not insert a mandatory active PATH command layer. PATH/ROUTE are application patterns, not requirements for every procedure. Avoid a mirror-only one-PATH ROUTE unless it has its own identity or behavior.

Keep readiness, availability for allocation, granted ownership, route establishment and actual operation distinct. Shared boundary equipment in two passive aggregates does not give both users command authority. Distinguish exclusive resources from compatible concurrent use; define start/direction/stop/release authority. Main-flow and recirculation users may have asymmetric rights, so do not infer a universal last-user-stops rule. Paused may retain transport or recirculation; document actual equipment actions and recovery per phase.

- Separate equipment belonging from action decomposition. Filling, dosing and heating use equipment; use by a procedure does not classify that equipment as EM. CM LVL2 and CM LVL1 have no own ISA-88 procedural control. Composite CM and internal FSMs alone do not create procedural objects or new LVLs.
- Equipment procedural elements implement executable technological behavior. Recipe procedural elements select/coordinate those capabilities and their parameters. Procedural control can operate without a dynamic recipe engine.
- Describe purpose, resources, start conditions, parameter units, completion and deviation behavior before implementation fields.
- Process each configured procedural instance every owner-task cycle, including idle and terminal states. Coordinate independent instances through commands and data rather than conditional nested handler calls. Helper calls inside a handler are allowed.
- Give each instance separate runtime/HMI/parameter data. Define execution order and command consumption. Cross-task/PLC interaction requires explicit delivery, freshness and consistency semantics.
- Command CM through its interface, check feedback, and preserve CM diagnostics/interlocks. A sent command or procedural terminal state is not proof of physical completion.
- Start permission and loss-of-readiness reactions are distinct. Define pause, hold, normal completion, stop, abort and recovery separately for each application.
- One STEP2 represents one sequence position. Independent parallel branches require separate coordinated elements; a single step may command several CM and wait for a combined condition.
- Manual procedural stepping is distinct from manual CM mode. Explicitly describe bypassable conditions, shared-resource rights and release conditions.
- Publish meaningful state/step text, time, mode, command availability and waiting/fault reasons. Event logging needs an explicit capture/delivery mechanism.

Equipment logic handles equipment Allocation. Procedures and PROC_MACH use commands, permissions and states without knowing the equipment allocation mechanism. Preserve direct recipe-to-equipment procedural links for commands, parameters and states. A phase observing path availability for a route is a distinct application example. Equipment Allocation logic clears unauthorized program commands after they are written and before the procedural element reads them. Preserve operator commands even if they arrive in the same cycle.

A fixed owner uses its dedicated equipment without Allocation, including across multiple phases. Only common resources with multiple potential users are classified as exclusive-use or shared-use. Starting the top-level equipment entity's own procedure does not require allocating that entity first. This does not waive allocation of exclusive-use resources needed by the procedure. For exclusive-use [equipment allocation](equipment-hierarchy.md), distinguish the equipment entity or control recipe holding the right of use from a phase issuing a command. A phase is not an independent allocation holder. The application-specific ROUTE ownership of PATH does not change this rule. Allocation does not restrict any operator procedural command, including START. Preserve the procedural state machine's transition conditions.

## Checked component semantics

The implementation inventory is `proc/program_entities_uk.md` in the documentation repository. Distinguish concepts, data types, instance containers and handlers. Implemented phase functions are PHFN_* with independent PROC_CFG in PHCFG, PROC_HMI in HMI and application parameters. PROC_PLC*, PATH_PLC* and ROUTE_PLC* organize calls; they are not new equipment tiers.

PATH and ROUTE both use PATH_CFG with PATH_STA; instances reside in PATH1/PATH2 and ROUTE. PATH_AGGR_INIT initializes aggregates and calls PATH_TIME_UPDATE and PATH_ALLOC_CTRL. PATH_AGGREQ_CORE folds MACHCORE contributions with EXCL masks. ROUTE_AGGR_INIT/ROUTE_AGGREQ_PATH aggregate paths, including ownership by this route. PATH_CAN_ALLOCATE checks the owner, PATH_ALLOCATE renews owner/time, ROUTE_ALLOC_PATH uses ROUTE.ID, and PATH_ALLOC_CTRL expires ownership. A residual reference to PATHFN in project rules is not the actual handler name. PATH_TO_HMI writes a DWORD (bits 0..20, no CANALLOC), not a separate PATH_HMI structure. PATHCONST is a constants container.

PHREQ_ASPIRATION is project-specific and is not a framework entity or part of the framework component-documentation backlog. Auxiliary-process coordination can be explained as an application need without promoting that function to a PFw component. Route sequencers command equipment and use the phase's sequence memory. SEQ_TRANS_A is a separate simpler helper: on COND it sets the passed step, resets time and returns whether TOSTEP=1; current callers are the residual path sequencers. Do not infer a live branch from calls inside an unreferenced helper. PH_1 is a prototype without detected direct callers; PHFN_UNLOAD is called but its ST body is empty. Type declarations and call sites alone do not establish completed functionality.

All 30 non-project-specific inventory positions now have separate descriptions linked from table 4 of `proc/program_entities_uk.md`. Read [procedural-components.md](procedural-components.md) for detailed component contracts, return semantics, ownership/aggregation rules and the documentation map. Historical entries retain their explicit status. Documentation completion does not mean code defects were fixed or runtime tests passed; PHREQ_ASPIRATION remains excluded.

Application rules include passive flow models; route ownership of paths; per-CM completion feedback; explicit shared-resource rights; optional one-path route; reserved objects excluded from operational calls/HMI; route selection primarily in the phase faceplate. The application names phases PH_<PROCESS>_<FROM>_<TO>, with X for a selectable endpoint; this is not automatically a framework-wide naming contract. Switching divert direction belongs to phase STARTING after allocation by the stated project rule, while a checked separation startup sequencer also writes direction commands. Record that discrepancy instead of treating every source rule as fully implemented.

The default `PROC_CFG` omits `ID` and `CLSID`. Projects may add `ID` to identify an instance for buffer exchange or batch integration and independently add `CLSID` for project-defined classes. The default engine needs neither the legacy `ID` argument nor the `CFG.ID` and `CFG.CLSID` assignments. Preserve them in historical examples. Writing `CFG.ID` alone does not implement a buffer exchange.

`PROC_CFG` holds structured STA/CMD/PRM, STEP1/STEP2, T_STEP1/T_STEP2, T_DELAY, TMIN/TMAX, T_PREV and implementation-specific ROUTE_NMB. CFG is not wholly configuration or persistent data. `STAPRC`, `CMDPRC`, `PRMPRC` supply internal flags. `PROC_HMI` contains STA DWORD, CMD UINT, PRM WORD, STEP1/STEP2 UINT, T_STEP1/T_STEP2 UDINT and IO[0..9] REAL. Application parameters include a checked PRC_PARA4 example with four REAL values. Describe each IO/PARA slot per type, including units and update/application rules.

STEP1 codes: IDLE=1, RUNNING=2, PAUSING=3, PAUSED=4, HOLDING=5, HELD=6, RESTARTING=7, COMPLETE=8, STOPPING=9, STOPPED=10, ABORTING=11, ABORTED=12, STARTING=13, COMPLETING=14; zero is initialization. STEP2 convention is STEP1*1000 through STEP1*1000+999. Do not generalize these codes to CM FSMs.

Normal lifecycle is IDLE → STARTING → RUNNING → COMPLETING → COMPLETE → IDLE via RESET. State-specific completion flags signal completion of a state's algorithm. STOP uses STOPPING/STOPPED; HOLD uses HOLDING/HELD and RESTARTING; PAUSE uses PAUSING/PAUSED. WRK includes STARTING/RUNNING/COMPLETING/RESTARTING. NOTWRK includes IDLE/COMPLETE/STOPPED/ABORTED. These groups are not complements.

Application logic handles conditions, CM commands and transition helpers before calling PROC_MACH. The engine consumes commands, changes states, updates flags, publishes HMI, clears transient commands/completion flags and updates time. Account for stale flags within the call after a helper directly changes STEP1. Repeated transition helpers may see the same unconsumed HMI command.

Under the PFw2 contract, `PROC_TRANS_A` treats an operator response to a message (`OK` or `CANCEL`) as a normal transition condition (`COND`). Application logic specifies which response satisfies each transition. The example does not yet implement response handling.

PROC_TRANS_A: AUTO=COND, MAN=HMI NEXT, SEMI=COND OR NEXT; MAN has precedence if both mode bits are true. NEXT is 16#0200. This is not COND AND NEXT. TOSTEP=1 signals completion of the current supported state; TOSTEP>1 writes STEP2 and STEP1=TOSTEP/1000. Direct cross-state transitions are a standard PFw2 mechanism for additional state transitions and multiple entry points within one state. The application checks the permitted target and entry prerequisites. STEP2 = 1000 × STEP1 + local step (0–999). State flags are refreshed later by PROC_MACH. A triggered TOSTEP=0 resets step time without changing target. CMDNEXT is a VAR_OUTPUT indicating the mode-dependent trigger. The declared UINT function result is not assigned in the checked body; do not use it as the transition result. The helper manages NEXT availability and disables OK/CANCEL.

After computing `CMDNEXT`, `PROC_TRANS_A` clears `HMI.CMD` when it accepts `NEXT` (`16#0200`) in `MAN` or `SEMI`. This also applies when `COND` is true at the same time in `SEMI`. One `NEXT` can trigger at most one transition. Independent transitions on `COND` remain possible.

When `PROC_TRANS_A` uses an `OK` or `CANCEL` response for a transition, it immediately clears `HMI.CMD` so the next step cannot reuse that response. The handler leaves unused responses unchanged.The only other command the handler clears is an accepted `NEXT`. The earlier example defers clearing NEXT to PROC_MACH and can consume it more than once.

In `MAN` and `SEMI`, neither acceptance of `NEXT` nor HMI button availability (`STA.ENCMD_NEXT`) depends on `CMD.ENBL`. The procedure’s application logic checks whether the transition to the specific step is permitted. This allows an operator to advance through shutdown steps manually after losing permission to start.

**Example deviation.** When `CMD.ENBL = FALSE`, `PROC_MACH` clears `STA.ENCMD_NEXT` even though `PROC_TRANS_A` accepts `NEXT` without checking this permission. Button availability can therefore depend on call order.

HMI codes: 1 standard combined button (IDLE: START, PAUSED: RESUME, HELD: RESTART, COMPLETE/STOPPED/ABORTED: RESET to IDLE only, new command required to start); 2 RESUME, 3 PAUSE, 4 RESET, 5 RESTART, 6 HOLD, 7 STOP, 8 ABORT, 9 state-dependent forced completion. Mode codes 16#0102 AUTO, 0103 MAN, 0104 toggle MAN, 0105 SEMI. Program START/RESET/RESUME/RESTART remain separate commands. HMI code 1 from a terminal state resets to IDLE without restarting in the same call. Application commands must be consumed before PROC_MACH clears HMI.CMD.

STAPRC_TO_DWORD explicitly assigns only bits 0..15: command availability 0..7; TMAXERR/TMINERR/ALM 8..10; SEMI/INBUF/MAN/ENBL/CMD_BUF 11..15. Read lifecycle from HMI.STEP1; internal state booleans do not imply packed high bits.

T_STEP1 accumulates RUNNING time in milliseconds, resets in IDLE and HELD, and freezes elsewhere. T_STEP2 is step elapsed time, reset on transition and in IDLE. AMINENBL/AMAXENBL enable TMIN/TMAX checks; only the earlier example clears timing errors in IDLE. TMAX is checked in RUNNING, TMIN on completion from STARTING/RUNNING. Errors alone do not command stop/hold.

## Implementation limitations; do not promote to requirements

- Time increment is (SYS.PLCCFG.TQ-T_PREV)*1000 using a seconds counter. Millisecond units do not imply millisecond resolution. HMI time is copied before increment; entry/initialization and arithmetic overflow need explicit checks.
- RESUME returns to STEP2=2000, not automatically to the suspended position. Application recovery logic may differ.
- ENBL does not disable all commands. Published availability is recalculated without globally masking by ENBL. Program START in STOPPING/COMPLETING can restart without the IDLE permission check.
- **Example deviation.** When `CMD.ENBL = FALSE`, the input filter rejects code 1 even for `RESET`, although dedicated code 4 still permits a reset. At the end of the call, the engine computes `STA.ENCMD_START` from state alone. Programmatic `RESUME` and `RESTART` and their respective HMI codes 2 and 5 bypass the `CMD.ENBL` check. When `CMD.ENBL = FALSE`, the example clears `STA.ENCMD_PAUSE` before checking HMI code 3, so it rejects the request even in `RUNNING`. The programmatic `CFG.CMD.PAUSE` remains available. This differs from the contract.
- Independent IF transitions have branch-specific last-write priorities. In HELD forced completion can override STOP; in STOPPING START can override completion. ABORT sets STEP1=11 before CASE, which must be considered separately.
- **Implementation defect in the `PROC_MACH` example.** The state machine allows `STOP` to trigger `RESTARTING → STOPPING`, but the expression for `CFG.STA.ENCMD_STOP` omits `CFG.STA.RESTARTING`. In `RESTARTING` the HMI filter therefore clears command code 7 before evaluating `CMD_STOP`. The programmatic command `CFG.CMD.STOP` bypasses this filter. To correct the defect, include `OR CFG.STA.RESTARTING` in the expression for `CFG.STA.ENCMD_STOP`.
- **Incorrect `CFG.STA.ENCMD_HOLD` calculation.** In `STARTING` and `RESTARTING`, the state machine accepts `HOLD` but the filter rejects HMI command code 6. In `COMPLETING`, the filter accepts that command even though no transition to `HOLDING` exists. To match the state machine, add `STARTING` and `RESTARTING` to the enable condition and remove `COMPLETING`.
- The project defines how each transition is implemented, taking into account process actions, synchronization with other procedural elements and SCADA/HMI event logging requirements. No common minimum duration applies to transitional states. In the example, `T_STEP2 > 3000` is one of several alternative conditions for leaving `ABORTING`. The transition may occur earlier, so an HMI polling periodically can miss this state.
- ABORTED incorrectly normalizes STEP2 to the ABORTING range 11000..11999. ABORTING can exit after T_STEP2>3000 without equipment completion. Abort is not an emergency-stop guarantee.
- `STA.ALM` indicates any alarm of the procedural element. `PROC_MACH` computes it as `TMINERR OR TMAXERR` and copies it to bit 10 of `PROC_HMI.STA`. This overwrites any application alarm written before the call. After the call, the application may OR its own alarm conditions into the freshly computed flag. In that case, update bit 10 from the final value in the same scan, preserving all other bits.

An equipment procedural element contributes its own alarms to the `AREA` of the equipment it belongs to. As with equipment, each active group at a source contributes once per scan. If a phase merely reports a pump alarm, only the pump contributes that alarm. If the phase also detects that its own execution time has exceeded the limit, the phase is the source of that separate condition.

The general acknowledgment rule applies to alarms originating in a procedural element. Command `16#2004` acknowledges alarms and clears latched causes, including `TMINERR` and `TMAXERR`. Returning to `IDLE` alone does not clear them. Acknowledgment leaves the procedural state, step and accumulated time unchanged. If a cause remains active on re-evaluation, include it again in `STA.ALM` and update bit 10 of `PROC_HMI.STA`.

The earlier `PROC_MACH` example clears both timing errors in `IDLE`. To implement the contract, handle acknowledgment before clearing the received command and replace the automatic clearing in `IDLE`.

The summary flag `STA.ALM` alone cannot distinguish alarm categories or sources. The built-in process alarms are `TMINERR` and `TMAXERR`. The developer defines any additional causes. By default, `STA.ALM` for the element's own alarms counts as `AL1`. Either or both timing errors contribute one count per scan to `CNTALM` in the element's `AREA`. Projects may change the classification. If `STA.ALM` combines different groups or sources, calculate each group's contribution from the element's own causes. Aggregation of procedural alarms by `AREA` has not yet been tested.
- Some application phases auto-reset COMPLETE after a delay. This is not an engine rule or acknowledged result delivery.
