# PLC statistics and common status flags

[English](plc_statistics_en.md) | [Українська](plc_statistics_uk.md)

## Purpose

The overall PLC state lets an operator or another program object see equipment totals without inspecting every mechanism: for example, whether any alarm exists, how many mechanisms are blocked and whether equipment remains in manual mode.

Even in a single-task application, `TASKFN` owns the task context `TASK_CFG` and local interface `TASK_HMI`. External clients, including peer PLCs, use one `PLC_HMI` per physical controller. They do not normally access local task structures.

Call the public, parameterless project POU `PLCFN();` once at the start of the scan, then call `TASKFN`. The coordinator publishes the last completed task snapshot and delivers incoming commands. The task handler accepts those commands, updates time and diagnostics, saves the previous pass's area totals in `*_PERM` and `TASK_HMI`, and clears the working accumulators. Input processing, equipment and output processing follow. A contribution from scan `k` reaches `TASK_HMI` in `k+1` and `PLC_HMI` in `k+2`. Client polling adds its own delay.

The earlier parameterized Machine Expert block `PLCFN` combines both roles in one `PLC_CFG` with a flat `PLC_HMI`. Its code illustrates the previous implementation.

See [task and PLC services](plcfn_en.md) for the interfaces and [EQ_TO_PLCSTAT](eq_to_plcstat_en.md) for each equipment contribution.

## Current totals and accumulated statistics

Not every counter accumulates events from startup.

Table 1. Current totals and accumulated statistics

| Data kind | Example | Meaning |
| --- | --- | --- |
| Current count | `CNTBLCK` | Objects blocked in the last complete pass |
| Aggregate flag | `STA_PERM.2` | Whether any object is blocked |
| Occurrence event | `NWALM` | A new activation of an alarm group was detected during the pass |
| Latched request | `BELLALM` | An audible-signalling request remains after a new alarm |
| Operating time | `TQ`, `TQM` | Operating duration, not equipment count |
| Time base | `TQMS` | Milliseconds used to measure intervals |

`CNTALM` is not the total number of alarms during a shift or since startup. Event logs, start counts, downtime and time spent in alarm require separate accounting. Current totals provide input flags but do not replace that accounting.

## Collection over a cycle

1. `PLCFN` transfers the completed local snapshot to `PLC_HMI`.
2. `TASKFN` saves the last pass in the area snapshots and `TASK_HMI` before clearing accumulators.
3. Equipment handlers update states. `EQ_TO_PLCSTAT` contributes once per source.
4. The next `TASKFN` publishes locally, then the following `PLCFN` publishes externally.

Presence means “at least one”: if a count exceeds zero, its aggregate bit is `TRUE`. Rebuilding from zero accounts for alarm clearing and mode changes without subtracting from previous sums.

Working fields are incomplete during traversal. Display prepared `PLC_HMI` or `*_PERM`, not an arbitrary intermediate `CNT*` read. Here `_PERM` means a retained pass result, not automatic nonvolatile persistence.

## Equipment counters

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

Each counter has a corresponding snapshot: `CNTALM_PERM`, `CNTWRN_PERM`, `CNTBAD_PERM`, `CNTFRC_PERM`, `CNTMAN_PERM`, `CNTBLCK_PERM`. Before clearing a working field, `TASKFN` copies it to its snapshot and the corresponding `TASK_HMI.AREA[i]` field without `_PERM`. The working field becomes zero, while the published total remains available until the next update.

### Alarms originating in procedural elements

An equipment procedural element contributes its own alarms to the `AREA` of the equipment it belongs to. As with equipment, each active group at a source contributes once per scan. If a phase merely reports a pump alarm, only the pump contributes that alarm. If the phase also detects that its own execution time has exceeded the limit, the phase is the source of that separate condition.

The summary flag `STA.ALM` alone cannot distinguish alarm categories or sources. The built-in process alarms are `TMINERR` and `TMAXERR`. The developer defines any additional causes. By default, `STA.ALM` for the element's own alarms counts as `AL1`. Either or both timing errors contribute one count per scan to `CNTALM` in the element's `AREA`. Projects may change the classification. If `STA.ALM` combines different groups or sources, calculate each group's contribution from the element's own causes. Aggregation of procedural alarms by `AREA` has not yet been tested.

## Internal task and area flags

`STA.SCN1` and `STA.SMLALL` belong to the task. `STA.DSBL` belongs to each area.

Table 3. Task and area service flags

| Field | Meaning | Update |
| --- | --- | --- |
| `DSBL` | At least one real LVL1 variable is excluded from technological equipment logic | Agreed OR of equipment flags, publication in STA_PERM.3 and subsequent clearing. Replaces legacy ALDIS; the checked example still requires adaptation |
| `SMLALL` | Controller-wide simulation | All tasks use the same setting. Individual equipment selection is outside the contract. |
| `SCN1` | First pass of the service-block instance | Produced for one call during initial instance initialization; different restart cases require separate verification |

`SMLALL` is not a count of simulated objects. The current interface has no separate command-acknowledgment bit; clearing an incoming command means transfer, not execution by all equipment.

