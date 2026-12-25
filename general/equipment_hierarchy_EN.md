[PFw2](../README.md) > [Models and software elements](models_working_EN.md)

# Equipment hierarchy in PFw2

[English](equipment_hierarchy_EN.md) | [Українська](equipment_hierarchy_UA.md)




**Status: Working description of the Equipment model from 23 November 2026.** Model boundaries defined; the composition of intermediate levels below is a proposal for further refinement. The document describes the concept, and not the completeness of its implementation in the software components of the framework.

## Purpose of the hierarchy

Production equipment is considered at different levels of detail. For work planning, you need an idea of ​​production sites and work centers, for the execution of the technological process — about nodes and mechanisms, and for debugging — about their signals. Hierarchy combines these representations and allows you to determine the place of each object in the system.

In PFw2, the **Equipment model** covers the entire equipment role hierarchy. It explains what we control, what the object is for, and which object it is a part of. The name Equipment is not limited to actuators or LVL2 software objects.

A role means the purpose of an object in a specific production. For example, "water supply pump" means its use in a process system. The model or manufacturer of the pump characterizes the physical device, and the type of functional unit — the method of software implementation of its control. This information is related, but answers different questions.

The complete hierarchy starts at the **enterprise**. **The top level within PFw is the work center**; levels above it show the context it belongs to. The lower limit is signal objects with a defined technological role.

## The general hierarchy of equipment

Practical criteria for selecting objects, checking their boundaries, and decomposition rules are given in [a separate document](equipment_decomposition_EN.md).

Figure 1 shows a working version of the model. The levels between the enterprise and the work center, as well as the grouping of equipment below the work center, still need to be agreed. English names are given for comparison of terms within this description; the diagram is not a declaration of conformity to a specific standard.

```mermaid
flowchart TB
    ENT["Enterprise"]
    SITE["Site"]
    AREA["Area"]
    subgraph PFW["PFw scope"]
        WC["Work Center"]
        WU["Work Unit"]
        CM["Control Modules · CM LVL2<br/>mechanisms, loops, composite CM"]
        SUBCM["Subordinate CM LVL2<br/>where needed"]
        SIG["CM LVL1<br/>technological variables — signals with a technological role"]
        WC --> WU --> CM
        CM --> SUBCM --> SIG
        CM --> SIG
    end
    ENT --> SITE --> AREA --> WC
```

Figure 1. A working version of the Equipment hierarchy and its boundaries in PFw.

Arrows show belonging in the role hierarchy. The scheme does not specify the order of program execution, the nesting of FB calls, or the required set of levels for each branch. Group names below work center do not set new numbers LVL.

### Enterprise, site, and area

**Enterprise** is the top point of the full model. It defines the general context of production, which includes work centers and their equipment.

In the proposed model, a **site** groups production by location, while an **area** separates part of a site by production purpose. For example, an enterprise may have several sites, and a site may have areas for raw-material preparation, main production, and packaging.

For PFw, these layers provide the context of the work center and can be used in navigation and integration. Their display on the general scheme does not in itself require creating a program object in PLC for each of them.

### Work center

The **Work Center** is the top level of Equipment within the PFw. At this level, equipment is considered, the joint purpose of which means a certain production work. For example, you can consider a raw material preparation center or a packaging line; exact limits are set for a specific production.

The work center sets the context of the subordinate equipment. Exactly which coordination functions, states, commands, and summary indicators belong to its program representation must be defined separately. The role model does not establish a ready-made universal FB for it.

### Work units and composite equipment

It is advisable to consider equipment below the work center in parts that have their own technological purpose. In the proposed scheme, **work unit** identifies such a part, for example, a node for preparing a mixture or packaging a product.

Inside the node there may be groups of equipment that perform a common function. If such a group is a basic control object without its own procedural control, it remains a **composite CM LVL2**, which may contain other CM LVL2 and CM LVL1 variables. The very fact of combining several mechanisms does not create a separate level above LVL2.

**Equipment Module (EM)** and **Control Module (CM)** are different ISA-88 concepts. Do not call an arbitrary aggregation of CM an equipment module. The principles of procedural control are described in [a separate section](../proc/README_EN.md); the universal representation of the EM still needs to be agreed. This diagram establishes no additional EM level.

The final names of these levels, the conditions for their allocation, the possibility of nesting and the rules for using common equipment are yet to be determined. You don't need to create an intermediate object just to populate a layer in the diagram.

### Basic control objects (LVL2)

General data, interfaces, commands, states, alarms, parameters, and simulation are described in [documents CM LVL2](../cm/lvl2_en.md). It covers the programming mechanisms of an object and its use, not just a place in a role hierarchy.

In PFw2, the division of **control modules ISA-88 (CM)** into **CM LVL2** and **CM LVL1** is preserved. Both levels belong to CM and do not have their own procedural control. The old hierarchy lost **CM LVL0**; LVL1 membership in CM was retained. The presence of states, timers or internal logic of transitions in itself is not procedural control in the sense of ISA-88.

CM may contain other CM. Therefore, the number of nesting degrees of equipment does not mean the number LVL: the composite object of the basic control and its subordinate mechanisms can belong to the same level **CM LVL2**.

At the LVL2 level, complete control objects are considered: motors, pumps, valves, control loops and other equipment with their own behavior. The object combines related signals and provides meaningful states and commands to the technological logic.

For example, for a pump, the start command, confirmation of operation, readiness and diagnostics are important. Its program element specifies how to process the command, check the result, and report failure. The higher object needs an interface to control the pump and its state, not to reproduce this logic from individual signals.

