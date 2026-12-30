[PFw2](../README.md)

# PFw2 models and software elements

[English](models_working_EN.md) | [Українська](models_working_UA.md)

> **Deferred.** The functional model will follow the core models. This overview describes their purposes and boundaries.

## Purpose and reading approach

PFw2 is based on several related models: platform abstraction, equipment, hardware configuration and interfaces, and procedural control. They define the composition of system objects, their functions, behavior, and interaction. The models are implemented through program elements — data types, functions, function blocks, and their interfaces — supplied in PFw2 libraries or developed for a particular application.

This document is a general introduction: it explains the purpose of the models, their relationships, and their software representation. Detailed object contracts, algorithms, and platform specifics are maintained in the linked topic descriptions.

**Status: working overview.** Including an object or relationship in a model does not itself establish a ready-made software component or a verified implementation.

## PFw2 models: overview

Each model is part of the PFw concept and defines the corresponding system objects, functions, and relationships. Equipment has a process purpose and behavior, uses hardware signals, and participates in process actions. A single vertical hierarchy does not express all these relationships.

The models are connected. For example, a filling procedure uses the commands and states of a valve defined in the Equipment model, while its signals are linked to hardware interfaces defined in the Device model.

### Platform abstraction model

PFw is intended for different PLCs, where access to inputs, outputs, time, and diagnostics is organized differently. Preserving control logic when moving between platforms requires common interfaces to these capabilities and separation of their platform-specific implementation. The platform abstraction model defines common interfaces for using different PLC and runtime capabilities in PFw, and the boundary between these interfaces and their platform-specific implementation.

The abstraction boundary for hardware and runtime capabilities is referred to as **HAL** (Hardware Abstraction Layer). Its implementation may be distributed across several program elements. Equipment and procedure handlers use these interfaces. Device describes particular devices and bindings, while platform abstraction defines how PFw uses platform capabilities.

Details: [platform abstraction model](platform_abstraction_EN.md).

### Equipment model

Controlling a process plant requires representing equipment such as pumps, valves, vessels, and their groups as complete control objects. Developing, combining, and using them requires common principles for designing behavior and interfaces. The Equipment model defines these objects' process purpose, composition and hierarchical relationships, control functions, behavior, data, and interfaces. Equipment relationships and groupings are represented through a hierarchy, which is part of this model.

Equipment handlers use platform services, their technological signals are linked to Device interfaces, and procedural control uses equipment commands and states to carry out the process.

Details: [equipment model and its hierarchy](equipment_hierarchy_EN.md).

### Hardware configuration and interface model (Device)

Connecting technological variables to physical hardware requires device configuration and bindings to device data. This information is also needed for diagnostics and maintenance. The Device model therefore defines hardware device types and project instances, their composition, interfaces, and technological signal bindings.

One device can serve signals from several mechanisms; hardware composition and process equipment composition describe different aspects of the system.

During execution, process control algorithms use agreed signal interfaces and do not depend on the hardware composition description. Communication with hardware requires correct bindings, but this model does not require a separate cyclic Device handler.

Details: [Device model](device_model_EN.md).

### Procedural control model

Performing process work requires coordinated use of equipment: the order of actions, their start and completion conditions, and responses to deviations must be specified. The procedural control model therefore defines process actions, their sequence and coordination, execution conditions, and interaction with equipment.

A procedure issues commands through equipment interfaces and considers equipment states and results.

Details: [procedural control model](../proc/README_EN.md).

## Relationships between models

The models are connected through specific relationships.

- A procedure uses equipment interfaces to perform process actions.
- Equipment uses technological variables to control and monitor the process, either directly or through the interfaces of other equipment objects. Equipment's process connections are shown on a Piping and Instrumentation Diagram (P&ID).
- For exchange with physical hardware, the relevant technological variables are bound to the data of specific devices with which the PLC communicates.
- Program elements implementing these objects use common, platform-independent interfaces for access to I/O, time, diagnostics, and other PLC capabilities. The HAL boundary separates their platform-specific implementation.

## Procedural control in batch and continuous production

PFw2 extends the ISA-88 approach to continuous production work centers. In both settings, equipment provides capabilities and a procedure specifies the sequence and conditions for using them to accomplish a process task.

- In batch production, a control recipe can initiate the addition of a component to a vessel. The dosing procedure finishes when the specified mass has been delivered. Processing of the batch may continue.
- In continuous production, an operator can start a line startup procedure. Once the line reaches the target operating conditions, the startup procedure ends. Basic control maintains those conditions. Separate procedures can handle operating mode changes and shutdown without a recipe or a batch.

In both examples, `COMPLETE` means that the individual procedural element has finished its task. Whether the recipient must acknowledge the result depends on the interface agreed with that recipient. See [procedural control](../proc/README_EN.md) for transition rules.

## Program and functional elements

Models are implemented in software through data, handlers, and their interfaces. For example, valve control requires state data, a command-processing algorithm, and interaction with signals. When building such an implementation, we distinguish the work to be done, the program elements providing it, and the particular instances operating in the application. Table 1 lists the main concepts.

Table 1. Basic concepts of PFw2 software implementation.

| Concept | Meaning | Example |
| --- | --- | --- |
| Model object | An entity considered within a particular model | A filling valve, an output module, a filling procedure |
| Function | Work or a result the system must provide | Control valve position, check opening duration |
| Functional element | An identified responsibility within a software implementation | Control, diagnostics, parameterization, or information exchange |
| Program element | A unit of software implementation providing functions and interfaces | A valve handler with the required data and interfaces |
| Program type | A shared definition of representation or processing for similar instances | A data structure or function block type |
| Program instance | Particular data and state in the application | Data and processing memory for the first vessel's filling valve |

One program element may perform several functions, while one function may require several elements. For example, valve control requires a valve handler, signal handlers, and a time service. A functional element may be part of code, a separate function, or a shared service.

Data, states, commands, and interfaces are considered together with the corresponding program element. Details: [common program entities](common_program_entities_EN.md), [object data and exchange](object_data_and_exchange_EN.md), and [program structure](program_structure_EN.md).

## Worked example: filling a vessel

All blocks in Figure 1 represent program elements: procedure, valve, and signal handlers with their associated data; the software representation of device interfaces; a time service; and I/O adapters.

Arrows show commands and data passing in the indicated direction. The "static bindings" line represents the mapping of technological variables to device data fields. The "provide data exchange" line connects platform adapters to the software representation of device interfaces.

```mermaid
flowchart TB
    PH["Filling procedure handler"] -->|"command"| VLV["Valve handler and data"]
    VLV -->|"state and diagnostics"| PH
    VLV -->|"output command"| SIG["LVL1: signal handlers and data"]
    SIG -->|"input values and quality"| VLV
    SIG ---|"static bindings"| DEV["Device: I/O module interface data"]
    TIME["Time-base service"] -->|"time for duration monitoring"| VLV
    IO["Platform I/O adapters"] ---|"provide data exchange"| DEV
```

Figure 1. Program-element relationships in the vessel-filling example.

When changing an I/O module, check the configuration, bindings, and adaptation. When changing valve commands or states, also check the procedures and other programs that use them.
