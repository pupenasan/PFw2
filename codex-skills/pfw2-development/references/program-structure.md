# Program Structure and Runtime Documentation

The documentation separates equipment CM from execution services. Runtime descriptions are in `runtime/`: PLCFN, EQ_TO_PLCSTAT, and PLC statistics. Signal/equipment CM and equipment helpers remain in `cm/`; procedures and route handlers are in `proc/`. The human overview is `general/program_structure_UA.md`. These paths describe documentation organization, not mandatory source-library or task names; this reference is self-contained.

## Execution organization

Distinguish application/task organization, cyclic call order, internal handler construction, and platform source-file layout. Equipment hierarchy does not require nested handler calls. Independently invoked handlers must account for data age and command consumption.

Call the parameterless PLCFN once before TASKFN, then inputs, equipment and outputs. See [runtime-contract.md](runtime-contract.md).

An expanded cycle may include network preprocessing, I/O diagnostics, simulation, route/procedural coordination, interlocks and external exchange. Place each by its dependencies: input preprocessing before consumption, commands before their receiving handler, outputs after their owners. A coordinator executed before equipment may read the previous pass's state. Simulation before inputs may use the previous output command. Describe latency and external exchange publication points explicitly.

Do not call handlers a second time merely to obtain fresh state: repeated calls can consume commands twice, alter timing or double aggregation. Each equipment object contributes once per pass. Per-object memory must remain isolated even when sharing one FB instance by type. Preserve one owner per control output and clear transient commands only after intended consumption/delivery.

**PFw2 multitasking is currently a theoretical design only.** Running equipment in multiple tasks with separate `TASK_CFG` instances has not been tested in practice.

Each task owns its TASK_CFG and TASK_HMI. Keep equipment logic independent of task count. See [runtime-contract.md](runtime-contract.md) for cycle order, area snapshots and command routing.

In multitask mode, explicitly pass the current task's `TASK_CFG` instance as a parameter to every handler and helper that uses it. A handler updating shared task data, such as statistics, must write to that same instance. `VAR_IN_OUT` is one way to do this.

Run the handler of each equipment instance, including CM LVL1, in exactly one task. Other tasks may read exposed fields and send permitted commands through the object's interface without running its handler again. The project developer decides whether to use the same variable in tasks with different polling periods. A faster task may read the same sample repeatedly, while a slower task may miss a brief signal change. The developer is responsible for assessing these effects and ensuring consistent value and quality readings.

## Documentation boundaries

Keep a short PLCFN integration example in its component description, linking to the overall program structure. Keep detailed testing in `tests/`. Do not equate PLCFN with a CM equipment object or folder placement with ontology classification. Device remains its separate hardware-configuration/interface model, without introducing a new LVL. HAL represents platform abstraction, not all runtime or LVL1 code.
