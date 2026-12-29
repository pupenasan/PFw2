# PFw2 platform decisions for Machine Expert

[English](implementation_en.md) | [Українська](implementation_uk.md)

> **Example scope.** The parameterized `PLCFN` and global `SYS.PLCCFG` belong to the earlier implementation. Its tests do not validate [separate task and coordinator services](../../runtime/plcfn_en.md) with AREA.

## Purpose and boundaries

The package supplies PFw2 components for EcoStruxure Machine Expert / Logic Builder. Its basis is the implementation verified at an operating site with M251/M262-class controllers. Shared contracts remain in [PLCFN](../../runtime/plcfn_en.md), [LVL1](../../cm/lvl1_en.md), [LVL2](../../cm/lvl2_en.md) and [program structure](../../general/program_structure_EN.md).

**Status: initial platform decisions and dependencies checked by static inspection. [Code, text views and whole XML](library_en.md) are now produced; IDE import and compilation remain unverified.** Record IDE, compiler, runtime, library and target-device versions in package verification. An internal build number in PLCopen export is not a complete environment description.

## Data and handlers

Represent structures as named DUTs and handlers as supported POU forms. Preserve verified FUNCTION, FUNCTION_BLOCK and PROGRAM forms during initial extraction; changing a POU form is a separate interface change. Existing `EQ_TO_PLCSTAT` is a parameterized PROGRAM and `PLCFN` is a FUNCTION_BLOCK. Do not silently convert them by analogy with another environment.

Equipment-instance data, global contexts and private FB memory have identified owners. Library types are separate from plant instances. Populate application signal/equipment containers from masterdata; do not include the source plant's equipment list in the shared library.

Preserve the existing `SYS.PLCCFG` global-context model for initial extraction. Direct references are permitted implementation dependencies: supply the required declaration and explain initialization. This is not an isolated multitask model. Replacing the global context with a parameter is not an extraction prerequisite.

## System dependencies

Table 1. Dependencies confirmed by source-export inspection

| Component | Dependency | Package obligation |
| --- | --- | --- |
| `PLCFN` | `BLINK`, `SysTimeRtcGet`, `SysTimeRtcConvertUtcToDate`, system-time types | Compatible libraries and calendar representation/settings |
| `PLCFN` | `IecTaskGetCurrent`, `IecTaskGetInfo3`, `CmpIecTask.Task_Info2` | Target-runtime API availability and verification of diagnostic meaning |
| `TQMS` | Auxiliary-task writes to `SYS.PLCCFG.TQMS` | Time-base owner, period and accuracy verification |
| LVL1 handlers, `MachEngFN`, `EQ_TO_PLCSTAT` | Reads/writes of `SYS.PLCCFG` | Shared context and coordinated call order |
| `VAR_TO_EQSTAIO` | `SetBitDWord` | Include the helper in library dependencies |

Local dependencies are accounted for in the extracted [23-DUT/23-POU set](library_en.md). TOGGLE in an EQCMD_TO_VAR comment is not an external call. An API name in an export does not establish that a compatible library version is installed in a new project. Specify versions and permitted substitutions after IDE verification.

## Time and execution order

[PLCFN](../../runtime/plcfn_en.md) defines time contracts; system APIs and auxiliary tasks implement them. The inspected source export contains multiple configurations with different main-task periods. Do not promote any one of their periods or priorities into a universal PFw2 setting.

The main pass starts with PLCFN, followed by input, equipment and output processing according to [program structure](../../general/program_structure_EN.md). The [shared example's](example_en.md) plant model has a 100 ms step. Make exchange order and data ownership explicit; the slower model cycle does not replace the control time base.

Do not hide current contract deviations during extraction. For example, source PLCFN saturates `TQ`, while the current contract specifies a wrapping UDINT counter. Adapt and verify such differences separately from mechanical extraction.

## Sources and import

Use PLCopen XML for program objects based on native Machine Expert export structure. The device/task/simulator project requires a native format that actually preserves its configuration; select its delivery form after checking IDE restoration. A POU-only PLCopen file is not a prepared hardware configuration.

Whole-library import includes declared DUTs, POUs and shared declarations. Link editable sources to derived imports reproducibly. Change generated algorithms in their source or generator rather than maintaining independently editable copies. ST conventions: [platform skill guidance](../../codex-skills/pfw2-development/references/example-machine-expert.md).

## Porting to CODESYS

Shared ST algorithms, types and the plant model can form the basis of a separate CODESYS adaptation. This package targets Machine Expert; CODESYS compatibility is unverified.

CODESYS supports PLCopen XML but explicitly documents incomplete object coverage and no guarantee of full compatibility. Native CODESYS XML and PLCopen XML are distinct formats ([export and import](https://content.helpme-codesys.com/en/CODESYS%20Development%20System/_cds_project_export_import.html)).

Confirmation requires selected CODESYS/runtime versions and checks of DUT/POU import and XML extensions, system libraries/task diagnostics, device configuration, time, global contexts and external exchange. After adaptation, compile and execute component checks and both shared-example routes. Schneider device settings are not automatically portable.

Checks and actual results belong in [Machine Expert tests](tests/README_EN.md).