The list of LVL2 types is determined by the needs of the application. The model does not require a single, unchanging catalog of classes for all productions. The rules for building software elements are given in [the PFw2 guide](../PFw2_guide_EN.md).

### Technological variables — signal objects (CM LVL1)

Purpose, shared data, interaction with LVL2, platform and service view are described in [general document CM LVL1](../cm/lvl1_en.md). Descriptions of types: [DIVAR](../cm/divar_en.md), [DQVAR](../cm/dqvar_en.md), [AIVAR](../cm/aivar_en.md), [AQVAR](../cm/aqvar_en.md), [WIVAR](../cm/wivar_en.md), [WQVAR](../cm/wqvar_en.md), [DWIVAR](../cm/dwivar_en.md). They also cover software interfaces and algorithms, so they are used outside the description of the role model.

The lower limit of the role hierarchy is **technological variables CM LVL1 — signals with a technological role**: start command, operation confirmation, readiness, pressure at the output of the unit, etc. A signal is defined by its purpose, not by the input or output address of the controller.

```text
Water feed pump — CM LVL2
├── Start command — CM LVL1
├── Run feedback — CM LVL1
├── Readiness — CM LVL1
└── Outlet pressure — CM LVL1
```

Figure 2. Technological variables — signal objects (CM LVL1)


The `DIVAR` type represents a discrete variable, but does not itself specify a technological role. A specific instance receives it through a project assignment; connecting to the `RUN` interface means using it as a confirmation of the operation of the equipment.

The same intended signal can come through a physical contact, a network device, or a simulator. Changing the source does not change its place in the role model. Similarly, disabling a parameter's use of a signal does not automatically remove it from the hierarchy; the role is not defined by the value `STA.ENBL` alone.

Reserve variables that have not yet been assigned a technology role remain in the general variable register PLC. They can be shown in the "Reserve Variables" service group using the same instances. Such a group does not need an artificial technological object. The participation of reserves in general diagnosis requires a separate rule.

## Equipment ownership and software interaction

Program entities are processed independently, without nesting of calls according to the equipment hierarchy: the handler of the higher object does not call the handlers of the subordinate objects as a way of realizing their belonging. The interaction of these entities is expected to be performed **in the context of the same task**. Independent processing does not mean concurrent execution: a task processes entities in a fixed order that should be considered when exchanging commands and states.

This rule applies to the organization of object processing and does not prohibit auxiliary functions within their handlers. Interaction between different tasks requires a separate data exchange and agreement contract; it should not automatically be considered equivalent to single-task interaction.

The role hierarchy explains the composition of equipment. Software interaction explains through which interfaces commands, states, and values ​​are passed. Ownership of one object to another does not grant arbitrary access to its internal data.

In the PFw2 process logic, **LVL1 variables are used only in LVL2**, and other objects interact through LVL2 interfaces. Service variable viewing, diagnostics and I/O maintenance are separate mechanisms.

The signal can, by its role, belong directly to a higher object, if intermediate equipment is not needed. This does not mean the direct use of LVL1 in its processing algorithm: software processing must maintain the defined limit of LVL2. Therefore, the membership tree does not necessarily repeat the graph of program connections.

Commands, states, and parameters need to define owners and allowed change interfaces. The use of one object by several consumers does not mean the presence of several independent owners of its outputs. The exact rules of sharing and addressing in the hierarchy require further elaboration.

## Communication with other models

The procedural model describes the actions and the sequence of their execution, and the Equipment describes the objects on which these actions are performed. For example, the Fill phase uses a valve and level measurement; its use of the valve does not change the role of this equipment.

PLC, execution tasks, I/O modules, and channel addresses describe the control implementation. They do not specify technology parents for the pump or valve. These questions are considered in [abstraction models from the platform](platform_abstraction_EN.md). In PFw2, a separate level of LVL0 channel objects is not introduced.

Similarly, the technological section on the full scheme should not be automatically identified with the possible object `AREA` for the aggregation of states and alarms. The mapping between them requires a separate definition; the concept of an area alone does not make such an extension implemented. Possible extensions are described in [documentation PLCFN](../runtime/plcfn_en.md).

## Hierarchy usage on HMI

The hierarchy helps the operator move from the production context to the equipment and the cause of its condition. It is advisable to organize a view from the work center to the node, mechanism and related signals. Higher levels can be shown for context selection, and the PLC service view and reserve variables can be shown separately from the process navigation.

The final state of the group should help find the object that caused it. For example, an indication of a node malfunction should allow you to go to the faulty mechanism and its diagnosis. The signal value should be shown with the appropriate quality, forcing, or simulation context.

The presence of a role hierarchy in itself does not mean an alarm and statistics aggregation algorithm. Expanding totals to new levels requires separate accounting rules so that one object is not counted multiple times. Current PLC counters `CNTALM/CNTWRN/CNTBAD` count equipment with the corresponding alarm group active, not individual alarm bits; the new grouping should not subtly change this semantics.

## Further refinement of the model

The next stage is to agree the names and contents of the levels between the work center and LVL2, to check them on examples of different productions and to determine the rules of ownership and joint use of equipment. After that, their software representation can be established, interfaces and HMI. The design data contract and their preparation will be considered separately.

The role diagram is the basis for that refinement. It does not establish ready-made data types or automatically available behavior for each level shown.

An explanation of CM nesting and CM/EM differences can also be found in the documentation [SIMATIC BATCH, section 6.9 "ANSI/ISA-88.01 models"](https://support.industry.siemens.com/cs/attachments/109986740/sb-onlinehelp_b_en-US.pdf). The division of CM into LVL2 and LVL1 is the accepted PFw way of detailing, not the numbering of levels ISA-88.
