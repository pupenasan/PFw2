# PLCFN: platform abstraction and task-context services

[English](plcfn_en.md) | [Українська](plcfn_uk.md)




## 1. General description

This is the main consolidated document for `PLCFN`: its purpose and role in HAL, data and interfaces, call rules, behavior, and example implementation code. Overview documents explain its place in the framework; the detailed description is concentrated here. Procedures and test cases are kept separately in `tests/`. Implemented mechanisms and possible extensions are identified separately.

Framework objects need time, a first-pass flag, periodic signals, and information about task execution. Different PLCs provide these through different system variables, libraries, and functions. The `PLC` variable of type `PLC_CFG` and its servicing code, `PLCFN`, give objects a common representation of these services while hiding how a particular platform obtains them.

For example, an actuator handler measures travel time using the millisecond time base `TQMS`. It need not know which system clock supplies that value. It uses `PLS.P1S` for a periodic action and `STA.SCN1` for initial setup. When moving to another PLC, the service implementation changes, while the agreed meaning of the fields used by process logic must remain the same.

This part of `PLCFN + PLC_CFG` belongs to **HAL—the abstraction boundary for the PLC platform**. HAL may be distributed across several software entities: `PLCFN` provides timing and system services, while LVL1 functions and structures provide a common representation of I/O signals. The abstractions also include software-generated signals, such as the first scan and square waves. They need not be direct copies of controller system bits.

The description primarily concerns **the main task and its execution context**. Other tasks are conceptually expected to use the same data structure with separate instances. The servicing code may differ according to the task's purpose: a common structure does not require the same FB to be called in every task or all controller-wide actions to be repeated.

In the current implementation, the main equipment executes in one task, so `PLCFN` combines services for that task's context with PLC-wide services: general commands, state summaries, HMI exchange, and alarm flags. The framework needs these additional mechanisms, but they are not themselves hardware-platform abstractions. For example, the count of blocked actuators depends on equipment states rather than the controller's system API.

The interface and algorithms below correspond to the Machine Expert variant. Possible extensions for multiple tasks and `AREA` objects are described separately in section 9. The general model and HAL boundaries are given in the [platform abstraction description](../general/platform_abstraction_EN.md).

### 1.1. Services at the HAL boundary

At the HAL boundary, framework objects receive the following common signals and services:

Table 1. 1.1. Services at the HAL boundary

| Service | Representation | Purpose |
| --- | --- | --- |
| First execution cycle | `STA.SCN1` | Initial object setup in the task context |
| Calendar date and time | `NOW`, additional field `NOWns` | Calendar timestamps; the particular behavior of `NOWns` is described in 11.1 |
| Millisecond time base | `TQMS` | Measuring durations and intervals between calls |
| Operating-second and operating-minute counters | `TQ`, `TQM` | Operating-time accounting and periodic actions |
| Periodic square waves | `PLS.M1S`, `PLS.M2S` | Signals with constant nominal active and inactive intervals |
| Single-cycle timing pulses | `PLS.P100MS` … `PLS.P60S` | Periodic actions in the same task pass |
| Hour-start and day-start events | `PLS.NEWHR`, `PLS.NEWDAY` | Actions associated with calendar periods |
| Task-cycle diagnostics | `TSK_LTIME`, `TSK_MAXTIME` | Monitoring task execution |

`TQMS` functionally belongs to these services even if a separate program or task produces it. Likewise, a square wave may come from a system bit or be generated in software. Consumers need the signal's meaning, timing characteristics, and usage rules.

The time base allows durations to be specified in physical units without tying an algorithm to a fixed task period. For example, a 2 s delay must be measured as a time difference rather than assuming that 200 scans always equal 2 s. The response still occurs on the handler's next call; its resolution depends on actual task execution.

### 1.2. PLCFN functional requirements

The current function block combines the services above with maintenance of shared framework data:

- detects the first scan and produces a flag for initial setup of other objects;
- produces bit pulses and square waves for use in the same task cycle;
- tracks operating time since the last start in seconds (`TQ`) and accumulated operating time in minutes (`TQM`);
- provides access to the current calendar time `NOW` in BCD format;
- produces hour-start and day-start pulses;
- reports the current and maximum task-cycle time;
- produces general flags and counts of equipment with alarms, forcing, manual mode, and blocking;
- saves collected states and counters before clearing them;
- receives broadcast commands from HMI and passes them to equipment handlers for one pass;
- produces flags for common audible signaling and handles resets of latched requests;
- transfers the general PLC state to the compact `PLC_HMI` structure.

Other objects use the millisecond counter `TQMS` to measure durations. In the implementation shown, a separate periodic task, `T5MS`, increments it, while the `PLCFN` FB body performs its initial reset. This distributes the implementation code of one timing service.

Controller alarms and communication with higher-level systems can be included in common signaling through the corresponding fields. The user program defines the sources of these flags: the existence of a field does not mean that `PLCFN` independently diagnoses that fault.

### 1.3. HMI usage recommendations

A general PLC-status component available on the main HMI pages is recommended. It should show:

- the presence of alarms, warnings, and bad-quality states;
- the presence of unacknowledged alarms at each level;
- whether at least one actuator is in manual mode;
- whether at least one object is forced or blocked;
- counts of equipment with the corresponding alarms and states.

For example, use `M` for manual mode, `F` for forcing, `W` for warnings, `A` for alarms, and `E` for bad quality. Choose colors and flashing behavior according to the project's HMI rules. An unacknowledged alarm may flash; after acknowledgment, its indication may remain steady while the alarm is active.

The general indication helps identify a condition but does not replace the alarm list or the individual equipment page. The component should provide navigation to the objects contributing to the corresponding summary.

Working flags and counters are cleared during the `PLCFN` call. Therefore, use the prepared `PLC_HMI` fields for display and the `*_PERM` snapshots for other software consumers. This allows the summary of the completed pass to remain readable throughout the next cycle.

To display a stopped or unavailable PLC, also monitor communication on the HMI or gateway side. A stopped program cannot update its own stopped-state flag. Display simulation and other additional modes only when their aggregation and transfer have been implemented in the project.

Multiple instances for different tasks and `AREA` objects are described in section 9 as possible extensions. They are not yet interfaces of the current implementation.

## 2. Data model and interface

### 2.1. PLCFN instance

Current interface in Machine Expert:

```pascal
FUNCTION_BLOCK PLCFN
VAR_IN_OUT
    PLC: PLC_CFG; // дані контексту виконання
    PLCHMI: PLC_HMI; // зовнішній інтерфейс стану та команд
END_VAR
```

In this variant, the pair `SYS.PLCFN` and `SYS.PLCCFG` services the main task and also represents the overall PLC runtime state. The corresponding external object, such as `HMI.PLC1`, is passed to the `PLCHMI` argument.

### 2.2. PLC_CFG—internal state and service data

`PLC_CFG` represents shared execution-context data: timing signals, diagnostics, commands, accumulators, and snapshots of a completed pass. The name `CFG` does not mean that every field is configurable or must survive a power loss. Alarm counters, flags, and operating time have different lifecycles.

For the single-task variant, create one `PLC_CFG` variable per PLC. Basic and procedural control functions and function blocks use it to read timing signals and general commands and contribute to general statistics. The variable can be passed as an argument. If the platform permits access to global data from inside a block, a specific implementation may use a global name such as `SYS.PLCCFG`.

Passing it as an argument makes the context selection explicit and allows several independent instances in the future. With direct access to a global variable, account for that dependency when moving a block or distributing its instances across tasks.

The general state can also be used in distributed control to coordinate several PLCs. Exchange the required states and commands rather than copying the entire internal structure. For example, changes in `TQ` can indicate program activity: if the value stops changing for longer than a set interval, the program may have stopped or the communication channel may be unavailable. Such transfer of `TQ` must be provided separately because the current `PLC_HMI` does not include this field.

### 2.3. PLC_HMI—external interface

`PLC_HMI` supports continuous exchange with an HMI or gateway. It receives packed states and counters; a command arrives through `CMD`. Separating this structure reduces the exchange volume and allows the internal implementation to change without exposing all its service fields to HMI.

### 2.4. Function-block internal memory

Instance memory includes `FirstScan`, `NextScan`, the previous timing-bit set `TMBITS_PREV`, `BLINK` instances, RTC variables, and task diagnostics. `LocalTime_ofset` has the initial value `2` and serves as a fixed offset from UTC in hours. The verified block body has no automatic daylight-saving-time adjustment.

