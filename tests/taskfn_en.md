# Platform-independent TASKFN tests

[English](taskfn_en.md) | [Українська](taskfn_uk.md)

## 1. Scope

`TASKFN` services one `TASK_CFG` context and publishes its local result to the corresponding `TASK_HMI`. Verify the [runtime contract](../runtime/plcfn_en.md) and [area statistics](../runtime/plc_statistics_en.md). Cross-task transfer and the external `PLC_HMI` are covered separately by the [PLCFN coordinator tests](plcfn_en.md).

This is a scenario specification for different platforms. It does not prescribe system APIs, timer-library names, a 5 ms increment, global `SYS.PLCCFG` or a particular FB call declaration. Scenarios are prepared for discussion and implementation; no execution results are claimed. Multi-task operation and AREA have not been validated in practice.

The old `TS_PLCFN` with `PLC_CFG` is preserved as a [historical Machine Expert example](../platforms/machine-expert/tests/plcfn_previous_example_en.md). Passing it is not a result for this test suite.

## 2. Preconditions and execution method

Define the platform profile before testing: initialization, time units and formats, time source, resolution and permitted error, task periods, configured area count and required `TQM` retention. Tolerances come from project requirements, not this document.

The profile also explains how to execute one invocation, inject an area contribution, observe pre/post-call data and, where possible, supply controlled time. Otherwise use real time and an appropriate reference; an unexecuted boundary case is `NOT RUN`, not `PASS`. The test adapter does not introduce PFw interface fields.

Initial configurations are one task with `ID = 0` and `AREA[0]`; one task with three areas; and two isolated tasks with different IDs. Prepare independent state for each experiment unless a sequence is specified. Steady-state tests start after initialization. Controlled accumulator values can replace equipment contributions to verify TASKFN independently of a drive or `EQ_TO_PLCSTAT` implementation.

Table 1. Observation points in a local pass

| Point | Recorded data |
| --- | --- |
| Before TASKFN | Context, previous snapshots, area contributions, local incoming commands and controlled time |
| After TASKFN | `SCN1`, `PLS`, `CMDHMI`, `AREA[i].ACC`, `AREA[i].STA`, `TASK_HMI` |
| After the test consumer | Commands observed during this pass and contributions for the next pass |

## 3. Scenarios

Keep `TFN-*` identifiers across platforms. Compare test meaning rather than its ST or other language implementation.

### Initialization and isolation

**TFN-001. First cycle after RUN.** Perform two STOP-to-RUN transitions, retaining instance memory where supported. For each transition and task, record the local cycle number and count of `STA.SCN1` activations. Expect exactly one activation in cycle 1.

**Control Expert.** Before repeating STOP → RUN, record a nonzero `PHASE_MS` in both tasks and retain instance memory. Capture the first two scans separately for MAST and FAST, including a run where FAST preempts MAST. On each first scan expect `%S21 = STA.SCN1 = TRUE`, `PREV_MS = CFG.TQMS`, `DELTA_MS = PHASE_MS = 0` and all periodic pulses from `P100MS` through `P60S` off. On the second scan both first-scan flags must be false and `DELTA_MS` must equal the difference between the two local `TQMS` samples modulo 2^32.

**TFN-002. Independent task startup.** Run A several times before starting B. B produces its own SCN1 without repeating A's first scan or resetting shared time sources, TQ or TQM. Repeat with the opposite startup order.

**TFN-003. Write boundaries.** Give A and B distinct controlled data, then invoke only A. With external writers disabled, B's context, accumulators, local HMI and commands remain unchanged. Check explicit context passing to helpers. Task ID 0 does not by itself select the coordinator.

**TFN-004. Restart modes.** Record actual memory initialization for supported STOP/RUN, reset, download and power-restoration modes. Compare against the platform profile and retention requirements, rather than assuming identical lifecycle semantics across PLCs.

### Time services

**TFN-005. Millisecond time base.** Observe TQMS at least after every invocation. It represents milliseconds and follows the selected source; its increment need not be 1 or 5. Measure `error = modular TQMS increment − reference elapsed time` against the profile tolerance. Repeat for different consumer periods and loads. Record source error separately from consumer reaction delay.

**TFN-006. Duration independent of scan count.** A consumer measures the same duration using timestamp differences with different and irregular invocation intervals. The measured duration follows the time base; a response can only occur on an invocation. Record resolution, error and maximum actual invocation gap. Using elapsed time alone does not require identical behavior from differently sampled filters.

**TFN-007. TQMS wrap.** Supply a time base and previous timestamp near the boundary. Example vector: `16#FFFF_FFFD + 5 → 2`; elapsed time is 5 ms modulo `2^32`. Five is a test increment, not a required update step. Check an assigned intermediate result and subtraction inside a comparison. Elapsed time must be less than a full counter period with no arbitrary reset.

