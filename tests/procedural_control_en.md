# Procedural-control verification

[English](procedural_control_en.md) | [Українська](procedural_control_uk.md)

> **Deferred.** The [procedural control contract](../proc/README_EN.md) is under review. These checks apply to the examples described here.

## Purpose and status

Verify procedural-element lifecycle, step transitions and interaction with CM, commands and HMI. The [procedural-control section](../proc/README_EN.md) describes the contract, the [equipment procedural-element description](../proc/procedure_en.md) gives interfaces, and [implementation specifics](../proc/implementation_en.md) list known deviations.

**Status:** plan for execution; no PLC/simulator tests were performed while preparing the documentation. The checks below are not a passing execution report.

## Environment and initial conditions

Use an isolated test application with two procedural-element instances and simulated CM. Give each separate `CFG`, HMI and parameters. Call handlers every cycle in a known order. In the second stage, connect a shared simulated resource with explicit use permission.

Before each independent scenario, clear commands and establish known state, time and feedback. Check first scan and reinitialization separately; manually zeroing memory is not a substitute. Record cycle number, input commands, `ENBL`, `STEP1/STEP2`, both timers, mode, status, CM commands and feedback before/after processing.

## Behavior checks

Table 1. Main scenarios and acceptance criteria.

| Code | Actions | Expected behavior |
| --- | --- | --- |
| P01 | Issue `START` with permission removed, then granted | Prohibited start rejected; permitted start begins preparation |
| P02 | Execute a normal cycle with delayed CM feedback | `IDLE → STARTING → RUNNING → COMPLETING → COMPLETE`; commands do not substitute for feedback |
| P03 | Let the delay expire in `COMPLETE`. Repeat with acknowledgment required and separately in `STOPPED` and `ABORTED`. | The default delay in `COMPLETE` triggers automatic `RESET`. The other cases require an explicit `RESET`. |
| P04 | Initiate pause, await feedback and resume | Required pause actions and phase-defined recovery path |
| P05 | Initiate hold during preparation and execution, then restart | Separate hold and recovery-preparation actions |
| P06 | Request normal completion, STOP and ABORT from working/transitional states | Each uses its documented commands/checks; automaton state is not proof of CM stopping |
| P07 | Enumerate `COND=0/1` and NEXT presence in every mode | Current mechanism: AUTO=COND, MAN=NEXT, SEMI=COND OR NEXT |
| P08 | Attempt manual transition with CM blocking active | Procedural transition does not bypass CM protection; phase-contract constraints apply |
| P09 | Start two instances; change one instance's commands/parameters | Other instance's state, time and HMI remain independent |
| P10 | Two phases request one shared resource; then its owner completes | No conflicting control; resource transfer follows the defined protocol |
| P11 | Remove readiness during operation/waiting, then restore it | Defined reaction occurs, not merely removal of permission for the next start |
| P12 | Delay HMI polling while traversing transitional states quickly | Consistent state/step; required logging delivers all events by its defined mechanism |
| P13 | Change simulated CM states/directions while phases are inactive | Passive PATH/ROUTE state updates; aggregation itself sends no CM commands |
| P14 | In the separation example, pause for material shortage or a full receiver | Defined feed actions stop; required transport/recirculation remain; phase logic performs recovery |
| P15 | Include a boundary CM in two aggregates and request incompatible phase actions | Both aggregates observe CM state; direction/stop rights are agreed separately, not inferred from PATH membership |
| P16 | With `ENBL = FALSE`, test program commands, button 1 and dedicated HMI commands in applicable states. | `START`, `RESUME` and `RESTART` are blocked. `PAUSE` remains available in `RUNNING` and `RESET` in terminal states. |
| P17 | In `HELD`, request `CMPLT` together with `RESTART`, then separately with `STOP` and `ABORT`. | Expect `COMPLETING`, `STOPPING` and `ABORTING`, respectively. Check the selected transition before processing exit conditions in the target state. |
| P18 | In one scan, send `START` to two incompatible idle phases of the same equipment. | At most one phase starts according to project rules. |

Repeat P04–P06 without expected feedback, with an incorrect step number and a repeated command. Record how waiting ends. For P10, separately test expiry of reservation freshness; criteria depend on the resource contract.

## Checks of the specific `PROC_MACH` implementation

This group reproduces the code dated 12 November 2026. A reproducible deviation does not mean its behavior is accepted as correct.

1. Check HMI code 1 in `IDLE`, `PAUSED`, `HELD`, `COMPLETE`, `STOPPED`, `ABORTED`. Compare with separate program `START/RESUME/RESTART/RESET`; verify end-of-call command clearing.
2. Check `ENBL=FALSE` and `ENCMD_START` before/after the engine. Separately issue program `START` in `STOPPING` and `COMPLETING`; record the current code's missing permission check there.
3. Combine `STOP` and completion in `HELD`, `START` and completion in `STOPPING`, and `ABORT` with other commands. Build the actual priority matrix, accounting for `ABORTING` assignment before `CASE`.
4. Enter `ABORTED` and compare `STEP1=12` with actual `STEP2`. Reproduce normalization into `11000…11999` as a coding defect.
5. Withhold completion in `ABORTING`. Observe exit at `T_STEP2>3000` and actual CM state; this timeout does not verify equipment stopping.
6. For `PROC_TRANS_A`, test `TOSTEP=0`, `1`, same-state/other-state steps and an invalid target; also `MAN=SEMI=TRUE`. Check `STEP1`, timing and when logical state flags update.
7. In `MAN` and `SEMI` issue one `NEXT` and call `PROC_TRANS_A` twice with `COND = FALSE` before invoking `PROC_MACH`. Expect `CMDNEXT = TRUE` and `HMI.CMD = 0` after the first call and `CMDNEXT = FALSE` after the second. Repeat in `SEMI` with `COND` true only on the first call. Verify that `PROC_TRANS_A` preserves `NEXT` in `AUTO` and other command codes in every mode.
8. Supply a seconds time base at step/state boundaries. Compare internal timers and HMI before/after increment; check `T_STEP1` reset in `HELD`, 1000 ms quantization, boundary values and reinitialization.
9. Enable `AMINENBL/AMAXENBL`; check `TMIN/TMAX` boundaries and error latch/reset. Before the call, write a technological alarm into `STA.ALM` and record its overwrite by timing aggregation. After the call, OR in an application alarm and update bit 10. For all combinations of timing and application alarms verify that the flag and bit equal the OR of the causes.
10. Compare `STAPRC` with `STAPRC_TO_DWORD`: check bits `0…15` and lifecycle state through `HMI.STEP1`. Do not build HMI on assumed high-bit packing of internal states.

## Recording results

Record component version/checksum, platform, call order/period, prescenario state, command, actual result and conclusion. After code changes, repeat affected scenarios and related normal paths. Record desired-contract deviations separately from confirmation of old-code behavior. Private installation protocols remain in local context.
