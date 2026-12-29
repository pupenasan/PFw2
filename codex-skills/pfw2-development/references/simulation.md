# Simulation

## Mirrored interface

Prefer a separate simulator with the same parameter names, types and directions as the main equipment handler: identity, object data, external representation and LVL1 signal interfaces. Pass the same object/signal instances. A main FB and a simulator function may differ in implementation form, return value and private working memory. Generate both call mappings from the same masterdata where supported; update them together when the type interface changes.

The main handler continues executing control, readiness checks, alarms and its state machine. The simulator models equipment response through feedback/input signals derived from control outputs, parameters and elapsed time. It does not replace the controller or force its operating state, clear alarms or acknowledge commands to manufacture success. A mirrored signature does not authorize writing all fields passed through EQCFG/EQHMI.

For a drive, the main handler owns CSTRT while the simulator derives RUN, optionally with start/stop delay or failure scenarios. Keep per-object simulator memory isolated; do not use private LVL1/main-handler memory as arbitrary simulator storage. Reading an explicitly documented output-signal timing interface is a separate permitted dependency.

Document call order, data age and forcing priority. A simulator before input processing may use the previous output command. Process simulation belongs with the equipment where that process occurs. Mirroring facilitates generation and is recommended. Test-only simulator calls may be omitted in production. See [LVL1 rules](lvl1-vars.md) for quality and output handling.

One reviewed drive FB/function pair has mirrored ID/EQCFG/EQHMI and RMT/LRUN/QYS/CSTRT/RUN/RDY parameters, immediate RUN := CSTRT, and SML on all those signals including CSTRT. Treat immediate response and all-signal marking as example-specific choices, not universal requirements. Detailed human guidance is in the documentation repository's cm/lvl2_simulation_uk.md, linked from the cm/lvl2_uk.md overview; validation procedures are in tests/lvl2_uk.md. This reference remains self-contained.

LVL2 simulation functions should simulate equipment behavior from commands, feedback signals, position, and time, not from the internal state of the main equipment state machine when enough external information is available.

`STA.SML` marks a simulated signal. Usually set it on simulated feedback/input variables such as `SOPN`, `SCLS`, `RUN`, `RDY`, or `POS`, not on command outputs such as `COPN`, `CCLS`, or `CSTRT` unless the output channel itself is being simulated.

## Movement and Position

Use elapsed time between simulator calls for dynamic models. Task cycle duration is valid only when the simulator runs every cycle of that same task; conditional/slower execution needs per-object elapsed-time tracking. Pulse-based integration is an alternative only with explicit quantization and missed-pulse assumptions. Neither method establishes physical fidelity without validation.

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

## Demonstration plant T1/T2 and D1/D2

Use the same preparation plant throughout requirements, equipment modeling, masterdata, implementation, simulation, verification and maintenance. The companion repository's lifecycle/example_uk.md describes the process. Reuse lifecycle/media/preparation-unit-pid-compact-labels.svg by relative link. Match signals by equipment and role, without treating P&ID labels or simulator pins as mandatory tag names. INIT empties both dosers. Fill them before the full standby condition. Keep sequence reset separate from model reset.

Use [portable ST](plant.st) for the standalone process model. Create smValve, smLevelCyl1 and smTankT before smObject1. Keep one persistent instance per device, map pins by name and preserve SEL(FALSE, a, b) = a. Reset with INIT for one call without advancing time, then step once per 100 ms. Keep simulated I/O isolated from physical outputs.

Keep the historical cndSEL_Vdoz_T1_T2 spelling. FALSE selects T1. Doser discharge does not enter the tank balance. Level spans 0..10000 for 0..10 cubic metres, temperature is in hundredths of a degree Celsius and heating demand spans 0..10000. Compile and test each port against tests/simulation/plant_uk.md in the companion repository. See examples/simulation/README.md for assumptions.

For optional input forcing, call smOutputs (owns the only smObject1 instance) then smInputs every 100 ms, followed by control logic. Map DQ[1..11] and AQ[0..1] as in plant.st. Keep RawDI and RawAI read-only for HMI. Pass persistent DI, AI, DIFRC and AIFRC by reference. Each TRUE flag suspends copying only its own index. HMI may then edit the held value. Release restores the latest model value on the next call. INIT clears all flags and refreshes values. The model keeps evolving during forcing. Use AIFRC[0] with AI[0] = 4500 for 45% T1 level and DIFRC[12] with DI[12] = TRUE for D1 high level. T2 temperature uses index 3. Mixer feedback extends DI to indices 18 and 19. This is an isolated simulator interface, independent of LVL1 forcing.

The authoritative source is examples/simulation/plant.st in PFw2. Edit it there and run codex-skills/package-pfw2.ps1 before distribution. The bundled ST is a generated copy. Use it when working from an installed package alone.
