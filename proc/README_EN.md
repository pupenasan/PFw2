[PFw2](../README.md)

# Procedural control

[English](README_EN.md) | [Українська](README.md)

> **Scope.** This chapter describes the PFw2 equipment procedural control contract. Recipe control and routing are deferred for separate review. PATH and ROUTE illustrate one implementation.

Procedural control organizes the execution of technological work: prepare equipment, perform processing, wait for the result, complete work or transfer the process to the intended state due to deviations. For example, a valve executes an open command, and a fill procedure decides when to open it, how much product to wait, and how to finish filling.

PFw separates the process sequence from basic equipment control. Procedures issue commands and read CM LVL2 states. Each CM handles its signals, diagnostics, blocking and outputs. Equipment can therefore be tested independently and process sequences can change without rewriting basic control logic.

A procedure can also verify equipment operation. For example, a valve stroke test procedure sequences opening and closing and evaluates the result using the limit switch signals. The valve CM executes commands and monitors position. The procedure runs outside the CM.

**Section status, 24 November 2026.** Here are the applicable old PACFramework principles and procedural control mechanisms, verified by static analysis of the current PFw2 export from 12 November 2026. This is not a performance report on PLC. Features of the legacy code, differences and issues of further development are listed separately. Universal recipe engine, model EM/Unit and masterdata format are not approved by this section.

## Reading guide

- This document explains the assignment, decomposition, and interaction rules.
- [Program entities of procedures and routes](program_entities_en.md) — list of data, handlers and containers, their status, example rules and navigation to 30 individual descriptions.
- [From process operations to the control program](control_model_en.md) — a complete model of phases, equipment, paths, routes and sequencers; a comprehensive example and the order of preparation of the description.
- [Equipment procedural elements](procedure_en.md) — states, steps, data, commands, modes, time and order of processing.
- [Rules of flow procedural control](flow_rules_en.md) — path boundaries, grants, sequencers, direction, shares, and HMI.
- [Features of the current implementation](implementation_en.md) — inheritance boundaries and specific code differences.
- [Inspection plan](../tests/procedural_control_en.md) — separate checks of the contract and the implementation example.

## Process actions, equipment and recipes