## Internal AREA_CFG.ALM flags

Blocking contributes to `CNTBLCK` through `STA.BLCK`. The equipment handler decides whether the condition also activates its `ALM.AL1` group. An active group contributes once to `CNTALM`. A rising group edge sets `NWALM`. There is no separate `NWBLCK` event.

A controller module with no enabled channels can fail while all process values remain valid. Thus `BAD = FALSE` does not rule out a controller fault. Map platform diagnostics to `AREA_CFG.ALM.PLCERR`, normally in area 0. The project assigns emergency stops to areas.

The area holds `ALM` and its packed snapshot `ALM_PERM`. Do not carry over `ALM1`, `ALM2`, `ALM2_PERM`, `NWBLCK` or `CONHIERR`. `PLCERR` represents project-defined controller faults beyond equipment quality faults (`BAD`), normally in area 0. Define its source and contribution to alarm counts explicitly. The project also supplies `EMCYSTP`.

`NWALM`, `NWWRN` and `NWBAD` latch `BELLALM`, `BELLWRN` and `BELLBAD` respectively. Read the requests directly from `AREA_CFG.ALM` immediately after `TASKFN`, without another snapshot. Requests survive the cause clearing. In the simplified design, general acknowledgment also silences requests. `16#0001` silences without acknowledgment. Projects may separate these operations. Unblocking remains a separate command. Local and group unblocking do not silence the controller. A new group event can set the request again.

Table 4. Area alarm flags

| Field | Purpose | Formation and clearing |
| --- | --- | --- |
| `NWALM` | New activation of an alarm-level group | `EQ_TO_PLCSTAT` sets it on `AL1: FALSE → TRUE`; `TASKFN` copies and clears |
| `NWWRN` | New activation of a warning group | Likewise for `AL2` |
| `NWBAD` | New activation of a bad-quality group | Likewise for `AL3` |

| `EMCYSTP` | General emergency-stop indication | Supplied by project logic, copied and cleared |
| `PLCERR` | Controller fault | Project-defined source, normally area 0 |

| `BELLMAN` | Short horn request before manual start | Supplied by equipment control, copied and cleared |
| `BELLPROCSTRT` | Horn request before procedure start | Supplied by procedural logic, copied and cleared |
| `BELLON` | Audible signalling active | Supplied by an external signalling handler, copied and cleared |
| `BELLALM` | Latched signalling request for a new alarm | Set by `NWALM`, retained until the defined reset command |
| `BELLWRN` | Latched warning sound request | Set by `NWWRN` and held until reset |
| `BELLBAD` | Latched signalling request for new bad-quality alarm | Set by `NWBAD`, retained until the defined reset command |

`NWALM/NWWRN/NWBAD` indicate an equipment group's rising edge. An extra alarm bit inside an already active group creates no new group edge for this handler. These flags neither count events nor replace an individual-alarm log.

A latched request remains set even if its cause clears.

## Packed state STA_PERM and PLC_HMI.STA

In `TASK_CFG.STA_PERM` and `TASK_HMI.STA`, bit 8 carries `SMLALL`. `SCN1` stays internal. In `AREA_CFG.STA_PERM` and `AREA_HMI.STA` bits 2, 3, 7 and 9 indicate blocking, disabled signals, forcing and manual mode respectively. The earlier combined DWORD is shown below.

Table 5. Combined status in the previous example, with the DSBL correction

| Bit | Value | Explanation |
| --- | --- | --- |
| 0, 1 | `FALSE` | Forced to zero in the current example |
| 2 | `CNTBLCK > 0` | At least one object is blocked |
| 3 | `STA.DSBL` | A real unused equipment signal exists; excluding its participation removes dependent alarms, not an individual alarm. The old example reads ALDIS here without a TRUE source |
| 4, 5 | Not assigned | No indication defined by this code |
| 6 | `FALSE` | Forced to zero |
| 7 | `CNTFRC > 0` | At least one object has forcing active |
| 8 | `STA.SMLALL` | General simulation if a source is provided |
| 9 | `CNTMAN > 0` | At least one object is in manual mode |
| 10–14 | `FALSE` | Forced to zero; `SCN1` is not transmitted in bit 12 |
| 15 | `FALSE` | Reserved, explicitly cleared in the example |
| 16–31 | Not assigned | No indication defined by this code |

Do not inherit reserved-bit meanings from the old framework. An unassigned field is not guaranteed zero merely because it was zero after initial startup.

## Packed alarms ALM_PERM and AREA_HMI.ALM

Each area copies its packed `ALM_PERM` word to `AREA_HMI.ALM`.

Table 6. Area alarm bits

