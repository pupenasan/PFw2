# Structure of the PFw program

[English](program_structure_EN.md) | [Українська](program_structure_UA.md)




## Purpose

Object models explain the composition of equipment and procedures, but do not define the order of execution of their program handlers. This document combines execution context, I/O, signals, technological coordination, equipment and exchange into a common program cycle.

It is about the functional organization of the application. Program names, number of files, FC/FB form, and placement of global data are implementation dependent. Examples show the way of organization; they are not a ready-made import library or a complete multitasking contract.

## Levels of code organization

Table 1. Subjects of the description of the program structure.

| Level | What needs to be defined | Where it is described in more detail |
| --- | --- | --- |
| Application and tasks | Execution contexts, periods, data owners and task interaction | This document, [PLCFN](../runtime/plcfn_en.md) |
| Task cycle | Order of calls and moment of availability of data, commands and snapshots | This document |
| A separate handler | Interface, working memory, algorithm sections and dependencies between them | [LVL1](../cm/lvl1_en.md), [LVL2](../cm/lvl2_en.md), [procedural elements](../proc/program_entities_en.md) |
| Organization of sources | Libraries, programs, frameworks, files, and platform adapters | Implementation-specific documentation |

The equipment hierarchy does not imply nesting of handler calls. The parent and child CM can be processed by independent calls in the same task. The order of these calls determines when one object will see the result of another.

## The minimum cycle of the task

For the current implementation, PLCFN is called once at the beginning of the main loop, before processing equipment. Next, input signals, equipment and outputs are processed.

```mermaid
flowchart TB
    START["Task cycle starts"] --> PLC["PLCFN: services, commands,<br/>previous-pass snapshot<br/>and accumulator clearing"]
    PLC --> IN["Acquire and process LVL1 inputs"]
    IN --> EQ["Process LVL2 equipment<br/>and contributions to PLC totals"]
    EQ --> OUT["Process LVL1 outputs<br/>and publish to I/O"]
    OUT --> END["Task cycle ends"]
```

Figure 1. The minimum task cycle PFw for the current aggregation method.

Abbreviated example of calls in Machine Expert:

```pascal
SYS.PLCFN(PLC := SYS.PLCCFG, PLCHMI := HMI.PLC1);
INPUTS1();
EQ_PLC1();
OUTPUTS1();
```

`INPUTS1`, `EQ_PLC1` and `OUTPUTS1` here denote the project programs of the respective purpose. The user must provide their declarations, bindings, and implementations. In another implementation, the same functions may be organized differently.

## Cycle expansion

A real application may include network data preparation, I/O diagnostics, routes, procedures, inter-object blocking, simulation, and external exchange. They are added by data and command dependencies, not by belonging to the documentation directory.

Table 2. Functional parts of the extended cycle.

| part | Location and dependencies |
| --- | --- |
| Fulfillment services | PLCFN prepares timestamps and general commands and publishes a preliminary summary for a new round of equipment |
| Preparation I/O | Obtaining network values, normalizing formats and diagnostics for consumption by the appropriate LVL1 handlers |
| Simulation | Compatible with LVL1 and output commands; can use the command of the previous cycle when called before inputs |
| Inputs LVL1 | Update values and quality before using equipment |
| Coordination, procedures and blocking | Forming commands to recipient handlers; read states may represent a previous pass |
| equipment LVL2 | Accepting commands, managing, diagnosing, publishing states and contributing to the drive |
| Outputs LVL1 | Processing of command values and transfer to I/O after corresponding output owners |
| Service and external exchange | It is placed with an explicit moment of reading, accepting commands and publishing; delays to the next customer are agreed upon |

There is no requirement of a uniform order between all additional parts. For example, the procedure can use the state of the route, and the route can use the states of equipment of the previous pass. Such dependencies and expected delays should be described. Re-calling an object for a "fresh state" is not a safe general solution: it can re-consume commands, change timers, or double the contribution to totals.

## Data, owners and update time

The data of each object is stored separately. Using a single instance of FB for multiple objects does not make its local variables private to each object. Isolation rules are described in the documents of the respective handlers.

Each control output has an agreed owner. Procedures and coordinators refer to the equipment interface rather than creating a second source to write to the output signal. Consumed single-cycle commands are cleared after transmission to all required receivers.

equipment adds a contribution to the drive once per pass. The next call to PLCFN posts the completed result and clears the drives. Therefore, the general snapshot of PLC and the current state of an individual object can represent different moments of the cycle. See [aggregation](../runtime/eq_to_plcstat_en.md) and [semantics of statistics](../runtime/plc_statistics_en.md).

## Several tasks

The given minimal cycle describes the coordinated execution of handlers in one task. Passing a shared `PLC_CFG` to multiple calls of the current PLCFN does not form a ready-made multitasking architecture.

Separation of tasks requires isolated contexts and drives, consistent sharing of snapshots, lossless delivery of commands and events, and ownership of common time and physical resources. The context structure can be common, but the code for its maintenance can be different. The final composition of the contexts is still being worked out; this document does not establish it.

## An example of application organization

In the main program of the considered export from 12 November 2026 after PLCFN I/O diagnostics, preparation of network values, project settings, inputs, routes, procedures, inter-object blocking, equipment, outputs and service exchange are performed. The mock program adds calling mocks before processing the inputs. A separate auxiliary task forms the time base.

This is an example of code distribution. The specific network handlers, subtask period, and routing model are not required parts of every PFw application. Multiple logical sets of equipment within the test runtime do not prove isolation of multiple physical PLCs or tasks.

## Organization of documentation

- [runtime](../runtime/README_EN.md) — execution context, PLCFN, aggregation and statistics PLC.
- [cm](../cm/README_EN.md) — CM LVL1, CM LVL2 and auxiliary mechanisms equipment.
- [proc](../proc/program_entities_en.md) — procedural and routing elements with their statuses.
- [Device](device_model_EN.md) — a separate model of hardware configuration and interfaces; it is not the new LVL.
- [HAL](platform_abstraction_EN.md) — platform abstraction model.
- [tests](../tests/README_EN.md) — individual inspection plans and procedures.

Documentation directories do not represent code execution order or new levels of role hierarchy.
