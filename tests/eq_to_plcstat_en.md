# EQ_TO_PLCSTAT testing

[English](eq_to_plcstat_en.md) | [Українська](eq_to_plcstat_uk.md)

## Addition: agreed DSBL aggregation

OR `EQC.STA.DSBL` into `TASK_CFG.AREA[AREAID].STA.DSBL`. Test both traversal orders. A clear input must not cancel another contribution. Verify isolation of `AREA[0]` and `AREA[1]`, bit 3 in the local snapshot after `TASKFN`, external publication after the next `PLCFN` and a clear result after a pass without contributions. Dummy signals must not set DSBL. The earlier code does not yet implement this check.

Purpose, interface and code are in the [EQ_TO_PLCSTAT description](../runtime/eq_to_plcstat_en.md). General rules are in [tests/README.md](README_EN.md).

## Conditions for the previous implementation

Use a separate application with test `MACHCORE` data and a defined `SYS.PLCCFG` variable. Because the implementation writes global data, isolating only a local `PLCFN` instance is insufficient. No other writers may update these accumulators during the test. These procedures are not reports of executed tests.

## Procedure for the previous implementation

1. Clear the six `SYS.PLCCFG.CNT*` counters, `NWALM`, `NWWRN`, `NWBAD` flags and test-equipment control flags. Set previous alarm groups to `FALSE`.
2. Call the handler with inactive flags. Counters and new-alarm flags must remain zero.
3. Activate `AL1`, `AL2`, `AL3`, `FRC`, `MAN`, `BLCK` in turn. Clear accumulators before each independent experiment. One call must add one only to the corresponding counter; an alarm-group edge also sets its corresponding new-alarm flag.
4. Keep an alarm group active and pass its previous value as `TRUE`. After clearing accumulators, the call must again add one to the active-equipment counter, but must not set a new-occurrence flag.
5. Clear the group and pass its previous active state: its counter must not increase. Another `FALSE` to `TRUE` transition must produce a new occurrence event.
6. Check several objects in one pass. For example, two objects with `AL1` and three with `BLCK` must produce `CNTALM = 2`, `CNTBLCK = 3`. If an object has several individual alarms within active `AL1`, its `CNTALM` contribution remains 1.
7. Call `PLCFN` after the prepared pass and verify publication to HMI and `*_PERM` and accumulator clearing. In the main program this corresponds to the start of the next cycle. Subsequent aggregation begins from zero.
8. Make a deliberate second call for the same active object and demonstrate the doubled contribution. This confirms the need for exactly one call per object per pass; no built-in duplicate-count protection exists.

General snapshot, HMI and signalling procedures are in [PLCFN testing](plcfn_en.md). For each experiment record initial flags, previous groups, call count, expected/actual counters and flags.
