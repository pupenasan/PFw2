# Alarms and Blocking

## Signal participation and DSBL

The accepted mechanism disables a real LVL1 variable's participation in equipment logic through ENBL=FALSE, rather than disabling an individual alarm. Exclude value/quality-dependent technological alarms and blocking from that variable while retaining independent causes and basic LVL1 processing. Equipment C.STA.DSBL is the OR of NOT ENBL over real, non-dummy signals. The general aggregation handler must OR equipment DSBL into PLC.STA.DSBL; PLCFN publishes it at STA_PERM.3 / PLC_HMI.STA.3 and clears the accumulator for the next sweep. It is a service status, not an alarm or a new counter. Replace legacy PLC_STA.ALDIS with DSBL without shifting packed bit positions. The checked example still has ALDIS copy/clear with no TRUE producer, and EQ_TO_PLCSTAT lacks DSBL aggregation; these are pending adaptations, not proof of implemented behavior. VAR_TO_EQSTAIO's unconditional ALBADL contribution also needs integration verification; do not hide it behind the new contract. VAR_STA.DISAL is not removed or renamed by this decision.

Technological alarms belong to LVL2 and above. LVL1 carries signal/channel quality such as `ALBAD` and may latch diagnostic evidence such as `ALBADL` if the project uses that pattern.

Technological alarm bits such as `ALLL`, `ALL`, `ALH`, `ALHH`, `ALWRN`, and `ALCRT` should not belong to `VAR_STA` / `AIVARSTA`. Keep them in LVL2 alarm structures. `ALBAD` remains a service quality/fault indication for the variable or channel.

## AL1, AL2, AL3

Use the project’s current meaning, but the common PFw2 convention is:

- `AL1`: critical technological alarm aggregate.
- `AL2`: warning aggregate.
- `AL3`: service/channel diagnostic aggregate.

Do not place technological conditions into `AL3`; `AL3` should represent LVL1/channel/service faults such as latched `ALBADL` where used.

## Latched Blocking Alarms

LVL2 alarms that cause equipment blocking (`BLCK`) should be latched alarm bits. They are set when the alarm condition appears and reset only by explicit equipment acknowledgement/unblocking, not automatically when the condition disappears.

`EQHMI.STA.13` should represent actual blocking:

```st
EQHMI.STA.13 := EQCFG.C.STA.BLCK; // заблокований
```

Do not use `AL1` as a substitute for `BLCK`; blocking may remain after the current alarm condition disappears.

## Acknowledgement and Broadcast Unblock

All LVL2 FBs, driven and non-driven, should support broadcast acknowledgement/unblocking with:

```st
SYS.PLCCFG.CMDHMI = 16#7007
```

as an analogue of local:

```st
EQHMI.CMD = 16#2007
```

The unblock branch should acknowledge latched alarm bits, clear `EQCFG.C.STA.BLCK`, and reset extra latched alarms such as `SNSR`, `USTP`, `NOPN`, or `NCLS` when they are not covered by the common acknowledgement function. Broadcast acknowledgement must not start/stop equipment or change `MAN/AUTO` mode.

## PLC Aggregation

`EQ_TO_PLCSTAT` aggregates equipment state into `SYS.PLCCFG`, including counters such as `CNTALM`, `CNTWRN`, `CNTBAD`, `CNTFRC`, `CNTMAN`, `CNTBLCK`, and new-event flags such as `NWALM`, `NWWRN`, `NWBAD`.

When debugging unexplained counts, inspect where `EQ_TO_PLCSTAT` is called and whether previous/current alarm values are captured before the intended resets.
