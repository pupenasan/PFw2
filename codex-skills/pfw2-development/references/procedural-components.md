# Procedural Component Contracts

Use with [procedural-control.md](procedural-control.md). Human component descriptions are linked from table 4 of `proc/program_entities_uk.md` in the documentation repository. Thirty inventory positions have filled descriptions with purpose, data/interfaces, behavior, rules and implementation examples. The application-specific PHREQ_ASPIRATION is excluded. Filled documentation does not imply corrected implementation or passed runtime tests.

## Data and state ownership

- PROC_CFG: ID UINT, legacy CLSID UINT, STA STAPRC, CMD CMDPRC, PRM PRMPRC, STEP1/STEP2 UINT, T_STEP1/T_STEP2/T_DELAY/TMIN/TMAX/T_PREV UDINT, ROUTE_NMB UINT. The checked PROC_MACH uses seconds TQ for T_PREV and publishes millisecond durations. CFG mixes state, commands, configuration and implementation memory; never persist it wholesale as settings.
- STAPRC contains command availability, time errors, modes, ENBL, buffer-related declarations, lifecycle booleans and WRK/NOTWRK. Update order matters after a helper directly changes STEP1. WRK and NOTWRK are not complements.
- CMDPRC includes program commands and state completion flags. RUNING_CMPLT retains its checked spelling. HL_RUNNING_CMPLT is promoted by phase logic. Do not confuse the declared CMPLT field with PROC_MACH's local CMD_CMPLT, which combines RUNING_CMPLT and HMI command 9. The engine clears transient commands and completion flags; ENBL is retained as an input condition.
- PRMPRC enables TMIN/TMAX diagnostics with AMINENBL/AMAXENBL and contains reserved BOOL positions. It is not the memory layout of HMI.PRM WORD. Errors alone do not cause HOLD/STOP.
- PROC_HMI: STA DWORD, CMD UINT, PRM WORD, STEP1/STEP2 UINT, T_STEP1/T_STEP2 UDINT, IO[0..9] REAL. Application IO and parameter meaning must be documented with units, range and application/update timing. PRC_PARA4 is four REAL slots, not a recipe engine or generic validator.
- PATH_CFG: ID/MATERIAL_TYPE/CULTURE_ID UINT; STA PATH_STA; CMD PATH_CMD; REQ PATH_REQ; OWNER_ID UINT; ALLOC_T UDINT; STEP1/STEP2 UINT; T_STEP1/T_STEP2/T_PREV UDINT. MATERIAL_TYPE/CULTURE_ID do not establish universal material or database identity contracts.
- PATH_STA includes RDY/RMTREADY/AUTO/STRTD/OPND/ALLOCATED/BLCK/AL1..3/EMPTY/NEEDTOCLEAN/CLEANING/ISCLEAN/STPD/CLSD/B14/B15/ESTABLISHED/SELECTED/ACTIVE/CANALLOC. RDY is external preparedness, not NOT ALM. Passive aggregates do not issue commands to make themselves ready. Continuous connection without a closing device uses OPND TRUE and CLSD FALSE. Application-specific flow criterion NOT CLSD is distinct from a confirmed final divert position and ESTABLISHED.
- PATH_CMD contains START/OPEN/CLOSE/STOP/ABORT/RESET; PATH_REQ omits RESET. They describe a residual active mechanism, not a requirement to insert a PATH command layer.

## Handler interfaces and actual results

