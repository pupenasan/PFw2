[PFw2](../README.md) > [Models and software elements](models_working_EN.md)

# Equipment hierarchy in PFw2

[English](equipment_hierarchy_EN.md) | [Українська](equipment_hierarchy_UA.md)

Status: working description of the Equipment hierarchy in PFw2. This document describes equipment levels and the rules governing their belonging relationships. Including a level in the model does not imply that a ready-made universal software component exists to implement it. Open questions are listed at the end of the document.

## Purpose of the hierarchy

Production equipment is considered at different levels of detail. Work planning requires a view of areas and work centers; process execution requires a view of units and mechanisms; debugging requires a view of their signals. The hierarchy connects these views and helps establish each object's place in the system.

In PFw2, the Equipment model combines the equipment role hierarchy defined in ISA-95 (IEC 62264) with the physical equipment model defined in ISA-88 (IEC 61512). ISA-95 considers equipment in the context of an enterprise's production structure and manufacturing operations management, while ISA-88 details its organization and relationship to control functions. These approaches complement each other; their alignment and the comparison of their models and terminology are discussed in [ISA-TR88.95.01-2008, Using ISA-88 and ISA-95 Together](https://www.isa.org/standard/isa-tr88-95-01).

In PFw2, the Equipment model covers equipment purpose, composition, control functions, behavior, and interfaces. This document focuses on the hierarchy and relationships between objects; data, commands, modes, states, and algorithms are covered in the descriptions of the respective objects. The complete hierarchy starts at the enterprise, while the highest level within the framework's scope is the work center. The lowest level consists of technological variables — signals with a defined technological role.

A role means an object's purpose in a particular production system. For example, "water supply pump" defines its use in a process system. The pump's model and manufacturer characterize the physical device, while the function block type describes how its control is implemented in software. These details are related but describe different aspects of the object. ISA-95 models represent a particular physical object as a Physical Asset. Physical asset tracking and management are outside the scope of PFw2. Equipment role objects may nevertheless be linked to the corresponding assets for use in other activities, including equipment maintenance and repair.

## General equipment hierarchy

The work center is the highest level of equipment description within PFw2. The levels above it show where it belongs within the enterprise. Technological variables form the lowest level. Practical criteria for selecting objects, checking their boundaries, and decomposing equipment are provided in [a separate document](equipment_decomposition_EN.md).

Figure 1 shows the working arrangement of the model.

![Equipment hierarchy with examples of multiple subordinate objects](media/equipment_hierarchy.svg)

Figure 1. Equipment hierarchy illustrating multiple subordinate objects and the PFw2 scope.

Each illustrated group shows two example objects of the same type. A break in the line and three dots indicate that the list can continue; the illustrated count establishes neither a required minimum nor a maximum. Only branches needed to demonstrate different belonging relationships are expanded; the others are abbreviated. Repeated object labels are in English. Nested CM retain the LVL2 designation.

Objects of the same type are shown on common horizontal rows. Nested CM are placed lower but remain at LVL2. In this example, technological variables, VARS (CM LVL1), are shown below their corresponding CM LVL2. This does not restrict their belonging: signals serving their own functions may also belong directly to EM, Unit or Work Center.

Lines represent belonging relationships in the equipment role hierarchy. Higher-level objects are placed above their subordinate objects. Control and coordination functions between them are defined separately.

The diagram does not specify program execution order, FB call nesting, or a mandatory set of levels for every branch. It shows the equipment's production purpose and its place in the role hierarchy.

A work center may contain work units, equipment modules (EM), and control modules (CM). A work unit may also contain EM and CM, while EM contain subordinate CM. Technological variables serving their own functions may belong directly to Work Center, Unit or EM. A control module may contain other CM LVL2 and CM LVL1 signals directly. EM are distinguished by their responsibility for performing processing actions; composite CM remain basic-control objects without their own procedural control. EM do not receive a new LVL number; their concrete software representation still needs agreement.

### Enterprise, site, and area

