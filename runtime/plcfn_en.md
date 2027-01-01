# TASKFN and PLCFN. Task context and PLC coordination

[English](plcfn_en.md) | [Українська](plcfn_uk.md)

## 1. General description

Even in a single-task application, `TASKFN` owns the task context `TASK_CFG` and local interface `TASK_HMI`. External clients, including peer PLCs, use one `PLC_HMI` per physical controller. They do not normally access local task structures.

Call the public, parameterless project POU `PLCFN();` once at the start of the scan, then call `TASKFN`. The coordinator publishes the last completed task snapshot and delivers incoming commands. The task handler accepts those commands, updates time and diagnostics, saves the previous pass's area totals in `TASK_HMI`, and clears only the six counters, `ACC.DSBL` and `ACC.EMCYSTP`. Input processing, equipment and output processing follow. A contribution from scan `k` reaches `TASK_HMI` in `k+1` and `PLC_HMI` in `k+2`. Client polling adds its own delay.

The [previous Machine Expert block](plcfn_example_en.md) has a different interface and execution order.

Framework objects need time, a first-pass flag, periodic signals, and information about task execution. Different PLCs provide these through different system variables, libraries, and functions. The task context `TASK_CFG` and its servicing code, `TASKFN`, give objects a common representation of these services while hiding how a particular platform obtains them.

For example, an actuator handler measures travel time using the millisecond time base `TQMS`. It need not know which system clock supplies that value. It uses `PLS.P1S` for a periodic action and `STA.SCN1` for initial setup. When moving to another PLC, the service implementation changes, while the agreed meaning of the fields used by process logic must remain the same.

This part of `TASKFN + TASK_CFG` belongs to **HAL—the abstraction boundary for the PLC platform**. HAL may be distributed across several software entities: `TASKFN` provides timing and system services, while LVL1 functions and structures provide a common representation of I/O signals. The abstractions also include software-generated signals, such as the first scan and square waves. They need not be direct copies of controller system bits.

See the [design principle behind separate task and PLC interfaces](../general/principles_EN.md) and the [platform abstraction model](../general/platform_abstraction_EN.md).

### 1.1. Services at the HAL boundary

At the HAL boundary, framework objects receive the following common signals and services:

Table 1. 1.1. Services at the HAL boundary

| Service | Representation | Purpose |
| --- | --- | --- |
| First execution cycle | `STA.SCN1` | Initial object setup in the task context |
| Calendar date and time | `NOW` | Calendar timestamps |
| Millisecond time base | `TQMS` | Measuring durations and intervals between calls |
| Operating-second and operating-minute counters | `TQ`, `TQM` | Operating-time accounting and periodic actions |
| Periodic square waves | `PLS.M1S`, `PLS.M2S` | Signals with constant nominal active and inactive intervals |
| Single-cycle timing pulses | `PLS.P100MS` … `PLS.P60S` | Periodic actions in the same task pass |
| Hour-start and day-start events | `PLS.NEWHR`, `PLS.NEWDAY` | Actions associated with calendar periods |
| Task-cycle diagnostics | `TSK_LTIME`, `TSK_MAXTIME` | Monitoring task execution |

`TQMS` functionally belongs to these services even if a separate program or task produces it. Likewise, a square wave may come from a system bit or be generated in software. Consumers need the signal's meaning, timing characteristics, and usage rules.

The time base allows durations to be specified in physical units without tying an algorithm to a fixed task period. For example, a 2 s delay must be measured as a time difference rather than assuming that 200 scans always equal 2 s. The response still occurs on the handler's next call; its resolution depends on actual task execution.

### 1.2. TASKFN functional requirements

The task handler provides the following services.

- detects the first scan and produces a flag for initial setup of other objects;
- produces bit pulses and square waves for use in the same task cycle;
- exposes operating time since the last start in seconds (`TQ`) and accumulated operating time in minutes (`TQM`);
- provides access to the current calendar time `NOW` in BCD format;
- produces hour-start and day-start pulses;
- reports the current and maximum task-cycle time;
- collects state flags and counts per area;
- saves collected states and counters before clearing them;
- accepts controller and area commands from `TASK_HMI` for one scan;
- provides equipment with the aggregated states of all areas;
- publishes the local snapshot to `TASK_HMI` for the coordinator.

Refresh `TQMS` at least once per task invocation. The implementation depends on the platform.

The project defines the sources of controller faults and emergency-stop indications.

### 1.3. HMI usage recommendations

A general PLC-status component available on the main HMI pages is recommended. It should show:

- the presence of alarms, warnings, and bad-quality states;
- whether at least one actuator is in manual mode;
- whether at least one object is forced or blocked;
- counts of equipment with the corresponding alarms and states.

For example, use `M` for manual mode, `F` for forcing, `W` for warnings, `A` for alarms, and `E` for bad quality. Choose colors and flashing behavior according to the project's HMI rules.

The general indication helps identify a condition but does not replace the alarm list or the individual equipment page. The component should provide navigation to the objects contributing to the corresponding summary.

Read `PLCHMI.AREA[i]` for display and `TASK_CFG.AREA[i].STA` for equipment logic. Local contributions are incomplete while equipment is being processed.

To display a stopped or unavailable PLC, also monitor communication on the HMI or gateway side. A stopped program cannot update its own stopped-state flag. Display simulation and other additional modes only when their aggregation and transfer have been implemented in the project.

Use `STA` to confirm command results. A cleared command field alone does not establish execution.

## 2. Data model and interface

On every PFw2 platform, each physical PLC has one shared system context declared as `PLCCFG : PLC_CFG;`. It holds shared settings, time and working data for the `PLCFN` coordinator. Platform-specific fields depend on the implementation. Each `TASKFN` reads shared data through its `PLC` parameter and updates its own `TASK_CFG`. Local states and area accumulators remain in the tasks.