Some declared auxiliary variables are unused. Their presence does not establish additional block functions.

## 3. Call organization

The general application cycle and the positions of procedures, equipment, I/O, and exchange are described in the [PFw program structure](../general/program_structure_EN.md). This section explains PLCFN's position and dependencies. PLCFN is a runtime service, not a CM in the equipment role model.

### 3.1. PLCFN's position in the task cycle

**Call the `PLCFN` function block at the beginning of the main cycle, before processing equipment.** This is necessary for correct timing signals, broadcast commands, and collection of general states.

```pascal
SYS.PLCFN(PLC := SYS.PLCCFG, PLCHMI := HMI.PLC1);
```

### 3.2. Program execution sequence

1. `PLCFN` reads the accumulators from the previous equipment pass and prepares state snapshots for HMI.
2. It updates timing signals, time, and diagnostics and processes alarm latching.
3. It saves counters, transfers them to HMI, and clears accumulators.
4. It copies the new HMI command to `PLC.CMDHMI` and clears `PLCHMI.CMD`.
5. Subsequent equipment handlers execute commands and accumulate the results of the current pass.

Packed states and counters represent the completed previous pass. This is the expected delay of one main cycle.

### 3.3. Interaction with equipment and EQ_TO_PLCSTAT

`EQ_TO_PLCSTAT` is a shared framework handler that adds equipment alarms, modes, and blocking states to the general PLC accumulators during equipment execution. It prepares the summary that the next `PLCFN` call saves, transfers to HMI, and clears for a new pass. `PLCFN` itself does not iterate over equipment; each object contributes once per pass.

The purpose, interface, call order, code, and testing are given in the [separate EQ_TO_PLCSTAT description](eq_to_plcstat_en.md).

### 3.4. Data owners and access rules

- Equipment and aggregation handlers write accumulators; `PLCFN` publishes and clears them.
- HMI writes `PLCHMI.CMD`; `PLCFN` copies and clears it.
- `PLCFN` produces its own timing signals `PLS`, `TQ`, `TQM`, `NOW`, diagnostics, and snapshots. Fields `PLS.NEWMIN` and `PLS.NEWSHIFT` are reserved for external handlers: PLCFN neither assigns nor resets them.
- The `TQMS` program in task `T5MS` increments the millisecond counter; `PLCFN` resets it on the first scan.

**The current collection method assumes that equipment handlers execute in the same task cycle as `PLCFN`.** Multiple tasks must not directly share the same accumulators. A possible extension is given in section 9.

## 4. Functional behavior

### 4.1. First scan and initialization

The block produces `PLC.STA.SCN1` on its instance's first call using internal `FirstScan` and `NextScan`. It resets `TQ`, `TQMS`, timing bits `TMBITS_CUR/TMBITS_PREV`, and `BELLON`, `BELLALM`, `BELLBAD`. This code does not reset `TQM`.

An instance's first call and a PLC restart are not equivalent in every environment mode. Verify behavior after STOP/RUN, reset, download, and power loss with the actual memory settings. The project's calling program also has a reinitialization command: after `PLCFN`, it forces `SCN1` for subsequent handlers. This is external logic.

### 4.2. Timing pulses and square waves

The service provides pulses `P100MS`, `P200MS`, `P500MS`, `P1S`, `P2S`, `P5S`, `P10S`, `P60S` at their respective nominal periods. Their generation depends on the platform; consumers use the prepared signals without selecting system bits or library timers.

Each bit pulse is active for one main-task call. For example, `P1S` allows a counter to be incremented or a periodic action to execute once per second, regardless of how many other program passes occur within that second.

Unlike a pulse, a square wave periodically changes level and holds it for half a period. `M1S` has nominal intervals of 0.5 s at `FALSE` and 0.5 s at `TRUE`; `M2S` has 1 s at each level. They can be used, for example, to flash a local indicator.

`P60S` occurs once per minute. `NEWHR` and `NEWDAY` support actions at the start of a new hour and day.

**Agreed contract note:** `NEWHR` is a single-cycle pulse within the hour's first calendar minute; `NEWDAY` is a single-cycle pulse within the day's first calendar minute. Any second of that minute is acceptable, including the 25th or 59th. Triggering exactly at `HH:00:00` or `00:00:00` is not required. With normal calendar-time progression and task execution, one event is required per corresponding period.

A simple implementation combines `P60S` with zero calendar minutes for `NEWHR` and zero hours and minutes for `NEWDAY`. It needs no memory of the previous hour, date, or year. The phase of `P60S` need not coincide with the calendar minute's zero second. Particulars of the verified example are given in 11.1; another consumer's need for an exact calendar boundary is a separate requirement, not a requirement of these signals.

Single-cycle signals serve consumers in the same task cycle. Accuracy and missed intervals depend on the task period and delays. Fields `NEWMIN`, `NEWSHIFT`, `b10`, `b11` are declared but not assigned in the verified `PLCFN` body.

**Contract for `PLS.NEWMIN`: the field is retained for an optional external implementation in another block.** PLCFN does not generate, initialize, or clear it, including writing `FALSE` on each pass or the first call. If needed, a separate handler owns event generation and reset and defines its relation to the calendar minute, initial state, and response to calendar-time corrections. Without such a handler, do not treat the field as an available calendar event. This rule does not require an external handler in every application and does not automatically apply to other PLS fields.

**The same rule is explicitly established for `PLS.NEWSHIFT`.** The field is reserved for an optional external production-shift handler; PLCFN does not generate, initialize, or clear it. If needed, the external block defines the schedule, shift-start event conditions, initial state, and reset. The field's presence does not introduce a mandatory shift schedule or handler into the framework.

### 4.3. Time counters TQ, TQM, and TQMS

`TQMS` provides time in **milliseconds**. Its generation depends on the platform implementation: a system time base or a software counter may be used. The service must support duration measurement with accuracy sufficient for project tasks while preserving the defined overflow and startup behavior.

Units, resolution, and accuracy have different meanings. For example, if a value is updated in increments of 5 ms, its units remain milliseconds, but its update step is 5 ms. Actual error also depends on the time source, accumulation method, task execution, and load. Neither the `UDINT` declaration nor the name `TQMS` guarantees 1 ms accuracy.

The following table describes the behavior of the Machine Expert example specifically:

Table 2. 4.3. Time counters TQ, TQM, and TQMS

| Field | Behavior |
| --- | --- |
| `TQ` | Increments on `P1S`, resets on the first scan; the code limits its value to `16#7FFF_FFFF` |
| `TQM` | Increments on `P60S` except on the first scan; has the same limit. Accumulation across restarts requires separately configured retention |
| `TQMS` | Millisecond time base. In this example, the `TQMS` program adds `5` in task `T5MS` at a 5 ms interval, and the `PLCFN` FB performs the startup reset. This is an implementation method, not a mandatory increment of the PFw2 service |

`TQMS` must wrap around the `UDINT` boundary modulo `2^32`, preserving the increment's remainder: `16#FFFF_FFFD + 5` gives `2`. Overflow is normal continuation of counting rather than an arbitrary reset. A full revolution of the millisecond counter takes approximately 49.71 days.

**General PFw2 rule for `TQ`: cyclic overflow modulo `2^32` in seconds, without saturation.** The sequence near the boundary is `16#FFFF_FFFE → 16#FFFF_FFFF → 0 → 1`; a full revolution takes approximately 136 years. An increment crossing the boundary preserves its remainder. For interval measurement, compute differences modulo the counter range under the same conditions as for `TQMS`, but in seconds. For example, `16#FFFF_FFFD → 2` means 5 s if less than a full revolution has elapsed and no arbitrary reset occurred.

This agreed rule replaces saturation of `TQ` at `16#7FFF_FFFF` in future implementations. The description above and the Machine Expert example code retain the actual old behavior as an explicit deviation; they do not confirm implementation of the new rule. This decision does not change the lifecycle of `TQM`. Initial initialization of `TQ` and its cyclic overflow are different events.

The timestamp difference is defined as `(current − previous) mod 2^32`: for `16#FFFF_FFFD → 2`, it is 5 ms. This is correct if less than a full revolution has elapsed between timestamps and no arbitrary reset occurred. Do not compare timestamps directly using `current >= previous` to detect the end of a delay. The target-platform implementation must provide modular semantics: the intermediate expression's width may differ from `UDINT`, especially when subtraction occurs directly inside a comparison. Verify correctness on the target runtime; an arithmetic check outside the PLC does not replace that test.

