# PFw2 design principles

[English](principles_EN.md) | [Українська](principles_UA.md)

These nine principles guide the transition from an automation diagram and a list of functions to a PLC program. A tank inlet valve illustrates where to put control logic, how to test it and which tools to provide for commissioning.

## 1. Always plan for the scope of your project to grow.

Keep independently changing parts of an application separate. This allows the project to grow while preserving established interfaces.

### Example with one task

All equipment may initially run in one task. A later extension may require moving some equipment to a faster task. Even then, `TASK_CFG` and `TASK_HMI` serve `TASKFN`, while external clients use the physical controller's `PLC_HMI`. Separate structures cost memory and an extra copy, but adding another task will not require a new external interface.

Call `PLCFN();` before `TASKFN` at the start of each scan. The coordinator transfers the latest completed state and counter snapshot from `TASK_HMI` to `PLC_HMI` and sends controller and area commands in the opposite direction. No cross-task aggregation is needed. The model for operator areas of responsibility (`AREA`) has yet to be tested.

### Multitasking considerations

**Note.** This is an untested design for cyclic and periodic tasks.

Each additional task gets its own `TASK_CFG` and `TASK_HMI`. The coordinator `PLCFN` includes its data and distributes commands. Adding a task requires no change to the `TASKFN` interface or SCADA connections to local structures.

See [program structure](program_structure_EN.md) and [task and PLC services](../runtime/plcfn_en.md).

## 2. Every function you automate belongs to the equipment or the process.

For each function in the requirements, identify the equipment capability it provides or the process action it performs. This helps place the control logic even when a separate software block implements it.

In PFw2, a process can also aim to clean equipment, verify its operation or prepare it for maintenance. Equipment provides capabilities, and the process defines how to use them to achieve the intended result. Procedural control is one way to implement that process.

For example, opening a valve and checking its position are valve functions. Filling a tank to a specified level is a process action. The action can also involve an operator opening the valve manually.

See [equipment and process actions](../proc/README_EN.md).

## 3. Design as if you had to switch platforms tomorrow.

Imagine moving the application to a PLC from another manufacturer. Which parts of the program would have to change?

For example, a valve handler uses `TQMS` in milliseconds to monitor how long the valve takes to open. How the application reads the system clock depends on the platform. Keeping clock access in the [HAL](platform_abstraction_EN.md) lets the valve monitoring algorithm stay the same.

## 4. Don’t do by hand what you can generate automatically.

When the same information appears in several places, choose a single data source and define how to generate each representation. This helps keep a change to a valve identifier consistent across the PLC program and SCADA.

For example, a list of valves of the same type can drive the generation of PLC variable declarations, handler calls and SCADA tags. When adding a valve, update the list, regenerate the outputs and check the result.

## 5. Run independently. Coordinate through data.

Across all PFw2 components and platforms, generate each single-cycle pulse exclusively in the task that consumes it. Never pass the pulse itself between tasks. If several tasks need the same event, each generates its own pulse from shared data or a received event notification.

Call each independent handler separately. Describe their interaction in terms of the data each reads and writes. Identify who updates each value and when.

For example, a filling procedure sends an open command to the inlet valve. On its own call, the valve handler checks whether opening is permitted and updates the valve state. The procedure checks the result by reading that state. If the procedure runs first in the scan, it sees the updated state on its next call.

This arrangement allows changes to the [call order](program_structure_EN.md) and lets execution be distributed across controllers. After moving a handler, check command delivery and data age.

## 6. Think in objects. Design their interactions.

Identify each object's responsibilities, the data it needs and what other objects need to know about it. Define common behavior once for objects of the same type. Each instance keeps its own parameters and state.

For example, two valves can share a handler while having different opening time limits. Each valve uses its own CM LVL1 process variables. The filling procedure only needs to know how to issue a command and obtain confirmation that the valve is open. The valve itself monitors its limit switches and travel time.

Data structures and functions can implement these [object interactions](object_data_and_exchange_EN.md) even on a platform without classes.

## 7. Determine equipment state as an observer.

This principle applies to **operating state in basic equipment control**. Distinguish the command, the control output and the equipment's actual response. A passive state machine compares the current request with available feedback. It can also take account of the previous state and time spent in that state.

For example, the output to open a valve is energized. Until the open limit switch actuates, the open position remains unconfirmed. If the valve has no such switch and the handler estimates position from travel time, distinguish that estimate from a position confirmed by feedback.

The observer does not drive the output. This recommendation for [equipment state machines](FSM_EN.md) does not extend to procedural control state machines.

## 8. Good commissioning tools give you peace of mind.

When a valve fails to open, the commissioning engineer needs to know whether the command arrived, what prevented execution, whether the controller activated the output and what signal came back from the limit switch. The engineer should be able to answer these questions without reading the PLC code.

Show the mode, state, interlocks and diagnostics in the [operator interface](object_data_and_exchange_EN.md). For detailed checks, provide access to signal values and quality, manual control, forcing and settings as appropriate for the object. For example, the engineer can adjust the valve opening time through the parameter buffer.

## 9. Test on models first, then on the plant.

A model can reproduce both normal operation and faults that are difficult to test on a running plant. For example, the valve simulator can delay the open position signal or withhold it entirely. This lets the engineer check how the valve handler and the filling procedure respond to the same event.

The recommended [equipment simulator](../cm/lvl2_simulation_en.md) mirrors the control handler's interface, using the same parameter names, types and directions. PFw2 simulation mode substitutes input data. Output calculations continue, so simulation mode alone does not isolate physical outputs.

On the plant, verify what depends on the actual installation and mechanics, including channel assignments, direction of motion and actual opening time. See the [test documentation](../tests/README_EN.md) for plans and acceptance criteria.