On every platform, the single external interface instance of a physical PLC is named `PLCHMI` and declared as `PLCHMI : PLC_HMI;` regardless of the number of tasks or areas. Each task has a separate local instance of type `TASK_HMI`.

### 2.1. Handler interfaces

`PLCFN();` invokes a public project POU without parameters. The coordinator accesses the configured `PLC_HMI` and `TASK_HMI` directly. For events it also accesses `ACC.NW*` and `RCV.NW*` in each task context directly.

`TASKFN` services its task’s `TASK_CFG` and `TASK_HMI`.

### 2.2. TASK_CFG internal state

`TASK_CFG` holds the task identifier, timing, first-scan and simulation flags, diagnostics, received command and area array. Use one instance even when all equipment runs in one task. Distributed consumers exchange published data through the HMI interface.

### 2.3. Local TASK_HMI and external PLC_HMI

The coordinator publishes completed data and delivers commands. Local interfaces keep the external structure independent of the number of tasks.

The HMI reads states and issues commands through the equipment object's interface without needing to know the handler's task or supply a `TASKID`. Task diagnostics are a separate concern.

#### Area structures

An `AREA` is an operator's zone of responsibility. Configure `N ≥ 1` areas. The `AREA[0..N-1]` array contains `AREA_CFG` elements in `TASK_CFG` and `AREA_HMI` elements in both HMI structures. `AREAID` is the array index. For three areas the indices are 0, 1 and 2. `AREA[0]` is the default area, including in a single-area configuration. There is no mandatory total across all areas.

Assign an area explicitly at Unit level or above. A Unit without an assignment inherits its parent's area, for example from its Process Cell. An explicit zero selects the default even under a parent in another area. Without an inherited assignment the default is zero. All subordinate equipment inherits its owner's area. Each object belongs to exactly one area. A pump serving multiple units contributes only to its own area's counters. A CM LVL1 variable inherits the area of its sole owner, regardless of other consumers.

`EQ_TO_PLCSTAT` counts each source once in `TASK_CFG.AREA[AREAID]`. The default area's alarm count, for example, is `TASK_CFG.AREA[0].ACC.CNTALM`. Publish each area's counters and states in `TASK_HMI.AREA[AREAID]` and then `PLC_HMI.AREA[AREAID]`.

**Status.** AREA is part of the baseline design. Its operation has not yet been tested.

`TASKHAL` denotes the platform-specific part of `TASKFN` responsible for time and diagnostics. It need not be a separate POU.

`AREAFN` is mandatory on all platforms. One call serves one area in one task. Equipment contributes to `TASK_CFG.AREA[i].ACC`. At the start of the next scan `AREAFN` publishes the local totals directly to `TASK_HMI.AREA[i]` before clearing only the six counters, `ACC.DSBL` and `ACC.EMCYSTP`. The contract has no separate `*_PERM` fields.

`EQ_TO_PLCSTAT` contributes one object; `AREAFN` services the local area totals; `TASKFN` services the task context and arranges area calls; `PLCFN` services shared PLC data, delivers external commands and folds completed task snapshots. `AREAFN` does not traverse equipment or drive the physical siren output. The primary AREAFN form is a function, with the platform exception described below. Mandatory availability does not establish a completed implementation on every platform.

Implement `AREAFN` as a function (`FUNCTION`). Only if the platform cannot implement a function with the agreed interface and behavior may it use a `FUNCTION_BLOCK`. In that case, use one FB instance per task to process all its areas sequentially. This exception does not permit private area state in the FB; all agreed rules for working through `ZONE` and `ZONE_HMI` remain in effect.

### AREAFN interface

The agreed interface basis for a normal pass is:

```st
VAR_INPUT
    GLOBAL_CMD : UINT; (* Accepted task-wide command *)
END_VAR

VAR_IN_OUT
    ZONE     : AREA_CFG; (* Area data in the current task *)
    ZONE_HMI : AREA_HMI; (* Local exchange for this area *)
END_VAR
```

`TASKFN` passes its accepted task-wide `CMDHMI`, an element of its own `TASK_CFG.AREA[i]`, and the corresponding `TASK_HMI.AREA[i]`. `AREAFN` reads `GLOBAL_CMD`, accepts the area command from `ZONE_HMI.CMD` into `ZONE.CMDHMI`, clears the input, and publishes results in the same local interface. `ZONE_HMI` is not the external `PLCHMI`.

Time, task ID and the shared `PLC_CFG` context are not needed for this processing. AREAFN needs no separate startup branch: normal data and command processing applies after RUN. No first-scan flag is therefore added to this interface. The platform exception allowing an FB does not change the three agreed parameters.

### AREAFN memory and sequential area processing

`AREAFN` uses `ZONE` and `ZONE_HMI`. Local variables are temporary. No private area state survives between calls.

One TASKFN can service all its areas sequentially through the same AREAFN. If a function cannot be implemented and the permitted FB fallback is used, use one instance per task. With identical initial data and commands, each area's result is independent of which other area was processed before it. A repeated call for the same area remains a new pass with normal command acceptance, snapshot formation and accumulator clearing.

This rule covers sequential use within one task, not concurrent calls of one instance from different tasks. The primary form is FUNCTION; one FB per task is permitted only as the platform exception described above.

## 3. Call organization

The general application cycle and the positions of procedures, equipment, I/O, and exchange are described in the [PFw program structure](../general/program_structure_EN.md). This section explains TASKFN's position and dependencies. TASKFN is a runtime service, not a CM in the equipment role model.

### 3.1. Position of TASKFN in the scan

Call `PLCFN();` first, then `TASKFN` before equipment.

### 3.2. Program execution sequence

