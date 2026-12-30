[Center for software development using PFw2](README_EN.md)

# 1. Analysis of the problem and formation of requirements

[English](01_requirements_en.md) | [Українська](01_requirements_uk.md)

> **Deferred.** Final agreement on [the scope of the lifecycle method](README_EN.md) is pending.

The purpose of the analysis for the PLC programmer is to find out the composition of the installation, the available signals and the desired behavior and prepare the basis for the decomposition and design data. We accept the information already specified in the original problem as inputs; we write down contradictions and issues that need to be clarified separately.

**Status: working description.** Demo initial conditions have been carried over from the original task; the software representation of PFw2 and open issues are still being worked out.

## What a programmer gets

Table 1. What a programmer gets

| Input materials | What do we take from them? |
| --- | --- |
| Description of the task, TK, technological sequence, recipes | Purpose, functions, modes, transition conditions, parameters and restrictions |
| P&ID, process diagram or automation diagram | Apparatus, mechanisms, measurements, flows and common equipment |
| Basic electrical diagrams and connection diagrams | Command method, content of signals, hardware blocking and connection to the PLC |
| List of I/O, passports of devices and mechanisms | Signal composition, ranges, units, confirmations, characteristics and diagnostics |
| Composition of PLCs and networks, exchange descriptions | Resources, addressing, interfaces of adjacent systems |
| Requirements for the operator, alarm, stop and recovery | Commands, displays, response to violations, and restart conditions |

The materials complement each other and can be added gradually. It is important for everyone to know the current edition. Upgrading also requires current programs and actual status information. We do not require ready-made masterdata as input.

The list of I/O and the PLC map are not necessarily ready at the beginning of the analysis: they can be formed and refined at later stages. [PLC layout and hardware bindings](hardware_configuration_en.md) considered as a separate work with a flexible place in the sequence.

## Iteration entry options

- A new task: clarify the purpose and boundaries of one fragment, even if the rest of the materials are not yet ready.
- Changing an existing system: We analyze the new requirement and its impact using the current specifications and program.
- Issue during validation: Clarifying expected behavior and success criteria before fixing.

The result may be an agreed requirement for one mechanism or scenario; a complete description of the entire installation is not required for this.

## Analysis of the demonstration installation


We use [description of installation with P&ID and technological sequence](example_en.md). The initial task already sets the following composition:

Table 2. Analysis of the demonstration installation

| equipment or measurement | Quantity | Known properties and signals |
| --- | --- | --- |
| Inlet and drain valves T1/T2 | 4 | Each has the limit switches "open" and "closed" |
| Inlet and drain valves D1/D2 | 4 | Each has only the ending "closed" |
| Common three-way valve | 1 | The statements "on T1" and "on T2" are confirmed by limit switches; normal position — "on T1" |
| Heating valves T1/T2 | 2 | Opening task 0–100% |
| Mixers T1/T2 | 2 | Availability of drive is given; participation in the cycle needs clarification |
| Level measurement T1/T2 | 2 | Range 0–100% |
| T1/T2 temperature measurement | 2 | Range 0–100 °C |
| Level alarms D1/D2 | 4 | Upper and lower levels of each dispenser |

So, from the initial condition, we already get 18 discrete control signals: 14 valve limit switches and 4 level indicators. Separately, four analog measurements and control effects are required for valves and agitators. This is an initial list by technological purpose; we specify the number of physical outputs, additional drive signals and addresses according to equipment diagrams and documentation.

The behavior is also partially set: each tank has a recipe, waiting dispensers are full, T2 expects occupied dispensers. Levels 50% and 80% participate in filling and dosing, heating and holding are performed according to the recipe, draining is completed with a delay of 5 s after the level drops below 1%. The complete sequence is given in the installation description.

During the analysis, we check the compliance of the actions with the available signals: for example, the closing of the dispenser valve can be confirmed by the limit switch, and the absence of this signal in itself is not a confirmation of full opening.

## What we pass on

Table 3. What we pass on

| Analysis result | Further use |
| --- | --- |
| List of devices, mechanisms and measurements with purpose and quantity | [Decomposition](02_equipment_model_en.md): definition of objects, boundaries, types and instances |
| Material links, sharing of D1/D2 and switching valve | Decomposition: belonging separately from use and coordination |
| Composition of commands and confirmations, ranges and units of signals | The initial masterdata records, which we specify during [definition of interfaces](03_interfaces_and_behavior_en.md) |
| Recipe, Thresholds, Timing and Sequence | Designing behavior and distribution of parameters between objects and technological algorithms |
| Known hardware connections and characteristics | Hardware bindings and properties of signals in design data |
| Open questions and assumptions | Clarification of relevant decisions before their implementation |

Known lists and characteristics can already be captured as initial masterdata artifacts. When decomposing and defining interfaces, we supplement them with types, instances, and connections; the final classification of all objects is not yet necessary at this stage. U [section 4](04_project_data_en.md) collate and verify accumulated data before deployment. Specific types of LVL2 are developed according to [principles of PFw](../cm/lvl2_en.md) or use from an additional library.

For example, it remains to clarify the participation of stirrers, the details of the dose measurement cycle, the closing of heating after exposure, the response to failures and the "Initialization of steps" command. Physical interfaces and addressing have also not yet been defined. Limits, ranges and conditions of the cycle, already given in the original problem, do not need to be redefined.
