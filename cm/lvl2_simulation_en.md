[PFw2](../README.md) > [CM LVL2](lvl2_en.md)

# Simulating CM LVL2 equipment

[English](lvl2_simulation_en.md) | [Українська](lvl2_simulation_uk.md)

Model observable behavior using the agreed signals, commands and timing. Copying a target state into feedback would conceal failed transitions. The `*Sml` functions illustrate one implementation pattern.

## Mirroring the equipment interface

A separate simulator should preferably **mirror the main handler's interface**. Use the same parameter names, types and directions for identity, object data, external representation and LVL1 signals. The main handler may be an FB and the simulator a function. Return values and private working memory need not match.

Pass both handlers the same data and signal instances. A generator can then derive both calls from a single connection list and maintain them together when the type changes. Developers may choose another interface. Select signals for the equipment being modeled.

The main handler still runs control logic, readiness checks, alarms and the state machine. The simulator turns output commands into simulated feedback.

For a drive, the handler sets `CSTRT` and the model derives `RUN` from that command and the simulated conditions. The model can delay starting or stopping, or withhold feedback to simulate a fault. The main state machine evaluates the result. The simulator must never force `STRTD`, clear alarms or acknowledge commands for the controller.

### Design guidelines

- Derive the response from commands, parameters and elapsed time. Avoid dependencies on private steps or transition matrices when the external interface suffices.
- Write only the agreed model fields, even when the whole `EQCFG` or `EQHMI` structure is accessible.
- Keep separate model memory per object. Leave private handler and LVL1 memory to their owners. Document any dependency on exposed output timing.
- Mark simulated signals with `STA.SML`. The model can set input values and quality, and simulate output quality. Under the [LVL1 contract](lvl1_en.md), computed output commands still reach their channels.
- Document call order and data availability. A simulator called before input processing and equipment logic may use the previous scan's output.
- Use elapsed time between model calls. Task cycle time is suitable only when the model runs every scan of that task. Conditional or less frequent calls require separate timekeeping. Integration based on single-scan pulses can miss steps.
- Define initial values, dummy signal behavior and model limits. A simplified simulation cannot establish the behavior of the physical plant.

## Use in testing

Simulation-only code may be included for tests and omitted or commented out in the production PLC program. Keep the main control logic independent of the simulator.

Model a process within the simulator of the equipment where it occurs. A tank simulator, for example, can calculate the level from valve positions and flow rates.

## Example and verification

In the [DRV example](drv_en.md#simulation), `driveSml` mirrors `driveFB`. Its immediate response and signal marking are specific to that example.

See [LVL2 tests](../tests/lvl2_en.md) for acceptance criteria and procedures. A model description alone does not establish that tests have passed.

See also [equipment and process simulation](../general/equipment_hierarchy_EN.md#simulating-equipment-and-processes).
