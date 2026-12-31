[Center for software development using PFw2](README_EN.md)

# Demonstration plant for product preparation

[English](example_en.md) | [Українська](example_uk.md)

> **Deferred.** Final agreement on [the scope of the lifecycle method](README_EN.md) is pending.

The example shows the application of PFw on a complete technological task: from the description of the installation to the control of mechanisms, coordination of their work and subsequent changes.

**Status: initial description for processing.** The previously proposed PACFramework demonstration installation was taken as the technological basis. We are developing its software representation for PFw2; interfaces and mechanisms of the old implementation are not automatically inherited.

## Plant equipment

Figure 1 shows tanks T1 and T2, dispensers D1 and D2, the main piping, valves and instruments.

![Simplified P&ID top-fed preparation units: D1 and D2 dispensers, T1 and T2 tanks, common three-way valve, piping and instruments](media/preparation-unit-pid-compact-labels_EN.svg)

Figure 1. Simplified P&ID of the demonstration plant.

The notation of measurement functions uses the approach [ISA-5.1](https://www.isa.org/standards-and-publications/isa-standards/isa-standards-committees/isa5-1): `LT` — level transducer, `TT` — temperature transducer, `LSH` and `LSL` — upper and lower level alarms. Conventional designations are given in the legend of the figure. The working positional designations of devices and valves on the diagram do not yet mean the names of the PFw program objects or the agreed rule for naming them.

This is an overview technological diagram. Valve limit switches, signal connections to PLC and wiring details not shown here; the composition of position confirmations is given in the table below. Armature drive types are not specified. The removal of the heating agent from the casings is shown conditionally, its execution needs to be clarified. The scheme does not establish a closed circuit of temperature control. The operator representation of the new PFw2 example is developed separately.

Table 1. Equipment and instrumentation

| Equipment | Function and instrumentation |
| --- | --- |
| Tanks T1 and T2 | Each tank has fill and drain valves with open and closed limit switches, a heating valve with a 0–100% position setpoint, level measurement from 0 to 100%, temperature measurement from 0 to 100 °C and an agitator drive. |
| Dispensers D1 and D2 | Each has fill and drain valves with closed limit switches only, plus high and low level switches. |
| Shared three-way valve | Routes dispenser discharge to T1 or T2. A limit switch confirms each position. The normal route is to T1. |

The base liquid enters each tank from above through a dedicated fill valve. Ingredients also enter from above, through the shared diverter valve.

Both tanks use the dispensers. Coordinate dosing with route selection. Document shared use separately from equipment ownership.

## Process requirements

The tanks run separate recipes. Each recipe specifies the number of doses from D1 and D2, the preheat temperature and the holding time. The dispensers are full in standby. Their controls operate separately from the tank controls but coordinate with them.

The initial requirements specify the following sequence.

1. On PLC startup, close the fill and drain valves of both tanks. Check the closed limit switches and enter standby. The operator sets the recipes.
2. On Start, begin filling T1 with base liquid. At 50% level, start dosing from D1 and D2 according to the T1 recipe while filling continues.
3. At 80% in T1, open the T2 fill valve. Once it is confirmed open, close the T1 fill valve. Continue processing in T1 while filling T2.
4. At 50% in T2, start dosing according to its recipe. If the dispensers are still serving T1, wait until they finish. Close the T2 fill valve at 80%.
5. For each tank, fully open the heating valve once the fill valve is closed and dosing is complete.
6. When the product reaches the recipe temperature, hold the heating valve at 10% opening for the specified time.
7. After the hold, open the drain valve. Close it five seconds after the level falls below 1%.
8. Return to the initial state when both tanks are empty.

The operator can use "Initialize Steps" at any time to return the sequence to its initial step. The required actuator response remains open.

The initial description leaves the agitator sequence, detailed dose measurement, heating shutoff after the hold and fault responses unspecified. Clarify them before implementation.

## Using the plant throughout the lifecycle

Use the sequence above for [requirements](01_requirements_en.md). From Figure 1 identify [equipment](02_equipment_model_en.md), define [interfaces](03_interfaces_and_behavior_en.md) and assemble [master data](04_project_data_en.md). Use the [plant simulator](../examples/simulation/README_EN.md) during [implementation](05_implementation_en.md) and [verification](06_verification_and_commissioning_en.md). Revisit these artifacts when [changing the system](07_operation_and_changes_en.md).

The diagram shows the physical ingredient paths. The current model can test routing and dispenser emptying. Extend it before checking the effects of ingredients on product volume and composition.

## Limits of the current description

The original package draws on [Machine Expert](../platforms/machine-expert/README_EN.md). The [Control Expert plan](../platforms/control-expert/plan_en.md) covers verification of the updated core on this plant. Physical I/O, all software-object names and operator-screen scope still need clarification. The recipe fields are set above; the permissible limits of their values ​​have yet to be defined. The installation description alone does not mean ready classification of tanks and dispensers as CM or EM. For this we use [model Equipment PFw](../general/equipment_hierarchy_EN.md) and consider their duties in [example models](02_equipment_model_en.md).

The next job is [analysis of the task and formation of requirements](01_requirements_en.md).
