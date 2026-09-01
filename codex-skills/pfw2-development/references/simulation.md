# Simulation

LVL2 simulation functions should simulate equipment behavior from commands, feedback signals, position, and time, not from the internal state of the main equipment state machine when enough external information is available.

`STA.SML` marks a simulated signal. Usually set it on simulated feedback/input variables such as `SOPN`, `SCLS`, `RUN`, `RDY`, or `POS`, not on command outputs such as `COPN`, `CCLS`, or `CSTRT` unless the output channel itself is being simulated.

## Movement and Position

For simple LVL2 simulations of movement/position, avoid using `SYS.PLCCFG.TSK_LTIME` as an integration time when it gives unstable simulation scaling.

Use single-cycle pulses such as `SYS.PLCCFG.PLS.P500MS` and calculate a step as a fraction of full travel over 0.5 s. Example for a position mechanism:

```st
dPos := 100.0 * 0.5 / T_MOVSP;
IF SYS.PLCCFG.PLS.P500MS THEN
    IF COPN.V THEN
        POS.V := POS.V + dPos;
    ELSIF CCLS.V THEN
        POS.V := POS.V - dPos;
    END_IF
END_IF
```

Then clamp position and derive end switches from position.

Do not use flashers/markers that stay true for many cycles, such as `M1S`, for step integration.

## Alarm Time Margin

A reaction/movement alarm can use a margin in the alarm condition, for example `1.5 * T_MOV_MS`. Do not modify the physical movement setpoint itself only to create alarm margin.