The enterprise is the top of the complete model. This level represents an organization that brings together one or more production sites and coordinates their activities. In the Equipment model, the enterprise provides the overall organizational context to which production objects belong.

A site groups the enterprise's production facilities by a shared location. An area is a part of a site distinguished by its production purpose. For example, an enterprise may have several sites, each containing areas for raw-material preparation, main production, and packaging.

In PFw2, these levels provide the context to which a work center belongs and may be used for navigation and integration with other systems. Showing them in the diagram does not require a separate PLC software object for every enterprise, site, or area.

### Work center

The work center is the highest Equipment level within PFw2. It groups equipment intended to perform a particular production job. Examples include a plant for manufacturing intermediate products or a packaging line. Work center boundaries reflect the organization of the particular production system.

The work center is an object of manufacturing operations management. In this context, it is represented as a distinct production entity for which work is planned and recorded and operating and performance indicators are evaluated. These indicators characterize the work center as a whole.

For PFw2, the work center is the starting point for describing the Equipment model and provides the context to which subordinate equipment belongs. An overall project may include several work centers. In that case, the equipment composition and hierarchy are defined for each center, while interactions between centers and rules for using shared equipment are described separately.

ISA-95 (IEC 62264-1) defines four work center types according to the nature of the production activity:

- production unit — for continuous manufacturing of a product or intermediate product. Material enters the work center as a continuous stream and undergoes the transformations required by the process as it passes through the equipment. A continuous stream of product or intermediate product is produced at the outlet;
- process cell — for batch manufacturing of a product or intermediate product. Material is processed in separate quantities — batches. Each batch follows a defined sequence of process operations in which it is considered as a complete quantity of material;
- production line — for discrete or repetitive manufacturing. Individual items or countable units of product pass through a sequence of processing, assembly, or packaging operations;
- storage zone — for receiving, storing, moving, and issuing materials. Deliberate process transformation of the material is not intended; its required properties should be preserved during storage.

The generic term "work center" is used when the specific type is not significant to the description.

### Work units

Below the work center, equipment is considered in parts with their own technological purpose. From a manufacturing operations management perspective, individual units and mechanisms may be included in the work center without separately planning their work. For process control, however, these objects need their own identification. Their designations are used in process diagrams, operating instructions, equipment lists, and control algorithms.

ISA-95 uses the generic term "work unit" for decomposing work centers. The following names apply according to the type of production activity:

- unit — within a production unit for continuous production;
- unit — within a process cell for batch production;
- work cell — within a production line for discrete or repetitive production;
- storage unit — within a storage zone.

The Unit model is developed in ISA-88 for batch production and in ISA-106 for procedural control of continuous processes. Work Unit is the generic ISA-95 term, while Unit is the name of the corresponding work unit type.

In PFw2, the Ukrainian term "робочий вузол" denotes the generic Work Unit level, while "технологічний вузол" denotes Unit. The following explanation of decomposition uses a Unit as its example.

Unit boundaries depend on the chosen production decomposition (see [Equipment decomposition recommendations](equipment_decomposition_EN.md)). PFw2 applies the ISA-88 approach to these units: a unit groups the equipment required to perform a complete stage of the process, from its start to the intended result. The sequence of process operations and the conditions for moving between them are defined by the corresponding process procedures. For example, a mixing unit may provide a complete batch preparation cycle, from loading the ingredients to discharging the finished mixture.

### Process and control equipment (EM and CM)

The lower equipment hierarchy levels in PFw2 are based on the model defined in ISA-88.

Within a work center or work unit, groups of equipment or individual objects may perform a particular function. This may be a processing function or a control or monitoring function. When the function concerns basic equipment control, such as opening a valve, starting a drive, or checking a state, ISA-88 represents that equipment or equipment group as a control module (CM). When a processing action is distinguished, such as heating, mixing, dosing, or discharging, the process and control equipment required to perform it is grouped into an equipment module (EM).

PFw2 divides CM into two levels. This is the framework's own subdivision, rather than ISA-88 level numbering:

- CM LVL2 — objects representing various technical means with control and monitoring logic;
- CM LVL1 — technological variables, meaning signals with a technological role.

The designation `CM LVL1` is mainly used to emphasize that these objects are also Control Modules under ISA-88, although they form the lowest equipment hierarchy level in PFw2. The names `technological variables` or `VARS` are normally used instead. In the following text, the names `control module`, `Control Module`, or `CM` without a level designation therefore refer to CM LVL2.

EM may contain CM LVL2 and their own CM LVL1 technological variables. CM LVL2 may contain both technological variables and other CM LVL2. CM nesting does not create a new level: a composite object and its subordinate mechanisms remain at LVL2.

LVL2 represents complete control objects: motors, pumps, valves, control loops, and other equipment with its own behavior. An object combines related signals and provides meaningful states and commands to the process logic. Common data, interfaces, commands, states, alarms, parameters, and simulation are described in the [CM LVL2 document](../cm/lvl2_en.md). For a pump, for example, the start command, run feedback, readiness, and diagnostics are important. Its software element defines how to process the command, check the result, and report an inability to execute it. A higher-level object needs the pump's control interface and state, rather than having to reconstruct this logic from individual signals.

The required LVL2 types are defined by the application's needs. The model does not require a single fixed catalog of classes for all production systems. Rules for constructing software elements are provided in [the PFw2 guide](../guide/README_EN.md).

### Service boxes and control cabinets

An object describing a separate service box or control cabinet may be represented as CM LVL2 with its own functions, state, interface and LVL1 signals. It need not be a process mechanism: it may service power monitoring, service buttons and audible/visual signaling.

For audible/visual signaling, distinguish requests from actuator-output control. Equipment, procedures and framework services generate requests; the cabinet object services its owned signals and outputs through its type interface. A verified example passes a siren command and sounding duration to the cabinet handler. This does not establish a universal sounding pattern, priority policy or set of indicator lights for all cabinets.

Do not automatically equate a cabinet object with the PLC, the PLCCFG system context or the PLCFN coordinator. Hardware configuration belongs to the Device model; service-equipment functions and operator representation belong to the Equipment model.

### Technological variables (VARS)

Technological variables represent signals that equipment objects use for control and monitoring. These may be measured quantities, state confirmations, or control commands. They form the lowest level of the Equipment model. In Figure 2, the valve represents a CM LVL2, while the open and closed limit signals and the solenoid opening command are its technological variables. The labels name the corresponding sensors and actuator; VARS represent their signals.

![Valve and subordinate limit-switch and solenoid signals](media/control_module_valve_EN.svg)

Figure 2. A valve as CM LVL2 and its technological variables

Each technological variable has its own designation and purpose. It combines the signal value with information about its quality and state. Whether the signal is obtained or transmitted through a physical channel, network exchange, or simulator does not change its technological role.

CM LVL2, EM, Unit and Work Center may use VARS directly for their own functions. When signal handling belongs to a subordinate CM LVL2, higher-level objects use that CM's commands, states and values through its interface.

The data, types, and processing of technological variables are described in the [general VARS document](../cm/lvl1_en.md).

## Operator areas

An `AREA` is an operator's zone of responsibility. Configure `N ≥ 1` areas. The `AREA[0..N-1]` array contains `AREA_CFG` elements in `TASK_CFG` and `AREA_HMI` elements in both HMI structures. `AREAID` is the array index. For three areas the indices are 0, 1 and 2. `AREA[0]` is the default area, including in a single-area configuration. There is no mandatory total across all areas.

Assign an area explicitly at Unit level or above. A Unit without an assignment inherits its parent's area, for example from its Process Cell. An explicit zero selects the default even under a parent in another area. Without an inherited assignment the default is zero. All subordinate equipment inherits its owner's area. Each object belongs to exactly one area. A pump serving multiple units contributes only to its own area's counters. A CM LVL1 variable inherits the area of its sole owner, regardless of other consumers.