1. `PLCFN` publishes the previous local snapshot and delivers commands.
2. `TASKFN` captures events from `RCV` in `STA`, updates task services, accepts commands and calls `AREAFN` for each area.
3. Equipment processes the commands and contributes to the next area results.

An equipment change in scan `k` reaches `TASK_HMI` in scan `k+1` and `PLC_HMI` in scan `k+2`. SCADA polling adds its own delay.

### 3.3. Interaction with equipment and EQ_TO_PLCSTAT

`EQ_TO_PLCSTAT` adds current equipment groups, modes and blocking to the area accumulators. The next `TASKFN` publishes the result locally.

The purpose, interface, call order, code, and testing are given in the [separate EQ_TO_PLCSTAT description](eq_to_plcstat_en.md).

### 3.4. Data owners and access rules

- Only `PLCFN` clears `ACC.NW*`. Only the receiving `TASKFN` clears its `RCV.NW*`. The local `AREAFN` clears the six counters, `ACC.DSBL` and `ACC.EMCYSTP`.
- The external client writes commands to `PLC_HMI`. `PLCFN` transfers commands to `TASK_HMI` and returns the latest completed state.
- `TASKFN` maintains time, diagnostics and local single-scan pulses.

## 4. Functional behavior

### 4.1. First scan and initialization

In every PFw implementation, after each PLC transition to RUN, each task sets `STA.SCN1 = TRUE` for its first cycle only, regardless of instance memory retention. It remains `FALSE` on subsequent cycles until the next transition to RUN. Starting another task later does not retrigger `SCN1` in a running task or reset the shared PLC clock.

An instance's first call and a PLC restart are not equivalent in every environment mode. Verify behavior after STOP/RUN, reset, download, and power loss with the actual memory settings.

Use normal processing on the first RUN scan. Publish available contributions before clearing them without an additional reset on `SCN1`.

On the first scan after RUN, accept commands under the normal rules. Transfer a nonzero value retained or received in a local HMI input to the corresponding `CMDHMI` for one pass, then clear the input. A zero input replaces the corresponding `CMDHMI` with zero, so a previously accepted value does not repeat. Entering RUN does not discard a command awaiting acceptance. This applies to task-wide and area commands and does not require retaining or restoring reinitialized memory.

The agreed area processing therefore has no separate startup branch. The three agreed AREAFN parameters `GLOBAL_CMD`, `ZONE` and `ZONE_HMI` suffice; these functions require no additional first-scan flag. `STA.SCN1` remains a TASKFN service for other consumers.

### 4.2. Timing pulses and square waves

Under the general PFw2 rule, the consuming task generates all single-cycle `PLS` pulses locally. `TASKFN` uses `TQMS` for periodic pulses and `NOW` for `NEWHR` and `NEWDAY`. Optional handlers in that same task generate `NEWMIN` and `NEWSHIFT` when needed. Tasks need not align their pulse phases. In the Control Expert draft, each instance keeps its own phase in the private variable `PHASE_MS`. The coordinator aggregates status, alarms and counters by area for the HMI. Local `PLS` pulses are excluded from aggregation.

The service provides pulses `P100MS`, `P200MS`, `P500MS`, `P1S`, `P2S`, `P5S`, `P10S`, `P60S` at their respective nominal periods. Their generation depends on the platform; consumers use the prepared signals without selecting system bits or library timers.

Each task generates `PLS` pulses locally using its own time base. Each pulse lasts one scan of that task. Periodic pulses from `P100MS` through `P60S` need not align across tasks.

Unlike a pulse, a square wave periodically changes level and holds it for half a period. `M1S` has nominal intervals of 0.5 s at `FALSE` and 0.5 s at `TRUE`; `M2S` has 1 s at each level. They can be used, for example, to flash a local indicator.

Synchronize `NEWHR` and `NEWDAY` across tasks using a common calendar. Each task signals the same hour or day boundary in its own scan within the first calendar minute. The exact trigger times may differ.

**Agreed contract note:** `NEWHR` is a single-cycle pulse within the hour's first calendar minute; `NEWDAY` is a single-cycle pulse within the day's first calendar minute. Any second of that minute is acceptable, including the 25th or 59th. Triggering exactly at `HH:00:00` or `00:00:00` is not required. With normal calendar-time progression and task execution, one event is required per corresponding period.

After a forward clock adjustment, do not replay missed `NEWHR` or `NEWDAY` events. If the clock moves back across an hour or day boundary, emit the corresponding pulse again when time crosses that boundary forward. An adjustment within the first minute without another boundary crossing must not duplicate an earlier pulse.

During normal clock progression, an implementation can combine `P60S` with zero calendar minutes for `NEWHR` and zero hours and minutes for `NEWDAY`. This condition alone cannot suppress duplicates if a clock adjustment places two `P60S` pulses in the same first minute. The phase of `P60S` need not coincide with the calendar minute's zero second. Particulars of the verified example are given in [the Machine Expert example](plcfn_example_en.md); another consumer's need for an exact calendar boundary is a separate requirement, not a requirement of these signals.

Single-cycle signals serve consumers in the same task cycle. Accuracy and missed intervals depend on the task period and delays.

**Contract for `PLS.NEWMIN`: the field is retained for an optional external implementation in another block.** TASKFN does not generate, initialize, or clear it, including writing `FALSE` on each pass or the first call. If needed, a separate handler owns event generation and reset and defines its relation to the calendar minute, initial state, and response to calendar-time corrections. Without such a handler, do not treat the field as an available calendar event. This rule does not require an external handler in every application and does not automatically apply to other PLS fields.

**The same rule is explicitly established for `PLS.NEWSHIFT`.** The field is reserved for an optional external production-shift handler; TASKFN does not generate, initialize, or clear it. If needed, the external block defines the schedule, shift-start event conditions, initial state, and reset. The field's presence does not introduce a mandatory shift schedule or handler into the framework.