- PROC_MACH: ID input, CFG/HMI IN_OUT, nominal INT result unassigned in checked code. Use CFG/HMI, not the nominal result. Process after phase logic once per owner-task cycle. Source branch ordering is not a universally agreed command-priority contract.
- PROC_TRANS_A: COND BOOL and TOSTEP UINT inputs, **CMDNEXT BOOL VAR_OUTPUT**, CFG/HMI IN_OUT. Nominal UINT result is unassigned. AUTO=COND, MAN=NEXT, SEMI=COND OR NEXT. TOSTEP=1 sets the supported current state's completion flag; >1 changes STEP2 and STEP1; 0 can reset time without changing step. It also publishes HMI status. Avoid competing helper calls without intentional priority. Do not replace with IF when mode/NEXT semantics are required.
- SEQ_TRANS_A: COND/TOSTEP inputs, STEP_NMB/T_STEP IN_OUT, BOOL result. On condition: set target, clear time, return TOSTEP=1. It has no mode/HMI processing; checked callers belong to the residual PATH-sequencer pair.
- PATH_AGGR_INIT: PATH IN_OUT. Calls PATH_TIME_UPDATE and PATH_ALLOC_CTRL, initializes AND state accumulators TRUE and OR diagnostics FALSE. Does not initialize every material/flow field. UINT result is 0.
- PATH_AGGREQ_CORE: EXCL WORD input default 0; PATH and CORE MACHCORE IN_OUT. RDY uses AND; BLCK/AL1..3 OR. EXCL bits 0/1/2 skip RMTREADY, AUTO, both STRTD/STPD respectively. AUTO uses RMT AND NOT MAN. EXCL_ALL=7 still includes RDY and diagnostics. UINT result is 0.
- ROUTE_AGGR_INIT: ROUTE IN_OUT PATH_CFG. Updates time, initializes aggregate state, starts CANALLOC from nonzero ID and preserves SELECTED/ACTIVE. Does not expire the route as though it were an allocated PATH. UINT result is 0. An empty AND-composition is not proof of a valid route.
- ROUTE_AGGREQ_PATH: ROUTE/PATH IN_OUT. AND readiness/run/flow/material confirmations, OR faults/cleaning needs. STRTD/OPND also require the route's ESTABLISHED. ALLOCATED requires PATH.ALLOCATED and owner equality for every path. CANALLOC folds PATH_CAN_ALLOCATE. UINT result is 0. Set ESTABLISHED before contributions that depend on it.
- PATH_CAN_ALLOCATE: OWNER_ID UINT input, PATH IN_OUT; BOOL condition is nonzero requested owner and current owner zero or equal. Does not refresh timeout, assign ownership or check equipment readiness.
- PATH_ALLOCATE: same arguments; on allowed owner assign OWNER_ID and ALLOC_T=TQMS, return TRUE; conflict returns FALSE. Does not directly update STA.ALLOCATED.
- PATH_ALLOC_CTRL: PATH IN_OUT. ALLOCATED=(owner nonzero AND elapsed<ALLOC_TIMEOUT). On failure clear owner, CMD, REQ and STEP1/2, not all material/time memory. It is the actual timeout handler, despite a legacy PATHFN name in rules. UINT result is 0. Expiration itself issues no CM stop command.
- ROUTE_ALLOC_PATH: ROUTE/PATH IN_OUT; if ACTIVE AND CANALLOC, return PATH_ALLOCATE(OWNER_ID=ROUTE.ID), else FALSE. FALSE has no distinct reason code.
- PATH_TIME_UPDATE: CFG IN_OUT PATH_CFG. Zero previous time gives zero increment; zero STEP clears its elapsed time; nonzero steps accumulate from TQMS with a limit. Nonzero-to-nonzero step changes need explicit timer reset. Do not mix elapsed duration with PATH_CTRL's timestamp usage.
- PATH_TO_HMI: PATH and PATHHMI DWORD IN_OUT. Clears whole word, assigns bits 0..20, leaves 21..31 zero. CANALLOC and owner ID are not packed. Nominal BOOL is always FALSE, not a packing-success indicator.
- STAPRC_TO_DWORD: STA STAPRC input, DWORD result. Assigns bits 0..15 only; unlike PATH_TO_HMI, does not explicitly zero the whole result. Do not invent high-bit semantics or lifecycle bits; use HMI.STEP1.

## Phase and sequencer policy

Explain technological goal before fields. Run each phase independently every cycle, including idle/terminal states. Helpers and call-group programs may be nested; equipment role hierarchy does not imply conditional nested lifecycle handlers. Keep separate state for each instance and explicitly define order and cross-task/PLC delivery.

Application policy: ordinary startup in STARTING/RESTARTING; normal finish in COMPLETING. Stable states do not run a whole-plant startup/stop sequence by default but may perform documented special actions, including resuming feed in PAUSED. COMPLETE may auto-RESET after display delay as phase policy, not engine behavior; nonnormal terminal states generally require operator action. HOLDING normally reuses orderly completion logic and ends HELD; shared-use exceptions must be explicit. STOPPING is a separate nonnormal stop. ABORTING is operator anti-hang without equipment control, not an automatic protective response. The engine accepts program ABORT too, so this operator-authority rule belongs to the phase/application contract rather than engine enforcement.

Pause responds to temporary flow limitation with intended automatic recovery. Hold responds to lost required ENBL, confirmed ownership, established route, readiness, required machinery or auxiliary service. Initial STARTING wait differs from losing an already confirmed prerequisite. During PAUSING/PAUSED do not require aggregate STRTD/OPND for mechanisms deliberately stopped or closed by the pause. RESTARTING does not silently rebuild divert positions.

Startup direction follows receiver-to-source; orderly shutdown source-to-receiver with clearing time. Check each step against commanded CM feedback, not a whole-route aggregate that depends on later steps. Document direction-changing deviation present in a checked startup sequencer rather than making it a general exception. For shared directional machinery define owner, direction, start/stop/release rights. Main-flow and recirculation rights can be asymmetric; do not infer last-user-stops. Machine startup belongs to the main process flow; waste/recirculation does not automatically command the machine. Unique equipment can be controlled directly by phase without artificial PATH/ROUTE.

