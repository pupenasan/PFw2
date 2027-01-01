# PLC statistics and common status flags

[English](plc_statistics_en.md) | [Українська](plc_statistics_uk.md)

## Purpose

The overall PLC state lets an operator or another program object see equipment totals without inspecting every mechanism: for example, whether any alarm exists, how many mechanisms are blocked and whether equipment remains in manual mode.

Even in a single-task application, `TASKFN` owns the task context `TASK_CFG` and local interface `TASK_HMI`. External clients, including peer PLCs, use one `PLC_HMI` per physical controller. They do not normally access local task structures.

Call the public, parameterless project POU `PLCFN();` once at the start of the scan, then call `TASKFN`. The coordinator publishes the last completed task snapshot and delivers incoming commands. The task handler accepts those commands, updates time and diagnostics, saves the previous pass's area totals in `TASK_HMI`, and clears only the six counters, `ACC.DSBL` and `ACC.EMCYSTP`. Input processing, equipment and output processing follow. A contribution from scan `k` reaches `TASK_HMI` in `k+1` and `PLC_HMI` in `k+2`. Client polling adds its own delay.

The earlier parameterized Machine Expert block `PLCFN` combines both roles in one `PLC_CFG` with a flat `PLC_HMI`. Its code illustrates the previous implementation.

See [task and PLC services](plcfn_en.md) for the interfaces and [EQ_TO_PLCSTAT](eq_to_plcstat_en.md) for each equipment contribution.

## Current totals and accumulated statistics

Not every counter accumulates events from startup.

Table 1. Current totals and accumulated statistics

| Data kind | Example | Meaning |
| --- | --- | --- |
| Current count | `CNTBLCK` | Objects blocked in the last complete pass |
| Aggregate flag | `STA.BLCK` | At least one blocked object in this area |
| Occurrence event | `NWALM` | A new activation of an alarm group was detected during the pass |
| Operating time | `TQ`, `TQM` | Operating duration, not equipment count |
| Time base | `TQMS` | Milliseconds used to measure intervals |

`CNTALM` is not the total number of alarms during a shift or since startup. Event logs, start counts, downtime and time spent in alarm require separate accounting. Current totals provide input flags but do not replace that accounting.

## Collection over a cycle

Use normal processing on the first RUN scan. Publish available contributions before clearing them without an additional reset on `SCN1`.

1. `PLCFN` transfers the completed local snapshot to `PLC_HMI`.
2. `TASKFN` calls `AREAFN` for each area to publish previous `ACC` contributions to `TASK_HMI.AREA[i]` and clear only the six counters, `ACC.DSBL` and `ACC.EMCYSTP`.
3. Equipment handlers update states. `EQ_TO_PLCSTAT` contributes once per source.
4. The next `TASKFN` publishes locally, then the following `PLCFN` publishes externally.

Presence means “at least one”: if a count exceeds zero, its aggregate bit is `TRUE`. Rebuilding from zero accounts for alarm clearing and mode changes without subtracting from previous sums.

For each index `PLCFN` combines the latest completed task snapshots and publishes eight flags in `PLCCFG.AREA[i]`. Before calling `AREAFN` for that index each `TASKFN` reads a coherent snapshot through `PLC` and copies those flags to `TASK_CFG.AREA[i].STA`. Equipment sees them throughout the scan even in a task with no sources for that area. Never feed the aggregate back into `ACC`. The six numeric totals are available in `PLCHMI.AREA[i]`.

## Equipment counters

`CNTALM`, `CNTWRN`, `CNTBAD`, `CNTFRC`, `CNTMAN` and `CNTBLCK` are `UINT` counters that saturate at `65535`. Before every increment, check that the value is below `65535`. At the limit, retain `65535` until the normal accumulator reset. When aggregating by `AREAID`, compare each contribution with `65535 - total` before adding it. If it exceeds that remainder, set the total to `65535` without adding.

All six working counters are `UINT`. Each active object adds one per pass.

Table 2. Equipment counters

| Counter | One-object contribution condition | Purpose |
| --- | --- | --- |
| `CNTALM` | `EQC.ALM.AL1 = TRUE` | Equipment with an active alarm-level group |
| `CNTWRN` | `EQC.ALM.AL2 = TRUE` | Equipment with an active warning group |
| `CNTBAD` | `EQC.ALM.AL3 = TRUE` | Equipment with an active invalidity group |
| `CNTFRC` | `EQC.STA.FRC = TRUE` | Equipment with a forcing flag |
| `CNTMAN` | `EQC.STA.MAN = TRUE` | Equipment in manual mode |
| `CNTBLCK` | `EQC.STA.BLCK = TRUE` | Blocked equipment |

