# Verifying a port of the plant simulator

[English](plant_en.md) | [Українська](plant_uk.md)

Compile the four model blocks and two exchange blocks with the target compiler. Test the [plant model](../../examples/simulation/README_EN.md) in isolation. Before each scenario, clear commands and run one scan with INIT. Check zero levels, temperatures of 2000, closed valves, inactive LSL and LSH, and routing to T1. Clear INIT. Number subsequent steps from 1.

1. Start filling D1 and select T2. At step 99 both direction switches must be off. At step 100 only T2 must be active and D1 must contain 5.05 ± 0.01 L. At step 600 LSL and LSH must both be active. D2 and both tanks remain empty. Stop filling and drain for 700 steps. Both D1 signals must clear.
2. Fill T1 with heating set to 10000. At step 100 expect the fill valve to be fully open, `stLE_T1 = 126 ± 1` and `stTE_T1 = 2123 ± 2`. At step 4200 expect 10000 and 4743 ± 5 respectively. T2 remains empty at 20 °C. Apply INIT without clearing commands and verify the initial outputs.
3. Swap tank and dispenser indices and repeat with the default route to T1. Check the agitators separately. For `smValve` set a target of 155. Check Kf after two steps (0.01 then 0.0155, tolerance 0.0001). Confirm that targets −1 and 12000 are limited to 0 and 10000 after full travel.

## Signal exchange and forcing

Follow the [call sequence and Table 1](../../examples/simulation/README_EN.md). Compare each calculated signal with its visible value after every call. Write an HMI value only after confirming its force flag.

1. With commands cleared, apply INIT for one call and then release it. Enable `AIFRC[0]` and `DIFRC[12]`. Expect 0 and FALSE before manual entry. Write `AI[0] = 4500` and `DI[12] = TRUE`. Expect 45.0% and an active D1 high-level switch, as in Fig. 2 of the example.
2. Enable only `DQ[1]` for 100 steps. Expect `RawAI[0] = 126 ± 1` and `RawDI[12] = FALSE` while the controller still sees 4500 and TRUE. Other signals must match their calculated values.
3. Clear only `AIFRC[0]`. On the next step the level must match the current `RawAI[0]` and the D1 signal must remain TRUE. Clear `DIFRC[12]` and verify a return to FALSE in one step.
4. Force each index separately. Set a value different from the model, change the corresponding calculated input to `smInputs` and check that the manual value persists. In particular, `AIFRC[3]` must affect only T2 temperature. Include DI indices 0 and 19 and AI indices 0 and 3.
5. Enable all flags and apply INIT to both blocks. Within the same call all flags must clear and DI and AI must match the initial model signals.
