# Simulating the product preparation plant

[English](README_EN.md) | [Українська](README.md)

The [lifecycle guide](../../lifecycle/README_EN.md) follows one [preparation plant](../../lifecycle/example_en.md). Figure 1 shows the base liquid entering T1 and T2. A shared three-way valve directs ingredients from measuring vessels D1 and D2 to the selected tank.

![Tanks T1 and T2, dispensers D1 and D2 and the shared diverter valve](../../lifecycle/media/preparation-unit-pid-compact-labels_EN.svg)

Fig. 1. Simplified P&ID of the demonstration plant.

[Open the full-size diagram](../../lifecycle/media/preparation-unit-pid-compact-labels_EN.svg)

## From the diagram to the program

Consider filling T1 with base liquid. The [equipment model](../../lifecycle/02_equipment_model_en.md) names the valve `T1_VSLD` and gives it type `VLV2LS`. Its [interface](../../lifecycle/03_interfaces_and_behavior_en.md) requires an open command and two position switches. [Master data preparation](../../lifecycle/04_project_data_en.md) associates those signals with the valve. The [ST model](plant.st) uses input `cmdOPN_Vnabor_T1` and outputs `stOPN_Vnabor_T1` and `stCLS_Vnabor_T1`. Simulator pin names need not match equipment tags.

When the valve starts opening, the closed switch clears first. Flow increases during travel and the tank level starts rising. The open switch activates at the end of travel. The recipe calls for dosing at 50% capacity, corresponding to `stLE_T1 = 5000`. The controller decides when to start dosing.

## Calling the model

Keep one instance of `smObject1` across calls. Set `INIT = TRUE` on the first call, then call every 100 ms with `INIT = FALSE`. Holding INIT keeps the initial state. Pass all commands before the call and read the outputs afterwards. In a standalone test each call advances simulated time by one step.

After `INIT` both measuring vessels are empty. To reach the specified standby condition, fill both until their high-level switches activate and close the fill valves. The operator's "Initialize steps" command resets the control sequence. Connecting it directly to `INIT` would discard all simulated vessel contents.

## Signals and model limits

- `cmdOPN_Vnabor_*` and `cmdOPN_Vsliv_*` open fill and drain valves. FALSE closes them. Full travel takes 10 s. Tank valves expose both limit switches. Dispenser valves expose only closed feedback.
- `cmdPOS_Vnagrev_*` maps 0…10000 to 0…100% opening. T1 and T2 each hold 10 m³. Maximum fill and drain rates are 0.025 m³/s and maximum heating fluid flow is 0.035 m³/s. Inlet temperatures are 20 and 90 °C respectively. `stLE_*` ranges from 0 to 10000 from empty to full. `stTE_*` reports hundredths of a degree Celsius. Agitator feedback follows the command without affecting heat transfer.
- Each dispenser holds 50 L and passes up to 1 L/s. `stLSL_*` is active above 0.1% and `stLSH_*` above 99.9%.
- The original name `cndSEL_Vdoz_T1_T2` is retained. FALSE selects T1 and TRUE selects T2. Both switches clear during travel. As in the original SCL model, dispenser discharge does not increase tank volume. Use this model for sequence and feedback tests, not recipe mass balances.

## Forcing individual inputs

To check HMI displays and fault responses, override one reading while the process continues. For example, a tank can keep filling while the controller sees a failed open switch.

### Operator screen example

