# LVL2 Equipment

LVL2 equipment aggregates LVL1 variables into a coherent equipment object and owns equipment control logic, technological alarms, simulation, dummy-variable adaptation, compact HMI state, and subordinate-state aggregation.

PFw2 should standardize interaction patterns with LVL1, HMI, buffers, commands, configuration, and interfaces. It should not require one fixed global list of LVL2 classes.

## Function Block Instance Rule

Some PFw2 projects use one local FB instance per equipment type in `EQ_PLCx`, called sequentially for all objects of that type. Therefore local FB variables are not per-object memory across cycles. Any state that belongs to a specific equipment object must live in `EQCFG.C`, `EQCFG.RT`, or another per-object structure. Local `b*` variables should be treated as calculation values for the current call only.

## Interface Rule

An LVL2 FB may expose the maximum set of possible LVL1 variables. If a concrete signal is absent, connect a same-type dummy variable such as `TMPL.DIVARDUMMY`.

For a new or temporary LVL2 FB, do not copy IO signals from another type by analogy. Inspect the actual interface in `masterdata` or the selected platform's native implementation artifact, such as PLCopen XML where applicable. If the type does not have `RUN2`, `CSTRT2`, or similar, do not invent it.

## Command Ownership

In IO names, prefix `C` means command/control signal, such as `CSTRT`, `CSTCL`, `CENBL`, `CPOS`. By default it has one owner: the equipment FB. External logic should affect it through the agreed equipment command interface.

Direct writes to `C*` from another POU are rare project-specific exceptions. Before changing such a signal, inspect all write sources and do not create a second owner.

Local feedback/request such as `LRUN` should not be mixed directly into PLC output commands such as `CSTRT.V`. Use it for state, diagnostics, or a separately agreed bypass rule.

## Drives

For driven LVL2 objects, the physical start output (`CSTRT`, `CSTRT2`, etc.) is a held equipment command. Do not self-latch the output from the state-machine states `STRTING` / `STRTD`. The state machine should evaluate command results using feedback such as `RUN`, `RUN2`, or `STA`.

The output is set by explicit `cmdStart` / sequence logic and reset by explicit `cmdStop`, blocking, loss of readiness, or another explicitly defined condition.

For equipment where `CSTRT` is only an enable/held permission and actual starting is local to the equipment, `RUN` is visual feedback only. In such FBs, do not use `RUN` for `NSTRT`, `NSTP`, `USTP`, blocking, or readiness unless the type-specific reference says otherwise.

For start/prestart equipment, use `EQCFG.C.STA.PRESTART`. In compact HMI state, publish it consistently as `EQHMI.STA.6`; keep `STA.0..5` for operation states and avoid using `STA.7` for prestart.

## VFD Speed Setpoints

For LVL2 mechanisms with VFDs, `MAN/AUTO` does not define the source of speed setpoint. The control section forms the internal working setpoint `EQCFG.CSPD`.

If process logic wants to set speed, it writes `EQCFG.CSPD` and sets `EQCFG.C.CMD.MOVETO`. If `MOVETO = FALSE`, process logic does not hold the setpoint and `EQCFG.CSPD` follows `EQHMI.CSPD`.

Local increase/decrease buttons (`LCUP`/`LCDN`) affect `EQCFG.CSPD` regardless of `MAN/AUTO`, only while the drive runs, commonly by 1.0 Hz on `SYS.PLCCFG.PLS.P500MS`.

If `EQHMI.CSPD` is also used as force value for `ANVAR_FORCE_FROM_HMI`, forcing `CSPD` must not affect `EQCFG.CSPD`. Synchronize `EQHMI.CSPD := EQCFG.CSPD` and `CSPD.V := EQCFG.CSPD` only when `CSPD.STA.FRC = FALSE`.

Copy actual speed `SPD.V` to `EQCFG.SPD` and `EQHMI.SPD`.