### 4.3. Time counters TQ, TQM, and TQMS

On every PFw2 platform, each physical PLC has one pair of counters shared by all tasks. `TQ` counts seconds since PLC startup and `TQM` accumulates PLC operating minutes. Only the `PLCFN` coordinator updates both counters using elapsed time between its calls. At the start of each cycle, each task copies their values into its own `TASK_CFG`. Individual `TASKFN` instances do not recompute them. Starting an individual task does not reset the shared counters.

`TQMS` provides time in **milliseconds**. Its generation depends on the platform implementation: a system time base or a software counter may be used. The service must support duration measurement with accuracy sufficient for project tasks while preserving the defined overflow and startup behavior.

Units, resolution, and accuracy have different meanings. For example, if a value is updated in increments of 5 ms, its units remain milliseconds, but its update step is 5 ms. Actual error also depends on the time source, accumulation method, task execution, and load. Neither the `UDINT` declaration nor the name `TQMS` guarantees 1 ms accuracy.

The counters differ in units and purpose.

Table 2. 4.3. Time counters TQ, TQM, and TQMS

| Field | Behavior |
| --- | --- |
| `TQ` | Seconds since startup. Counting wraps to zero after the maximum `UDINT` value |
| `TQM` | Accumulated operating minutes. Retention across restarts depends on memory configuration |
| `TQMS` | Millisecond time base for measuring durations |

`TQMS` must wrap around the `UDINT` boundary modulo `2^32`, preserving the increment's remainder: `16#FFFF_FFFD + 5` gives `2`. Overflow is normal continuation of counting rather than an arbitrary reset. A full revolution of the millisecond counter takes approximately 49.71 days.

**General PFw2 rule for `TQ`: cyclic overflow modulo `2^32` in seconds, without saturation.** The sequence near the boundary is `16#FFFF_FFFE → 16#FFFF_FFFF → 0 → 1`; a full revolution takes approximately 136 years. An increment crossing the boundary preserves its remainder. For interval measurement, compute differences modulo the counter range under the same conditions as for `TQMS`, but in seconds. For example, `16#FFFF_FFFD → 2` means 5 s if less than a full revolution has elapsed and no arbitrary reset occurred.

The previous Machine Expert block saturates `TQ` at `16#7FFF_FFFF` and requires adaptation. The wrap rule for `TQ` leaves the lifecycle of `TQM` unchanged.

The timestamp difference is defined as `(current − previous) mod 2^32`: for `16#FFFF_FFFD → 2`, it is 5 ms. This is correct if less than a full revolution has elapsed between timestamps and no arbitrary reset occurred. Do not compare timestamps directly using `current >= previous` to detect the end of a delay. The target-platform implementation must provide modular semantics: the intermediate expression's width may differ from `UDINT`, especially when subtraction occurs directly inside a comparison. Verify correctness on the target runtime; an arithmetic check outside the PLC does not replace that test.

`TQMS` is a shared millisecond time base for measuring durations. Its increment must reflect elapsed time regardless of the consumer's call period. Project requirements define the necessary accuracy; the error measurement method is given in the [test procedures](../tests/plcfn_en.md). An arbitrary reset or restart of the time base requires consumers' previous timestamps to be reinitialized: two counter values alone cannot distinguish it from natural overflow.

Refresh `TQMS` in each `TASK_CFG` instance at least once per scan of its task. The implementation determines the time source and refresh mechanism. Consecutive readings may be identical if the clock resolution is coarser than the task period.

Simply declaring `TQM` in a structure does not guarantee nonvolatile retention.

For **long intervals** that do not need millisecond resolution, use the second counter `TQ` if its implementation provides the required accuracy over that duration. This reduces the need to handle large millisecond values and their more frequent overflows. Choose a time base according to the required resolution, range, and measured error.

Changing to seconds does not itself remove accumulated error. Simply dividing an inaccurate millisecond time base by 1000 does not improve its accuracy. In this example, `TQ` counts `P1S` pulses; its accuracy over long intervals must also be verified. If existing counters do not meet requirements, change how they are generated or select another suitable time source.

To measure a duration, an object stores the time-base value. On its next call, the difference shows how much time has elapsed:

```text
Δt = TQMS of the current call − TQMS of the previous call
step duration = step duration + Δt
```

After the calculation, save the current value for the next call. Another method is to store the action's start time and compare the difference with the required duration. `Δt` here explains a consumer-side calculation; it is not a separate `TASK_CFG` field.

This approach frees an algorithm from assuming a predetermined task period. If 30 ms rather than 10 ms elapsed between calls, the calculation must use the actual measured interval. However, completion of a delay is detected only on the next execution, and changing the processing frequency may affect filtering or another discrete algorithm.

A single-cycle `BOOL` does not convey the number of missed periods. Accurate duration accounting should use a time base; preserving every event requires a separate delivery mechanism. In the previous example, `TQ` and `TQM` count observed pulses, while `TQMS` is generated with a fixed increment in an auxiliary task. Therefore, independence from execution delays and missed runs cannot automatically be attributed to all timing mechanisms.

### 4.4. Calendar time NOW

The service provides the current calendar date and time in `NOW` fields. Framework objects use these fields for calendar-based actions without directly accessing the platform's system clock. The time source and retrieval method belong to the implementation.

For external exchange and calendar-based project actions, agree which time the interface represents—UTC or local time—and the rules for changing the time offset. Calendar time may be adjusted during synchronization; do not equate it with a duration-measurement time base.

The described `NOW` interface uses the following BCD representation:

Table 3. 4.4. Calendar time NOW

| Field | Representation |
| --- | --- |
| `NOW[0]` | BCD seconds in the low part of the word |
| `NOW[1]` | BCD hours and minutes: `16#hhmm` |
| `NOW[2]` | BCD month and day: `16#mmdd` |
| `NOW[3]` | BCD year: `16#yyyy` |