`TQMS` is a shared millisecond time base for measuring durations. Its increment must reflect elapsed time regardless of the consumer's call period. Project requirements define the necessary accuracy; the error measurement method is given in the [test procedures](../tests/plcfn_en.md). An arbitrary reset or restart of the time base requires consumers' previous timestamps to be reinitialized: two counter values alone cannot distinguish it from natural overflow.

Simply declaring `TQM` in a structure does not guarantee nonvolatile retention.

For **long intervals** that do not need millisecond resolution, use the second counter `TQ` if its implementation provides the required accuracy over that duration. This reduces the need to handle large millisecond values and their more frequent overflows. Choose a time base according to the required resolution, range, and measured error.

Changing to seconds does not itself remove accumulated error. Simply dividing an inaccurate millisecond time base by 1000 does not improve its accuracy. In this example, `TQ` counts `P1S` pulses; its accuracy over long intervals must also be verified. If existing counters do not meet requirements, change how they are generated or select another suitable time source.

To measure a duration, an object stores the time-base value. On its next call, the difference shows how much time has elapsed:

```text
Δt = TQMS of the current call − TQMS of the previous call
step duration = step duration + Δt
```

After the calculation, save the current value for the next call. Another method is to store the action's start time and compare the difference with the required duration. `Δt` here explains a consumer-side calculation; it is not a separate `PLC_CFG` field.

This approach frees an algorithm from assuming a predetermined task period. If 30 ms rather than 10 ms elapsed between calls, the calculation must use the actual measured interval. However, completion of a delay is detected only on the next execution, and changing the processing frequency may affect filtering or another discrete algorithm.

A single-cycle `BOOL` does not convey the number of missed periods. Accurate duration accounting should use a time base; preserving every event requires a separate delivery mechanism. Current `TQ` and `TQM` count observed pulses, while `TQMS` is generated with a fixed increment in an auxiliary task. Therefore, independence from execution delays and missed runs cannot automatically be attributed to all timing mechanisms.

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

The additional field `NOWns` is retained in the structure for the fractional part of time. Its current calculation is discussed in 11.1.

### 4.5. Task execution diagnostics

`TSK_LTIME` reports the current task-cycle time in milliseconds, while `TSK_MAXTIME` stores the greatest observed value. This helps assess load and detect increased cycle time after adding logic.

Retrieving system diagnostics and converting their units to the framework interface depend on the platform. The method used by this example and particulars of resetting the maximum are given in 11.1.

These diagnostics concern a particular task, not the total execution time of the entire PLC. No minimum time is tracked. Verify the meaning and units of the system field on the target runtime.

### 4.6. Collecting equipment states and statistics

The purpose of each counter, internal and packed bits, and rules for reading summaries are collected in the [separate PLC statistics description](plc_statistics_en.md).

General flags follow an “at least one” principle. For example, each blocked actuator adds one to `CNTBLCK`. If the value is above zero after all equipment has executed, at least one blocking condition exists at PLC level. Alarms, forcing, and manual modes are collected similarly.

Clearing before the next collection ensures that the summary reflects the current state. Once an actuator is unblocked, it no longer increments the counter; the general count automatically decreases after the next complete pass. There is no need to track each released blocking condition separately and subtract it from the previous total.

Alarm-presence flags in `ALM1_PERM` are produced from `CNTALM > 0`, `CNTWRN > 0`, `CNTBAD > 0`. Blocking, forcing, and manual-mode flags in `STA_PERM` come from `CNTBLCK > 0`, `CNTFRC > 0`, `CNTMAN > 0`.

The current `EQ_TO_PLCSTAT` does not accumulate every possible PLC status. For `ALDIS`, `SMLALL`, and signaling requests, account for other write locations in the program.

**Agreed variable-enablement contract:** the general flag is named `PLC.STA.DSBL` instead of `ALDIS`. It means that at least one real LVL1 variable is disconnected from equipment process logic (`ENBL = FALSE`) so that its value or quality does not cause dependent alarms and blocking conditions. It does not indicate that an individual alarm is disabled. Basic LVL1 processing continues; a dummy signal does not produce DSBL.

An equipment handler produces `EQCFG.C.STA.DSBL` from its real signals. The general aggregation handler ORs these flags into `PLC.STA.DSBL`. At the start of the next pass, PLCFN copies the summary to `STA_PERM.3` (and then to `PLC_HMI.STA.3`) and clears `PLC.STA.DSBL` for new collection. This decision introduces no separate counter and shifts no other bits.

This is a newly agreed rule. The declarations and code of the earlier Machine Expert example below still contain `ALDIS`, and the verified `EQ_TO_PLCSTAT` does not collect DSBL. They require explicit adaptation rather than being considered a ready implementation of the new contract. The existing separate field `VAR_STA.DISAL` is neither removed nor renamed by this decision.

### 4.7. Producing and retaining *_PERM snapshots

At the start of aggregate processing, packed `STA_PERM`, `ALM1_PERM`, and bits 0 and 1 of `ALM2_PERM` are produced. Counters are copied to `CNT*_PERM` before being cleared. These fields retain the completed-pass result after the working accumulators have been cleared.

For example, after collecting three blocked actuators, `CNTBLCK` equals 3. The next `PLCFN` call writes 3 to `CNTBLCK_PERM` and `PLCHMI.CNTBLCK`, sets the general blocking bit, and resets the working `CNTBLCK`. Throughout the new pass, HMI sees the completed result while equipment accumulates statistics again.

`STA_PERM` is not a bit-for-bit copy of `PLC_STA`: some flags are computed from counters, while others are copied or reset. Bit mappings are given in section 5.

### 4.8. Exchange with PLC_HMI

`PLCHMI.STA := PLC.STA_PERM`, `PLCHMI.ALM := PLC.ALM1_PERM`. The six counters are transferred before the accumulators are cleared. The current `PLC_HMI` receives no copies of `ALM2_PERM`, time fields, or diagnostics.

Copying individual fields is not a transaction for an asynchronous external reader. A strictly consistent external snapshot requires an additional publication mechanism.

### 4.9. Receiving and distributing broadcast commands

At the end of each call:

```pascal
PLC.CMDHMI := PLCHMI.CMD;
PLCHMI.CMD := 0;
```

Subsequent handlers in the same cycle see `CMDHMI`. If no new command arrives, the next call replaces it with zero. This interface uses no separate command-delivery acknowledgment bit.

Clearing `PLCHMI.CMD` after copying prevents the same write from being accepted again on every cycle. As a result, if no new command arrives, zero is copied to `CMDHMI` on the next call, and equipment handlers do not execute the previous command again.

### 4.10. Audible signaling flags and requests

`NWALM` latches a request in `BELLALM`; `NWBAD` latches one in `BELLBAD`. Both requests reset when `CMDHMI = 16#0001` or `16#7007`. Signaling is processed before the new HMI command is accepted, so the command from the previous pass is checked here.

`BELLALM` and `BELLBAD` are copied to `ALM2_PERM.0` and `.1` before being updated in the current call. This adds one cycle between a change to a latched request and its appearance in that snapshot.

`BELLMAN`, `BELLPROCSTRT`, `BELLON` are transferred through `ALM1_PERM`. External code after `PLCFN` controls the physical siren; the block itself does not write a hardware output.

### 4.11. Resetting accumulators before the next cycle

All six `CNT*`, `STA.ALDIS`, `STA.SMLALL`, flags of new and unacknowledged alarms, `EMCYSTP`, `PLCERR`, `CONHIERR`, `BELLMAN`, `BELLPROCSTRT`, `BELLON` are cleared.

Do not generalize this as “all bits are reset”: `BELLALM` and `BELLBAD` persist until their defined reset conditions; `NWBLCK` is not processed. `SCN1` is updated separately.

## 5. Structure descriptions

The contents of the verified export are listed below. Memory layout, alignment, and addresses are not defined by table order and depend on the platform.

### 5.1. PLC_CFG

Table 4. 5.1. PLC_CFG

