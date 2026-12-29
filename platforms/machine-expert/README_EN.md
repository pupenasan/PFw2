# PFw2 for EcoStruxure Machine Expert

[English](README_EN.md) | [Українська](README.md)

> **Example scope.** The parameterized `PLCFN` and global `SYS.PLCCFG` belong to the earlier implementation. Its tests do not validate [separate task and coordinator services](../../runtime/plcfn_en.md) with AREA.

## Purpose and status

The general [implementation package definition](../README_EN.md) is the basis for this set. Machine Expert is the first platform for package extraction, using the existing PFw2 implementation verified at an operating site. An initial shared library has been extracted while preserving source behavior.

The package is intended to provide reusable PFw2 data types, handlers and platform services for Machine Expert / Logic Builder. A new application should be able to use these shared components without copying a particular plant application.

**Status: version 0.1.0 extracted — 23 DUTs, 23 POUs and SYS GVL; whole XML and textual ST views produced.** 47 objects match supplied source and 10 offline tests pass. IDE import, compilation and execution are unverified; inherited contract deviations are preserved and documented.

The target is Machine Expert / Logic Builder, not Machine Expert — HVAC/M172. Exact environment, CPU and runtime compatibility must be recorded during library verification.

## Package documents and workflow

1. [Library, readable code and import](library_en.md) — [all code](src/library.st), [component index](src/README_EN.md), [whole XML](import/pfw2-machine-expert.xml).
2. [Platform decisions](implementation_en.md) — DUT/POU forms, global context, system dependencies, time, delivery formats and CODESYS portability boundary.
3. [Masterdata preparation](masterdata_en.md) — required prior reading before deployment; type/signal mapping, platform bindings and open issues.
4. [Simulator project](example_en.md) — initial project contents, T1/T2 and D1/D2 model, interface and cycle.
5. [Deployment](deployment_en.md) — shared start: import simulator project, import library, then manual or automated deployment from the same masterdata.
6. [Tests and results](tests/README_EN.md) — platform plan, shared criteria and actual result-record location.

These documents explain contents and preparation order. Whole-library import is now produced; the native simulator project, completed data adaptation and automated-route tool still need preparation. Links to a shared model or procedure do not establish a ready platform artifact.

## Library boundary

The [common entity inventory](../../general/common_program_entities_EN.md) leaves the final mandatory core open. The following groups describe the first extracted set, not a final mandatory core. Mandatory PFw2 semantics do not require every application to instantiate all seven signal types or use every library service.

Table 1. Extracted shared Machine Expert library groups

| Group | Types and handlers | Extraction boundary |
| --- | --- | --- |
| PLC services | `PLC_CFG`, `PLC_HMI`, `PLC_STA`, `PLC_ALM1`, `PLS`, `PLCFN` | Separate the shared contract from system libraries, calendar clock and task diagnostics |
| LVL1 signals | `VAR_STA`, `DIVAR`, `DQVAR`, `AIVAR`, `AQVAR`, `WIVAR`, `WQVAR`, `DWIVAR`; `DIFN`, `DQFN`, `AIFN`, `AQFN`, `WIFN`, `WQFN`, `DWIFN` | The package may contain all types; an application selects those it needs |
| Shared signal processing | `SCALEIN`, `SCALEOUT`, `A_FLTR`, `ANALOG_ALARM`, `ANVAR_FORCE_FROM_HMI` | Refine helper data and membership from LVL1 dependencies |
| LVL2 core | `MACHCORE`, `EQ_STA`, `EQ_CMD`, `EQ_ALM`, `MachEngFN` | Shared equipment construction without a mandatory concrete type catalog |
| Interaction and aggregation | `EQCMD_TO_VAR`, `VAR_TO_EQSTAIO`, `EQALM_ACK`, `EQ_TO_PLCSTAT` | Specify PLC context access and ownership of commands and accumulators |
| Parameter exchange | `EQ_BUF`, `F_EQBUF_HASH`, `F_HASH_ADD_DWORD` | Verify dependencies, numeric conversions and client compatibility; equipment-specific parameter handling belongs to its type |
| Signal representation | `VARHMI`, `VARSTA_TO_HMI`, `VAR_BUF`, `VAR_PRM` | Separate LVL1 dependencies from optional service-view organization |

Full contents and external dependencies are in [library.json](library.json) and the [library description](library_en.md). Local types and calls in this set are accounted for; verify system libraries in the IDE. No old fields were removed. Unfinished VARHMI_TO_PRM and VARPRM_TO_HMI placeholders are not included as implemented services.

Consider procedural control, PATH/ROUTE, dynamic signal viewing and simulation separately. Moving code does not change their extension status. Concrete drives, valves and other LVL2 types may be supplied as separate examples or a type library.

Project instances, process phases, signal lists, hardware addresses and plant-specific programs are outside the shared library. Device interfaces and I/O bindings follow the [Device model](../../general/device_model_EN.md).

## Extraction sequence

1. Record the source export revision, type and POU inventory and full dependencies. Keep private application provenance and local paths in internal records; check selected content for suitability for publication.
2. Extract types and handlers while preserving verified behavior. Record dependencies on global data, other POUs and platform libraries for each component.
3. The first version preserves SYS, all its declarations and direct SYS.PLCCFG access. Replacing that context later is a separate adaptation, not a prerequisite for using the extracted set.
4. Adapt known contract deviations separately. Do not turn old export behavior into PFw2 rules or regard a fix as verified merely because it was copied successfully.
5. Prepare a native import package, a minimal integration example and required library and task settings. Choose one editable source of algorithms and generate derived files reproducibly.
6. Verify clean-project import, compilation and execution of applicable contract checks. Record versions, results and limitations.

## Verification and related descriptions

The 0.1.0 extraction stage is complete. Further work, deliverables and dependencies are recorded as [future tasks](plan_en.md). Use that plan to resume; it does not establish pending IDE/runtime verification or complete-example readiness.

[Whole import](import/pfw2-machine-expert.xml) matches component XML under src/; [build/import instructions](library_en.md) explain reproduction, dependencies and verification limits.

For shared project-data, deployment, verification, handover and maintenance guidance, see [package lifecycle use](../lifecycle_en.md); platform sequence: [Machine Expert deployment](deployment_en.md). Agents can use [pfw2-development](../../codex-skills/pfw2-development/SKILL.md) and its Machine Expert reference; the skill is not required for manual package use.

Shared criteria are under [tests](../../tests/README_EN.md). An initial platform plan is available in [Machine Expert tests](tests/README_EN.md); executable suites and results are added after preparation and actual execution. A working source application does not replace verification of the extracted library.

Shared rules: [HAL](../../general/platform_abstraction_EN.md), [program structure](../../general/program_structure_EN.md), [PLCFN](../../runtime/plcfn_en.md), [LVL1](../../cm/lvl1_en.md), [LVL2](../../cm/lvl2_en.md). Platform guidance for agents: [Machine Expert](../../codex-skills/pfw2-development/references/example-machine-expert.md).
