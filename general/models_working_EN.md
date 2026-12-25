# PFw2 models and software elements

[English](models_working_EN.md) | [Українська](models_working_UA.md)




**Status: Working Concept from 23 November 2026.**

The document fixes the basis for further elaboration of framework abstractions. It is not a final specification, not a requirement to rebuild current code, and not a claim that terms conform to a particular standard.

## Why distinguish between models

The general scheme of the frame should explain both technological roles, procedures, and software mechanisms for their implementation. One vertical hierarchy does not convey all these connections: belonging to equipment, performing an action and transferring data have different meanings.

Working formulation:

> PFw describes a system through a set of related models. Framework software elements implement functions and interfaces defined in the context of these models.

Models are related views of a system. It is not necessary to create separate copies of all program objects for each view.

## Models

Described separately [physical assets and their relationships with PFw2](physical_assets_EN.md). A Physical Asset is an external model, not a framework component or an additional layer of Equipment. masterdata and other implementation descriptions may contain references to assets; this does not introduce mandatory accounting of assets in PFw2.

Working [a list of shared software entities](common_program_entities_EN.md) is the basis for detailing the functional model and descriptions of software elements. It separates common concepts from specific types of equipment and platform tools.

Table 1. Models

| Model | What she explains |
| --- | --- |
| Equipment model (role model equipment) | The entire role hierarchy: what we control, what purpose objects have and how they are related |
| Procedural model | Actions, their coordination and sequence of execution |
| [Model of hardware configuration and interfaces (Device)](device_model_EN.md) | Types and project instances of devices, hardware ownership, data interfaces and bindings of technological signals |
| Platform abstraction model | Controller and runtime capabilities, HAL limit and use of these capabilities by PFw functional elements |

This is a working list. The final composition of the models, their names and limits have yet to be clarified. The functional breakdown of software elements explains the implementation of functions in the context of these models; it does not need to be automatically declared as yet another role hierarchy.

**The Equipment model encompasses the entire hierarchical equipment role model.** LVL2 objects are considered in the context of this general model; the Equipment name does not limit it to the LVL2 level. The exact composition of the levels, their names and the rules of connections require further elaboration.

### Complete hierarchy and limits of PFw

A detailed description, a working version of the levels and examples are given in a separate document ["Equipment hierarchy in PFw2"](equipment_hierarchy_EN.md).

The complete Equipment model is given from **enterprise** to show the place of managed equipment in the overall hierarchy. **A work center is the top level of a model within PFw.** Higher levels show the context it belongs to in the full model.

```text
Enterprise
    ⋮                     higher-level context
Work Center               highest level within PFw scope
    ⋮                     subordinate role objects
Signals with a technological role
```

Figure 1. Complete hierarchy and limits of PFw


Omissions indicate levels and connections not yet defined here. The scheme fixes the boundaries of the working concept; it does not establish the mandatory passage of each branch through all levels and does not mean that the corresponding program objects have already been implemented.

## Platform abstraction model

[Device model](device_model_EN.md) separately describes hardware and device interfaces. It is related to, but does not replace, the abstraction boundary below. A separate named data type is provided for each type of device; its composition and comparison with the equipment are still being detailed.