| Field | Type | Purpose and lifecycle |
| --- | --- | --- |
| `STA` | `PLC_STA` | Internal service flags; see 5.2 |
| `CMDPRG` | `UINT` | Program-command field; not processed in the `PLCFN` body |
| `CMDHMI` | `UINT`, initially 0 | Command for handlers in the current pass; overwritten at the end of `PLCFN` |
| `PRM1`, `PRM2` | `UINT` | Parameter fields; not processed in the `PLCFN` body |
| `PLS` | `PLS` | Timing signals; see 5.4 |
| `ALM1` | `PLC_ALM1` | Accumulated and latched flags; see 5.3 |
| `ALM2` | `INT` | Not processed in the `PLCFN` body |
| `TQ`, `TQM` | `UDINT` | Seconds since startup and accumulated minutes; see 4.3 |
| `NOW` | `ARRAY[0..3] OF UINT` | BCD calendar time; updated by `PLCFN` |
| `CNTALM`, `CNTWRN`, `CNTBAD` | `UINT` | Counts of equipment with active alarm groups; cleared on every call |
| `CNTFRC`, `CNTMAN`, `CNTBLCK` | `UINT` | Counts of forced, manual, and blocked equipment; cleared on every call |
| `TSK_LTIME`, `TSK_MAXTIME` | `UINT` | Current and maximum task-cycle time in ms |
| `STA_PERM` | `DWORD` | Packed state snapshot |
| `ALM1_PERM`, `ALM2_PERM` | `WORD` | Packed alarm and signaling snapshots |
| `CNTALM_PERM`, `CNTWRN_PERM`, `CNTBAD_PERM` | `UINT` | Snapshots of the corresponding counters before clearing |
| `CNTFRC_PERM`, `CNTMAN_PERM`, `CNTBLCK_PERM` | `UINT` | Snapshots of the corresponding counters before clearing |
| `NOWns` | `UDINT` | Additional time field with a conversion peculiarity; see 4.4 |
| `TQMS` | `UDINT` | Millisecond time base; update method and step depend on the implementation. In this example, it is updated by task `T5MS` |

### 5.2. PLC_STA

Table 5. 5.2. PLC_STA

| Field | Type | Behavior |
| --- | --- | --- |
| `DSBL` | `BOOL` | At least one real LVL1 variable is disconnected from equipment logic; OR of equipment summaries, published and cleared in PLCFN. Replaces the old ALDIS in the agreed contract |
| `SMLALL` | `BOOL` | General simulation flag; `PLCFN` copies and clears it. The calling code defines how it is maintained and used |
| `SCN1` | `BOOL` | Produced on the instance's first call |

Mapping of the defined bits in `STA_PERM` / `PLC_HMI.STA`:

Table 6. 5.2. PLC_STA

| Bits | Value |
| --- | --- |
| 0, 1, 6, 10–14 | Forced to `FALSE`; in particular, `SCN1` is not transferred to bit 12 |
| 2 | `CNTBLCK > 0` |
| 3 | `STA.DSBL` under the agreed contract; the old example code still uses `STA.ALDIS` |
| 7 | `CNTFRC > 0` |
| 8 | `STA.SMLALL` |
| 9 | `CNTMAN > 0` |
| 15 | `FALSE`, reserved |
| 4, 5, 16–31 | Not assigned by the current `PLCFN` |

### 5.3. PLC_ALM1

All fields have type `BOOL` and initial value `FALSE`.

Table 7. 5.3. PLC_ALM1

| Fields | Purpose |
| --- | --- |
| `NWALM`, `NWWRN`, `NWBAD` | A new active alarm group has appeared; set by aggregation, cleared by `PLCFN` |
| `ALMNACK`, `WRNNACK`, `BADNACK` | Unacknowledged-alarm flags; copied and cleared |
| `NWBLCK` | Declared new-blocking flag; not processed in `PLCFN` |
| `EMCYSTP` | General emergency-stop flag; copied and cleared |
| `PLCERR`, `CONHIERR` | PLC and higher-level communication error flags; copied and cleared |
| `BELLMAN`, `BELLPROCSTRT` | Manual-start and procedure-start signaling requests; copied and cleared |
| `BELLON` | Audible signaling active flag; copied and cleared |
| `BELLALM`, `BELLBAD` | Latched alarm and bad-quality signaling requests |

Mapping of `ALM1_PERM` / `PLC_HMI.ALM`:

Table 8. 5.3. PLC_ALM1

| Bit | Source |
| --- | --- |
| 0 | `CNTALM > 0` |
| 1, 2 | `NWALM`, `ALMNACK` |
| 3 | `CNTWRN > 0` |
| 4, 5 | `NWWRN`, `WRNNACK` |
| 6 | `CNTBAD > 0` |
| 7, 8 | `NWBAD`, `BADNACK` |
| 9 | `EMCYSTP` |
| 10, 11, 12 | `BELLMAN`, `BELLPROCSTRT`, `BELLON` |
| 13 | `FALSE` |
| 14, 15 | `PLCERR`, `CONHIERR` |

`ALM2_PERM.0` corresponds to `BELLALM`, and `.1` to `BELLBAD`; this block does not define the remaining bits.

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
| `NEWMIN`, `NEWSHIFT` | Fields for optional external minute-start and production-shift handlers; under the contract, PLCFN does not generate, initialize, or reset them |
| `b10`, `b11` | Reserved; not generated by the current algorithm |

For HMI and user programs, use only signals whose generation is provided by the implementation. Merely declaring a field does not ensure that it is updated.

### 5.5. PLC_HMI

Table 10. 5.5. PLC_HMI

| Field | Type | Direction |
| --- | --- | --- |
| `STA` | `DWORD` | PLC → HMI, from `STA_PERM` |
| `ALM` | `WORD` | PLC → HMI, from `ALM1_PERM` |
| `CMD` | `UINT` | HMI → PLC, copied and cleared by `PLCFN` |
| `CNTALM`, `CNTWRN`, `CNTBAD` | `UINT` | PLC → HMI, alarm-group statistics |
| `CNTFRC`, `CNTMAN`, `CNTBLCK` | `UINT` | PLC → HMI, mode and blocking statistics |

## 6. Commands

### 6.1. List of supported commands

**List maintenance rule:** every agreed PLCFN command code must be added to this list. State its code, purpose, and the division of processing between PLCFN and broadcast-command consumers. Agreement on a new code or a change to its meaning must be accompanied by an update to the list and the corresponding skill description. Identify implementation and verification separately: an agreed code must not automatically be called implemented or tested. A mention only in chat, a code example, or an individual equipment description does not replace an entry here.

Table 11. 6.1. List of supported commands

| Code | Confirmed processing |
| --- | --- |
| `16#0000` | No command |
| `16#0001` | Resets `BELLALM` and `BELLBAD` in `PLCFN` |
| `16#7007` | Resets `BELLALM` and `BELLBAD` in `PLCFN`; also performs broadcast unblocking in the verified LVL2 handlers |

This is confirmed behavior, not a complete project command catalog. Other nonzero codes are also copied to `CMDHMI`; consumers determine their support. The old PACFramework v1 command catalog is not automatically inherited.

### 6.2. Command lifecycle

1. HMI writes a code to `PLC_HMI.CMD`.
2. At the end of the next `PLCFN` call, it is copied to `PLC_CFG.CMDHMI`, and the input field is cleared.
3. Equipment after `PLCFN` processes the command for that pass.
4. On the next `PLCFN` call, its internal signaling logic sees the previous `CMDHMI`; at the end, it is replaced by the next command or zero.

The command is cleared to prevent repeated execution in later cycles. After copying it to `CMDHMI`, `PLC_HMI.CMD` is reset; if no new write occurs, `CMDHMI` also resets on the next call. This is not confirmation of successful execution by every object. The input field holds only one command, so several writers or several writes between calls may overwrite it.

If an external client needs execution confirmation, after writing the command it must check the expected state response of the relevant object. For example, after a mode-change command, check that the required mode appears; after unblocking, check that blocking is released under conditions permitting it. For a broadcast command, check every required recipient: the general PLC summary does not always reveal each recipient's result.

If the expected response does not occur within the allotted time, the client may resend the command, accounting for execution conditions, allowable response time, and retry limits. An unchanged state may indicate not only a lost command but also inhibited execution or an unavailable object or communication channel. Commands with explicit final states, such as “enable mode” or “disable mode,” are preferable for retries. Repeating a “toggle” command may undo the first execution's result, so without a separate duplicate-detection mechanism it cannot be automatically retried as guaranteed safe.

Response monitoring and retries improve interaction reliability, but the current interface does not guarantee exactly-once execution. If that guarantee is required, a separate command protocol with request identification and result acknowledgment is needed.

