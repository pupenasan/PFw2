# Machine Expert Implementation Example

This reference is one implementation example of PFw2 for Schneider Electric EcoStruxure Machine Expert / Logic Builder, currently based on experience with Modicon M251/M262-class projects. Read it only when the selected project uses this environment or when comparing possible PFw2 implementations.

The syntax and artifact rules below are not PFw2 architectural requirements. Other PLC environments may use different bit access, statement termination, source organization, libraries, export formats, tasks, and controller services while preserving PFw2 object semantics and contracts.

## Reusable library extraction

Read [implementation-packages.md](implementation-packages.md) for the shared package definition. Machine Expert is the first package platform, based on the existing implementation verified at an operating site. Direct global access is allowed with documented dependencies and ownership; extraction does not itself require replacing globals with parameters.

The companion documentation repository's `platforms/machine-expert/README.md` and `README_EN.md` describe the initial shared-library extraction. Version 0.1.0 contains 23 DUTs, 23 POUs and SYS GVL, whole import at `import/pfw2-machine-expert.xml` and generated readable ST under `src/` (combined `src/library.st`). Native component XML is editable source; `tools/build_library.py` reproduces import and text without private source access. All 47 objects match the supplied export; 10 offline integrity tests pass. IDE import, compilation and runtime are unverified. The final mandatory core remains open; package membership does not require every application to use every component.

Before publishing extracted components, close their dependencies, check suitability for public use, and explicitly resolve global context references such as `SYS.PLCCFG`. Keep plant instances, phases, addresses and hardware profiles outside the shared package. Separate platform adapters, optional extensions and equipment-type examples. Preserve source behavior during extraction and track contract adaptations separately; source-application operation does not prove clean-project import, compilation or runtime correctness of the extracted library.

## Package documentation and portability

The companion `platforms/machine-expert/plan_uk.md` and `plan_en.md` record future tasks ME-01 through ME-09 and the separate possible CODESYS task CS-01. The 0.1.0 extraction stage is complete; resume from its actual records and current contract/artifact state. Plans do not establish IDE verification or complete-example readiness. These are package-development tasks, not new portable-core requirements.

The companion section has paired Ukrainian/English `library_*`, `implementation_*`, `masterdata_*`, `example_*` and `deployment_*` descriptions and tests under `platforms/machine-expert/tests/`. Read platform decisions, then masterdata adaptation before deployment. Whole-library import now exists; simulator-project import, completed platform data and automated-route tooling remain to be prepared. Read `library_uk.md`/`library_en.md` and `tests/extraction_validation_uk.md` in the companion platform directory for build commands, artifacts and verification limits.

Initial extraction preserves current DUT/POU forms and the documented SYS.PLCCFG global model. Existing EQ_TO_PLCSTAT is a parameterized PROGRAM, PLCFN is a FUNCTION_BLOCK; changing form is a separate interface adaptation. Source configurations have different main-task periods; do not infer a universal period/priority. External dependencies include BLINK, SysTimeRtc APIs, IecTaskGetCurrent/IecTaskGetInfo3 and CmpIecTask.Task_Info2. SetBitDWord is included. TOGGLE is a command name in a comment, not an external call. Local baseline dependencies are accounted for; external library versions remain unverified. Unfinished VARHMI_TO_PRM and VARPRM_TO_HMI placeholders are excluded. Native fields and actual algorithms are retained, including known contract deviations; extraction is not a contract-correction pass.

CODESYS is a separate potential target. ST/PLCopen XML reuse does not establish compatibility: verify XML extensions and POU forms, runtime libraries/system diagnostics, target configuration, time, global contexts and external exchange, then compile and execute tests and both example routes. Do not describe a Machine Expert project as a ready CODESYS project. The current simulator does not cover two mixer CSPD references in shared masterdata; Device types and CHSTA diagnostics also remain open. Do not hide missing mappings during adaptation.

## ST Style

Use the existing project style unless changing it is necessary for correctness.

For bits in `WORD`, `DWORD`, and similar bit-addressable values, direct dot access is allowed when supported by the project environment and used in the existing code:

```st
useLOLO := PRM.0;
useLO   := PRM.1;
useHI   := PRM.2;
useHIHI := PRM.3;
```

Prefer dot access for static parameter bits when it is clearer than masks such as `(PRM AND 16#0004) <> 0`.

In this Machine Expert context, do not put a standalone semicolon after final block constructs such as `END_IF`, `END_CASE`, `END_FOR`, or `END_WHILE`. Such a semicolon is treated as an empty instruction. Keep semicolons after normal ST instructions inside constructs.

## Generated Artifacts

When a Machine Expert project uses generated PLCopen XML, prefer changing the generator or source data rather than hand-editing generated outputs, unless the user explicitly asks for a temporary generated artifact.
