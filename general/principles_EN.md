# PFw2 design principles

[English](principles_EN.md) | [Українська](principles_UA.md)

> **Deferred.** The full list of principles and their rationale remain open. The principle below has been agreed.

## 1. Allow for future expansion from the outset

Keep independently changing parts of an application separate. This allows the project to grow while preserving established interfaces.

### Example with one task

All equipment may initially run in one task. A later extension may require moving some equipment to a faster task. Even then, `TASK_CFG` and `TASK_HMI` serve `TASKFN`, while external clients use the physical controller's `PLC_HMI`. Separate structures cost memory and an extra copy, but adding another task will not require a new external interface.

Call `PLCFN();` before `TASKFN` at the start of each scan. The coordinator transfers the latest completed state and counter snapshot from `TASK_HMI` to `PLC_HMI` and sends controller and area commands in the opposite direction. No cross-task aggregation is needed.

### Multitasking considerations

**Note.** This is an untested design for cyclic and periodic tasks.

Each additional task gets its own `TASK_CFG` and `TASK_HMI`. The coordinator `PLCFN` includes its data and distributes commands. Adding a task requires no change to the `TASKFN` interface or SCADA connections to local structures.

See [program structure](program_structure_EN.md) and [task and PLC services](../runtime/plcfn_en.md).