The Device allocation is a model-specific decision and does not introduce a new LVL. Classifications according to standards and possible mappings are saved only as [thoughts](device_model_EN.md#reflections-and-questions-for-further-discussion), and not as working architecture rules.

The accepted working name is **"Platform Abstraction Model"**. The short name of the figure is **"The limit of platform dependence of PFw"**.

The model focuses on the capabilities of a specific controller and runtime, the HAL (Hardware Abstraction Layer) boundary and its interfaces, and the PFw functional elements that use these capabilities. It should not list all the functions of the framework or turn into its full functional structure.

HAL here is a concept of the limit of abstraction from the platform, and not a separate model or necessarily a single software module. On one side of the boundary are the specific I/O, diagnostics, time sources and system services; on the other — defined interfaces for their use in PFw. The implementation of the boundary can be distributed among several adapters.

`PLCFN`, `VARS` and related software entities are shown through the corresponding functional elements and only in part of their interaction with the platform:

Table 2. Platform abstraction model

| Functional element | Mapping with program entities | The subject of consideration on the scheme |
| --- | --- | --- |
| General services PLC | `PLCFN` together with `PLC_CFG` and corresponding adapters | Time, execution cycle, system diagnostics and other required platform services |
| Processing and presentation of signals | `VARS` together with functions LVL1 and bindings I/O | Receiving and transmitting values, quality and diagnostics I/O |

The `VARS` is itself a data area, so it is not identified with the entire signal processing functionality. Similarly, a complete description of PLC services includes data and interfaces, not just FB `PLCFN`.

Common abstractions and schemes are given in [description of the abstraction model from the platform](platform_abstraction_EN.md). The platform here is PLC and its runtime; field device profiles are considered separately. `TQMS` is functionally included in `PLCFN` services, even when formed by a separate program. The model shows the resulting signals and services; bindings and transformations are implementation operations. The model name does not mean that the current code already implements a completely separate HAL.

`PLCFN + PLC_CFG` conceptually serves the task and its execution context; the current implementation combines this role with level PLC. The independence of time algorithms from a fixed period of the task is achieved through the measurement of durations on a time base and has the limitation of discrete execution. Details are given in [description of the task context](platform_abstraction_EN.md#the-context-of-the-task-and-independence-from-its-period).

## Informative descriptions of software elements

An example of such a description is [CM LVL1](../cm/lvl1_en.md) and documents of its types: they combine a role in a system with data, signal processing, interfaces, and service views. References to them are used both from the role hierarchy and from the platform abstraction model.

The information model of the element is described in its documentation: data and their semantics, states, commands, parameters, signals, data owners and interaction interfaces. This is not just a list of structure fields.

We do not introduce a separate general information model or exchange model at this stage. The method of data transfer differs from their content and is described in the relevant interfaces and exchange mechanisms. A separate view of the exchange can be extracted later if necessary.

## Equipment role hierarchy limit

In framework terms, signal objects with a technology role are **CM LVL1**. Together with **CM LVL2**, in particular the compiled CM LVL2, they belong to control modules ISA-88 without their own procedural control. Only **CM LVL0** has been removed from the previous hierarchy; aggregating CM does not automatically create EM or a new LVL. Details are given in [description of the equipment hierarchy](equipment_hierarchy_EN.md).

As the lower limit, we accept signal objects with a defined role in control: for example, a start command, confirmation of operation, readiness or pressure at the output of the unit.

`DIVAR` is a type. A specific instance receives a technological role due to its design purpose. Connecting to a named equipment interface, for example `RUN`, defines the use of this signal in the equipment.

The role of the signal is preserved when the source is changed: the contact, the network device and the simulator can provide the same signal. The I/O address, register or transfer method belongs to its implementation.

```text
Pump assembly
├── Start command
├── Run feedback
├── Readiness
└── Outlet pressure
```

Figure 2. Equipment role hierarchy limit


The assigned role and current signal engagement are different. Disabling a parameter's use of a signal should not in itself remove it from the role hierarchy. The eligibility criterion should not be mechanically equated to `STA.ENBL`.

In the role model, a signal can belong directly to a higher-level object; the mandatory passage of each role branch through all levels is not established. This relationship of ownership does not allow bypassing the program interface LVL2: in the technological logic, the variables of LVL1 are used only in LVL2, and other objects interact through LVL2. Service view LVL1 is a separate mechanism. On the diagram HAL, therefore, we show LVL2 inside the group of PFw objects and connect LVL1 exactly with LVL2.

### Reserve variables

A fallback variable may have a software representation, a link to I/O, and service diagnostics, but not yet have a technological role. Such variables remain in the general register of variables PLC and can be displayed in the "Reserve variables" service group.

This group is a viewing method. It is not necessary to create an artificial technological object equipment for it. The role hierarchy and the service view use the same instance variables.

The participation of reserves in the general diagnosis of PLC requires a separate rule. This concept does not change current aggregation algorithms.

## Software and functional elements

**Software element** is a unit of framework software implementation that provides certain functions and interfaces. Its exact mapping to POU, FB, data structures or their combination still needs clarification.

**Functional element** is the allocated part of the responsibility of this implementation. For a valve software element, these parts can be control, signal processing, diagnostics, parameterization, and information exchange.

The functional element does not necessarily have to be issued as a separate FB. It can be implemented as part of the code, a separate function or a shared service.

Conformance is not limited to a one-to-one scheme: a single software element can provide multiple functions in the context of different models; one function can be implemented by several interacting software elements.

## Example: valve

In the equipment model, the valve has a technological role. Its software element implements commands, modes, states, and behaviors, and provides external states, commands, and parameter access. Data and interfaces are defined in the element description. The procedural phase uses it as an action executor; the valve itself does not become a procedural object.

```mermaid
flowchart TB
    SW["Valve program element"]
    SW --- CTRL["Control"]
    SW --- SIG["Signal processing"]
    SW --- DIAG["Diagnostics"]
    SW --- CFG["Parameterization"]
    SW --- COM["Information exchange"]
    CTRL -.->|"implements behavior"| EQ["Valve in the equipment model"]
    COM -.->|"implements interfaces"| EX["External data and command consumers"]
    PH["Phase in the procedural model"] -->|"commands"| CTRL
    CTRL -->|"state and execution result"| PH
```

Figure 3. Example: valve


Diagram diagram shows the functional responsibilities and connections to the models. It does not specify the order of calls, placement of data or mandatory separate FB. Linking specific exchange mechanisms to equipment or procedures should also not be interpreted as a technological embeddedness.

## General functional model

A separate area of further development is the general functional model of PFw. It should link framework functions, software elements, data and interfaces into a single system. Unlike the overview model HAL, its purpose is a detailed analysis of all functional responsibilities and relationships.

Such a model can be represented by several schemes with different details: general structure, signal processing, equipment control, procedures, diagnostics and information exchange. Data flows, commands, calls, and ownership should be differentiated by content. The platform abstraction model remains a separate view of platform dependencies, not a replacement for the entire functional model.

This is a direction of development, not a statement that a complete functional model has already been built.

## A framework for the PFw ontology

The repository should also serve as the conceptual basis of the PFw ontology; in the future, its presentation in the OWL format is possible. Therefore, descriptions of different models should use a consistent system of concepts, preserving the distinction between the concept and its software implementation.

For a concept, it is advisable to provide a definition, limits of application, difference from related concepts, named connections and examples. For example, a program element **implements a function**, an equipment object **has a technological role**, and a signal is **represented by a variable**. These are different relationships; they should not be reduced to the same connection "contains".

The status of the working proposal, the agreed concept and the implemented mechanism must be clearly distinguished. Decisions about specific OWL-classes, properties and publication method have not yet been made; this document does not represent a ready-made OWL-ontology.

## What still needs to be worked out

- Final names, composition and limits of models.
- Limits of a software element and a list of typical functional elements.
- Presentation of general PLC services, simulation, statistics and saving parameters.
- Relationship of ownership, use and shared maintenance.
- Mapping the concept to current structures, functions, FB and masterdata.

Further refinement of this concept does not in itself constitute permission to change the implementation.