For example, a mechanism with three individual alarms inside `AL1` adds only 1 to `CNTALM`. One mechanism can increment several counters simultaneously by being blocked, manual and in alarm. Therefore their sum is not the number of unique objects with deviations.

`CNTFRC` counts equipment with the aggregate flag, not individual forced signals. Likewise `CNTBLCK` counts blocked objects, not blocking causes. Count each object's contribution exactly once. The current code has no explicit sum saturation; verify `UINT` capacity and absence of overflow for the actual project inventory.

`AREA_ACC` contains seven `BOOL` fields (`NWALM, NWWRN, NWBAD, DSBL, EMCYSTP, NWMANSTRT, NWPRCSTRT`) and six `UINT` counters (`CNTALM, CNTWRN, CNTBAD, CNTFRC, CNTMAN, CNTBLCK`). OR `DSBL` and `EMCYSTP`. Event sources only set `NW*` when an event occurs. Counters saturate at 65535. Nonzero counts give `ALM, WRN, BAD, FRC, MAN, BLCK` respectively. Collect `DSBL` from equipment `EQC.STA.DSBL` for real variables and `EMCYSTP` from emergency stop sources assigned to the area.

### Alarms originating in procedural elements

An equipment procedural element contributes its own alarms to the `AREA` of the equipment it belongs to. As with equipment, each active group at a source contributes once per scan. If a phase merely reports a pump alarm, only the pump contributes that alarm. If the phase also detects that its own execution time has exceeded the limit, the phase is the source of that separate condition.

The summary flag `STA.ALM` alone cannot distinguish alarm categories or sources. The built-in process alarms are `TMINERR` and `TMAXERR`. The developer defines any additional causes. By default, `STA.ALM` for the element's own alarms counts as `AL1`. Either or both timing errors contribute one count per scan to `CNTALM` in the element's `AREA`. Projects may change the classification. If `STA.ALM` combines different groups or sources, calculate each group's contribution from the element's own causes. Aggregation of procedural alarms by `AREA` has not yet been tested.

## From contributions to area state

Table 3. AREA_CFG context

| Field | Purpose |
|---|---|
| `ACC : AREA_ACC` | Local contributions and events pending collection |
| `RCV : AREA_RCV` | Incoming events for this task. Five `BOOL` fields — `NWALM`, `NWWRN`, `NWBAD`, `NWMANSTRT`, `NWPRCSTRT` |
| `STA : AREA_STA` | Area states and events |
| `CMDHMI : UINT` | Area command for one scan |

`AREA_ACC` contains seven `BOOL` fields (`NWALM, NWWRN, NWBAD, DSBL, EMCYSTP, NWMANSTRT, NWPRCSTRT`) and six `UINT` counters (`CNTALM, CNTWRN, CNTBAD, CNTFRC, CNTMAN, CNTBLCK`). OR `DSBL` and `EMCYSTP`. Event sources only set `NW*` when an event occurs. Counters saturate at 65535. Nonzero counts give `ALM, WRN, BAD, FRC, MAN, BLCK` respectively. Collect `DSBL` from equipment `EQC.STA.DSBL` for real variables and `EMCYSTP` from emergency stop sources assigned to the area.

`AREA_STA` has 13 `BOOL` fields. The first eight (`BLCK, DSBL, FRC, MAN, ALM, WRN, BAD, EMCYSTP`) describe the entire area. The remaining five (`NWALM, NWWRN, NWBAD, NWMANSTRT, NWPRCSTRT`) represent events in the consuming task.

Table 4. Task and PLC states

| Field | Purpose |
|---|---|
| `TASK_CFG.STA.SCN1` | First task scan after RUN |
| `TASK_CFG.STA.SMLALL` | Global simulation, PLCHMI.STA.8 |
| `TASK_CFG.STA.PLCERR` | System fault, PLCHMI.STA.14 |

In `PLCHMI.STA` bit 8 represents `SMLALL` and bit 14 represents `PLCERR`. All remaining bits are reserved and zero. Project diagnostics set `PLCCFG.PLCERR`. `TASKFN` copies `PLC.PLCERR` to `CFG.STA.PLCERR` and `PLCFN` publishes it in `PLCHMI.STA.14`. Neither clears the source. A faulty module with no enabled channels can cause `PLCERR` without `BAD`.

Table 5. Area flags in AREA_HMI.STA

| Field | Purpose |
|---|---|
| `0 BLCK` | Blocked |
| `1 DSBL` | Disabled variable |
| `2 FRC` | Forcing active |
| `3 MAN` | Manual mode active |