Respect CM-specific interfaces: a three-position gate may require OPEN70/OPND70 before OPEN30/OPND30, independent of the physical percent of its upper position. A drum's OPEN may mean its cleaning mode; do not generalize this meaning to other types. In the checked application normal completion/holding may await its STA33 empty-stop permission, whereas faults and nonnormal stop do not wait. Cleaning confirmation requires ordered level disappearance then closed-position feedback; renewed product resets confirmation. Phase code must not write equipment HMI commands or physical outputs to bypass CM ownership.

## Selection, resource policy and HMI

ROUTE_NMB is a local phase option number, not ROUTE.ID. Invalid values normalize to zero. Selection changes only in IDLE; selection can be allowed despite current resource/readiness problems, while START remains inhibited. SELECTED is derived from the option; ACTIVE from selected option AND NOT IDLE, including paused/held/terminal states. Each option route belongs to one phase instance; shared paths mediate conflicts. Retention of selection must be configured deliberately, not inferred from the type alone.

The partly agreed application policy requests all-or-nothing route allocation after checking every path. Helpers are sequential, so transactional behavior, ordering under competing requests and stale CANALLOC require explicit verification at the caller level; do not claim guaranteed atomicity from PATH_ALLOCATE alone. Current ownership is exclusive; collective access remains a separate extension. Preserve allocation through paused/held/terminal states until IDLE stops renewal. Do not clear foreign owner fields directly.

Rules require excessive STARTING waiting to be controlled, but PROC_MACH TMAX measures RUNNING, not arbitrary STARTING step duration. Do not claim existing generic step timeout without implementation evidence.

Flow phases observe only their immediate downstream phase: downstream PAUSING/PAUSED makes upstream phase pause its own feed, with recovery when acceptance resumes. Downstream does not issue commands to upstream or wait for its acknowledgment. Horizontal prerequisite phases may be started and verified by their direct user, with loss after confirmation causing HOLD; automatic stopping after user completion is not a general provided rule. Aspiration policies have application-specific exceptions and PHREQ_ASPIRATION remains project-specific.

Flow-phase HMI convention: IO[1] selected option, IO[2] active option (zero in IDLE); option state triplet ESTABLISHED/STRTD/(OPND AND STRTD) is published for all alternatives. This is not universal meaning for all phases' IO slots. A checked SCADA mapping uses 30 WORD for PROC_HMI and 8 WORD for PRC_PARA4, stride 38; recheck alignment/representation on each platform. PATHHMI does not require a separate operator faceplate.

Application cleaning completion uses custom HMI 16#0501 from RUNNING/PAUSED, parsed by phase before PROC_MACH. It enters COMPLETING subrange 14100..14199, leaves engine/state types unchanged, keeps active route/allocation and repeats absence dwell if product reappears. Verified only in specific phases; not a universal engine feature. Distinguish required phases' cleaning behavior from a draft or deferred implementation.

## Residual and incomplete artifacts

PATH_CTRL has two command-to-request FSMs, no detected active direct caller, and writes T_STEP fields as TQMS timestamps. Its residue and old PATH sequencers are not a required command tier. PROC_BUF declaration does not prove addressable parameter exchange; it is not layout-compatible with PROC_CFG. PH_1 is a time-based prototype with simplifications, without detected direct callers. PHFN_UNLOAD is called but has an empty ST body. Describe their status without inventing functionality or deleting fields.

## Human documentation map

Type descriptions: `proc_cfg_uk.md`, `staprc_uk.md`, `cmdprc_uk.md`, `prmprc_uk.md`, `proc_hmi_uk.md`, `prc_para4_uk.md`, `path_cfg_uk.md`, `path_sta_uk.md`, `path_commands_uk.md` under `proc/`.

Handler descriptions follow their lower-case names with `_uk.md`: proc_mach, proc_trans_a, seq_trans_a, path_aggr_init, path_aggreq_core, route_aggr_init, route_aggreq_path, path_can_allocate, path_allocate, path_alloc_ctrl, route_alloc_path, path_time_update, path_to_hmi, staprc_to_dword.

Pattern/organization descriptions: `phase_uk.md`, `sequencers_uk.md`, `containers_uk.md`, `cycle_programs_uk.md`, `pathconst_uk.md`. Historical descriptions: `path_ctrl_legacy_uk.md`, `procedural_legacy_uk.md`. Consolidated applicable rules: `flow_rules_uk.md`. Detailed verification procedures live only in `tests/procedural_components_uk.md` and the integration plan, not duplicated in component documents.
