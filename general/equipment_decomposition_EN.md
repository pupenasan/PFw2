[PFw2](../README.md) > [Equipment model](equipment_hierarchy_EN.md)

# Equipment decomposition recommendations

[English](equipment_decomposition_EN.md) | [Українська](equipment_decomposition_UA.md)

Decomposing an installation into several entities makes it possible to represent it through related objects with meaningful boundaries, their own data, and clear interactions. Smaller objects make algorithms easier to develop and programs easier to debug. PFw2 decomposition principles draw largely on the equipment model rules defined in ISA-88 and ISA-95.

Besides reducing algorithmic complexity, this approach helps organize equipment control and maintenance around entities familiar to production personnel. A program is easier to understand when it works with the same objects as the people operating the plant. For example, a process algorithm can open a valve and check the result instead of processing its output, limit switches, travel time, and faults itself. This basic behavior is concentrated in the valve object and reused across its instances.

ISA-88 describes some of the rules for identifying individual objects within the available equipment. This document uses those rules and adds explanations of how to choose object boundaries and review the resulting decisions. The objects' places in the role hierarchy are described in the [Equipment model](equipment_hierarchy_EN.md), and their software construction in the descriptions of [CM LVL2](../cm/lvl2_en.md) and [CM LVL1](../cm/lvl1_en.md).

Status: working PFw2 recommendations. CM classification and the relationship between equipment and procedural control are aligned with the Equipment model. The following criteria support decisions; they do not require every object to have all the listed characteristics. Levels and their names are provided in the equipment hierarchy description. Common software representations for the work center, Unit, and EM, and rules for shared use still require agreement.

## Inputs for decomposition

An installation diagram, an operating description, and equipment and signal lists are needed. The piping and instrumentation diagram (P&ID) describes process equipment and flows; electrical diagrams and device documentation describe the available means of control and monitoring. The process sequence description helps identify which parts are used together, independently, or jointly by several consumers. Inputs are discussed further in the [requirements analysis stage](../lifecycle/01_requirements_en.md).

For each candidate object, it is useful to begin with a one-sentence explanation of its purpose: what it is, what capability it provides, and where its responsibility ends. A name on a diagram or a variable in a program is not sufficient on its own.

## Criteria and approaches for identifying an object

Decomposition may start from the installation as a whole, individual mechanisms, or a signal list, depending on the available information.

When a signal list is available, a convenient starting point is to identify technological variables (CM LVL1) — named signals with a technological role. A programmer often has an I/O or tag list before development begins. It can provide a starting point once each signal's purpose has been clarified. A technological variable's value may come from a physical input, a network exchange, or a calculation; a control value may be transmitted through the corresponding output or interface.

Signals are grouped by the mechanisms they control or monitor. For example, the solenoid command and limit signals belong to a valve represented as CM LVL2.

The criteria below then help justify which remaining equipment should be represented separately and its role: a composite CM LVL2, EM, or Unit.

Alternative starting points are illustrated in the [equipment model development description](../lifecycle/02_equipment_model_en.md#iteration-entry-options).

An object is worth identifying when it represents a coherent equipment role that needs to be used, observed, or maintained separately. The criteria in Table 1 help assess this choice.

Table 1. Criteria for identifying an equipment object.

| Criterion | What justifies identifying a separate object |
| --- | --- |
| Coherent function | It has a clear purpose and operating result |
| Own state | Its position, readiness, or operating state needs to be known separately |
| Control | It has its own commands, modes, or command execution conditions |
| Diagnostics | Faults need to be detected and recovery organized separately |
| Interface | Its signals, parameters, and interactions can usefully be grouped in one interface |
| Use | It is used independently or by several consumers |
| Operating indicators | Operating time, actuations, or throughput need to be recorded separately |

The criteria are considered together, according to the object's purpose. Not every characteristic is required: for example, a monitoring object may have no control commands, and a valve may have no separate throughput indicators.

Object boundaries should allow each object to perform its task with only the necessary dependencies on others. Their shared work is organized through clear coordination. This means functional independence, rather than a requirement to execute in separate PLC tasks.

Intermediate objects should not be created merely to fill every hierarchy level. Each identified object must be justified by its purpose and responsibility.

## Consider technological capabilities and procedural control

Decomposition requires an understanding of the process technology, the means of implementing it, and the actions those means must perform. Equipment objects are identified so that each has a clear purpose and supports a particular processing task.

An equipment object includes physical means and their associated control. Choosing its boundaries therefore requires identifying not only its mechanisms and signals but also the technological actions it can perform. For example, an equipment group may provide component dosing, while a Unit may provide a complete mixing cycle.

Equipment procedural elements describe the execution of technological actions, while procedural control ensures their execution in the defined order, taking transition and completion conditions into account. These capabilities belong to the equipment and can serve different production tasks.

Equipment procedural elements may be initiated by an operator, a coordination program, or recipe control. If a recipe is used, it defines requirements for a particular production, and its procedural part uses the corresponding equipment capabilities. A recipe is not a prerequisite for identifying an equipment object or applying procedural control. In PFw2, this approach applies to batch and other types of production.

The nature of control is therefore one of the decomposition criteria. A control module (CM) provides basic control of a mechanism or group of mechanisms without its own procedural control. Identifying an equipment module (EM) requires justification of a processing action and responsibility for performing it; identifying a Unit requires justification of a complete process stage. Merely grouping several mechanisms or having an internal state machine does not establish these classifications. Neither CM LVL1 nor CM LVL2 has its own procedural control. A composite CM may contain other CM LVL2 and CM LVL1 technological variables while remaining at LVL2.

Decomposition should establish which actions equipment performs independently, which commands and parameters it receives, and which outcome it reports. Equipment boundaries are chosen according to stable technological capabilities. Changes to the product, recipe parameters, or the order in which these capabilities are used do not, by themselves, require different equipment objects. The relationship between equipment, equipment procedural elements, and recipes is explained further in the [procedural control principles](../proc/README_EN.md).

## Distinguish equipment composition from its use

For each object, specify the equipment it belongs to. For example, a valve belongs to a dosing device. These relationships form the equipment hierarchy.

If equipment is used by several objects, it should be placed in the part of the hierarchy common to them. For example, a dosing device supplying a component to two tanks may belong to the work center containing those tanks. The dosing device is represented once, and each tank is identified as a potential user. If simultaneous use is not possible, control should provide coordination of the dosing device's occupancy.

A pipe connection does not mean that one object belongs to another. It shows where material can flow. Equipment composition, use, and material and energy flows should therefore be shown separately.

## Decomposition result

The result of decomposition is an equipment model defining each identified object's designation, purpose, technological capabilities, composition, and place in the hierarchy. The accepted classification is also recorded: CM LVL1, CM LVL2, EM, Unit, and so on. Relationships describing the use of shared equipment are recorded separately.

The model may be presented as a hierarchy diagram and a list of objects with short descriptions. These should explain why each object is identified separately, its function, and the equipment it belongs to. Questions for which there is not yet enough information remain open.

The resulting model supports subsequent definition of types, interfaces, and control algorithms. Object boundaries may be refined during this work. Decomposition is revisited if responsibility is duplicated or some required functions have not been assigned to any object.

A worked example is provided in the [description of equipment model development for the demonstration installation](../lifecycle/02_equipment_model_en.md).