### 6.3. Division of processing between PLCFN and equipment

A broadcast command targets several objects at once. For example, an operator can request general unblocking without addressing every actuator in turn. `PLCFN` accepts the code, and each equipment handler checks it and performs the corresponding action in its own context.

General unblocking must not by itself start an actuator or change `MAN/AUTO`. An object that does not support the command does not execute it. Describe custom broadcast commands in one place together with their consumers.

## 7. Usage examples

The fragments explain integration; they are not a separately verified importable library. Names `INPUTS1`, `EQ_PLC1`, `OUTPUTS1`, `EQCFG`, `HMI` illustrate application organization in Machine Expert; the user project must provide their declarations and implementations.

### 7.1. Minimal program cycle

```pascal
SYS.PLCFN(PLC := SYS.PLCCFG, PLCHMI := HMI.PLC1);
INPUTS1();
EQ_PLC1();
OUTPUTS1();
```

This is an abbreviated call-order outline. Process procedures, routes, exchange, and signaling are added at project-defined positions.

Extensions to the cycle and placement rules for these parts are given in the [general program-structure description](../general/program_structure_EN.md).

### 7.2. Collecting equipment statistics

An example of connecting equipment to general statistics is given in the [EQ_TO_PLCSTAT description](eq_to_plcstat_en.md).

### 7.3. Sending a command from HMI

```pascal
(* Еквівалент одиничного запису зовнішнього клієнта *)
HMI.PLC1.CMD := 16#7007;
```

Do not perform this write unconditionally on every cycle, or the command will repeat. Check the unblocking response in the corresponding objects, not merely by observing that `CMD` was cleared.

### 7.4. Using timing signals

After `PLCFN`, in the same cycle:

```pascal
IF SYS.PLCCFG.PLS.P1S THEN
    TEST_SECONDS := TEST_SECONDS + 1;
END_IF
```

`TEST_SECONDS` is a separately declared example counter. The fragment shows use of a periodic pulse in the same task. To measure arbitrary durations, use the millisecond-time difference with overflow accounted for, rather than counting program passes or assuming their period; see 4.3.

### 7.5. Interaction with an external siren handler

After `PLCFN`, the external handler reads `ALM1_PERM.10` for manual start, `.11` for procedure start, `.12` for active signaling, and `ALM2_PERM.0/.1` for latched alarm/bad-quality requests. It determines beep priorities, duration, and repetition and sends a command to the siren object.

In the project, this logic is located in the calling programs. Beep parameters and the particular output object are not universal `PLCFN` parameters.

### 7.6. Machine Expert implementation example

The type declarations and code example below are based on the examined PLCopen XML export. The unused command-acknowledgment bit has been removed from the example interface; bit 15 of `STA_PERM` is cleared as reserved. Other algorithm particulars are given in section 11.1. The example does not define a requirement to use these particular libraries on other PLCs.

Create each type as a separate DUT. For POUs, declarations and bodies are provided separately: place them in the corresponding areas of the Machine Expert editor. These fragments do not replace configuration of the target application's libraries, tasks, and memory.

#### 7.6.1. Type declarations

**PLC_STA**

```pascal
TYPE PLC_STA :
STRUCT
	// не актуально BLK: BOOL; // =1 – є хоча б один заблокований ВМ
	ALDIS: BOOL; // є хоча б одна відключена тривога
	// не актуально FRC: BOOL; // =1 - йде опитування по мережі (MODBUS або аналогічній) засобів віддаленого вводу/виводу
	SMLALL: BOOL; // ознака загальної імітації; джерело задається програмою користувача
	// не актуально DISP: BOOL; // =1 – хоча б один елемент в режимі ручного управління
	SCN1: BOOL; // перший виклик після ініціалізації екземпляра
END_STRUCT
END_TYPE
```

**PLC_ALM1**

```pascal
TYPE PLC_ALM1 :
STRUCT
	NWALM        : BOOL := FALSE; // нова активація групи AL1
	ALMNACK      : BOOL := FALSE; // є неквітовані аварії
	NWWRN        : BOOL := FALSE; // нова активація групи AL2
	WRNNACK      : BOOL := FALSE; // є неквітовані попередження
	NWBAD        : BOOL := FALSE; // нова активація групи AL3
	BADNACK      : BOOL := FALSE; // є неквітовані тривоги недостовірності
	NWBLCK       : BOOL := FALSE; // поле нового блокування; у наведеному алгоритмі не обробляється
	EMCYSTP      : BOOL := FALSE; // загальна ознака аварійного зупину
	PLCERR       : BOOL := FALSE; // загальна помилка PLC; джерело діагностики задається проєктом
	CONHIERR     : BOOL := FALSE; // помилка зв'язку з верхнім рівнем
	BELLMAN      : BOOL := FALSE; // запит гудка перед ручним пуском
	BELLPROCSTRT : BOOL := FALSE; // запит гудка перед запуском процедури
	BELLON       : BOOL := FALSE; // ознака активної звукової сигналізації від її обробника
	BELLALM      : BOOL := FALSE; // запам’ятований запит сигналізації нової AL1
	BELLBAD      : BOOL := FALSE; // запам’ятований запит сигналізації нової AL3

END_STRUCT
END_TYPE
```

**PLS**

```pascal
TYPE PLS :
STRUCT
	P100MS: BOOL; // 100 мс
	P200MS: BOOL; // 200 мс
	P500MS: BOOL; // 500 мс
	P1S: BOOL; // 1 с
	P2S: BOOL; // 2 с
	P5S: BOOL; // 5 с
	P10S: BOOL; // 10 с
	P60S: BOOL; // 1 хв
	M1S: BOOL; // меандр з періодом 1 с (0.5 с + 0.5 с)
	M2S: BOOL; // меандр з періодом 2 с (1 с + 1 с)
	b10: BOOL; // резерв; не формується
	b11: BOOL; // резерв; не формується
	NEWMIN: BOOL; // для опціонального зовнішнього обробника; PLCFN не змінює
	NEWHR: BOOL; // імпульс у першій хвилині години; див. 11.1
	NEWDAY: BOOL; // імпульс у першій хвилині доби; див. 11.1
	NEWSHIFT: BOOL; // для опціонального зовнішнього обробника змін; PLCFN не змінює
END_STRUCT
END_TYPE
```

**PLC_CFG**

```pascal
TYPE PLC_CFG :
STRUCT
	STA: PLC_STA;
	CMDPRG: UINT; // поле програмних команд; у наведеному PLCFN не обробляється
	CMDHMI: UINT :=0; // широкомовна команда поточного проходу
	PRM1: UINT; // поле параметрів; у наведеному PLCFN не обробляється
	PRM2: UINT; // поле параметрів; у наведеному PLCFN не обробляється
	PLS: PLS;
	ALM1: PLC_ALM1;
	ALM2: INT; // у наведеному PLCFN не обробляється
	TQ: UDINT; // секунди роботи від старту; обнуляється першим сканом
	TQM: UDINT; // накопичувані хвилини роботи; збереження налаштовується окремо
	NOW: ARRAY[0..3] OF UINT; // календарний час BCD: секунди, hhmm, mmdd, yyyy
	CNTALM: UINT; // кількість обладнання з активною групою AL1
	CNTWRN: UINT; // кількість обладнання з активною групою AL2
	CNTBAD: UINT; // кількість обладнання з активною групою AL3
	CNTFRC: UINT; // кількість обладнання з ознакою форсування
	CNTMAN: UINT; // кількість обладнання в ручному режимі
	CNTBLCK: UINT; // кількість заблокованого обладнання

	TSK_LTIME: UINT; // поточний показник часу циклу задачі, мс
	TSK_MAXTIME: UINT; // максимум часу циклу, мс; умови скидання див. 11.1
	STA_PERM: DWORD; // упакований підсумок станів завершеного проходу
	ALM1_PERM: WORD; // упакований підсумок тривог і запитів сигналізації
	ALM2_PERM: WORD; // біти 0 і 1 — знімки BELLALM та BELLBAD
	CNTALM_PERM: UINT := 0; // знімок CNTALM перед очищенням
	CNTWRN_PERM: UINT := 0; // знімок CNTWRN перед очищенням
	CNTBAD_PERM: UINT := 0; // знімок CNTBAD перед очищенням
	CNTFRC_PERM: UINT := 0; // знімок CNTFRC перед очищенням
	CNTMAN_PERM: UINT := 0; // знімок CNTMAN перед очищенням
	CNTBLCK_PERM: UINT; // знімок CNTBLCK перед очищенням
	NOWns: UDINT; // дробова частина календарного часу; особливість обчислення див. 11.1
	TQMS: UDINT; // часова основа в мс; циклічне переповнення UDINT
END_STRUCT
END_TYPE
```

