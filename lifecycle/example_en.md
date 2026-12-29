[Center for software development using PFw2](README_EN.md)

# Demonstration installation of product preparation

[English](example_en.md) | [Українська](example_uk.md)

> **Deferred.** Final agreement on [the scope of the lifecycle method](README_EN.md) is pending.

The example shows the application of PFw on a complete technological task: from the description of the installation to the control of mechanisms, coordination of their work and subsequent changes.

**Status: initial description for processing.** The previously proposed PACFramework demonstration installation was taken as the technological basis. We are developing its software representation for PFw2; interfaces and mechanisms of the old implementation are not automatically inherited.

## Composition of the installation

In fig. 1 shows tanks T1/T2, dispensers D1/D2, main piping, fittings and instruments. The scheme is made in vector format SVG using the principles of P&ID. It is possible [open separately to enlarge](media/preparation-unit-pid-compact-labels_EN.svg).

![Simplified P&ID top-fed preparation units: D1 and D2 dispensers, T1 and T2 tanks, common three-way valve, piping and instruments](media/preparation-unit-pid-compact-labels_EN.svg)

Figure 1. Simplified P&ID product preparation demonstration plant.

The notation of measurement functions uses the approach [ISA-5.1](https://www.isa.org/standards-and-publications/isa-standards/isa-standards-committees/isa5-1): `LT` — level transducer, `TT` — temperature transducer, `LSH` and `LSL` — upper and lower level alarms. Conventional designations are given in the legend of the figure. The working positional designations of devices and valves on the diagram do not yet mean the names of the PFw program objects or the agreed rule for naming them.

This is an overview technological diagram. Valve limit switches, signal connections to PLC and wiring details not shown here; the composition of position confirmations is given in the table below. Armature drive types are not specified. The removal of the heating agent from the casings is shown conditionally, its execution needs to be clarified. The scheme does not establish a closed circuit of temperature control. The operator representation of the new PFw2 example is developed separately.

Table 1. Composition of the installation

| part | Purpose and equipment |
| --- | --- |
| Tanks T1 and T2 | In each tank: intake and drain valves, each with end caps "open" and "closed"; heating agent supply valve with the task of opening 0–100%; measuring level 0–100% and temperature 0–100 °C; agitator drive |
| Dispensers D1 and D2 | In each dispenser: intake and drain valves, each only with the end "closed"; signaling devices of the lower and upper levels |
| Common three-way valve | Supply direction from dispensers to T1 or T2; the endings of the provisions "on T1" and "on T2"; normal position — "on T1" |

The base is fed into each tank from above through a separate set valve. Components from the dispensers also come from above, through a common diverter valve.

Dispensers are used for both tanks. Their work requires coordination with the choice of direction of supply. Shared use is shown separately from the ownership of equipment in the hierarchy.

## Technological task

Products are prepared in tanks according to separate recipes. The recipe for each tank contains the number of doses of components from D1 and D2, preheat temperature and holding time. Dispensers in standby state are full. Their control is separate from, but coordinated with, tank control.

The initial task sets the following sequence:

1. After starting the PLC, close the intake and drain valves of both tanks, check the limit switches "closed" and go into standby mode. The operator sets recipes.
2. Open the base set in T1 using the "Start" command. At the 50% level, start dosing with D1/D2 according to the prescription, continuing the set.
3. At the 80% level in T1, open the set in T2. After confirming the opening of the T2 set valve, close the T1 set. Further cooking in T1 and filling in T2 are done in parallel.
4. At the level of 50% in T2, start dosing according to his prescription. If dispensers are busy for T1, wait for them to complete. At the level of 80% in T2, close its dial valve.
5. For each tank, after closing the set and finishing dosing, fully open the heating valve.
6. After the recipe temperature is reached, leave the heating valve open at 10% for the holding time.
7. After waiting, open the drain. After 5 s after the level drops below 1%, close the drain valve.
8. When both tanks are empty, return to the initial state.

An "Initialize Steps" command is also provided to return the sequence to the initial step at any time. Actions of executive mechanisms during this command need to be clarified.

The involvement of agitators in the cycle, the detailed sequence of measuring the dose, the moment of closing the heating after exposure and the response to failures are not disclosed in the initial description. We are working on these issues in the meantime [problem analysis](01_requirements_en.md). We consider the place of the technological sequence in the program separately from the basic control of the mechanisms.

## Using the plant throughout the lifecycle

Use the sequence above for [requirements](01_requirements_en.md). From Figure 1 identify [equipment](02_equipment_model_en.md), define [interfaces](03_interfaces_and_behavior_en.md) and assemble [master data](04_project_data_en.md). Use the [plant simulator](../examples/simulation/README_EN.md) during [implementation](05_implementation_en.md) and [verification](06_verification_and_commissioning_en.md). Revisit these artifacts when [changing the system](07_operation_and_changes_en.md).

The diagram shows the physical ingredient paths. The current model can test routing and dispenser emptying. Extend it before checking the effects of ingredients on product volume and composition.

## Limits of the current description

[Machine Expert](../platforms/machine-expert/README_EN.md) is the first reproduction platform; the process task remains shared across platforms. Physical I/O, all software-object names and operator-screen scope still need clarification. The recipe fields are set above; the permissible limits of their values ​​have yet to be defined. The installation description alone does not mean ready classification of tanks and dispensers as CM or EM. For this we use [model Equipment PFw](../general/equipment_hierarchy_EN.md) and consider their duties in [example models](02_equipment_model_en.md).

The next job is [analysis of the task and formation of requirements](01_requirements_en.md).
