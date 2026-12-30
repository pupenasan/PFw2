# Structure of the PFw program

[English](program_structure_EN.md) | [Українська](program_structure_UA.md)

## Purpose

Object models explain the composition of equipment and procedures, but do not define the order of execution of their program handlers. This document combines execution context, I/O, signals, technological coordination, equipment and exchange into a common program cycle.

It is about the functional organization of the application. Program names, number of files, FC/FB form, and placement of global data are implementation dependent. Examples show the way of organization; they are not a ready-made import library or a complete multitasking contract.

## Levels of code organization

Table 1. Subjects of the description of the program structure.

| Level | What needs to be defined | Where it is described in more detail |
| --- | --- | --- |
| Application and tasks | Execution contexts, periods, data owners and task interaction | This document, [TASKFN and PLCFN](../runtime/plcfn_en.md) |
| Task cycle | Order of calls and moment of availability of data, commands and snapshots | This document |
| A separate handler | Interface, working memory, algorithm sections and dependencies between them | [LVL1](../cm/lvl1_en.md), [LVL2](../cm/lvl2_en.md), [procedural elements](../proc/program_entities_en.md) |
| Organization of sources | Libraries, programs, frameworks, files, and platform adapters | Implementation-specific documentation |

The equipment hierarchy does not imply nesting of handler calls. The parent and child CM can be processed by independent calls in the same task. The order of these calls determines when one object will see the result of another.

## Minimum single-task cycle

Even in a single-task application, `TASKFN` owns the task context `TASK_CFG` and local interface `TASK_HMI`. External clients, including peer PLCs, use one `PLC_HMI` per physical controller. They do not normally access local task structures.

Call the public, parameterless project POU `PLCFN();` once at the start of the scan, then call `TASKFN`. The coordinator publishes the last completed task snapshot and delivers incoming commands. The task handler accepts those commands, updates time and diagnostics, saves the previous pass's area totals in `*_PERM` and `TASK_HMI`, and clears the working accumulators. Input processing, equipment and output processing follow. A contribution from scan `k` reaches `TASK_HMI` in `k+1` and `PLC_HMI` in `k+2`. Client polling adds its own delay.

The earlier parameterized Machine Expert block `PLCFN` combines both roles in one `PLC_CFG` with a flat `PLC_HMI`. Its code illustrates the previous implementation.

Contributions are grouped by `AREAID` in the task’s `AREA` array. Even a single area uses `AREA[0]`. AREA has not yet been tested.

The platform-specific part of `TASKFN` is called `TASKHAL`. A separate POU is optional. A reusable `AREAFN` can handle one area per call.

```mermaid
flowchart TB
    START["Task scan starts"] --> PLC["PLCFN() · publish snapshot and distribute commands"]
    PLC --> TASK["TASKFN · time, commands, area snapshots and clearing"]
    TASK --> IN["Acquire and process LVL1 inputs"]
    IN --> EQ["Process equipment and accumulate contributions by area"]
    EQ --> OUT["Process LVL1 outputs<br/>and publish to I/O"]
    OUT --> END["Task cycle ends"]
```

Figure 1. Minimum PFw2 scan sequence.

Earlier Machine Expert example with a combined service block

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
| Runtime services | `PLCFN` coordinates external exchange. `TASKFN` updates local services and area snapshots before equipment runs. |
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

Count each equipment source once per pass in its area. Data consumed before the producer runs belong to an earlier pass.

## Multitasking considerations

**Status.** Multitasking is an untested design limited to cyclic and periodic tasks.

Each task acts as a virtual PLC sharing physical resources. Give it its own `TASK_CFG`, `TASK_HMI` and `TASKFN`. `TASK_CFG.ID : UINT` is unique within the physical PLC. Zero identifies the default task and grants no coordination privileges. Other IDs range from 1 to 65535. Context service code may differ across tasks. Explicitly pass the owning task's context to every handler and helper using it, for example via `VAR_IN_OUT`. Avoid hard-coded references to `SYS.PLCCFG`. Each equipment instance, including CM LVL1, runs in exactly one task.

Each task has its own `STA.SCN1`, `PLS` and execution diagnostics. Shared values such as `NOW`, `TQ`, `TQM`, `TQMS` and `STA.SMLALL` may be copied into task contexts. Refresh `TQMS` at least once per invocation. Starting a task must not reset the common time base or retrigger another task's first scan.

Run `PLCFN` only once per scan of the slowest task with a guaranteed recurrence interval that meets HMI refresh and command latency requirements. Call it before that task's `TASKFN`. Generate or write the coordinator for the configured tasks and areas, using direct access to their named HMI structures. Local task interfaces normally remain internal. Task scheduling alone cannot guarantee delivery of short events. Handling stopped tasks or checking snapshot freshness is project-specific.

For each nonzero controller or area command, `PLCFN` writes the code once into every task's matching local HMI field, regardless of previous contents, and clears the external field. A zero external field leaves the local fields unchanged. Each `TASKFN` consumes its own copy. Synchronize reading and clearing in the project to avoid losing a concurrent write. If a slow task misses a superseded command, the operator or peer application can check `STA` and retry when permitted. The contract provides no client arbitration or guaranteed delivery.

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