`EQ_TO_PLCSTAT` counts each source once in `TASK_CFG.AREA[AREAID]`. The default area's alarm count, for example, is `TASK_CFG.AREA[0].ACC.CNTALM`. Publish each area's counters and states in `TASK_HMI.AREA[AREAID]` and then `PLC_HMI.AREA[AREAID]`. The signaling consumer handles sound requests for its assigned areas and maps them to physical sounders.

**Status.** AREA is part of the baseline design. Its operation has not yet been tested.

## Equipment ownership and software interaction

In PFw2, each equipment object is represented by one or more software entities that include at least a processing program and its own data instance. Building a project according to PFw2 principles allows these entities to be placed in different programs and on different devices, provided that their interaction is properly organized. The following description concerns implementation within a single PLC.

Run the handler of each equipment instance, including CM LVL1, in exactly one task. Other tasks may read exposed fields and send permitted commands through the object's interface without running its handler again.

Software entities representing equipment objects are processed independently and unconditionally within their assigned task (Task in IEC 61131-3 terminology). Unconditional processing means that the handler is called on every execution of the task, regardless of the equipment's current state or mode.

Handler calls do not reproduce the nesting of the equipment hierarchy: a higher-level object's handler does not call subordinate object handlers to implement their belonging relationship. This does not prohibit calls to helper functions within a handler.

In a single task, use the call sequence to establish when data become available. A recipient may read the previous pass if its source has not yet run.

Hierarchy levels establish rules for object interaction through their interfaces: a higher-level object sends commands to a subordinate object and takes its states and modes into account in its own control logic.

EMs, Units and Process Cells can support the full range of CM LVL2 functions and additional functions suited to their roles. The equipment type design specifies which functions to include. [Aggregated basic control](FSM_EN.md) follows the rules for a composite CM LVL2.

A change in one object's mode or state may cause a change in another object's mode or state. Propagation may be downward, upward or bidirectional. The design specifies which changes propagate, under what conditions and to which objects. A design may omit propagation entirely. For example, a Unit may indicate that a valve is in manual mode while remaining in automatic mode itself.

The role hierarchy explains equipment composition. Software interaction explains which interfaces carry commands, states, and values. One object belonging to another does not grant arbitrary access to its internal data.

