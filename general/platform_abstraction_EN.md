# PFw Platform Abstraction Model

[English](platform_abstraction_EN.md) | [Українська](platform_abstraction_UA.md)

Status: working conceptual model. Defines the purpose and scope of the PLC abstraction boundary and how it is represented in the framework's program entities.

## Purpose

PFw objects need input and output signals, time, and information about program execution. Different programmable logic controllers (PLCs) provide these capabilities through different addresses, formats, libraries, and system services. Porting an application requires a common representation whose meaning is preserved when the platform changes.

Here, the platform is the PLC executing the program, together with its runtime environment and input/output (I/O) subsystem.

**HAL (Hardware Abstraction Layer) is the boundary at which PLC capabilities become common PFw signals and services.** Consumers use their defined meaning without needing to know the platform-specific implementation. Common services also include software-generated first-cycle indications, square waves, and time pulses.

## PFw Platform Dependency Boundary

Figure 1 shows the PLC system and hardware at the bottom, abstraction functions within program entities in the middle, and consumers of these abstractions at the top. CM LVL2 and higher-level objects are shown as consumers of the LVL1 interface for their own signals, without exposing object internals. Arrows indicate service provision and I/O directions, rather than call order.

```mermaid
flowchart BT
    PLC["PLC system and hardware"]
    subgraph HAL["HAL — common abstractions"]
        direction LR
        TASKFN["TASKFN + TASK_CFG<br/>Time · pulses · square waves<br/>First cycle · cycle diagnostics"]
        LVL1["LVL1<br/>Input and output values<br/>Signal quality"]
    end
    subgraph PFW["PFw consumers"]
        OBJECTS["EM · Unit · Work Center"]
        LVL2["CM LVL2"]
    end
    PLC --> TASKFN
    PLC <--> LVL1
    TASKFN --> OBJECTS
    TASKFN --> LVL2
    LVL1 <--> LVL2
    LVL1 <-->|"Own signals"| OBJECTS
```

Figure 1. Common PLC abstractions and the program entities providing them.

