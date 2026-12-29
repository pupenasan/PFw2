# Machine Expert plant example with simulator

[English](example_en.md) | [Українська](example_uk.md)

## Purpose and readiness

The example implements the shared [product-preparation task](../../lifecycle/example_en.md): tanks T1/T2, dosers D1/D2 and the shared tank-selector valve. Its initial project provides a prepared model execution environment into which users import the library and deploy control through [either route](deployment_en.md).

**Status: the shared ST model and interface already exist in the repository; the native initial Machine Expert project with configuration and simulator has not yet been prepared.** Model availability does not establish import or complete-example readiness.

## Project basis

Model source: [plant.st](../../examples/simulation/plant.st); explanation: [plant simulation](../../examples/simulation/README_EN.md). Keep one editable model source. Generate platform imports from it rather than independently editing algorithm copies.

The initial project must contain a simulation target device/runtime, task configuration, model POUs and instance, I/O buffers and control integration points. Record device, runtime and library versions after actual project restoration and compilation. Keep simulated I/O separate from physical I/O.

Create dependencies in this order: `smValve`, `smLevelCyl1`, `smTankT`, then `smObject1`, followed by `smOutputs` and `smInputs` wrappers. One `smOutputs` owns the sole plant-model instance; avoid accidentally creating a second parallel plant.

## Interface and cycle

Table 1. Current model interface arrays

| Data | Type and bounds | Purpose |
| --- | --- | --- |
| `DQ` | `ARRAY[1..11] OF BOOL` | Discrete actuator commands |
| `AQ` | `ARRAY[0..1] OF INT` | Analog heating commands |
| `DI` | `ARRAY[0..19] OF BOOL` | Limit switches, level switches and mixer feedback |
| `AI` | `ARRAY[0..3] OF INT` | T1/T2 levels and temperatures |
| `DIFRC`, `AIFRC` | BOOL arrays matching input bounds | Hold individual inputs for test stimulus |

Call the model every 100 ms: `smOutputs`, then `smInputs`. Apply `INIT` on the initial call; dosers are empty afterward. Control must fill them to reach the process standby condition with full dosers. Control-step initialization must not silently reset the model's physical state.

Explicitly define when control reads inputs and when the model consumes output commands. If model and control use different tasks, provide coordinated exchange and buffer ownership; shared access alone does not guarantee a consistent snapshot. Such separation does not establish multiple PLCFN contexts.

Model level 0…10000 represents 0…100 %, temperature uses hundredths of °C and heating demand spans 0…10000. Input state and quality are separate mechanisms; arrays alone do not provide a Device diagnostic interface. `RawDI`/`RawAI` remain model sources; individual simulator-input forcing differs from LVL1 forcing.

## Example limits and verification

The model supports sequence and signal verification, not complete recipe material balance: doser discharge is not added to tank volume. The two mixer speed references in masterdata have no separate analog channels in the current model. Keep these differences explicit during [data adaptation](masterdata_en.md).

Shared model criteria: [port verification](../../tests/simulation/plant_en.md). Platform project restoration, model execution and both deployment-route procedures/results belong in [tests](tests/README_EN.md).