Each CM LVL1 variable with a technological role has exactly one equipment owner. Only the owner handles the variable at the equipment level. Other consumers may only read exposed fields and, when needed, send permitted commands through the agreed interface. The owner coordinates permitted command sources for output control, forcing and configuration changes. Access rules and existing service limits are described in [direct use of technological variables](../cm/lvl1_en.md#direct-use-of-technological-variables).

For example, a temperature measurement may belong directly to a Unit and be used by its logic without an intermediate CM LVL2 merely to forward the value. A valve's limit switches, however, remain the valve CM's responsibility: higher logic uses the mechanism state instead of duplicating its processing. Private LVL1 handler memory is not an interface for any equipment level.

Owners and permitted modification interfaces must be specified for commands, states, and parameters. Several consumers using one object does not imply several independent owners of its outputs. The exact rules for shared use and addressing within the hierarchy require further elaboration.

In PFw2, one equipment object may directly change another object's state bits, including a higher-level object changing a subordinate object's state. There is no general requirement that only the object's own handler may write its state. Such writes may be part of normal equipment interaction. Correct use should account for the bit's meaning, call order and when the object's handler recomputes or overwrites the state. Responsibility for a state does not imply exclusive write permission for one handler. Private algorithm-memory rules must not be applied automatically to every field in a state structure.

### Multitasking considerations

**Status.** Multitasking is an untested design limited to cyclic and periodic tasks.

Each task acts as a virtual PLC sharing physical resources. Give it its own `TASK_CFG`, `TASK_HMI` and `TASKFN`. `TASK_CFG.ID : UINT` is unique within the physical PLC. Zero identifies the default task and grants no coordination privileges. Other IDs range from 1 to 65535. Context service code may differ across tasks. Explicitly pass the owning task's context to every handler and helper using it, for example via `VAR_IN_OUT`. Avoid hard-coded references to `SYS.PLCCFG`. Each equipment instance, including CM LVL1, runs in exactly one task.

Each task has its own `STA.SCN1`, `PLS` and execution diagnostics. Shared values such as `NOW`, `TQ`, `TQM`, `TQMS` and `STA.SMLALL` may be copied into task contexts. Refresh `TQMS` at least once per invocation. Starting a task must not reset the common time base or retrigger another task's first scan.

Run `PLCFN` only once per scan of the slowest task with a guaranteed recurrence interval that meets HMI refresh and command latency requirements. Call it before that task's `TASKFN`. Generate or write the coordinator for the configured tasks and areas, using direct access to their named HMI structures. Local task interfaces normally remain internal. Task scheduling alone cannot guarantee delivery of short events. Handling stopped tasks or checking snapshot freshness is project-specific.

Synchronize command reads and clearing to avoid losing a concurrent write.

## Simulating equipment and processes

Use a separate simulator with an interface mirroring the equipment handler where practical. Matching arguments allow one connection list to serve both calls. The controller computes commands and the simulator models the corresponding process and feedback in the equipment where the process occurs. Simulation-only calls can be removed from production builds. See [CM LVL2 simulation](../cm/lvl2_simulation_en.md).

## Relationship between the Equipment model and other models

[Procedural control](../proc/README_EN.md) uses equipment interfaces: it sends commands and takes equipment states and modes into account. Equipment executes these commands according to its own control logic. For example, a vessel-filling procedure commands a valve to open, while the valve controls the solenoid, checks the limit switches, and reports the result.

The relationship with the [Device model](device_model_EN.md) is established by binding technological variables to device interfaces. For a valve, these are the bindings for the solenoid command and limit signals. Changing the device or its connection does not change the valve's technological purpose.

The relationship with the [platform abstraction model](platform_abstraction_EN.md) is implemented through equipment handlers' use of platform services: access to I/O, time, and diagnostics. For example, a valve handler uses the time base to monitor its opening duration. The implementation of these services depends on the platform, while the required valve behavior is defined in the Equipment model.

## Using the hierarchy on HMI

The hierarchy helps an operator move from the production context to the equipment and the cause of its state. Navigation should lead from the work center to the unit, mechanism, and related signals. Higher levels may be shown for context selection, while PLC service views and reserve variables may be presented separately from process navigation.

A group's summary state should help locate the object that caused it. For example, a unit fault indication should allow navigation to the faulty mechanism and its diagnostics. A signal value should be displayed with the necessary quality, forcing, or simulation context.

### Aggregated equipment status

In the `STA` status variable of composite CM LVL2 objects, EMs, Units and Process Cells, eight bits indicate whether any subordinate equipment entity at any depth has the corresponding condition. Each bit is the logical OR of that condition across all descendants. It clears when the last contributing condition clears.

Table 1. Aggregated STA bits for composite CM LVL2 objects, EMs, Units and Process Cells

| Bit | Name | Condition on subordinate equipment |
|---|---|---|
| 0 | `ALM` | Alarm |
| 1 | `WRN` | Warning |
| 2 | `BAD` | Bad quality |
| 3 | `FRC` | Forcing active |
| 4 | `MAN` | Manual mode |
| 5 | `BLCK` | Blocked |
| 6 | `DSBL` | Out of service |
| 7 | `SML` | Simulation active |

For example, switching a valve on tank T1 to manual sets the tank's aggregate `MAN` bit. The tank itself may remain in automatic mode. The design specifies how the equipment responds to these indications.

These positions apply to equipment summaries. Individual CM and PLC bit maps retain their own definitions. The current PLC counters `CNTALM/CNTWRN/CNTBAD` count equipment with an active corresponding alarm group, rather than individual alarm bits; new grouping must preserve this meaning.

Record an alarm at its source. Use the aggregated `STA.ALM`, `STA.WRN` and `STA.BAD` flags of higher-level equipment exclusively for control logic and HMI display. Do not use these flags to register subordinate alarms again or to compile PLC statistics. A higher-level object that generates its own process alarm accounts for it in its own alarm group. See [EQ_TO_PLCSTAT](../runtime/eq_to_plcstat_en.md) for CM LVL1 fault accounting.

Aggregate a shared equipment alarm in every unit it affects, regardless of current allocation. For example, if an `AL1` alarm on pump P1 affects Unit1 and Unit2, both units have `STA.ALM = TRUE`. P1 contributes one to `TASK_CFG.AREA[AREAID].ACC.CNTALM`. Neither unit adds the pump alarm to its own alarm groups.

### Equipment group commands

Each object handles its own area commands directly. Hierarchical propagation is a separate project decision. For example, acknowledging area 1 of a Process Cell does not acknowledge a Unit assigned to area 2.

Composite CM LVL2 objects, EMs, Units and Process Cells follow the same group command principle. A group command is issued through the parent interface for execution by subordinate objects. The design specifies the recipients, propagation depth and execution conditions for each command. Aggregating status across all levels does not imply automatic command propagation to all levels.

Acknowledgement `16#2004` and unblocking `16#2007` addressed to a composite object extend to the subordinates designated for each action. The same applies to separate reset `16#2005` if implemented. For example, acknowledging T1 includes alarms on its subordinate valves without unblocking them or affecting T2.

For example, `16#7001` addressed to tank T1 applies to forcing on its subordinate equipment. Forcing on T2 equipment remains unchanged. Group unblocking with `16#7014` does not request a PLC-wide sound reset. See the [command catalog](CMD_EN.md) for codes and verification limits.

## Own status flags of EMs, Units and Process Cells

`ALLOCATED` is 1 while an exclusive-use resource is allocated to a holder. The equipment may already be allocated while all its procedural elements are still in `IDLE`.

`PRCACT` is 1 if at least one of the equipment entity's own procedural elements is in any state other than `IDLE`. This includes all transitional states, `PAUSED`, `HELD`, `COMPLETE`, `STOPPED` and `ABORTED`. The bit is 0 when all its own procedural elements are in `IDLE` or it has none. Procedural elements of subordinate equipment do not by themselves set this bit.

For example, if one dosing module phase is in `IDLE` and the other is in `COMPLETE`, `PRCACT = 1`. The bit clears when the second phase returns to `IDLE`. Evaluate `NOT IDLE` for each element. The [WRK and NOTWRK flags](../proc/staprc_en.md) cover different groups of states.

### Possible additional flags

Table 2 suggests additional status bits for specific EM, Unit or Process Cell types. The equipment type design selects applicable flags and defines when each is set and cleared according to the equipment's process role.

Table 2. Possible additional equipment status bits for fill level and cleaning

| Flag | Meaning |
|---|---|
| `EMPTY` | No material is present |
| `FULL` | The equipment is full |
| `ISCLEAN` | The equipment is clean |
| `NEEDTOCLEAN` | The equipment needs cleaning |
| `CLEANING` | Cleaning is in progress |

## Equipment allocation

Equipment normally has a single owner established by design. For example, tank T1 controls its inlet valve. Even if several phases of T1 use that valve, it still has one owner. At any hierarchy level, this arrangement requires no allocation requests, allocation holder record or holder monitoring. Top-level equipment also needs no allocation for its own operation.

Only **common resources** need separate access coordination. They have multiple potential users, even if only one is requesting access at present. For example, the dosing module `EMDozators` can supply either T1 or T2. The following distinction applies only to common resources.

- **Exclusive-use resource**. Only one user can use the equipment at a time. PFw2 requires allocation and identification of the current holder (`OWNER`). For example, a dosing module can supply only one of two tanks at a time.
- **Shared-use resource**. Several users can use the resource concurrently. PFw2 requires neither allocation nor an `OWNER` for this case. Define compatible actions, including when one user may stop equipment that another user still needs.

Exclusive-use equipment may be allocated to another equipment entity or to a control recipe. For example, if the dosing module is allocated to tank T1, T1 remains the allocation holder even when its equipment phase issues a command. A procedural element cannot hold an allocation in its own right.

Allocation leaves the equipment hierarchy unchanged and does not establish readiness or actual operation. The [procedural model](../proc/control_model_en.md) explains these distinctions. The implementation specifies how to grant and release the resource and verify command authority.

Equipment logic handles allocation. Procedural elements and their state machine engine do not check who holds the equipment, compare allocation IDs or monitor the holder. Commands, parameters and states pass directly between recipe and equipment procedural elements. Checking access rights does not require routing this exchange through the equipment entity.

After a program writes a command and before the procedural element processes it, the equipment's allocation logic checks the sender's authority. If the sender lacks permission to issue that command, the allocation logic clears it in the target procedural element's input data.

All operator commands to equipment procedural elements, including `START`, are accepted regardless of allocation. These commands require no ID match with the current holder. The procedural state machine's transition conditions still apply.

### Exclusive-use allocation data

The common `STA` structure retains its status bits because they require little memory. EMs, Units and Process Cells without allocation retain `STA.ALLOCATED` and keep it at 0. `STA.PRCACT` is evaluated independently of allocation.

Only exclusive-use common resources need the additional allocation fields `OWNER_ID`, `BATCH_ID`, `ALLOCTM`, the request fields `REQ_OWNER_ID`, `REQ_BATCH_ID`, `REQ_ALLOCTM` and the private timestamp `T_ALLOC`. Equipment with a fixed owner and shared-use resources need no storage for these allocation data. The formula for `STA.ALLOCATED` below applies only when allocation is implemented.

A future implementation will package allocation logic and the handling of its associated data as an equipment extension with a separate group of structure fields. The implementation form remains open.

On the resource, `OWNER_ID : UDINT` identifies the equipment entity holding the allocation, and `BATCH_ID : UDINT` identifies the batch for which the resource was allocated. Zero in either field means that the corresponding identifier is absent. Equipment and batch identifiers use separate namespaces and may have the same numeric value.

Table 3. Identifying the holder of an exclusive-use resource from allocation data

| `OWNER_ID` | `BATCH_ID` | `STA.ALLOCATED` | Allocation holder |
|---|---|---|---|
| 0 | 0 | 0 | None, resource free |
| ≠ 0 | 0 | 1 | Another equipment entity with no batch specified |
| 0 | ≠ 0 | 1 | The control recipe for the specified batch |
| ≠ 0 | ≠ 0 | 1 | Another equipment entity working on the specified batch |

```iecst
STA.ALLOCATED := (OWNER_ID <> 0) OR (BATCH_ID <> 0);
```

For example, when tank T1 acquires `EMDozators` for batch 125, the dosing module stores the ID of T1 in `OWNER_ID` and 125 in `BATCH_ID`. T1 is the sole holder. When the resource is allocated directly to a control recipe, `OWNER_ID = 0` and the application must be able to identify the corresponding control recipe execution unambiguously from the batch ID.

Release clears both allocation fields. This rule applies only to the current allocation. Material contents and batch history are separate concerns.

### Allocation and release requests

The handler receives all fields of the structure together as one consistent request. The command and both identifiers must belong to the same request.

Table 4. Allocation request structure

| Field | Type | Purpose |
|---|---|---|
| `CMD` | `UINT` | Allocate the resource (`ALLOCATE`) or release it (`RELEASE`) |
| `REQ_OWNER_ID` | `UDINT` | Equipment holder ID in the request |
| `REQ_BATCH_ID` | `UDINT` | Batch ID in the request |
| `REQ_ALLOCTM` | `UDINT` | Allocation counter in seconds, updated by the holder |

For example, if tank T1 requests the resource without a batch after a request for batch 125, it sends `REQ_BATCH_ID = 0` together with the command and the ID of T1. The previous value of 125 must not carry over. The current allocation fields `OWNER_ID` and `BATCH_ID` remain unchanged on receipt alone.

If HMI communication cannot guarantee consistent delivery of the structure, a proxy can assemble a complete request and pass it to the handler in one step. The implementation selects the consistency mechanism.

### Accepting ALLOCATE

An allocation request must identify a holder. The pair `(0, 0)` represents a free resource and cannot set `STA.ALLOCATED`.

- If the resource is free, the handler accepts `ALLOCATE` and copies the requested identifiers into `OWNER_ID` and `BATCH_ID`, respectively.
- If the resource is allocated, the handler accepts a repeated `ALLOCATE` only when both `REQ_OWNER_ID = OWNER_ID` and `REQ_BATCH_ID = BATCH_ID`. The current allocation remains in effect.
- If either identifier differs for an allocated resource, the handler rejects the request and preserves both current values.

Zero participates in the comparison. For example, if T1 holds the dosing module for batch 125, a repeat request from T1 with `REQ_BATCH_ID = 0` is rejected.

### Accepting RELEASE

The handler accepts `RELEASE` when all three conditions hold:

- `REQ_OWNER_ID = OWNER_ID`
- `REQ_BATCH_ID = BATCH_ID`
- `STA.PRCACT = FALSE`

On acceptance, the handler clears both `OWNER_ID` and `BATCH_ID`, so `STA.ALLOCATED = FALSE`. If any condition fails, the handler rejects the command and leaves both identifiers unchanged.

For example, while the dosing phase is in `COMPLETE`, `STA.PRCACT` remains active. Even when both identifiers match, the dosing module can be released only once all its own procedural elements are in `IDLE`.

### Loss of the allocation holder and forced release

While an exclusive-use resource is allocated, monitoring its holder is mandatory even when both parties run on the same PLC. Upon acquiring the resource, the holder starts `REQ_ALLOCTM` at zero and increments it once per second.

The equipment field `ALLOCTM : UDINT` stores the last accepted `REQ_ALLOCTM` value in seconds. The HMI may display it. For timeout monitoring, the handler keeps only the timestamp `T_ALLOC : UDINT` in milliseconds in each instance's private memory.

On a new allocation, the handler sets `ALLOCTM := REQ_ALLOCTM` and `T_ALLOC := TQMS`. It subsequently updates both fields only when the current holder supplies a `REQ_ALLOCTM` value different from `ALLOCTM`. A repeated value does not restart the timeout. Applications may track total occupancy time separately if needed.

The default timeout for monitoring the allocation holder is 5 seconds. Since `TQMS` and `T_ALLOC` are in milliseconds, the handler uses the literal `5000` in its code. There is no separate configuration parameter for this timeout.

When the timeout expires, the handler latches loss of communication with the allocation holder as an additional alarm, `OWNERLOST`, in the equipment alarm list. The [existing acknowledgment mechanism](../cm/eqalm_ack_en.md) handles it alongside the other equipment alarms. No separate status bit is required. Restoring communication or releasing the resource does not acknowledge the alarm. If the cause persists at acknowledgment, the handler reasserts the alarm.

If equipment loses its allocation holder during operation, the programmer specifies the target state for each active phase. The recommended transition is to `ABORTING`.

When the holder can no longer issue `RELEASE`, the service command `FORCERELEASE` (`16#3003`) allows release without matching the requested IDs to the current IDs, but only when `STA.PRCACT = FALSE`. On acceptance, the handler clears `OWNER_ID` and `BATCH_ID`. When `STA.PRCACT = TRUE`, it rejects the command and preserves both values.

For example, after loss of the holder, a dosing phase enters `ABORTING` and then `ABORTED`. In both states, `STA.PRCACT = TRUE`. Forced release becomes possible once this phase and all other procedural elements belonging to the equipment have returned to `IDLE`.

## Open questions

**Deferred to the [procedural and coordination review](../proc/README_EN.md).**

The following require further agreement:

- common data and software interfaces for the work center, Unit, and EM, and their relationship with procedural control;
- coordination of concurrent use, including conflicting commands.

Criteria for selecting object boundaries are already provided in the [equipment decomposition recommendations](equipment_decomposition_EN.md). The open questions concern common contracts for implementing these objects and their interaction.