BCD representation is convenient for transferring date and time as individual decimal digits. For example, at 14:35, `NOW[1]` contains `16#1435`. Convert such a value to an ordinary number before arithmetic operations.

On all PFw2 platforms, `PLCFN` produces a common calendar timestamp for all tasks. Each task uses the latest complete snapshot in `TASK_CFG.NOW`. Its `TASKFN` derives local `NEWHR` and `NEWDAY` pulses from that snapshot. The timestamp has one-second resolution. Applications that need fractional seconds can provide them through a platform-specific extension.

### 4.5. Task execution diagnostics

`TSK_LTIME` reports the execution duration of the last completed task scan in milliseconds. The interval between task invocations is not an execution time measurement. `TSK_MAXTIME` retains the greatest observed execution duration in milliseconds since that task was initialized. For MAST and FAST in Control Expert, the system maximum since the last PLC cold start is also accepted. There is no separate reset command.

**Note.** PFw deliberately keeps `TSK_LTIME` and `TSK_MAXTIME` in each task-specific `TASK_CFG` and excludes them from the standard HMI exchange through `TASK_HMI` and `PLC_HMI`. If the HMI needs these values, the application programmer implements their transfer and display for each relevant task.

Retrieving system diagnostics and converting their units to the framework interface depend on the platform. The method used by this example and particulars of resetting the maximum are given in [the Machine Expert example](plcfn_example_en.md).

These diagnostics concern a particular task, not the total execution time of the entire PLC. No minimum time is tracked. Verify the meaning and units of the system field on the target runtime.

### 4.6. Collecting equipment states and statistics

The purpose of each counter, internal and packed bits, and rules for reading summaries are collected in the [separate PLC statistics description](plc_statistics_en.md).

General flags follow an “at least one” principle. For example, each blocked actuator adds one to `CNTBLCK`. If the value is above zero after all equipment has executed, at least one blocking condition exists in that area. Alarms, forcing, and manual modes are collected similarly.

Clearing before the next collection ensures that the summary reflects the current state. Once an actuator is unblocked, it no longer increments the counter; the general count automatically decreases after the next complete pass. There is no need to track each released blocking condition separately and subtract it from the previous total.

See section 5.2 for flag sources and accumulator fields.

A disabled real LVL1 variable (`ENBL = FALSE`) contributes to `ACC.DSBL` through its equipment. Dummy signals do not.

### 4.7. Local and aggregate states

Equipment contributes to `TASK_CFG.AREA[i].ACC`. At the start of the next scan `AREAFN` publishes the local totals directly to `TASK_HMI.AREA[i]` before clearing only the six counters, `ACC.DSBL` and `ACC.EMCYSTP`. The contract has no separate `*_PERM` fields.

For each index `PLCFN` combines the latest completed task snapshots and publishes eight flags in `PLCCFG.AREA[i]`. Before calling `AREAFN` for that index each `TASKFN` reads a coherent snapshot through `PLC` and copies those flags to `TASK_CFG.AREA[i].STA`. Equipment sees them throughout the scan even in a task with no sources for that area. Never feed the aggregate back into `ACC`. The six numeric totals are available in `PLCHMI.AREA[i]`.

### 4.8. Exchange with PLC_HMI

`PLCFN` copies the completed snapshot from `TASK_HMI` to `PLC_HMI`, preserving each area index.

Copying individual fields is not a transaction for an asynchronous external reader. A strictly consistent external snapshot requires an additional publication mechanism.

### 4.9. Receiving and distributing broadcast commands

Only a nonzero external command triggers delivery. A zero leaves a pending local command intact. Section 6.2 describes consumption.

### 4.10. Audible signaling flags and requests

**Area events.** `NWALM`, `NWWRN` and `NWBAD` indicate a new alarm, warning and bad quality respectively. `NWMANSTRT` and `NWPRCSTRT` indicate initiation of a manual start and a procedure start. Neither confirms signaling or permission to start.

#### Distributing events across tasks

A fast task can finish processing an event before the coordinator runs. Each task therefore retains events separately for each area at both stages of the exchange. `ACC` collects equipment contributions, `RCV` holds events for this task and `STA` presents them to all its consumers for one scan.

Apply these rules separately to each area index in every task.

1. Equipment through `EQ_TO_PLCSTAT` or another source sets the relevant `ACC.NW*` only when an event occurs. Otherwise it performs no write. An unconditional assignment such as `ACC.NWALM := ACC.NWALM OR event` can restore a bit already cleared by the coordinator during preemption.
2. In the slowest task, `PLCFN` checks each event type in **every** task’s `ACC` even after finding TRUE in another task. It ORs the contributions and clears only bits observed TRUE. A FALSE read causes no write. Each fold starts with an empty event result.
3. For each TRUE result the coordinator sets the corresponding `RCV.NW*` for that area in every task, including the source. A fold with no events leaves pending deliveries untouched.
4. At scan start `TASKFN` copies each of its own `RCV` bits into the matching `STA.NW*`, including FALSE. It clears the corresponding `RCV` bit only if the copied value was TRUE. `STA.NW*` stays stable for the rest of the scan. There is no direct path from `ACC` to `STA`.

At each stage repeated events of the same type in one area merge until the corresponding bit clears, including repeats between reading TRUE and clearing it. Each TRUE in `STA` means one reception. Two consecutive TRUE scans mean two events. Consumers test the value directly without edge detection. Each task generates its own pulses.

For example, an alarm occurs in area 2 after FAST has called `TASKFN`. Even if the cause clears before the next `PLCFN` call, `ACC.NWALM` stays set. The coordinator delivers the event through `RCV.NWALM` to FAST as well. Since the event and current state follow different paths, `STA.NWALM = TRUE` and `STA.ALM = FALSE` can occur in the same scan.