CM LVL2, EM, Unit and Work Center may use their own LVL1 signals without knowing channel addresses or platform-specific diagnostic codes. When signal handling belongs to a subordinate CM LVL2, higher equipment uses its interface. A direct connection in the diagram denotes permitted use, not arbitrary writing: command, configuration and service-intervention ownership must be defined. The [LVL1 access rules](../cm/lvl1_en.md#direct-use-of-technological-variables) distinguish the accepted principle from existing service implementation limits. `TASKFN` services are available to consumers in the relevant task. Diagnostic access to LVL1 for debugging is a separate mechanism.

HAL is a functional boundary distributed across program entities. The figure highlights their abstraction functions; `TASKFN` and LVL1 also perform other framework functions. In the [Equipment model](equipment_hierarchy_EN.md), technological variables are considered as CM LVL1 objects with assigned roles; here, they are considered through their common signal-value and quality interface. The HAL grouping does not imply a separate program module or an additional hierarchy level.

## Abstraction Inventory

Table 1 lists the common abstractions, their representations, and the program entities. Field names connect the model to component descriptions; syntax and data layout may differ across platforms while preserving the agreed meaning.

Table 1. Common abstractions, their representations, and program entities.

| Common abstraction | Representation | Program entity |
| --- | --- | --- |
| First execution-cycle indication | `STA.SCN1` | `TASKFN` + `TASK_CFG` |
| Calendar date and time | `NOW`, `NOWns` | `TASKFN` + `TASK_CFG` |
| Millisecond time base for intervals | `TQMS` | `TASKFN` + `TASK_CFG` |
| Counter of seconds since execution started | `TQ` | `TASKFN` + `TASK_CFG` |
| Operating-minutes counter | `TQM` | `TASKFN` + `TASK_CFG` |
| Periodic square waves | `PLS.M1S`, `PLS.M2S` | `TASKFN` + `TASK_CFG` |
| One-cycle pulses at specified periods | `PLS.P100MS`, `P200MS`, `P500MS`, `P1S`, `P2S`, `P5S`, `P10S`, `P60S` | `TASKFN` + `TASK_CFG` |
| Hour-start and day-start pulses | `PLS.NEWHR`, `PLS.NEWDAY` | `TASKFN` + `TASK_CFG` |
| Current and maximum cycle time | `TSK_LTIME`, `TSK_MAXTIME` | `TASKFN` + `TASK_CFG` |
| Discrete input | `V: BOOL` | `DIFN` + `DIVAR` |
| Discrete output | `V: BOOL` | `DQFN` + `DQVAR` |
| Analog input in engineering units | `V: REAL` | `AIFN` + `AIVAR` |
| Analog output in engineering units | `V: REAL` | `AQFN` + `AQVAR` |
| 16-bit input word | `V: WORD` | `WIFN` + `WIVAR` |
| 16-bit output word | `V: WORD` | `WQFN` + `WQVAR` |
| Signed 32-bit integer input | `V: DINT` | `DWIFN` + `DWIVAR` |
| Invalid signal quality | `STA.ALBAD` | LVL1 functions + variable structures |

A square wave is a periodic logic level; a pulse indicates an event for one execution cycle. The calendar clock and the time base for measuring intervals serve different purposes.

`TQMS` functionally belongs to `TASKFN` services. Generating it in a separate program or task is an implementation choice. The first-cycle indication can also be generated in software without a PLC system flag.

## Timing Services and Execution Context

PFw2 models each task as a virtual PLC with its own scan and execution context. Virtual PLCs share the physical controller's resources. For example, each task can read the same system clock independently and store the reading in its own `TQMS`.

`TASKHAL` denotes the platform-specific portion of `TASKFN`. It may share its implementation with other services. Exchange through `TASK_HMI` and `PLC_HMI` and the coordinator `PLCFN` are outside HAL.

### Multitasking considerations

**Status.** Multitasking is an untested design limited to cyclic and periodic tasks.

Each task acts as a virtual PLC sharing physical resources. Give it its own `TASK_CFG`, `TASK_HMI` and `TASKFN`. `TASK_CFG.ID : UINT` is unique within the physical PLC. Zero identifies the default task and grants no coordination privileges. Other IDs range from 1 to 65535. Context service code may differ across tasks. Explicitly pass the owning task's context to every handler and helper using it, for example via `VAR_IN_OUT`. Avoid hard-coded references to `SYS.PLCCFG`. Each equipment instance, including CM LVL1, runs in exactly one task.

Each task has its own `STA.SCN1`, `PLS` and execution diagnostics. Shared values such as `NOW`, `TQ`, `TQM`, `TQMS` and `STA.SMLALL` may be copied into task contexts. Refresh `TQMS` at least once per invocation. Starting a task must not reset the common time base or retrigger another task's first scan.

Run `PLCFN` only once per scan of the slowest task with a guaranteed recurrence interval that meets HMI refresh and command latency requirements. Call it before that task's `TASKFN`. Generate or write the coordinator for the configured tasks and areas, using direct access to their named HMI structures. Local task interfaces normally remain internal. Task scheduling alone cannot guarantee delivery of short events. Handling stopped tasks or checking snapshot freshness is project-specific.

By default, `TQ` counts seconds since PLC startup and `TQM` accumulates PLC operating minutes. Each `TASK_CFG` instance exposes both PLC-wide counters. The first scan of an individual task does not reset the shared counters. Projects may use task-local counters instead.

Refresh `TQMS` in each `TASK_CFG` instance at least once per scan of its task. The implementation determines the time source and refresh mechanism. Consecutive readings may be identical if the clock resolution is coarser than the task period.

Each task generates `PLS` pulses locally using its own time base. Each pulse lasts one scan of that task. Periodic pulses from `P100MS` through `P60S` need not align across tasks. Synchronize `NEWHR` and `NEWDAY` across tasks using a common calendar. Each task signals the same hour or day boundary in its own scan within the first calendar minute. The exact trigger times may differ.

Timing abstractions allow durations to be measured in physical units without assuming a fixed task period. This does not eliminate discrete response times or the possibility of missing one-cycle pulses. Project requirements define the required accuracy.

Timing-service contracts, units, update rules, startup and wraparound behavior, and the status of optional fields are documented in the [TASKFN description](../runtime/plcfn_en.md). Error measurements against an independent reference and other procedures are provided in the [TASKFN tests](../tests/plcfn_en.md). This overview explains where the services fit in the model without duplicating their specification.

## Relationship with the Device Model

The [Device model](device_model_EN.md) is related to abstraction through the identification of hardware signal sources and destinations. It allows a signal that PFw uses through a common interface to be matched to a particular device and an element of its hardware interface. This mapping is needed when preparing the configuration, diagnosing faults, and maintaining the system.

For example, a valve handler uses the value and quality of a limit-switch signal through LVL1. To check the connection or locate a fault, Device information identifies the module and channel supplying that signal. The process-control algorithm uses the agreed signal interface; hardware identification is used as needed.

Device objects are not part of the platform abstraction model.

## Implementation on a Specific Platform

The model defines common signals and services used by PFw objects. Their implementation depends on the capabilities of the PLC and its runtime environment.

When porting to another platform, preserve the agreed interface semantics: values, units, quality, timing characteristics, and update rules. Detailed contracts are provided in the component descriptions, while verification criteria and procedures are in the [testing section](../tests/README_EN.md).

Related descriptions: [models and program elements](models_working_EN.md), [CM LVL1](../cm/lvl1_en.md), [TASKFN](../runtime/plcfn_en.md), [Device](device_model_EN.md), [agent rules](../codex-skills/pfw2-development/references/platform-abstraction.md).