Table 6. Area alarms in PLCHMI.AREA[i].ALM

| Field | Purpose |
|---|---|
| `0 ALM` | Alarm active |
| `1 WRN` | Warning active |
| `2 BAD` | Bad quality |
| `3 EMCYSTP` | Emergency stop |
| `4 BELLON` | Sound signaling active |

In `TASK_HMI` and `PLCHMI` bits 0–3 of `AREA[i].STA` are `BLCK, DSBL, FRC, MAN`. External `PLCHMI.AREA[i].ALM` bits 0–3 are `ALM, WRN, BAD, EMCYSTP`. Aggregate state masks are `DWORD#16#000F` and `WORD#16#000F`. Match flags by meaning before OR. Repack local `ALM` bits if their positions differ. All other external area bits except `ALM.4` are zero.

After folding all tasks and before `PLCSTAT_PUBLISH`, project logic in `PLCFN` sets `PLCCFG.PLCSTAT_TMP.AREA[i].ALM.4` to indicate active sound signaling (`BELLON`). Without this assignment the bit remains zero after `PLCSTAT_INIT`. It is excluded from task aggregation.

`NWALM/NWWRN/NWBAD` indicate an equipment group's rising edge. An extra alarm bit inside an already active group creates no new group edge for this handler. These flags neither count events nor replace an individual-alarm log.

**Area events.** `NWALM`, `NWWRN` and `NWBAD` indicate a new alarm, warning and bad quality respectively. `NWMANSTRT` and `NWPRCSTRT` indicate initiation of a manual start and a procedure start. Neither confirms signaling or permission to start.