Setting or clearing each bit must be atomic and leave adjacent flags unchanged even under preemption. Verify this on the target platform. Declaring separate `BOOL` fields alone does not guarantee it. `PLCHMI` does not publish `NW*` events.

The signaling consumer latches requests from alarm events, retains them after the cause clears and handles silence. It clears requests before applying new events. Entering RUN alone does not clear retained requests. Restoring erased memory is not required. Run the shared siren handler in the coordinator task. `AREAFN` neither stores requests nor drives outputs.

Audible/visual signaling may be implemented through a separate [cabinet or service-box CM LVL2](../general/equipment_hierarchy_EN.md#service-boxes-and-control-cabinets). Project logic supplies a request to that object, whose handler controls its owned actuator outputs. This cabinet function does not make the PLC, PLCCFG or PLCFN the same object. The cabinet type contract describes the specific arrangement of pattern generation and output control.

### 4.11. Resetting accumulators before the next cycle

After publication `AREAFN` clears only the six counters, `ACC.DSBL` and `ACC.EMCYSTP`. It leaves `ACC.NW*`, `RCV` and `STA` intact.

## 5. Structure descriptions

### 5.1. TASK_CFG

Table 4. Task context TASK_CFG

| Field or bit | Purpose |
| --- | --- |
| `ID` (`UINT`) | Unique within a PLC. 0 identifies the default task, 1…65535 the remaining tasks |
| `STA.SCN1`, `STA.SMLALL`, `STA.PLCERR` | First scan, simulation and system fault |
| `PLS`, `TQ`, `TQM`, `TQMS`, `NOW` | Task timing services |
| `TSK_LTIME`, `TSK_MAXTIME` | Task cycle diagnostics |
| `CMDHMI` | Controller-wide command for one scan |
| `AREA[0..N-1]` | One `AREA_CFG` per area |

### 5.2. Areas and state snapshots

Table 5. AREA_CFG context

| Field | Purpose |
|---|---|
| `ACC : AREA_ACC` | Local contributions and events pending collection |
| `RCV : AREA_RCV` | Incoming events for this task. Five `BOOL` fields — `NWALM`, `NWWRN`, `NWBAD`, `NWMANSTRT`, `NWPRCSTRT` |
| `STA : AREA_STA` | Area states and events |
| `CMDHMI : UINT` | Area command for one scan |

`AREA_ACC` contains seven `BOOL` fields (`NWALM, NWWRN, NWBAD, DSBL, EMCYSTP, NWMANSTRT, NWPRCSTRT`) and six `UINT` counters (`CNTALM, CNTWRN, CNTBAD, CNTFRC, CNTMAN, CNTBLCK`). OR `DSBL` and `EMCYSTP`. Event sources only set `NW*` when an event occurs. Counters saturate at 65535. Nonzero counts give `ALM, WRN, BAD, FRC, MAN, BLCK` respectively. Collect `DSBL` from equipment `EQC.STA.DSBL` for real variables and `EMCYSTP` from emergency stop sources assigned to the area.

`AREA_STA` has 13 `BOOL` fields. The first eight (`BLCK, DSBL, FRC, MAN, ALM, WRN, BAD, EMCYSTP`) describe the entire area. The remaining five (`NWALM, NWWRN, NWBAD, NWMANSTRT, NWPRCSTRT`) represent events in the consuming task.

Table 6. Task and PLC states

| Field | Purpose |
|---|---|
| `TASK_CFG.STA.SCN1` | First task scan after RUN |
| `TASK_CFG.STA.SMLALL` | Global simulation, PLCHMI.STA.8 |
| `TASK_CFG.STA.PLCERR` | System fault, PLCHMI.STA.14 |

In `PLCHMI.STA` bit 8 represents `SMLALL` and bit 14 represents `PLCERR`. All remaining bits are reserved and zero. Project diagnostics set `PLCCFG.PLCERR`. `TASKFN` copies `PLC.PLCERR` to `CFG.STA.PLCERR` and `PLCFN` publishes it in `PLCHMI.STA.14`. Neither clears the source. A faulty module with no enabled channels can cause `PLCERR` without `BAD`.

Table 7. Area flags in AREA_HMI.STA

| Field | Purpose |
|---|---|
| `0 BLCK` | Blocked |
| `1 DSBL` | Disabled variable |
| `2 FRC` | Forcing active |
| `3 MAN` | Manual mode active |

Table 8. Area alarms in PLCHMI.AREA[i].ALM

| Field | Purpose |
|---|---|
| `0 ALM` | Alarm active |
| `1 WRN` | Warning active |
| `2 BAD` | Bad quality |
| `3 EMCYSTP` | Emergency stop |
| `4 BELLON` | Sound signaling active |

In `TASK_HMI` and `PLCHMI` bits 0–3 of `AREA[i].STA` are `BLCK, DSBL, FRC, MAN`. External `PLCHMI.AREA[i].ALM` bits 0–3 are `ALM, WRN, BAD, EMCYSTP`. Aggregate state masks are `DWORD#16#000F` and `WORD#16#000F`. Match flags by meaning before OR. Repack local `ALM` bits if their positions differ. All other external area bits except `ALM.4` are zero.

After folding all tasks and before `PLCSTAT_PUBLISH`, project logic in `PLCFN` sets `PLCCFG.PLCSTAT_TMP.AREA[i].ALM.4` to indicate active sound signaling (`BELLON`). Without this assignment the bit remains zero after `PLCSTAT_INIT`. It is excluded from task aggregation.

### 5.3. Equipment contributions

Blocking increments `CNTBLCK`. Equipment logic decides whether it also raises an alarm. A rising edge of group `AL1` sets `ACC.NWALM`. Another alarm within an active group does not produce a new group edge.

### 5.4. PLS

The structure groups timing signals; all its fields have type `BOOL`.

Table 9. 5.4. PLS

| Fields | Purpose |
| --- | --- |
| `P100MS`, `P200MS`, `P500MS` | Pulses with nominal periods of 100, 200, and 500 ms |
| `P1S`, `P2S`, `P5S`, `P10S` | Pulses with nominal periods of 1, 2, 5, and 10 s |
| `P60S` | Once-per-minute pulse; does not coincide with the minute's start |
| `M1S`, `M2S` | Square waves with nominal periods of 1 and 2 s |
| `NEWHR`, `NEWDAY` | Hour-start and day-start events with the particulars described in 4.2 |
| `NEWMIN`, `NEWSHIFT` | Fields for optional external minute-start and production-shift handlers; under the contract, TASKFN does not generate, initialize, or reset them |
| `b10`, `b11` | Reserved; not generated by the current algorithm |

For HMI and user programs, use only signals whose generation is provided by the implementation. Merely declaring a field does not ensure that it is updated.

### 5.5. PLC_HMI

Table 10. Exchange between TASK_HMI and PLC_HMI

| Field or bit | Purpose |
| --- | --- |
| `STA` | The task reports SMLALL. The coordinator adds PLCERR from the shared context |
| `AREA[i].STA`, `AREA[i].ALM`, `AREA[i].CNT*` | Task to PLC. Area state, alarms and six counters |
| `CMD` | PLC to task for all areas |
| `AREA[i].CMD` | PLC to task for area `i` only |

## 6. Commands

### 6.1. List of supported commands

**List maintenance rule:** every agreed TASKFN command code must be added to this list. State its code, purpose, and the division of processing between TASKFN and broadcast-command consumers. Agreement on a new code or a change to its meaning must be accompanied by an update to the list and the corresponding skill description. Identify implementation and verification separately: an agreed code must not automatically be called implemented or tested. A mention only in chat, a code example, or an individual equipment description does not replace an entry here.

Table 11. Commands and handling

| Code | Recipient action |
| --- | --- |
| `16#0000` | No new command |
| `16#7001` | Clear forcing at recipients. Handling in the earlier example is unconfirmed |
| `16#7010` | Zero mask: no actions from this group |
| `16#7011` | Silence without acknowledgment or unblocking |
| `16#7012` | Acknowledge alarms without silencing or unblocking |
| `16#7013` | Silence and acknowledge alarms |
| `16#7014` | Unblock without silencing or acknowledgment |
| `16#7015` | Silence and unblock |
| `16#7016` | Acknowledge alarms and unblock |
| `16#7017` | Silence, acknowledge alarms and unblock |

Earlier codes `16#0001` and `16#7007` are outside the current TASKFN/AREAFN contract, are not aliases of the new commands and require no support. They remain only in historical examples. The agreed new codes are listed above; implementation of their actions is verified separately.

### 6.2. Command lifecycle

The field selects the scope. `PLC_HMI.CMD` addresses the controller. `PLC_HMI.AREA[i].CMD` addresses only area `i`, including area 0. `PLCFN` copies a nonzero code once to the matching `TASK_HMI.CMD` or `TASK_HMI.AREA[i].CMD` and clears the source. A zero source leaves a pending local command intact.

`TASKFN` takes the local codes into `TASK_CFG.CMDHMI` and `TASK_CFG.AREA[i].CMDHMI` for one pass and clears the local inputs. Each recipient checks both fields. Execute identical actions once and process both independent actions when they differ. If no further command arrives, the next pass sees zero. Area delivery does not trigger hierarchical propagation. Projects define group recipients separately.

An incoming write can overwrite a pending command. Clearing a field indicates transfer only. Check the resulting state through `STA` before considering a retry.

If an external client needs execution confirmation, after writing the command it must check the expected state response of the relevant object. For example, after a mode-change command, check that the required mode appears; after unblocking, check that blocking is released under conditions permitting it. For a broadcast command, check every required recipient: the general PLC summary does not always reveal each recipient's result.

If the expected response does not occur within the allotted time, the client may resend the command, accounting for execution conditions, allowable response time, and retry limits. An unchanged state may indicate not only a lost command but also inhibited execution or an unavailable object or communication channel. Commands with explicit final states, such as “enable mode” or “disable mode,” are preferable for retries. Repeating a “toggle” command may undo the first execution's result, so without a separate duplicate-detection mechanism it cannot be automatically retried as guaranteed safe.

Response monitoring and retries improve interaction reliability, but the current interface does not guarantee exactly-once execution. If that guarantee is required, a separate command protocol with request identification and result acknowledgment is needed.

### 6.3. Responsibilities of the coordinator, task and equipment

`PLCFN` distributes codes. `TASKFN` makes them available for one pass. Each equipment handler checks its task and area commands and executes supported actions.

General unblocking must not by itself start an actuator or change `MAN/AUTO`. An object that does not support the command does not execute it. Describe custom broadcast commands in one place together with their consumers.

### 6.4. CMDHMI groups with independent actions

The agreed coding principle combines a group offset `BASE` with a mask of independent actions in `CMDHMI`. For `N` actions, the group contains `2^N` values from `BASE` through `BASE + 2^N - 1`. Each bit of the relative value `ACTIONS = CMDHMI - BASE` represents one action. A zero mask requests no actions from that group; multiple set bits request their combination. The number of bits is not limited to two, but the group must fit the command type and must not overlap other groups.

The handler checks group membership before subtracting the offset and inspecting bits. Decode the accepted task-wide command passed as `GLOBAL_CMD` and the area command `ZONE.CMDHMI` separately. Combine this group's decoded action masks with OR: execute an identical action once and distinct independent actions together. Do not OR the numeric command codes before group validation and decoding.

This is a rule for interpreting accepted `CMDHMI`, not a declaration that every incoming `CMD` is a universal bit mask. The agreed command transfer and clearing lifecycle remains in effect. `16#7001` remains a separate command for removing forcing. Earlier `16#0001` and `16#7007` are removed from the current contract, with no compatibility support.

The agreed bit assignments in the relative mask `ACTIONS = CMDHMI - BASE` are:

- bit 0, mask `1` — silence the siren;
- bit 1, mask `2` — acknowledge alarms;
- bit 2, mask `4` — unblock equipment.

Mask 3 combines silence and acknowledgment, 7 requests all three actions. The signaling consumer handles bit 0. Equipment handles acknowledgment and unblocking independently by their respective bits.

The current group has three agreed independent actions: silence the siren, acknowledge alarms and unblock equipment. It uses three bits and covers eight combinations. Removing forcing is outside this group and remains a separate command. The agreed offset is `BASE = 16#7010`, giving the range `16#7010..16#7017`; the relative mask is `CMDHMI - 16#7010`. These codes are included in the agreed command list. The group is not yet implemented in the reviewed AREAFN draft. Support for earlier codes is unnecessary: these are the first implementations of the new contract. The rule concerns independent actions; it establishes no priority for mutually exclusive actions.

## 7. Usage examples

A pump belongs to `AREA[1]`. Writing `16#7014` to `PLC_HMI.AREA[0].CMD` targets only the default area and leaves the pump unaffected. Writing the same code to `PLC_HMI.CMD` reaches both areas. If `PLC_HMI.AREA[1].CMD` also carries this code, the pump handler acts once.

## 8. Testing

Platform-independent checks are divided into [TASKFN scenarios](../tests/taskfn_en.md) for the task context and [PLCFN coordinator scenarios](../tests/plcfn_en.md) for snapshot folding, commands and task interaction. The sets use stable TFN, PFN and RTI identifiers; unresolved contract questions are identified separately. Test organization rules are in the [tests directory](../tests/README_EN.md).

[Historical TS_PLCFN](../platforms/machine-expert/tests/plcfn_previous_example_en.md) exercises the earlier parameterized block. Its results do not validate the new TASKFN or the `PLCFN();` coordinator.

## 9. Multitasking considerations

Each task reads the latest completed aggregate. Tasks with different periods can observe it at different times.

### 9.1. Isolated task contexts

**Status.** Multitasking is an untested design limited to cyclic and periodic tasks.

Each task acts as a virtual PLC sharing physical resources. Give it its own `TASK_CFG`, `TASK_HMI` and `TASKFN`. `TASK_CFG.ID : UINT` is unique within the physical PLC. Zero identifies the default task and grants no coordination privileges. Other IDs range from 1 to 65535. Context service code may differ across tasks. Explicitly pass the owning task's context to every handler and helper using it, for example via `VAR_IN_OUT`. Avoid hard-coded references to `SYS.PLCCFG`. Each equipment instance, including CM LVL1, runs in exactly one task.

Each task has its own `STA.SCN1`, `PLS` and execution diagnostics. Shared values such as `TQMS` and `STA.SMLALL` may be copied into task contexts. Refresh `TQMS` at least once per invocation. Starting a task must not reset the common time base or retrigger another task's first scan.

Run `PLCFN` only once per scan of the slowest task with a guaranteed recurrence interval that meets HMI refresh and command latency requirements. Call it before that task's `TASKFN`. Generate or write the coordinator for the configured tasks and areas, using direct access to their named HMI structures. Local task interfaces normally remain internal. Task scheduling alone cannot guarantee delivery of short events. Handling stopped tasks or checking snapshot freshness is project-specific.

### 9.2. Coordinator and area snapshots

If the coordinator runs in a slower task, an HMI exchange between MAST scans may occur before aggregation finishes. Before each cross-task aggregation, `PLCFN` clears the status and alarm words and counters in a separate working buffer. While it processes completed task snapshots, `PLCHMI` retains the previous result. After processing all tasks, the coordinator publishes only status, alarms and counters. Publication leaves `PLCHMI.CMD` and `PLCHMI.AREA[i].CMD` untouched. Copying fields does not guarantee an atomic read of the entire snapshot.

The PFw2 contract specifies three functions for cross-task aggregation. The coordinator `PLCFN` calls them in this order.

1. `PLCSTAT_INIT` clears the status and alarm words and counters in the working buffer for all areas once before aggregation.
2. `TASK_TO_PLCSTAT` updates the running result once per task using its latest completed `TASK_HMI` snapshot. The first and subsequent tasks follow the same rules. Combine data for matching `AREAID` values as described in this section.
3. `PLCSTAT_PUBLISH` copies only the aggregated status, alarms and counters to `PLCHMI` once after the last task. It leaves global and area commands unchanged.

These functions are agreed for all platforms. Control Expert implementation and testing are pending.

Use the latest completed snapshot from each task, once per aggregation. Sum `CNTALM`, `CNTWRN`, `CNTBAD`, `CNTFRC`, `CNTMAN` and `CNTBLCK` separately for each matching `AREAID`. Only the coordinator clears accepted `ACC.NW*` bits. Local counters stay with their task. A task can serve several areas and an area can span several tasks. Apply [UINT saturation](plc_statistics_en.md) to every contribution, checking the limit before addition.

Combine area flags by OR for matching area indices. See tables 7 and 8 for bit positions.

### 9.3. Command and event delivery

For each nonzero controller or area command, `PLCFN` writes the code once into every task's matching local HMI field, regardless of previous contents, and clears the external field. A zero external field leaves the local fields unchanged. Each `TASKFN` consumes its own copy. Synchronize reading and clearing in the project to avoid losing a concurrent write. If a slow task misses a superseded command, the operator or peer application can check `STA` and retry when permitted. The contract provides no client arbitration or guaranteed delivery.
