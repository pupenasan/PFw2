# T1/T2 in Control Expert

[English](demo_en.md) | [Українська](demo_uk.md)

The [process description and P&ID](../../lifecycle/example_en.md) define the process. The [equipment model](../../lifecycle/02_equipment_model_en.md) defines composition and working names. This page scopes the first simulation. The [implementation plan](plan_en.md) separates core checks from plant checks.

## Equipment and signals

The process cell contains two units T1 and T2, a shared EMDozators with two composite CMs D1 and D2, and one common diverter P1_VST1T2. Each mechanism has one instance. Sharing the dosing equipment between tanks does not duplicate it in the program.

Table 1. Thirteen mechanisms in the demonstration

| Type | Count | Function and signals |
|---|---:|---|
| `VLV2LS` | 5 | T1/T2 fill and drain valves with two limit switches each. The fifth valve selects T1 or T2 and normally points to T1. |
| `VLV1LS` | 4 | D1/D2 fill and discharge valves with closed feedback only. |
| `VLVHEAT` | 2 | Heating medium supply, 0–100% demand. The process specification provides no position feedback. |
| `MIXDRV` | 2 | The library example uses discrete start and analog speed demand. The mixing sequence remains open. |

Each tank measures level over 0–100% and temperature over 0–100 °C. Each dosing vessel has high and low level switches. The first run proposes a single `AREA[0]` and symbolic binding without physical addresses. Equipment simulators derive inputs and quality from mechanism commands. Provide independent delays and the option to hold a limit switch at its previous value.

## Demonstration sequence

Supply each tank's D1 and D2 dose counts, target temperature and hold time as test data. This run requires no separate recipe engine.

1. Confirm both tanks' fill and drain valves closed at startup. The dosing vessels are full while waiting.
2. Start filling T1. At 50% begin dosing while filling continues. At 80% open the T2 fill valve and wait for open feedback before closing the T1 fill valve.
3. At 50% in T2 request dosing. T2 waits while the dosing equipment serves T1. At 80% close the T2 fill valve. The two dosing vessels share one discharge direction at a time.
4. For each tank, after fill closure and dosing completion, open heating fully. At target temperature hold at 10% opening for the specified duration. Open the drain after the hold and close it 5 s after the level falls below 1%. Return to the initial state once both tanks are empty.

## Verification boundaries

To model contention, the proposed test treats the shared dosing group as an exclusive resource. Record the exact resource boundary and release condition before testing allocation. T2 waiting alone does not demonstrate allocation compliance.

[Open requirements](../../lifecycle/01_requirements_en.md) cover metering, mixing, heating closure after the hold, failure handling, parameter limits and actuator behavior during step initialization. Record assumptions for partial runs. Exclude unresolved behavior from the verified scope. See [CE03–CE04](tests/acceptance_en.md).
