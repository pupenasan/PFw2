# Future tasks for the Machine Expert package

[English](plan_en.md) | [Українська](plan_uk.md)

## Recorded result

The current extraction stage is complete as **0.1.0**: 23 DUTs, 23 POUs and `SYS` GVL, component XML sources, individual/combined ST views, whole PLCopen XML, build tools and documentation. Algorithms remain unchanged. All 47 objects match source and 10 offline tests pass — [record](tests/extraction_validation_en.md).

IDE import, compilation and execution of the extracted library remain unverified. The complete example and both deployment routes are not yet prepared. The following items are future work, not executed checks or available components.

## Continuation tasks

- [ ] **ME-01. Verify the library in Machine Expert.** Record IDE, compiler, runtime, device and system-library versions. Import whole XML into a clean test project, check all 47 objects and perform a full build. Deliver a record under this package's `tests/`, import/dependency issues and necessary minimal changes.

- [ ] **ME-02. Reconcile code with current contracts.** Compare components against current descriptions, including wrapping `TQ`, `TQMS` accuracy/wraparound, calendar events, initialization and ownership. Separate confirmed deviations from unverified properties. Make each correction separately from baseline 0.1.0 with a test and change record. Do not remove old fields without separate agreement. Deliver a deviation inventory and verified changes in a new revision.

- [ ] **ME-03. Prepare the initial simulator project.** Include the shared T1/T2, D1/D2 and selector-valve model, device/runtime and tasks, buffers and integration points. Verify restoration from the repository, compilation and autonomous model execution before deploying control. Deliver a native project import/archive, instructions and record; physical outputs must not replace simulated I/O.

- [ ] **ME-04. Complete masterdata adaptation and Device interfaces.** Prepare platform types/bindings, ranges and diagnostics. Explicitly resolve the two mixer `CSPD` references absent from the model interface. Check relationships, names, IDs and output owners. Deliver coordinated data for both routes and a completed adaptation description to be read before deployment.

- [ ] **ME-05. Implement required example control.** Prepare missing equipment types, interfaces, instances and application algorithms against the agreed shared-plant decomposition/contracts. These types do not become a mandatory PFw2 core catalog. Deliver code, descriptions and example-scope checks.

- [ ] **ME-06. Reproduce the manual route.** Import the initial simulator project, then the library, and manually deploy control from prepared masterdata. Deliver verified step-by-step instructions and a clean-start reproduction record.

- [ ] **ME-07. Prepare the automated route.** Extract or implement applicable generators/scripts; document versions, inputs/outputs and manual-addition boundaries. Deploy control from the same masterdata into a copy of the initial project and check regeneration. Deliver available tools, execution instructions and record; a private project flow is not already a reusable package tool.

- [ ] **ME-08. Execute functional and integration tests.** Implement applicable platform procedures for PLCFN, LVL1, shared LVL2, parameter exchange and the example. Check both routes, initial conditions, boundaries and recovery. Deliver test code/imports, execution instructions and actual records under `platforms/machine-expert/tests/`, linked to specific revisions.

- [ ] **ME-09. Prepare a coordinated full-package version.** Update imports, text views, example, masterdata, tools, instructions and changelog. Check reproduction, compatibility, upgrade and restoration. Align documentation/repository skill and assess installed-copy synchronization. Deliver a set with explicit verified usage boundaries and residual limitations.

ME-01 establishes platform-decision evidence; ME-03 and ME-04 may proceed in parallel. ME-06 and ME-07 require prepared project, data and example components. ME-08 also accompanies preceding tasks rather than occurring only at the end. ME-09 consolidates a compatible verified revision.

## Separate possible direction

- [ ] **CS-01. Investigate CODESYS adaptation.** Select CODESYS/runtime separately and verify XML, libraries, system APIs, configuration and both example routes. Deliver confirmed compatibility or a separate adaptation package. This is not a verified capability of 0.1.0 or a prerequisite for completing Machine Expert delivery.

## Before resuming

Read this plan, the [library description](library_en.md) and current records; check working-file state and contract changes since 0.1.0. From repository root, `python platforms/machine-expert/tools/build_library.py --check` checks derived files against component sources without an IDE or source-project access.
