# Procedural Control

## Scope and evidence status

For conceptual comparison with ISA-106, see O. Pupena's 2024 article, https://doi.org/10.15673/atbp.v16i4.3017, and the human bibliography `general/references_UA.md`. Its recommendation is to consider combining ISA-88 tools and ISA-106 practices after reconciling their concepts. Distinguish procedure specifications from implementation, allow non-1:1 mappings, and do not equate the physical Device interpretation with a software CM. Criticism of insufficiently described composable procedures does not establish their prohibition. The article is author analysis, not a PFw2 implementation contract, and creates no FSM ban or mandatory recipe engine. Distinguish early Procedure Requirement Model wording from later Procedure Specification Model wording when discussing particular sources.

Procedural control coordinates technological actions using equipment commands and feedback. The human documentation is `proc/README.md`, with component semantics in `proc/procedure_uk.md`, implementation deviations in `proc/implementation_uk.md`, and detailed tests in `tests/procedural_control_uk.md` in the documentation repository. This reference remains usable without that repository.

The description retains applicable PACFramework concepts and is grounded in static inspection of a PFw2 PLCopen export dated 2026-11-12. It is not a runtime validation report. Historical recipe implementations and current recipe drafts do not establish a universal PFw2 recipe, Batch, EM/Unit, allocation or masterdata contract.

## Framework rules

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

`PROC_CFG` holds ID, legacy CLSID, structured STA/CMD/PRM, STEP1/STEP2, T_STEP1/T_STEP2, T_DELAY, TMIN/TMAX, T_PREV and implementation-specific ROUTE_NMB. CFG is not wholly configuration or persistent data. `STAPRC`, `CMDPRC`, `PRMPRC` supply internal flags. `PROC_HMI` contains STA DWORD, CMD UINT, PRM WORD, STEP1/STEP2 UINT, T_STEP1/T_STEP2 UDINT and IO[0..9] REAL. Application parameters include a checked PRC_PARA4 example with four REAL values. Describe each IO/PARA slot per type, including units and update/application rules.

STEP1 codes: IDLE=1, RUNNING=2, PAUSING=3, PAUSED=4, HOLDING=5, HELD=6, RESTARTING=7, COMPLETE=8, STOPPING=9, STOPPED=10, ABORTING=11, ABORTED=12, STARTING=13, COMPLETING=14; zero is initialization. STEP2 convention is STEP1*1000 through STEP1*1000+999. Do not generalize these codes to CM FSMs.

Normal lifecycle is IDLE → STARTING → RUNNING → COMPLETING → COMPLETE → IDLE via RESET. State-specific completion flags signal completion of a state's algorithm. STOP uses STOPPING/STOPPED; HOLD uses HOLDING/HELD and RESTARTING; PAUSE uses PAUSING/PAUSED. WRK includes STARTING/RUNNING/COMPLETING/RESTARTING. NOTWRK includes IDLE/COMPLETE/STOPPED/ABORTED. These groups are not complements.

Application logic handles conditions, CM commands and transition helpers before calling PROC_MACH. The engine consumes commands, changes states, updates flags, publishes HMI, clears transient commands/completion flags and updates time. Account for stale flags within the call after a helper directly changes STEP1. Repeated transition helpers may see the same unconsumed HMI command.

PROC_TRANS_A: AUTO=COND, MAN=HMI NEXT, SEMI=COND OR NEXT; MAN has precedence if both mode bits are true. NEXT is 16#0200. This is not COND AND NEXT. TOSTEP=1 signals completion of the current supported state; TOSTEP>1 writes STEP2 and STEP1=TOSTEP/1000. A triggered TOSTEP=0 resets step time without changing target. CMDNEXT is a VAR_OUTPUT indicating the mode-dependent trigger. The declared UINT function result is not assigned in the checked body; do not use it as the transition result. The helper manages NEXT availability and disables OK/CANCEL.

HMI codes: 1 START with state-dependent reset/resume/restart behavior; 2 RESUME, 3 PAUSE, 4 RESET, 5 RESTART, 6 HOLD, 7 STOP, 8 ABORT, 9 state-dependent forced completion. Mode codes 16#0102 AUTO, 0103 MAN, 0104 toggle MAN, 0105 SEMI. Program START/RESET/RESUME/RESTART remain separate commands. HMI code 1 from a terminal state resets to IDLE without restarting in the same call. Application commands must be consumed before PROC_MACH clears HMI.CMD.

STAPRC_TO_DWORD explicitly assigns only bits 0..15: command availability 0..7; TMAXERR/TMINERR/ALM 8..10; SEMI/INBUF/MAN/ENBL/CMD_BUF 11..15. Read lifecycle from HMI.STEP1; internal state booleans do not imply packed high bits.

T_STEP1 accumulates RUNNING time in milliseconds, resets in IDLE and HELD, and freezes elsewhere. T_STEP2 is step elapsed time, reset on transition and in IDLE. AMINENBL/AMAXENBL enable TMIN/TMAX checks; errors latch until IDLE. TMAX is checked in RUNNING, TMIN on completion from STARTING/RUNNING. Errors alone do not command stop/hold.

## Implementation limitations; do not promote to requirements

- Time increment is (SYS.PLCCFG.TQ-T_PREV)*1000 using a seconds counter. Millisecond units do not imply millisecond resolution. HMI time is copied before increment; entry/initialization and arithmetic overflow need explicit checks.
- RESUME returns to STEP2=2000, not automatically to the suspended position. Application recovery logic may differ.
- ENBL does not disable all commands. Published availability is recalculated without globally masking by ENBL. Program START in STOPPING/COMPLETING can restart without the IDLE permission check.
- Independent IF transitions have branch-specific last-write priorities. In HELD forced completion can override STOP; in STOPPING START can override completion. ABORT sets STEP1=11 before CASE, which must be considered separately.
- ABORTED incorrectly normalizes STEP2 to the ABORTING range 11000..11999. ABORTING can exit after T_STEP2>3000 without equipment completion. Abort is not an emergency-stop guarantee.
- ALM is overwritten as TMINERR OR TMAXERR; application alarm writes there can be lost.
- Some application phases auto-reset COMPLETE after a delay. This is not an engine rule or acknowledged result delivery.
- Legacy CLSID=16#3000 assignment, PROC_BUF declarations, reserved fields and buffer bits are not universal PFw2 contracts. PROC_TRANS_M and the old separate PROC_CTRL interface are not present as current procedural handlers/interfaces in the checked export. Do not infer implemented buffer/OK/CANCEL/step-jump commands from old comments.
- ROUTE/PATH and their owner/time-based allocation are application examples, not mandatory PFw2 entities or a general EM ownership contract.
- Legacy PATH_CTRL and path-sequencer declarations coexist with active route-sequencer logic. Exclude comments when inspecting callers; a commented PATH_CTRL call is not an active command layer. Do not delete legacy elements solely from this observation.

Before adaptation, agree on transition/priority matrix, command authority, recovery, time quality, technological diagnostics and parameter exchange. Keep detailed tests separate from component descriptions. Documentation alone does not authorize deleting fields or changing an implementation.