For a comparison of approaches ISA-88 and ISA-106, see [author's article on ISA-106 in the source collection](../general/references_EN.md#isa-106-decomposition-of-equipment-and-procedural-control). Her findings help distinguish between physical equipment, procedure specification, and software implementation; they do not represent an off-the-shelf implementation or mandatory PFw2 recipe system.

The equipment model describes what performs the work. The procedural model describes the actions and their coordination. A unit, tank, dosing unit and valve are equipment. Preparation, dosing, heating and draining are actions. Using a tank in a procedure does not classify the tank as an EM or a procedural element. See the [equipment hierarchy](../general/equipment_hierarchy_EN.md).

The procedural hierarchy comprises procedure, unit procedure, operation and phase. Select the levels needed for coordination in the application. A step identified by `STEP2` is internal to a procedural element.

An **equipment procedural element** implements an action on specific equipment, such as dosing through a particular dispenser. A **recipe procedural element** specifies how to use that capability and coordinate it with other actions. Recipe parameters define the desired result. Equipment logic determines how to achieve it.

An operator or a coordination program can run equipment phases without a recipe engine. HMI presets alone do not imply recipe management, batch tracking or execution history.

PFw2 also applies the ISA-88 distinction between equipment capabilities and procedures to continuous production work centers (Production Units). For example, line startup, a change of operating regime and shutdown can each be implemented as a procedure without a recipe or batch. This is a PFw2 design choice.

In the following, **phase** and **stage** refer to the same procedural element `phase`. The phase has a technological meaning, for example "separation with delivery to the selected receiver". The **Sequencer** executes part of its algorithm, such as running mechanisms sequentially. A separate sequencer function does not mean a separate phase with its own life cycle.

```mermaid
flowchart TB
    C["Operator or coordination program"] -->|"commands and parameters"| P["Equipment procedural element"]
    P -->|"commands"| E["CM LVL2: basic control"]
    E -->|"states and diagnostics"| P
    P -->|"state, step, time, result"| C
    E --- S["CM LVL1: technological signals"]
```

Figure 1. Interaction of procedural and basic control.

Arrows in fig. 1 show sharing, not nested calls or belonging to equipment. A procedure can use multiple CM and a shared CM to serve different jobs according to agreed access rules.

## Equipment responsibility for procedural elements

Equipment phases, operations, unit procedures and process cell procedures share the [`PROC_CFG`, `PROC_HMI` and `PROC_MACH` contract](procedure_en.md). Each level can extend it. The example does not demonstrate implementation at every level.

Each equipment procedural element belongs to a particular piece of equipment. Code can express this relationship directly without a separate equipment instance or identifier field. For example, a dosing phase belongs to the dosing unit even when different tanks request a dose.

Equipment logic sets `CMD.ENBL` separately for each of its phases based on readiness, mode, interlocks and phase compatibility. When two `START` requests arrive in the same scan, both phases may still be in `IDLE`. Checking the other phase's previous state alone cannot prevent incompatible starts. The project defines how to select one request or reject both. It also defines how each running phase responds to loss of permission.

For an [exclusive resource subject to allocation](../general/equipment_hierarchy_EN.md), equipment logic checks the sender's authority before the addressed procedural element processes a program command. Phase compatibility still matters when both requests come from the same owner. Equipment sets `STA.PRCACT` while any of its own procedural elements is outside `IDLE`.

For alarm aggregation, supported area commands and HMI display, the element inherits the equipment's `AREA`, including `AREA[0]`. No separate `AREAID` field is required in `PROC_CFG`. The `AREA` model has not yet been tested in practice.

### Multitasking considerations

**Not yet tested in practice.** Prefer running the element in the same task as its equipment. With separate tasks, the project must keep data consistent, check authority before command execution and use current activity information when releasing a resource. The core provides no dedicated synchronization mechanism.

## Construction rules

The theoretical basis combines the role representation of equipment, management through states and commands, and coordination of technological actions. In the new approach, a clear separation of **material flow model** and **algorithm of its maintenance** is added to them.

For transport and streaming applications, `PATH` describes the non-alternative part of the path and `ROUTE` the selected path from the component paths. They provide the phase and the operator with information about the readiness, position, operation and availability of equipment. The phase decides which route is needed and what to do next. The start or stop sequencer transmits CM LVL2 commands and monitors their execution.

Thus, state aggregation works even without a running phase. Launch phase involves preparation, right of use, direction setting, agreed sequence and validation. This division is explained in [description of the control model](control_model_en.md). It is applicable to the relevant class of installations; `PATH/ROUTE` does not require heating, stirring or any other procedure.

Theory and proven practice agree at the level of this division of responsibility. Differences of the common driver are given in [implementation description](implementation_en.md). Fixing them and finalizing the recipe model are separate works.

1. **Describe the technological goal.** For each procedural element, specify the result, equipment, starting conditions, parameters with units, termination conditions and reactions to deviations. The name of the function or the list of steps does not replace this description.
2. **Separate life cycle and process steps.** State indicates whether an element is running, executing, holding, or terminating; step explains the current action within the state. The common engine serves the life cycle, the applied logic — actions and their conditions.
3. **Process independently and cyclically.** Each instance activated in the application is processed in each cycle of its task, also in `IDLE`, `HELD`, `STOPPED`, and other states. The top routine coordinates the bottom routine through data and commands, rather than conditionally calling it only at runtime. This rule does not prohibit calling a helper function inside a handler.
4. **Keep separate instance memory.** One type of algorithm can serve multiple instances with separate `CFG`, HMI and parameters. Do not treat a single state structure as two independent procedural elements.
5. **Consider cycle order.** Determine when commands are generated, when they are consumed by equipment, and when the procedure sees confirmation. Interaction through another task or PLC requires a separate data delivery and timeliness contract.
6. **Manage through the equipment interface.** The procedure commands the CM and checks its states. It does not replace the CM diagnostics and does not record physical outputs bypassing basic control. Sending a command is not confirmation of its execution.
7. **Distinguish between startup prerequisite and runtime response.** `ENBL` enables startup. Loss of readiness after start-up must separately cause the intended hold, stop or other response; removing the permission itself doesn't do the job.
8. **Differentiate termination methods.** Regular termination, pause, hold, controlled stop, and interruption have different technological purposes. For each method, describe equipment commands, result control, and continuation conditions. The final state of the machine by itself does not prove the actual state of the mechanisms.
9. **Denote transition mode.** Procedure manual mode and CM manual mode are different things. Allowed omission of a step condition must be explicitly described; protective blocking equipment retains its own effect.
10. **Reconcile shared equipment.** Before managing a shared resource, check the right of use; before release — completion of necessary actions. The specific reservation method is part of the application. The presence of `ROUTE`/`PATH` in the example does not make them mandatory PFw objects.
11. **Make execution observable.** Output status, step content, time, mode, availability of commands, and reason for wait or rejection. Set the method of fixation for the log of transitions; polling HMI does not guarantee to capture a short state.
12. **Verify recovery separately.** Describe PLC first start, item restart, resume after pause and hold, resource failure, and loss of communication. Do not assume automatic continuation from an arbitrary saved step.

## Decomposition and parallel work

## Scope of inherited features

A separate step is appropriate if the action has its own start and end conditions, independent control of pause or stop, or is reused in different process operations. Small commands to one mechanism can remain steps of such a stage.

In the basic procedural engine, the `STEP2` stores one current step. If several branches need to be followed independently, they are represented by separate procedural elements and the results are coordinated. Parallel commands of several CM within one step are possible: the transition is waiting for a common condition. This does not mean that there are several independent execution positions in one `STEP2`.

For the T1/T2 demo unit, the individual actions of dosing, filling, heating and draining and cooking coordination can be considered. The D1/D2 dispensers and the common valve are not duplicated in equipment just because they are used by both tanks. The concrete decomposition of this example remains working; this approach does not validate new types, masterdata fields, or node classifications. See [sequence of application of PFw](../lifecycle/README_EN.md).

## HMI and support

For the operator, next to the status, the action should be shown: "valve opening is expected", "heating to setpoint", "resource occupied by other work". The same step number without a description does not provide enough information to make a decision.

The availability of the buttons reflects the validity of the command, but the final acceptance is checked by PLC. Mode change, manual transition and restart should be registered together with the procedural element and its step. The logging mechanism depends on the system; frame status does not automatically mean magazine availability.

The parameters of the procedure should be given by their content and units, with permissible limits and the moment of application. Service names such as `PARA1` do not replace the "dwell time, s" signature. If the parameter can be changed during operation, it must be explained whether the change takes effect immediately, from the next step, or from a new run.

## Limits of inheritance and further development

PFw2 retains the separation of application logic from the state engine, cyclic execution, observable states and steps, startup and shutdown sequences, and transition modes. The example equipment phases illustrate project-specific applications of these mechanisms.

Historical examples cover recipe coordination, equipment allocation, formulas and archiving. Control recipe execution, batch association and result exchange in PFw2 remain deferred.

## Checks

Criteria, initial conditions, procedures and fixation of results are given in [plan of procedural control checks](../tests/procedural_control_en.md). It separates requirements for behavior and verification of specific code. The static analysis on which this section is based is not a substitute for these tests.