![Tanks screen with AIFRC index 0 and DIFRC index 12 selected](https://raw.githubusercontent.com/pupenasan/hmi/d4edadae086c784884348c747ab6f757b8cce3c7/lab/citect2021/media2/2_20a.png)

Fig. 2. Forcing the T1 level and D1 high-level switch on the legacy Tanks screen.

In Fig. 2, enabling `AIFRC[0]` allows the operator to enter `4500` for `T1_LT1`. SCADA displays 45.0%. On the right, `DIFRC[12]` is enabled and `D1_LSH` is set. The high-level switch indicates liquid even when the dispenser is empty. Enabling forcing and entering a value are separate actions.

On a new screen, bind buttons to flags and entry fields to `AI` and `DI` elements. Show forcing next to each reading, enable editing only after flag confirmation and limit analog entries to 0…10000. For temperature, 4500 means 45.00 °C. The old speed buttons are outside the block interface.

### Exchange sequence

For forcing, use two persistent block instances instead of calling `smObject1` directly. `smOutputs` sends controller outputs to its own `smObject1` and returns `RawDI` and `RawAI`. `smInputs` prepares controller inputs. The following declarations and calls implement one 100 ms step. Set `ResetPlant = TRUE` on the first call and `FALSE` thereafter.

```iecst
VAR
    SimOut : smOutputs;
    SimIn : smInputs;
    ResetPlant : BOOL;
    DQ : ARRAY[1..11] OF BOOL;
    AQ : ARRAY[0..1] OF INT;
    DI : ARRAY[0..19] OF BOOL;
    AI : ARRAY[0..3] OF INT;
    DIFRC : ARRAY[0..19] OF BOOL;
    AIFRC : ARRAY[0..3] OF BOOL;
END_VAR

SimOut(INIT := ResetPlant, DQ := DQ, AQ := AQ);
SimIn(INIT := ResetPlant, RawDI := SimOut.RawDI, RawAI := SimOut.RawAI,
      DIFRC := DIFRC, AIFRC := AIFRC, DI := DI, AI := AI);
```

The controller then reads `DI` and `AI` and writes the next step's commands to `DQ` and `AQ`. Keep the arrays separate from physical I/O and retain them across calls. With a flag off, the reading follows the model. Enabling a flag holds the last reading until an HMI write. Releasing it restores the current model reading on the next call. `INIT` clears all flags and refreshes all readings immediately.

Table 1. Plant commands and signals by array index.

| Array | Indices | Signals in index order |
| --- | --- | --- |
| `DQ` | 1…4 | T1 fill, T1 drain, T2 fill, T2 drain |
| `DQ` | 5…8 | D1 fill, D2 fill, D1 drain, D2 drain |
| `DQ` | 9…11 | Route to T2, T1 agitator, T2 agitator |
| `AQ` | 0, 1 | T1 and T2 heating |
| `DI`, `DIFRC` | 0…3 | Open feedback for T1 fill, T2 fill, T1 drain, T2 drain |
| `DI`, `DIFRC` | 4…7 | Closed feedback in the same order |
| `DI`, `DIFRC` | 8…11 | Closed feedback for D1 fill, D2 fill, D1 drain, D2 drain |
| `DI`, `DIFRC` | 12…15 | D1 high, D1 low, D2 high, D2 low |
| `DI`, `DIFRC` | 16, 17 | Route to T1, route to T2 confirmed |
| `DI`, `DIFRC` | 18, 19 | T1 and T2 agitator running feedback (example extension) |
| `AI`, `AIFRC` | 0…3 | T1 level, T2 level, T1 temperature, T2 temperature |

Use `AIFRC[3]` for T2 temperature. The legacy Tanks export labels a control `AIFRC[3]` but binds it to `AIFRC[4]` of a different plant.

## Calculating plant state

In each $h = 0.1$ s step, `smObject1` updates each vessel's valve positions before calculating its state from the new flows. To run faster, execute more steps while preserving the step length and controller exchange order.

### Valve travel and flow

`smValve` limits the target to 0…10000. Actual position $p$ moves up to 100 units toward the target per step. Two-position valves move to an endpoint. Heating valves may stop in between. For a linear characteristic, $F = F_{max} p / 10000$. A half-open tank fill valve delivers 0.0125 m³/s.

### Dispenser and tank levels

`smLevelCyl1` and `smTankT` add the net inflow over the step to the previous volume.

$$
V' = \min(V_{max},\max(0,V+h(F_{in}-F_{out}))).
$$

Dispensers use liters and tanks use m³. Flow rates use the corresponding units per second. With constant cross-section, relative height is $V'/V_{max}$. Compare it with dispenser switch thresholds or convert it to the tank level scale. Only the base liquid contributes to tank $F_{in}$ in this version.

### Product and heating fluid temperatures

`smTankT` assumes perfect mixing. Product temperature $T$ depends on incoming base liquid, product discharge and heat exchange with the jacket at $T_a$. For $V'$ in m³, the simplified area is $A = 10\max(1,V')$ m² and $K = 2A/(1000\cdot4.19)$ m³/s.

For $0.01 < V' < 10$, calculate product temperature first.

$$
T' = \frac{VT+h(20F_{in}-TF_{out}+K(T_a-T))}{V'}.
$$

For a full tank only heat exchange applies, so $T'=T+hK(T_a-T)/10$. In either case use the new product temperature when updating the jacket. The jacket volume is $V_a=1$ m³ and heating fluid enters at 90 °C at flow $F_a$.

$$
T_a'=T_a+\frac{h}{V_a}\bigl(F_a(90-T_a)-K(T_a-T')\bigr).
$$

For $V' \le 0.01$ m³ the model sets product temperature to 20 °C and accounts only for heating fluid flow in the jacket. This avoids division by a small or zero volume.

## Parameter selection and differences between versions

The example uses the PACFramework interface for TIA Portal and the related PLCnext model. Nominal parameters follow SCL. Some Unity Pro instances have different capacities and travel times. Both fluids use the Unity Pro specific heat of 4.19 kJ/(kg·K). The original volume-dependent heat transfer area and full-tank simplification are retained.

In SCL and PLCnext the dispenser fill logic called the tank valves again. Here each valve has independent state and dispenser closed switches update explicitly. Heating valves approach the target without overshooting. Reset takes one call. Scaling level to vessel capacity prevents INT overflow at full volume. Account for these choices when comparing earlier projects.

[Port verification](../../tests/simulation/plant_en.md)