**PLC_HMI**

```pascal
TYPE PLC_HMI :
STRUCT
	STA: DWORD; // упакований стан із STA_PERM
	ALM: WORD; // упаковані тривоги з ALM1_PERM
	CMD: UINT; // команда клієнта; очищається після перенесення в CMDHMI
	CNTALM: UINT; // кількість обладнання з активною групою AL1
	CNTWRN: UINT; // кількість обладнання з активною групою AL2
	CNTBAD: UINT; // кількість обладнання з активною групою AL3
	CNTFRC: UINT; // кількість обладнання з ознакою форсування
	CNTMAN: UINT; // кількість обладнання в ручному режимі
	CNTBLCK: UINT; // кількість заблокованого обладнання
END_STRUCT
END_TYPE
```

Example comments have been clarified according to field purposes. In particular, `PLC_CFG.NOW` contains calendar time, not production-shift parameters.

#### 7.6.2. PLCFN function block

Declarations:

```pascal
FUNCTION_BLOCK PLCFN
VAR_IN_OUT
	PLC: PLC_CFG; // дані контексту виконання
	PLCHMI: PLC_HMI; // зовнішній інтерфейс стану та команд
END_VAR
VAR_STAT
	TMBITS_PREV: INT; // попереднє значення таймерних меандрів
	MEM_RT: LREAL; // оголошено, але в наведеному тілі не використовується
	Clock_10Hz: BOOL;
	Clock_5Hz: BOOL;
	Clock_2Hz: BOOL;
	Clock_1Hz: BOOL;
	Clock_0_5Hz: BOOL;
	BLINK_10Hz: BLINK;
	BLINK_5Hz: BLINK;
	BLINK_2Hz: BLINK;
	BLINK_1Hz: BLINK;
	BLINK_0_5Hz: BLINK;
	iecResult: RTS_IEC_RESULT; // код результату системного виклику
	pIecInfo: POINTER TO CmpIecTask.Task_Info2; // інформація про задачу поточного виклику
	LocalTime_ofset: INT := 2; // фіксований зсув від UTC у годинах; без автоматичного літнього часу
	FirstScan: BOOL:=FALSE; // ознака першого виклику екземпляра
	NextScan: BOOL:=FALSE; // пам’ять про виконану початкову ініціалізацію
END_VAR
VAR_TEMP
	TMBITS_CUR: INT; // поточні рівні часових сигналів для виявлення фронтів
	i: INT; // оголошено, але в наведеному тілі не використовується
END_VAR
VAR
	RTC: RTC; // оголошено, але в наведеному тілі не використовується
	NOW: SYSTIMEDATE; // проміжна структура календарної дати й часу
	NOWRTC: RTS_IEC_RESULT; // код результату читання RTC
	NOWSEC: DWORD; // оголошено, але в наведеному тілі не використовується
	tmp: INT:=0; // оголошено, але в наведеному тілі не використовується
END_VAR
```

Body:

```pascal
(*--------------------------------- Визначення біту першого скану*)

	IF NOT FirstScan AND NOT NextScan THEN
		FirstScan := TRUE;
		NextScan:=TRUE;
	ELSE
		FirstScan := FALSE;
	END_IF



	PLC.STA.SCN1 := FirstScan;
	IF PLC.STA.SCN1 THEN (*при першому скані*)
	    PLC.TQ := 0;
	    TMBITS_CUR := 0;
	    TMBITS_PREV := 0;
		PLC.TQMS := 0;
		PLC.ALM1.BELLON := FALSE;
		PLC.ALM1.BELLALM := FALSE;
		PLC.ALM1.BELLBAD := FALSE;
	END_IF;
	PLC.STA_PERM.0 := FALSE;
	PLC.STA_PERM.1 := FALSE;
	PLC.STA_PERM.2 := PLC.CNTBLCK > 0; // BLK;
	PLC.STA_PERM.3 := PLC.STA.ALDIS;
	PLC.STA_PERM.6 := FALSE;
	PLC.STA_PERM.7 := PLC.CNTFRC > 0; //FRC;
	PLC.STA_PERM.8 := PLC.STA.SMLALL;
	PLC.STA_PERM.9 := PLC.CNTMAN > 0; //PLC.STA.DISP;
	PLC.STA_PERM.10 := FALSE;
	PLC.STA_PERM.11 := FALSE;
	PLC.STA_PERM.12 := FALSE;
	PLC.STA_PERM.13 := FALSE;
	PLC.STA_PERM.14 := FALSE;
	PLC.STA_PERM.15 := FALSE; // резерв

	PLC.ALM1_PERM.0 := plc.CNTALM > 0; // ALM;
	PLC.ALM1_PERM.1 := PLC.ALM1.NWALM;
	PLC.ALM1_PERM.2 := PLC.ALM1.ALMNACK;
	PLC.ALM1_PERM.3 := plc.CNTWRN > 0; //WRN;
	PLC.ALM1_PERM.4 := PLC.ALM1.NWWRN;
	PLC.ALM1_PERM.5 := PLC.ALM1.WRNNACK;
	PLC.ALM1_PERM.6 := plc.CNTBAD > 0; //BAD;
	PLC.ALM1_PERM.7 := PLC.ALM1.NWBAD;
	PLC.ALM1_PERM.8 := PLC.ALM1.BADNACK;
	PLC.ALM1_PERM.9 := PLC.ALM1.EMCYSTP;
	PLC.ALM1_PERM.10 := PLC.ALM1.BELLMAN;
	PLC.ALM1_PERM.11 := PLC.ALM1.BELLPROCSTRT;
	PLC.ALM1_PERM.12 := PLC.ALM1.BELLON;
	PLC.ALM1_PERM.13 := FALSE;
	PLC.ALM1_PERM.14 := PLC.ALM1.PLCERR;
	PLC.ALM1_PERM.15 := PLC.ALM1.CONHIERR;

	PLC.ALM2_PERM.0 := PLC.ALM1.BELLALM;
	PLC.ALM2_PERM.1 := PLC.ALM1.BELLBAD;

	PLCHMI.STA := PLC.STA_PERM;
	PLCHMI.ALM := PLC.ALM1_PERM;


	(*--------------------------------- таймерні біти та лічильники*)
	BLINK_10Hz(enable:=TRUE, timelow:=T#50MS, timehigh:=T#50MS, out=>Clock_10Hz);
	BLINK_5Hz(enable:=TRUE, timelow:=T#100MS, timehigh:=T#100MS, out=>Clock_5Hz);
	BLINK_2Hz(enable:=TRUE, timelow:=T#250MS, timehigh:=T#250MS, out=>Clock_2Hz);
	BLINK_1Hz(enable:=TRUE, timelow:=T#500MS, timehigh:=T#500MS, out=>Clock_1Hz);
	BLINK_0_5Hz(enable:=TRUE, timelow:=T#1000MS, timehigh:=T#1000MS, out=>Clock_0_5Hz);

	(*плинні значення*)
	TMBITS_CUR.0 := Clock_10Hz;         // 100MS
	TMBITS_CUR.1 := Clock_5Hz;        // 200MS
	TMBITS_CUR.2 := Clock_2Hz;        // 500MS
	TMBITS_CUR.3 := Clock_1Hz;      // 1S
	TMBITS_CUR.7 := PLC.NOW[0] > 16#29; //min

	(*відловлювання імпульсів необхідних часових періодів*)
	PLC.PLS.P100MS := TMBITS_CUR.0 AND NOT TMBITS_PREV.0; (*100 мс *)
	PLC.PLS.P200MS := TMBITS_CUR.1 AND NOT TMBITS_PREV.1; (*200 мс*)
	PLC.PLS.P500MS := TMBITS_CUR.2 AND NOT TMBITS_PREV.2; (*500 мс*)
	PLC.PLS.P1S := TMBITS_CUR.3 AND NOT TMBITS_PREV.3; (*1 с*)
	PLC.PLS.P60S := TMBITS_CUR.7 AND NOT TMBITS_PREV.7; (*1 хв*)
	(*підрахунок кількості секунд і хвилин*)
	IF PLC.PLS.P1S THEN
	    PLC.TQ := PLC.TQ + 1;
	END_IF;  (*загальний час з початку 1-го циклу контролера (в секундах)*)
	IF PLC.TQ > 16#7FFF_FFFF THEN
	    PLC.TQ := 16#7FFF_FFFF;
	END_IF;
	IF PLC.PLS.P60S AND NOT PLC.STA.SCN1 THEN
	    PLC.TQM := PLC.TQM + 1;
	END_IF; (*загальний час роботи ПЛК з моменту пуску (в хвилинах)*)
	IF PLC.TQM > 16#7FFF_FFFF THEN
	    PLC.TQM := 16#7FFF_FFFF;
	END_IF;

	(*розрахунок інших часових періодів*)
	PLC.PLS.P2S := (PLC.TQ MOD 2) = 0 AND PLC.PLS.P1S;(*2 с*)
	PLC.PLS.P5S := (PLC.TQ MOD 5) = 0 AND PLC.PLS.P1S;(*5 с*)
	PLC.PLS.P10S := (PLC.TQ MOD 10) = 0 AND PLC.PLS.P1S;(*10 с*)

	(* меандри *)
	PLC.PLS.M1S := Clock_1Hz;  (*меандр з періодом 1 с (0.5 с + 0.5 с)*)
	PLC.PLS.M2S := Clock_0_5Hz;(*меандр з періодом 2 с (1 с + 1 с) *)

	(* астрономічний час *)
	SysTimeRtcConvertUtcToDate(dwTimestampUtc:= SysTimeRtcGet (NOWRTC)+LocalTime_ofset*3600, pDate:=NOW );
	//NOWSEC:= SysTimeRtcGet (NOWRTC);
	PLC.NOW[0] := INT_TO_BCD(NOW.wSECOND); //NOW[0] seconds,-- (16ss,--)
	PLC.NOW[1] := SHL(INT_TO_BCD(NOW.wHOUR), 8) OR INT_TO_BCD(NOW.wMINUTE);//16hhmm
	PLC.NOW[2] := SHL(INT_TO_BCD(NOW.wMONTH), 8) OR INT_TO_BCD(NOW.wDAY);  //16mmdd
	PLC.NOW[3] := SHL(INT_TO_BCD(NOW.wYEAR / 100), 8) OR INT_TO_BCD(NOW.wYEAR MOD 100);; //16yyyy
	PLC.NOWns := INT_TO_BCD(UINT_TO_INT(now.wMilliseconds))*1000000;
	(* початок години *)
	PLC.PLS.NEWHR := (PLC.NOW[1] AND 16#00FF) = 0 (*хвилини*)AND PLC.PLS.P60S (*один раз за хвилину*);

	(* початок доби*)
	PLC.PLS.NEWDAY := PLC.NOW[1] = 0 (*години_хвилини*)AND PLC.PLS.P60S (*один раз за хвилину*);

	TMBITS_PREV := TMBITS_CUR;(*збереження попередніх значень*)

	(*цикли*)
	pIecInfo := IecTaskGetInfo3(hIecTask := IecTaskGetCurrent(pResult := ADR(iecResult)), pResult := ADR(iecResult));
	PLC.TSK_LTIME := DWORD_TO_UINT(pIecInfo^.dwCycleTime / 1000);


	IF NOT FirstScan THEN
	    //обмеження
	    IF PLC.TSK_MAXTIME > 3000 THEN
	        PLC.TSK_MAXTIME := 0;
	    END_IF;
	    IF PLC.TSK_MAXTIME < PLC.TSK_LTIME THEN
	        PLC.TSK_MAXTIME := PLC.TSK_LTIME;
	    END_IF;
	ELSE
	    PLC.TSK_MAXTIME := 0;
	END_IF;

	(* активація сигналізації по тривогам *)
	IF PLC.ALM1.NWALM THEN
		PLC.ALM1.BELLALM := TRUE;
	END_IF
	IF PLC.ALM1.NWBAD THEN
		PLC.ALM1.BELLBAD := TRUE;
	END_IF
	IF PLC.CMDHMI = 16#0001 OR PLC.CMDHMI = 16#7007 THEN
		PLC.ALM1.BELLALM := FALSE;
		PLC.ALM1.BELLBAD := FALSE;
	END_IF

	(*запамятовування лічильників*)
	PLC.CNTALM_PERM := PLC.CNTALM;
	PLC.CNTWRN_PERM := PLC.CNTWRN;
	PLC.CNTBAD_PERM := PLC.CNTBAD;
	PLC.CNTFRC_PERM := PLC.CNTFRC;
	PLC.CNTMAN_PERM := PLC.CNTMAN;
	PLC.CNTBLCK_PERM := PLC.CNTBLCK;

	PLCHMI.CNTALM :=  PLC.CNTALM;
	PLCHMI.CNTWRN :=  PLC.CNTWRN;
	PLCHMI.CNTBAD :=  PLC.CNTBAD;
	PLCHMI.CNTFRC :=  PLC.CNTFRC;
	PLCHMI.CNTMAN :=  PLC.CNTMAN;
	PLCHMI.CNTBLCK :=  PLC.CNTBLCK;

	(*скидання статусів і тривог*)
	PLC.STA.ALDIS := FALSE;
	PLC.STA.SMLALL := FALSE;

	PLC.ALM1.NWALM := FALSE;
	PLC.ALM1.ALMNACK := FALSE;
	PLC.ALM1.NWWRN := FALSE;
	PLC.ALM1.WRNNACK := FALSE;
	PLC.ALM1.NWBAD := FALSE;
	PLC.ALM1.BADNACK := FALSE;
	PLC.ALM1.EMCYSTP := FALSE;
	PLC.ALM1.PLCERR := FALSE;
	PLC.ALM1.CONHIERR := FALSE;
	PLC.ALM1.BELLMAN := FALSE;
	PLC.ALM1.BELLPROCSTRT := FALSE;
	PLC.ALM1.BELLON := FALSE;

	(*скидання лічильників*)
	PLC.CNTALM := 0;
	PLC.CNTWRN := 0;
	PLC.CNTBAD := 0;
	PLC.CNTFRC := 0;
	PLC.CNTMAN := 0;
	PLC.CNTBLCK := 0;

	// для обробки широкомовності
	PLC.CMDHMI := PLCHMI.CMD;
	PLCHMI.CMD := 0;
```

#### 7.6.3. Millisecond-time program

The program is called by task `T5MS` at a 5 ms interval. The fixed increment must match the configured period; its accuracy is checked using the [test procedure](../tests/plcfn_en.md).

Declarations:

```pascal
PROGRAM TQMS
VAR
END_VAR
```

Body:

```pascal
SYS.PLCCFG.TQMS := SYS.PLCCFG.TQMS + 5;
```

#### 7.6.4. Connecting to the application

The example creates separate global variable lists, `SYS` and `HMI`. If they already exist in the project, add only missing declarations.

```pascal
(* GVL SYS *)
VAR_GLOBAL
    PLCCFG: PLC_CFG;
    PLCFN: PLCFN;
END_VAR
```

```pascal
(* GVL HMI *)
VAR_GLOBAL
    PLC1: PLC_HMI;
END_VAR
```

Call `SYS.PLCFN(PLC := SYS.PLCCFG, PLCHMI := HMI.PLC1)` at the start of the main program. Equipment executes after it. Attach the `TQMS` program to a separate cyclic task, `T5MS`, with a 5 ms interval. If operating hours must accumulate across restarts, configure retention of `TQM`; an ordinary `VAR_GLOBAL` declaration does not provide it.

The example uses external environment types and functions: `BLINK`, `RTC`, `SYSTIMEDATE`, `RTS_IEC_RESULT`, `CmpIecTask.Task_Info2`, `IecTaskGetCurrent`, `IecTaskGetInfo3`, `SysTimeRtcGet`, `SysTimeRtcConvertUtcToDate`, and `INT_TO_BCD`. Provide them through the appropriate libraries of the installed Machine Expert version. After configuring dependencies, compile and then perform the checks in section 8.

The code does not correct the particulars of `NOWns`, `P60S`, incomplete packed-word assignment, or alarm latching. This matters for reproducing the described behavior; changes to these mechanisms must be accompanied by updates to the description and tests.

## 8. Testing