**TFN-008. TQ and TQM.** Verify seconds since PLC startup and accumulated operating minutes over a controlled interval. By default these PLC-wide values are available in each task; starting another task does not reset them. For TQ check `16#FFFF_FFFE → 16#FFFF_FFFF → 0 → 1` without saturation and modular `16#FFFF_FFFD → 2 = 5 s`. Check TQM retention against the profile. Explicitly identify any project-specific task-local count.

**TFN-009. Long-interval accuracy.** Compare the chosen seconds counter against an independent reference over a representative long duration. Record resolution, error, load and tolerance. Changing units or dividing TQMS by 1000 does not establish improved accuracy. A short test cannot substitute for unavailable long-duration observation.

**TFN-010. Periodic pulses.** For P100MS, P200MS, P500MS, P1S, P2S, P5S, P10S and P60S measure event counts and periods against a reference within profile tolerance. Use a task period that distinguishes adjacent events when checking one-cycle duration. Slow invocation may put separate events in consecutive passes: "two TRUE scans always indicate failure" is not universal. Another task is not a guaranteed pulse consumer.

**TFN-011. Square waves.** Measure full periods and both level durations for M1S and M2S. Nominal periods are 1 s and 2 s with corresponding half-periods, subject to tolerance and sampling. The test does not depend on a particular timer FB.

**TFN-012. Calendar time and events.** Verify NOW against the agreed representation and time offset. During ordinary hour/day transitions each executing task emits one local NEWHR/NEWDAY pulse within the first calendar minute. Different seconds, including second 25 or 59, are valid; task phases need not coincide. Check month/year transitions separately.

Simulate three clock changes while the task continues to run.

- Jump from 23:59:50 to 00:01:10 the next day. Neither missed event is replayed.
- After both midnight pulses, move back to 23:59:50 the previous day. Expect one new pulse of each kind in the first minute after crossing midnight again.
- After both pulses, move from 00:00:50 to 00:00:10. Neither pulse repeats before 00:01:00, even if `P60S` triggers again in that minute.

**TFN-013. External NEWMIN and NEWSHIFT.** Set each field TRUE before first invocation and check preservation. Repeat with FALSE and later external-owner changes. TASKFN neither generates, initializes nor clears these fields. An external handler is not required for the remaining services.

**TFN-014. Cycle diagnostics.** Vary task load at a fixed invocation period. Compare `TSK_LTIME` with an independent measurement of the same task’s last completed scan in ms. Starting with a maximum of zero, for a test sequence of 3, 8, 4 ms, expect `TSK_MAXTIME` of 3, 8, 8 ms respectively. For Control Expert MAST and FAST system maxima, include all scans since the last PLC cold start. For a local maximum, after reinitialization a first completed scan of 2 ms must yield a maximum of 2 ms. Verify that another task retains its own measurements and maximum.

### Publication and commands

**TFN-015. Publishing ACC.** Set `CNTALM, CNTWRN, CNTBAD, CNTFRC, CNTMAN, CNTBLCK` in `ACC` to (2,1,0,3,4,1). After the call local HMI contains these counts, STA = 13, ALM and WRN active, BAD clear. Counters are clear. The next scan without contributions publishes zeros.

**TFN-016. Area isolation.** For N ≥ 3 seed distinct contributions, DSBL, events and commands in areas 0, 1 and 2. Every snapshot retains its index. AREA[0] covers its own area, not all areas combined. Each object contributes to one area; duplicated cross-area contributions are invalid test preparation.

**TFN-017. State separation.** Set each of the eight flags in `PLCCFG.AREA[i]` in turn with empty ACC. STA already contains it before AREAFN, retains it after the call and the local snapshot stays zero. Inject ACC.DSBL and ACC.EMCYSTP with zero aggregate state. Only the local snapshot reports them and both contributions clear.

**TFN-018. One-pass command.** Write a nonzero local TASK_HMI.CMD before invocation. Afterwards TASK_CFG.CMDHMI contains it and the incoming field is zero. A test consumer sees it during this pass; the next call with no new command produces CMDHMI = 0. Repeat for TASK_HMI.AREA[i].CMD → AREA[i].CMDHMI, including i = 0. Clearing tests command lifecycle, not technological execution.

**TFN-019. Global and area command.** Test consumers belong to areas 0 and 1. An area command reaches only its area; a global command reaches both. Matching global/area codes cause one consumer action; different independent codes cause their two actions. The action counter belongs to the test consumer, not TASKFN. Do not invent priority for conflicting commands.

