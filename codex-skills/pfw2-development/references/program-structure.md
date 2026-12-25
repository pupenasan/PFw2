# Program Structure and Runtime Documentation

The documentation separates equipment CM from execution services. Runtime descriptions are in `runtime/`: PLCFN, EQ_TO_PLCSTAT, and PLC statistics. Signal/equipment CM and equipment helpers remain in `cm/`; procedures and route handlers are in `proc/`. The human overview is `general/program_structure_UA.md`. These paths describe documentation organization, not mandatory source-library or task names; this reference is self-contained.

## Execution organization

Distinguish application/task organization, cyclic call order, internal handler construction, and platform source-file layout. Equipment hierarchy does not require nested handler calls. Independently invoked handlers must account for data age and command consumption.

For the current single-task aggregation pattern, call PLCFN once at the beginning of the main cycle, before equipment. It publishes completed previous-pass aggregates, refreshes context services/commands and clears accumulators. Then process inputs, equipment, and outputs. The illustrative calls are PLCFN, INPUTS1, EQ_PLC1, OUTPUTS1; those names and Machine Expert GVL organization are implementation examples, not universal identifiers.

An expanded cycle may include network preprocessing, I/O diagnostics, simulation, route/procedural coordination, interlocks and external exchange. Place each by its dependencies: input preprocessing before consumption, commands before their receiving handler, outputs after their owners. A coordinator executed before equipment may read the previous pass's state. Simulation before inputs may use the previous output command. Describe latency and external exchange publication points explicitly.

Do not call handlers a second time merely to obtain fresh state: repeated calls can consume commands twice, alter timing or double aggregation. Each equipment object contributes once per pass. Per-object memory must remain isolated even when sharing one FB instance by type. Preserve one owner per control output and clear transient commands only after intended consumption/delivery.

The current PLC snapshot and individual equipment state may represent different moments. Reusing the same PLC_CFG in multiple PLCFN calls is not task isolation. Multitask extension requires isolated contexts/accumulators, consistent snapshots, reliable command/event delivery, and owners of shared time/physical resources. A common context structure may have different servicing code. Do not present final task-context composition as settled.

## Documentation boundaries

Keep a short PLCFN integration example in its component description, linking to the overall program structure. Keep detailed testing in `tests/`. Do not equate PLCFN with a CM equipment object or folder placement with ontology classification. Device remains its separate hardware-configuration/interface model, without introducing a new LVL. HAL represents platform abstraction, not all runtime or LVL1 code.