| Bit | Source | Purpose |
| --- | --- | --- |
| 0 | `CNTALM > 0` | Equipment with an alarm exists |
| 1 | `NWALM` | New alarm-group activation |
| 2 | Reserved | Extended acknowledgment |
| 3 | `CNTWRN > 0` | Equipment with a warning exists |
| 4 | `NWWRN` | New warning-group activation |
| 5 | Reserved | Extended acknowledgment |
| 6 | `CNTBAD > 0` | Equipment with bad quality is present |
| 7 | `NWBAD` | New bad-quality group activation |
| 8 | Reserved | Extended acknowledgment |
| 9 | `EMCYSTP` | General emergency stop |
| 10 | `BELLMAN` | Manual-start horn request |
| 11 | `BELLPROCSTRT` | Procedure-start horn request |
| 12 | `BELLON` | Audible signalling active according to its handler |
| 13 | `FALSE` | Forced to zero |
| 14 | `PLCERR` | PLC error according to its source |
| 15 | Reserved | Excluded from aggregation. The former `CONHIERR` flag has been removed. |

The default `AREA_CFG.ALM` has no separate flags for unacknowledged alarms. Bits 2, 5 and 8 in `AREA_CFG.ALM_PERM` and the corresponding `ALM` words in `TASK_HMI` and `PLC_HMI` are reserved for extended acknowledgment. Exclude them from cross-task aggregation and HMI indications.

Only in the previous implementation, `ALM2_PERM` is a separate `WORD`: bit 0 retains `BELLALM`, bit 1 `BELLBAD`. The current block does not assign bits 2–15. This word is absent from current `PLC_HMI` and is used by the external signalling handler. Do not confuse `ALM2` in `PLC_CFG` with `ALM2_PERM`: the former is `INT` and is not processed in the current body.

The `ALM2_PERM` snapshot is formed before the current call updates latched requests. Therefore the new `BELLALM/BELLBAD` state appears in that snapshot on the next call. See [PLCFN](plcfn_example_en.md) for overall operation order.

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

`NOW` is calendar date/time, not accumulated operating time. PLCFN separately describes its format and use; do not infer them from the integer field type alone. `NOWns` is an additional time field with a known example limitation, not an independent statistics counter.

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

`EQ_TO_PLCSTAT` counts each source once in `TASK_CFG.AREA[AREAID]`. The default area's alarm count, for example, is `TASK_CFG.AREA[0].CNTALM`. Publish each area's counters and states in `TASK_HMI.AREA[AREAID]` and then `PLC_HMI.AREA[AREAID]`. Each area processes its commands and generates its own `BELLALM`, `BELLWRN` and `BELLBAD` requests. The project maps requests to physical sounders.

**Status.** AREA is part of the baseline design. Its operation has not yet been tested.

## Multitasking considerations

**Status.** Multitasking is an untested design limited to cyclic and periodic tasks.

Each task acts as a virtual PLC sharing physical resources. Give it its own `TASK_CFG`, `TASK_HMI` and `TASKFN`. `TASK_CFG.ID : UINT` is unique within the physical PLC. Zero identifies the default task and grants no coordination privileges. Other IDs range from 1 to 65535. Context service code may differ across tasks. Explicitly pass the owning task's context to every handler and helper using it, for example via `VAR_IN_OUT`. Avoid hard-coded references to `SYS.PLCCFG`. Each equipment instance, including CM LVL1, runs in exactly one task.

Each task has its own `STA.SCN1`, `PLS` and execution diagnostics. Shared values such as `NOW`, `TQ`, `TQM`, `TQMS` and `STA.SMLALL` may be copied into task contexts. Refresh `TQMS` at least once per invocation. Starting a task must not reset the common time base or retrigger another task's first scan.

Run `PLCFN` only once per scan of the slowest task with a guaranteed recurrence interval that meets HMI refresh and command latency requirements. Call it before that task's `TASKFN`. Generate or write the coordinator for the configured tasks and areas, using direct access to their named HMI structures. Local task interfaces normally remain internal. Task scheduling alone cannot guarantee delivery of short events. Handling stopped tasks or checking snapshot freshness is project-specific.

Use the latest completed snapshot from each task, once per aggregation. Sum `CNTALM`, `CNTWRN`, `CNTBAD`, `CNTFRC`, `CNTMAN` and `CNTBLCK` separately for each matching `AREAID`. Never clear another task's accumulators. A task can serve several areas and an area can span several tasks.

For each `PLC_HMI.AREA[i].STA`, OR corresponding task bits 2 (blocked), 3 (`DSBL`), 7 (forced) and 9 (manual). Ignore reserved bits. Controller-wide `SMLALL` appears at bit 8 of `PLC_HMI.STA`.

For `PLC_HMI.AREA[i].ALM`, OR the active group bits 0, 3 and 6. Force single-scan bits 1, 4, 7 to FALSE on each merge. Their local values remain available in `TASK_HMI.AREA[i].ALM`. A client cannot rely on seeing a one-scan event. Use a separate delivery mechanism if lossless event reporting is required.

OR bits 9 (`EMCYSTP`), 10 (`BELLMAN`), 11 (`BELLPROCSTRT`), 12 (`BELLON`) and 14 (`PLCERR`) independently. This accommodates multiple emergency-stop or sounder buttons. Exclude bit 15. Combine latched sound requests per area independently of the counter calculation.