**TFN-020. Simulation and diagnostics.** Vary SMLALL and PLCCFG.PLCERR independently. Check both in every TASK_CFG.STA, SMLALL in TASK_HMI.STA bit 8 and unchanged PLCERR source. Local AREA_HMI.STA bits 4–31 clear even when previously set.

**TFN-021. Counter saturation.** For each of the six counters, seed `65534` and apply three unit contributions before publication. Expect `65535` after each. Verify `65535` in the snapshot and zero in the cleared accumulator. Without new contributions the next snapshot must show zero.

**TFN-022. Calls.** Verify one AREAFN call per area from 0 through AREA_LAST before equipment, GLOBAL_CMD from CFG.CMDHMI and matching ZONE and ZONE_HMI. Use a function or, only when impossible, one FB per task.

**TFN-023. Decoding a CMDHMI group of independent actions.** For the three agreed independent actions (silence, acknowledgment and unblocking), check all eight codes `16#7010..16#7017`, including the zero mask of `16#7010`; the relative mask is `CMDHMI - 16#7010`. The agreed relative mask bits are 0 for silencing, 1 for acknowledgment and 2 for unblocking. Masks 1, 2 and 4 request only their respective single actions; 3 requests silencing and acknowledgment; 5 silencing and unblocking; 6 acknowledgment and unblocking; 7 all three. An absent bit must not be replaced by an implicit combined action inherited from earlier codes. Removing forcing must not occur as an action of this group. Codes outside the group must not trigger its actions. Supply identical and distinct independent actions simultaneously through task-wide and area CMDHMI; expect OR of the decoded masks and one execution per action. Verify that numeric codes need not be ORed before decoding and that no action repeats on the next pass without a command. Record the agreed BASE = `16#7010`, N = 3, bit meanings and responsible consumers. In particular, combine task-wide `16#7011` with area `16#7012`: expect mask 3 rather than OR of the numeric codes. Check `16#700F` and `16#7018` outside the group. The status before execution is `NOT RUN`; if an implementation or test facility is unavailable, identify the specific reason for `BLOCKED`. Separately verify that removed codes `16#0001` and `16#7007` trigger no AREAFN actions and are not aliases of new codes.

**TFN-024. Signaling consumer memory.** Inject a request and clear its cause. With memory retained it survives STOP → RUN. Acknowledgment leaves it set. Silence clears it unless a new event arrives simultaneously. Check all three categories separately without physical output.

**TFN-025. First RUN scan.** Before STOP set nonzero ACC counters different from local HMI. With retained memory the first call publishes contributions before clearing them. The next call without contributions yields zeros.

**TFN-026. Command acceptance on the first RUN scan.** Seed different old task-wide and area CMDHMI values and nonzero commands in their local HMI inputs. Before the first TASKFN after RUN, confirm which inputs are actually present. After TASKFN/AREAFN with SCN1 = TRUE, expect the new codes in the corresponding CMDHMI, zero in consumed inputs and actions available to test consumers for one pass. Repeat with zero inputs and nonzero old CMDHMI: each corresponding CMDHMI must become zero. The next pass without new writes must not repeat actions. Check task-wide, area and simultaneous delivery, including area 0 and identical codes. An independent-action example is task-wide 16#7011 with area 16#7012, yielding mask 3 in that area. If the platform does not preserve memory after STOP, check actual available values and a separate controlled fixture; do not require restoration of an erased command. This tests normal first-scan acceptance, not an end-to-end exactly-once guarantee.

**TFN-027. Sequential processing.** From identical initial conditions process distinct area contributions and commands in both orders through one handler. Local snapshots, STA and commands match by index. Calling again for the same area without contributions produces empty local totals.

**TFN-028. Event capture.** For each flag start with empty `RCV`. Set the bit after `TASKFN`. Two consumers see FALSE during that scan. The next scan starts with TRUE in `STA` and FALSE in `RCV`. Set the bit again during the scan. Two further calls without new writes must yield TRUE then FALSE. Both consumers must register two events. Check that `AREAFN` leaves pending `ACC.NW*` and `RCV.NW*` unchanged.

## 4. Results

For every TFN-* record contract/implementation revision, configuration, preparation method, pre/post-call trace, expected and actual values and PASS, FAIL, NOT RUN or BLOCKED. Identify the missing rule or unavailable test facility for blocked cases. Schema checks or successful compilation do not count as runtime-scenario execution.

## 5. Questions for subsequent agreement

Table 2. Questions that must not become hidden test expectations

| Question | Already testable | Decision required |
| --- | --- | --- |
| Task suspension | TFN-012 covers clock changes during continuous execution | Behavior after suspension causes the task to miss the first minute |
| Reset and retention | First invocation and platform profile | Complete required TQMS/TQ/TQM lifecycle per restart mode |

Final task-context composition remains a separate discussion. This plan adds no fields or command codes.