Only `PLCFN` collects and clears `ACC.NW*`, then sets the corresponding `RCV.NW*` in every task for the same area. At scan start `TASKFN` captures events from its own `RCV` in `STA`. Repeats before clearing merge. Two consecutive TRUE scans in `STA` mean two events. Events are absent from `PLCHMI`. See [task exchange rules](plcfn_en.md#distributing-events-across-tasks).

The signaling consumer latches requests from alarm events, retains them after the cause clears and handles silence. It clears requests before applying new events. Entering RUN alone does not clear retained requests. Restoring erased memory is not required. Run the shared siren handler in the coordinator task. `AREAFN` neither stores requests nor drives outputs.

## Time indicators

Table 7. Time indicators

| Field | Type and units | Purpose and specifics |
| --- | --- | --- |
| `TQ` | `UDINT`, seconds | Operating time since execution started; the common rule wraps from `16#FFFF_FFFF` to `0` without saturation. The example resets on first scan and counts `P1S`; its old `16#7FFF_FFFF` cap deviates from the new rule |
| `TQM` | `UDINT`, minutes | Accumulated operating time; retention across starts requires appropriate memory configuration. The example counts `P60S` and caps at `16#7FFF_FFFF` |
| `TQMS` | `UDINT`, milliseconds | Time base for timestamp differences; wraps modulo `2^32`. Update method/increment are implementation-specific; one period is about 49.71 days |
| `TSK_LTIME` | `UINT`, milliseconds | Current task-cycle-time indicator. Check exact system-source semantics on the platform |
| `TSK_MAXTIME` | `UINT`, milliseconds | Maximum observed cycle-time value. The example resets it at startup and if its previous value exceeds 3000 |

These measure program execution or its service time base, not each mechanism's operating hours. For example, `TQ` increases while equipment is stopped if the PLC program runs. A mechanism needs separate accounting based on its running state.

Millisecond units do not guarantee 1 ms resolution or accuracy. For long intervals not requiring millisecond resolution, use a seconds counter with project-verified accuracy. Overflow, source selection and error measurement are described in [TASKFN and its testing guidance](plcfn_en.md).

`NOW` is calendar date/time, not accumulated operating time. PLCFN separately describes its format and use; do not infer them from the integer field type alone.

## PLS time bits

These belong to time services, not equipment totals. They are included to distinguish time events, state flags and statistical results.

Table 8. PLS time bits

| Field | Purpose |
| --- | --- |
| `P100MS` | Pulse with nominal period 100 ms |
| `P200MS` | Pulse with nominal period 200 ms |
| `P500MS` | Pulse with nominal period 500 ms |
| `P1S` | Pulse with nominal period 1 s |
| `P2S` | Pulse with nominal period 2 s |
| `P5S` | Pulse with nominal period 5 s |
| `P10S` | Pulse with nominal period 10 s |
| `P60S` | One pulse per minute; in the example it is not aligned with the calendar-minute start |
| `M1S` | Square wave with nominal period 1 s: 0.5 s at each level |
| `M2S` | Square wave with nominal period 2 s: 1 s at each level |
| `NEWHR` | Single-cycle pulse at any second of the first calendar minute of the hour; exact second zero is not required |
| `NEWDAY` | Single-cycle pulse at any second of the first calendar minute of the day; exact second zero is not required |
| `NEWMIN` | Field for an optional external calendar-event handler; TASKFN neither produces, initializes nor clears it. An external block defines its lifecycle if needed |
| `NEWSHIFT` | Field for an optional external production-shift handler; TASKFN neither produces, initializes nor clears it. An external block defines schedule and lifecycle |
| `b10`, `b11` | Reserved, not processed |

A pulse lasts one cycle of its task; a square wave holds a level over part of its period. Counting every active square-wave scan does not count seconds. Another task can miss a one-cycle pulse, and one bit cannot convey how many events occurred between calls.

## HMI use and verification

A general HMI component should show active alarms, manual mode, forcing and blocking. Counters show equipment quantities; common bits show state presence; alarm lists and equipment navigation reveal causes. New events and signalling requests do not replace active state.

Check contributions during traversal, then snapshots and clearing after `TASKFN`. Check external publication after the following `PLCFN`.

The tables describe the implementation example with its unused command-confirmation field removed. Unused/unassigned bits do not automatically inherit old PACFramework meanings. Separate-task or `AREA` extensions require defined accumulator owners and result-combination rules.

## Area aggregation

An `AREA` is an operator's zone of responsibility. Configure `N ≥ 1` areas. The `AREA[0..N-1]` array contains `AREA_CFG` elements in `TASK_CFG` and `AREA_HMI` elements in both HMI structures. `AREAID` is the array index. For three areas the indices are 0, 1 and 2. `AREA[0]` is the default area, including in a single-area configuration. There is no mandatory total across all areas.

Assign an area explicitly at Unit level or above. A Unit without an assignment inherits its parent's area, for example from its Process Cell. An explicit zero selects the default even under a parent in another area. Without an inherited assignment the default is zero. All subordinate equipment inherits its owner's area. Each object belongs to exactly one area. A pump serving multiple units contributes only to its own area's counters. A CM LVL1 variable inherits the area of its sole owner, regardless of other consumers.

`EQ_TO_PLCSTAT` counts each source once in `TASK_CFG.AREA[AREAID]`. The default area's alarm count, for example, is `TASK_CFG.AREA[0].ACC.CNTALM`. Publish each area's counters and states in `TASK_HMI.AREA[AREAID]` and then `PLC_HMI.AREA[AREAID]`.

**Status.** AREA is part of the baseline design. Its operation has not yet been tested.

## Multitasking considerations

**Status.** Multitasking is an untested design limited to cyclic and periodic tasks.

Each task acts as a virtual PLC sharing physical resources. Give it its own `TASK_CFG`, `TASK_HMI` and `TASKFN`. `TASK_CFG.ID : UINT` is unique within the physical PLC. Zero identifies the default task and grants no coordination privileges. Other IDs range from 1 to 65535. Context service code may differ across tasks. Explicitly pass the owning task's context to every handler and helper using it, for example via `VAR_IN_OUT`. Avoid hard-coded references to `SYS.PLCCFG`. Each equipment instance, including CM LVL1, runs in exactly one task.

Each task has its own `STA.SCN1`, `PLS` and execution diagnostics. Shared values such as `NOW`, `TQ`, `TQM`, `TQMS` and `STA.SMLALL` may be copied into task contexts. Refresh `TQMS` at least once per invocation. Starting a task must not reset the common time base or retrigger another task's first scan.

Run `PLCFN` only once per scan of the slowest task with a guaranteed recurrence interval that meets HMI refresh and command latency requirements. Call it before that task's `TASKFN`. Generate or write the coordinator for the configured tasks and areas, using direct access to their named HMI structures. Local task interfaces normally remain internal. Task scheduling alone cannot guarantee delivery of short events. Handling stopped tasks or checking snapshot freshness is project-specific.

Use the latest completed snapshot from each task, once per aggregation. Sum `CNTALM`, `CNTWRN`, `CNTBAD`, `CNTFRC`, `CNTMAN` and `CNTBLCK` separately for each matching `AREAID`. Only the coordinator clears accepted `ACC.NW*` bits. Local counters stay with their task. A task can serve several areas and an area can span several tasks.

Combine area flags by OR for matching area indices. See tables 5 and 6 for bit positions.
