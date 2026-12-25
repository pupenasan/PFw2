# EQ_TO_PLCSTAT: collecting equipment states for the PLC

[English](eq_to_plcstat_en.md) | [Українська](eq_to_plcstat_uk.md)




## Purpose and place in the framework

The [PLC statistics description](plc_statistics_en.md) explains counters and common bits. This document presents the handler that contributes one object to those totals.

`EQ_TO_PLCSTAT` is a common framework handler that adds one equipment object's state to the overall PLC state. Its name means “from equipment to PLC statistics.” It avoids implementing the same collection of alarms, modes and blocking separately in every equipment type.

Overall-state collection consists of two related parts:

- `EQ_TO_PLCSTAT` is called while processing each object and accumulates its contribution;
- `PLCFN`, at the start of the next pass, retains the completed totals, publishes them to HMI and clears the accumulators.

Therefore, `EQ_TO_PLCSTAT` is described here as part of the common PLC service mechanism, although its code is outside FB `PLCFN`. `PLCFN` itself does not traverse equipment or call this handler for every object.

`EQ_TO_PLCSTAT` receives the equipment's `MACHCORE` and previous alarm-group values. It increments the corresponding `SYS.PLCCFG.CNT*` counters and sets new-alarm flags when a group changes from `FALSE` to `TRUE`.

**Agreed contract extension:** the handler must also OR `EQC.STA.DSBL` into `PLC.STA.DSBL` of the corresponding context. This indicates a real LVL1 signal excluded from equipment logic, not a disabled alarm. PLCFN publishes the aggregate in bit 3 and clears the accumulator. The checked example below does not yet make this contribution; implementation and testing are required. This formula does not define context boundaries or how the context is passed.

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

Run the statistics handler once per object per pass. Calling it again for the same object doubles its contribution.

Result publication, `PLC_CFG` and subsequent use of totals are described in the [PLCFN document](plcfn_en.md).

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

The equipment model supplies `MACHCORE`; PLC services supply `PLC_CFG` and the global `SYS.PLCCFG`. Call the handler after calculating equipment states in the same main cycle that begins with `PLCFN`. PLC data examples and call order are in the [PLCFN description](plcfn_en.md).

## Testing

Related elements: [common core](../cm/machcore_en.md), [signal diagnostics](../cm/var_to_eqstaio_en.md) and [LVL2 overview](../cm/lvl2_en.md). Statistics collect completed object contributions rather than replacing object processing.

Initial conditions, actions and expected results are in the [separate EQ_TO_PLCSTAT test procedure](../tests/eq_to_plcstat_en.md).

## Current implementation limits

- The handler only accumulates data; `PLCFN` clears and publishes it.
- A new event is activation of a group, not each individual bit within an already active group.
- This algorithm does not collect `ALDIS`, `SMLALL` or sound-signalling requests.
- The hardcoded `SYS.PLCCFG` binding requires adaptation for separate tasks or `AREA` regions. Creating another handler instance alone does not implement that extension.
- The code and interface come from a statically checked export. No compilation or test execution was performed while preparing this document.