The verification plan, acceptance criteria, procedures, and `TS_PLCFN` example are given in the [separate PLCFN testing document](../tests/plcfn_en.md). Test organization rules are in the [tests directory](../tests/README_EN.md).

## 9. Possible extensions

### 9.1. Separate contexts for other tasks

One possible direction is separate instances of the same context data structure for other tasks. Each task's objects receive their own first-pass flags, single-cycle pulses, diagnostics, and required commands and accumulators.

The code servicing these structures may differ. The main task may retain the full `PLCFN` with controller-wide responsibilities, while another implements only the services it needs. Several instances of the same `PLCFN` type are one possible implementation, subject to appropriate adaptation. A shared data format does not oblige every task to read the RTC, service the general HMI, or control signaling. A separate `TASKFN` type is not mandatory either.

Adaptation is required: equipment and aggregation must receive their task's context instead of a hard-coded `SYS.PLCCFG`; each equipment instance has one owner task. The general clock must not be reset by each local instance's first call. Sharing a `PLC_CFG` among several instances does not provide isolation.

### 9.2. General PLC-state aggregator

A separate coordinator collects completed, consistent task snapshots, sums counters, and combines statuses. It does not clear local accumulators and is not simply another call to the current `PLCFN`. Define a publication method and freshness indication for each snapshot; a stopped task must not silently leave old statistics presented as current.

The general clock and physical siren have defined owners. Local single-cycle pulses cannot be transferred between tasks as guaranteed events.

### 9.3. Delivering commands and events between tasks

New-alarm events must be held until accepted or transferred through event counters/identifiers. General commands are delivered to every target task with acceptance tracking and protection against reprocessing the same delivery. The current `CMD` mailbox does not implement this.

### 9.4. Optional process areas AREA

`AREA` may be an additional object for collecting a process area's states, alarms, and statistics. Without areas, general PLC aggregation remains; with them, area summaries are added. The PLC's aggregation part can be viewed as a general area, but the PLC also has other service responsibilities.

This is useful when signaling and indication must be separated between process sections. For example, receiving and cleaning sections may have separate alarm summaries while being processed by one PLC. A section operator sees the state of their equipment, while the general PLC component shows the installation as a whole.

An area number can be assigned to equipment through masterdata. One possible interface is an `ARNO` parameter in the statistics-collection handler or a reference to the corresponding `AREA` structure. This is an extension proposal: the current `EQ_TO_PLCSTAT` has no such argument.

An area structure may contain general flags `ALM`, `WRN`, `BAD`, new-alarm flags, and counters `CNTALM`, `CNTWRN`, `CNTBAD`, `CNTFRC`, `CNTMAN`, `CNTBLCK`. Their purposes correspond to the identically named PLC summaries, but only equipment in that area contributes. Exact contents, types, and field layout must be defined during implementation; the old AREA table must not be treated as a current PFw2 format.

The first stage may be limited to statistics and indication. It requires equipment assignments through masterdata and changes to the aggregation handler, generator, and HMI, but no restructuring of actuator process algorithms. Area commands, acknowledgment, and sirens are a separate extension.

Preserve counter semantics explicitly. With nested or overlapping areas, the general summary must not count the same equipment twice.

### 9.5. Independence of areas and task contexts

A task determines the execution context; `AREA` determines process membership. One area may span several tasks; introducing `AREA` does not require a multitask model. An area containing equipment from several physical PLCs requires intercontroller exchange or higher-level aggregation.

## 10. Differences from PACFramework v1

Table 12. 10. Differences from PACFramework v1

| Aspect | PACFramework v1 | Verified PFw2 implementation |
| --- | --- | --- |
| Interface | Main `PLC_CFG`; HMI could be separated additionally | Explicit `PLC` and `PLCHMI` of types `PLC_CFG`, `PLC_HMI` |
| Identification | Fields `ID`, `CLSID` | Absent from `PLC_CFG` |
| Commands | `PLC.CMD` and a separate pass-acknowledgment bit | Copying `PLCHMI.CMD` to `PLC.CMDHMI` and clearing the input field |
| General flags | Included directly accumulated state and alarm-presence bits | Main presence flags are produced from counters `> 0` |
| Blocking | General bit | Added `CNTBLCK`, its snapshot, and an HMI field |
| Millisecond time | The old Machine Expert example increments it in `PLCFN` by `TSK_LTIME` | `TQMS` program in task `T5MS` |
| Audible signaling | General extension capability | Latching `BELLALM/BELLBAD`, start-beep flags, external siren logic |
| Production shifts | `SHIFTPARA`, `SHIFTNMB`, shift-start processing | Shift-configuration fields removed; `NEWSHIFT` remains in `PLS` without processing |
| Other fields | Channel counters, `STEP1`, `T_STEP1`, `MSG` | Absent from the current `PLC_CFG` |

The first scan, timing pulses, square waves, BCD time, cycle diagnostics, and the principle of saving results before clearing accumulators are retained. The `TASKFN`/`TASKS` and `AREA` models from the early description are not implemented behavior of the current block.

## 11. Sources and verification status of the description

### 11.1. Particulars of the current implementation

The notes below concern the specific algorithm. Account for them during testing and porting to another platform:

- In the Machine Expert example, calendar time is read through `SysTimeRtcGet` and converted through `SysTimeRtcConvertUtcToDate` after adding `LocalTime_ofset * 3600`. This is an implementation method, not an API requirement for other platforms. The fixed initial offset is 2 hours; this code performs no automatic daylight-saving-time adjustment.
- The example generates timing signals using five `BLINK` instances and edge detection. `P2S`, `P5S`, `P10S` come from `P1S` and divisibility of `TQ`. Another implementation may use another mechanism while preserving the required signal behavior.
- Task diagnostics are obtained through `IecTaskGetCurrent` and `IecTaskGetInfo3`, with `TSK_LTIME` calculated as `dwCycleTime / 1000` and converted to `UINT`. Verify the system metric's meaning and units for the target runtime.
- `P60S` is detected from the rising edge of `PLC.NOW[0] > 16#29`, approximately at the minute's 30th second. The value of `NOW` is read before its update in the current call. Therefore, `NEWHR` and `NEWDAY` are not exact-calendar-boundary pulses.
- `NOWns` is calculated as `INT_TO_BCD(milliseconds) * 1000000`. This is not an ordinary numeric conversion from milliseconds to nanoseconds; the implementation needs clarification before use.
- `TSK_MAXTIME` resets on the first scan and when its previous value exceeded 3000. It is therefore not an unconditional maximum over the entire operating time.
- Bits 4, 5, and 16–31 of `STA_PERM` and bits 2–15 of `ALM2_PERM` are not assigned by the `PLCFN` body. They cannot be used as flags defined by this block.
- `NEWMIN`, `NEWSHIFT`, reserved `PLS` fields, `NWBLCK`, and some other declared fields have no processing in `PLCFN`. Bit 15 of `STA_PERM` is reserved and cleared in the example; there is no separate command-acknowledgment bit.
- `BELLALM` and `BELLBAD` are copied to the snapshot before being updated, and a new HMI command is accepted after signaling is processed. These operations have the cycle delays described in 4.10 and 6.2.

### 11.2. Sources

The description was prepared through static inspection of a PLCopen XML export of the Machine Expert implementation. The inspection covered `PLCFN`, structures `PLC_CFG`, `PLC_HMI`, `PLC_STA`, `PLC_ALM1`, `PLS`, handler `EQ_TO_PLCSTAT`, program `TQMS`, task configuration, and calls from the main programs. The original application project is not included in this repository; the provided fragments do not form a complete executable application.

Sources for the first version:

- [Public PACFramework v1 technical report](https://www.preprints.org/manuscript/202507.1180/v1).
- [General PLCFN description and v1 testing methodology](https://github.com/pupenasan/PACFramework/blob/master/cm/2_plcfn.md).
- [Old Machine Expert / CODESYS example](https://github.com/pupenasan/PACFramework/blob/master/platforms/machinestruxure/PLC.md).

To verify correspondence with another project, compare its interfaces and algorithms with the described variant. Historical v1 documents explain the mechanisms' origins but do not define PFw2 behavior.

Verification was static: compilation, test execution, and checks on a physical PLC were not performed while preparing this document. The particulars of `P60S`, `NOWns`, incomplete packed-word assignment, unused fields, and signaling delays describe existing code rather than recommending that future implementations reproduce them.
