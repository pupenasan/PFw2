# Alarms and Blocking

## Signal participation and DSBL

The accepted mechanism disables a real LVL1 variable's participation in equipment logic through ENBL=FALSE, rather than disabling an individual alarm. Exclude value/quality-dependent technological alarms and blocking from that variable while retaining independent causes and basic LVL1 processing. Equipment C.STA.DSBL is the OR of NOT ENBL over real, non-dummy signals. The general aggregation handler must OR equipment DSBL into TASK_CFG.AREA[AREAID].ACC.DSBL; TASKFN publishes it at AREA_HMI.STA.1 and clears the accumulator for the next sweep. It is a service status, not an alarm or a new counter. Replace legacy PLC_STA.ALDIS with DSBL using bit 1 of AREA_HMI.STA. The checked example still has ALDIS copy/clear with no TRUE producer, and EQ_TO_PLCSTAT lacks DSBL aggregation; these are pending adaptations, not proof of implemented behavior. VAR_TO_EQSTAIO's unconditional ALBADL contribution also needs integration verification; do not hide it behind the new contract. VAR_STA.DISAL is not removed or renamed by this decision.

Technological alarms belong to LVL2 and above. LVL1 carries signal/channel quality such as `ALBAD` and may latch diagnostic evidence such as `ALBADL` if the project uses that pattern.

Technological alarm bits such as `ALLL`, `ALL`, `ALH`, `ALHH`, `ALWRN`, and `ALCRT` should not belong to `VAR_STA` / `AIVARSTA`. Keep them in LVL2 alarm structures. `ALBAD` remains a service quality/fault indication for the variable or channel.

## AL1, AL2, AL3

Use the project’s current meaning, but the common PFw2 convention is:

- `AL1`: critical technological alarm aggregate.
- `AL2`: warning aggregate.
- `AL3`: service/channel diagnostic aggregate.

Do not place technological conditions into `AL3`; `AL3` should represent LVL1/channel/service faults such as latched `ALBADL` where used.

## Latched Blocking Alarms

LVL2 alarms that cause equipment blocking (`BLCK`) should be latched alarm bits. They are set when the alarm condition appears and reset only by explicit equipment acknowledgement, not automatically when the condition disappears.

`EQHMI.STA.13` should represent actual blocking:

```st
EQHMI.STA.13 := EQCFG.C.STA.BLCK; // заблокований
```

Do not use `AL1` as a substitute for `BLCK`; blocking may remain after the current alarm condition disappears.

## Acknowledgement and Broadcast Unblock

In the simplified model, `16#2004` acknowledges alarms and resets latched alarm causes. Code `16#2005` is reserved for a separate reset if the project handles acknowledgement and reset independently. In this model, the unblock handler may also acknowledge alarms.

When a composite CM LVL2, EM, Unit or Process Cell receives `16#2004` (acknowledge), `16#2007` (unblock) or `16#2005` (separate reset, if implemented), propagate the action to subordinate equipment under the group command rules. The project specifies recipients, propagation depth and execution conditions for each action. Propagate the action within the group without issuing a PLC-wide broadcast. Group delivery has not been verified.

Unblocking is a separate command. Acknowledgement alone does not clear the block. Check task and matching area commands as described in [runtime-contract.md](runtime-contract.md). The previous implementation uses this broadcast condition:

```st
SYS.PLCCFG.CMDHMI = 16#7007
```

as an analogue of local:

```st
EQHMI.CMD = 16#2007
```

In the earlier implementation example the unblock branch also calls `EQALM_ACK`. In the new broadcast group, do not infer acknowledgment from unblocking: execute acknowledgment only for relative-mask bit 1 and unblocking only for bit 2. The caller clears `EQCFG.C.STA.BLCK` and handles additional latches. Broadcast unblocking must not start or stop equipment or change `MAN/AUTO` mode.

## PLC siren

The current TASKFN/AREAFN contract uses `16#7010..16#7017`. Relative-mask bit 0 requests silence from the signaling consumer, bit 1 requests equipment acknowledgment and bit 2 unblocking. These actions are independent: 7011 silences, 7012 acknowledges, 7014 unblocks, and combinations request only their selected actions. The signaling consumer clears sound requests before applying NWALM/NWWRN/NWBAD, so a new event wins over a simultaneous reset. Codes 0001 and 7007 are historical and unsupported; no compatibility aliases are required. The earlier code shown above is source evidence, not a template for current command decoding.

## PLC Aggregation

`EQ_TO_PLCSTAT` aggregates equipment state into the owning task’s `AREA[AREAID]`, including counters such as `CNTALM`, `CNTWRN`, `CNTBAD`, `CNTFRC`, `CNTMAN`, `CNTBLCK`, and new-event flags such as `NWALM`, `NWWRN`, `NWBAD`.

Record an alarm at its source. Use the aggregated `STA.ALM`, `STA.WRN` and `STA.BAD` flags of higher-level equipment exclusively for control logic and HMI display. Do not use these flags to register subordinate alarms again or to compile PLC statistics. A higher-level object that generates its own process alarm accounts for it in its own alarm group.

In the implementation example, CM LVL1 does not update PLC statistics directly. For example, `DIFN` latches a fault in `STA.ALBADL`. For a signal with `DUMMY = FALSE`, `VAR_TO_EQSTAIO` ORs this flag into the equipment's `ALM.AL3`. If two such signals on one drive are faulty, one `EQ_TO_PLCSTAT` call for that drive increments `CNTBAD` by one.

When two CM LVL2 objects use one CM LVL1 variable, only its owner includes `STA.ALBADL` in its `ALM.AL3` group. The other CM LVL2 may use signal quality in its logic without counting the same fault again in `CNTBAD`.

Aggregate a shared equipment alarm in every unit it affects, regardless of current allocation. For example, if an `AL1` alarm on pump P1 affects Unit1 and Unit2, both units have `STA.ALM = TRUE`. P1 contributes one to `TASK_CFG.AREA[AREAID].ACC.CNTALM` in the pump’s own area. Neither unit adds the pump alarm to its own alarm groups.

When debugging unexplained counts, inspect where `EQ_TO_PLCSTAT` is called and whether previous/current alarm values are captured before the intended resets.

## AREA

Use [runtime-contract.md](runtime-contract.md) for per-area counting, siren requests, broadcast scope and consolidation. AREA is part of the baseline contract even when there is only one area.
