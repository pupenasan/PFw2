# EQ_TO_PLCSTAT: collecting equipment states for the PLC

[English](eq_to_plcstat_en.md) | [Українська](eq_to_plcstat_uk.md)

## Purpose and place in the framework

The [PLC statistics description](plc_statistics_en.md) explains counters and common bits. This document presents the handler that contributes one object to those totals.

`EQ_TO_PLCSTAT` counts each equipment source once in the owning area of its task. The same rule applies to the default `AREA[0]`.

Overall-state collection consists of two related parts:

- `EQ_TO_PLCSTAT` is called while processing each object and accumulates its contribution;
- `AREAFN` publishes local totals in `TASK_HMI.AREA[i]` and clears the six counters, `ACC.DSBL` and `ACC.EMCYSTP`.
- When an event occurs set its `ACC.NW*` bit. Otherwise perform no write. Conditional assignment of TRUE avoids restoring a cleared bit after preemption. Only `PLCFN` collects and clears `ACC.NW*`, then sets the corresponding `RCV.NW*` in every task for the same area. At scan start `TASKFN` captures events from its own `RCV` in `STA`. Repeats before clearing merge. Two consecutive TRUE scans in `STA` mean two events. Events are absent from `PLCHMI`. See [task exchange rules](plcfn_en.md#distributing-events-across-tasks).

The interface and code below illustrate the previous combined implementation.

`EQ_TO_PLCSTAT` receives the equipment's `MACHCORE` and previous alarm-group values. It increments the corresponding `SYS.PLCCFG.CNT*` counters and sets new-alarm flags when a group changes from `FALSE` to `TRUE`.

**Agreed extension.** OR `EQC.STA.DSBL` into `TASK_CFG.AREA[AREAID].ACC.DSBL`. `TASKFN` publishes bit 1 and clears the accumulator. The example below still needs adaptation.

Table 1. Purpose and place in the framework

| Argument | Type and direction | Purpose |
| --- | --- | --- |
| `EQC` | `MACHCORE`, `IN_OUT` | Common equipment data supplying alarm groups `AL1/AL2/AL3` and flags `FRC`, `MAN`, `BLCK` |
| `alcrit_prev` | `BOOL`, `INPUT` | `AL1` before its recalculation in the current pass |
| `alwrn_prev` | `BOOL`, `INPUT` | `AL2` before its recalculation in the current pass |
| `albad_prev` | `BOOL`, `INPUT` | `AL3` before its recalculation in the current pass |

There is no separate result argument: the handler changes `SYS.PLCCFG` accumulators directly. `EQC` is passed as `IN_OUT`, but the algorithm shown only reads its fields. A different task or area context requires adapting this global binding.

Order inside the equipment handler:

1. Capture previous `AL1`, `AL2`, `AL3` before recalculating alarms.
2. Execute equipment logic to obtain current states and alarm groups.
3. Call `EQ_TO_PLCSTAT` with the current `MACHCORE` and captured previous groups.

For example, processing a blocked mechanism with active `AL1` adds one to both `CNTBLCK` and `CNTALM`. If `AL1` has just appeared, it also sets `NWALM`. Other mechanisms add their contributions in the same way; the next `PLCFN` call forms the overall result.

`CNTALM`, `CNTWRN`, `CNTBAD` count equipment with an active `AL1`, `AL2`, `AL3` group, not individual active alarm bits. An additional alarm within an already active group does not itself produce a new group edge in `EQ_TO_PLCSTAT`.

Record an alarm at its source. Use the aggregated `STA.ALM`, `STA.WRN` and `STA.BAD` flags of higher-level equipment exclusively for control logic and HMI display. Do not use these flags to register subordinate alarms again or to compile PLC statistics. A higher-level object that generates its own process alarm accounts for it in its own alarm group.

In the implementation example, CM LVL1 does not update PLC statistics directly. For example, `DIFN` latches a fault in `STA.ALBADL`. For a signal with `DUMMY = FALSE`, `VAR_TO_EQSTAIO` ORs this flag into the equipment's `ALM.AL3`. If two such signals on one drive are faulty, one `EQ_TO_PLCSTAT` call for that drive increments `CNTBAD` by one.

When two CM LVL2 objects use one CM LVL1 variable, only its owner includes `STA.ALBADL` in its `ALM.AL3` group. The other CM LVL2 may use signal quality in its logic without counting the same fault again in `CNTBAD`.

Run the statistics handler once per object per pass. Calling it again for the same object doubles its contribution.

Aggregate a shared equipment alarm in every unit it affects, regardless of current allocation. For example, if an `AL1` alarm on pump P1 affects Unit1 and Unit2, both units have `STA.ALM = TRUE`. P1 contributes one to `TASK_CFG.AREA[AREAID].ACC.CNTALM`. Neither unit adds the pump alarm to its own alarm groups.

See [TASKFN and PLCFN](plcfn_en.md) for publication and the task context.

Before each increment, `EQ_TO_PLCSTAT` checks the `UINT` limit and leaves `65535` unchanged. See the [statistics contract](plc_statistics_en.md) for saturation. The earlier example below lacks this check.

## Call example

Inside the equipment handler, after its current states have been calculated:

```pascal
EQ_TO_PLCSTAT(
    alcrit_prev := alcrit_prev,
    alwrn_prev := alwrn_prev,
    albad_prev := albad_prev,
    EQC := EQCFG.C
);
```

Capture previous groups before recalculating them. If the equipment handler already contains this call, do not repeat it in the call program.

## Machine Expert implementation example

This POU is an adjacent component forming data for `PLCFN`. In the current export it is declared as a parameterized `PROGRAM` and accesses the global `SYS.PLCCFG`; transferring it to another project requires accounting for this interface and the `MACHCORE` type.

Declaration:

```pascal
PROGRAM EQ_TO_PLCSTAT
VAR_INPUT
	alcrit_prev: BOOL; // AL1 до перерахунку тривог поточного проходу
	alwrn_prev: BOOL; // AL2 до перерахунку тривог поточного проходу
	albad_prev: BOOL; // AL3 до перерахунку тривог поточного проходу
END_VAR
VAR_IN_OUT
	EQC: MACHCORE; // спільні дані обладнання; цей обробник лише читає поля
END_VAR
```

Body:

```pascal
IF EQC.ALM.AL1 THEN
	sys.PLCCFG.CNTALM := sys.PLCCFG.CNTALM + 1;
END_IF;
IF EQC.ALM.AL2 THEN
	sys.PLCCFG.CNTWRN := sys.PLCCFG.CNTWRN + 1;
END_IF;
IF EQC.ALM.AL3 THEN
	sys.PLCCFG.CNTBAD := sys.PLCCFG.CNTBAD + 1;
END_IF;
IF EQC.STA.FRC THEN
	sys.PLCCFG.CNTFRC := sys.PLCCFG.CNTFRC + 1;
END_IF
IF EQC.STA.MAN THEN
	sys.PLCCFG.CNTMAN := sys.PLCCFG.CNTMAN + 1;
END_IF
IF EQC.STA.BLCK THEN
	sys.PLCCFG.CNTBLCK := sys.PLCCFG.CNTBLCK + 1;
END_IF
IF EQC.ALM.AL1 AND NOT alcrit_prev THEN
	sys.PLCCFG.ALM1.NWALM := TRUE;
END_IF
IF EQC.ALM.AL2 AND NOT alwrn_prev THEN
	sys.PLCCFG.ALM1.NWWRN := TRUE;
END_IF
IF EQC.ALM.AL3 AND NOT albad_prev THEN
	sys.PLCCFG.ALM1.NWBAD := TRUE;
END_IF
```

The equipment model supplies `MACHCORE`; PLC services supply `PLC_CFG` and the global `SYS.PLCCFG`. Call the handler after calculating equipment states in the same main cycle that begins with `PLCFN`. PLC data examples and call order are in the [PLCFN description](plcfn_example_en.md).

## Testing

Related elements: [common core](../cm/machcore_en.md), [signal diagnostics](../cm/var_to_eqstaio_en.md) and [LVL2 overview](../cm/lvl2_en.md). Statistics collect completed object contributions rather than replacing object processing.

Initial conditions, actions and expected results are in the [separate EQ_TO_PLCSTAT test procedure](../tests/eq_to_plcstat_en.md).

## Current implementation limits

- The previous parameterized `PLCFN` block publishes and clears accumulators. Under the current contract `AREAFN` publishes local totals and `PLCFN` consumes and clears `ACC.NW*`.
- A new event is activation of a group, not each individual bit within an already active group.
- This algorithm does not collect `ALDIS`, `SMLALL` or sound-signalling requests.
- The hardcoded `SYS.PLCCFG` binding requires adaptation for separate tasks or `AREA` regions. Creating another handler instance alone does not implement that extension. In multitask mode, pass the `PLC_CFG` instance of the task running the equipment handler explicitly as a parameter to `EQ_TO_PLCSTAT`.
- The code and interface come from a statically checked export. No compilation or test execution was performed while preparing this document.

Blocking contributes to `CNTBLCK` through `STA.BLCK`. The equipment handler decides whether the condition also activates its `ALM.AL1` group. An active group contributes once to `CNTALM`. A rising group edge sets `NWALM`. There is no separate `NWBLCK` event.

## Area accounting

An `AREA` is an operator's zone of responsibility. Configure `N ≥ 1` areas. The `AREA[0..N-1]` array contains `AREA_CFG` elements in `TASK_CFG` and `AREA_HMI` elements in both HMI structures. `AREAID` is the array index. For three areas the indices are 0, 1 and 2. `AREA[0]` is the default area, including in a single-area configuration. There is no mandatory total across all areas.

Assign an area explicitly at Unit level or above. A Unit without an assignment inherits its parent's area, for example from its Process Cell. An explicit zero selects the default even under a parent in another area. Without an inherited assignment the default is zero. All subordinate equipment inherits its owner's area. Each object belongs to exactly one area. A pump serving multiple units contributes only to its own area's counters. A CM LVL1 variable inherits the area of its sole owner, regardless of other consumers.

`EQ_TO_PLCSTAT` counts each source once in `TASK_CFG.AREA[AREAID]`. The default area's alarm count, for example, is `TASK_CFG.AREA[0].ACC.CNTALM`. Publish each area's counters and states in `TASK_HMI.AREA[AREAID]` and then `PLC_HMI.AREA[AREAID]`. The signaling consumer handles sound requests for its assigned areas and maps them to physical sounders.

**Status.** AREA is part of the baseline design. Its operation has not yet been tested.

### Multitasking considerations

**Status.** Multitasking is an untested design limited to cyclic and periodic tasks.

Each task acts as a virtual PLC sharing physical resources. Give it its own `TASK_CFG`, `TASK_HMI` and `TASKFN`. `TASK_CFG.ID : UINT` is unique within the physical PLC. Zero identifies the default task and grants no coordination privileges. Other IDs range from 1 to 65535. Context service code may differ across tasks. Explicitly pass the owning task's context to every handler and helper using it, for example via `VAR_IN_OUT`. Avoid hard-coded references to `SYS.PLCCFG`. Each equipment instance, including CM LVL1, runs in exactly one task.

Each task has its own `STA.SCN1`, `PLS` and execution diagnostics. Shared values such as `NOW`, `TQ`, `TQM`, `TQMS` and `STA.SMLALL` may be copied into task contexts. Refresh `TQMS` at least once per invocation. Starting a task must not reset the common time base or retrigger another task's first scan.

Run `PLCFN` only once per scan of the slowest task with a guaranteed recurrence interval that meets HMI refresh and command latency requirements. Call it before that task's `TASKFN`. Generate or write the coordinator for the configured tasks and areas, using direct access to their named HMI structures. Local task interfaces normally remain internal. Task scheduling alone cannot guarantee delivery of short events. Handling stopped tasks or checking snapshot freshness is project-specific.
