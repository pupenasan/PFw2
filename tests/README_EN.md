# PFw2 testing

[English](README_EN.md) | [Українська](README.md)

This folder holds shared verification plans, acceptance criteria and platform-independent component scenarios. Concrete platform procedures, test code, imports, runners and actual result records belong under `platforms/<platform>/tests/`. This index retains links to them.

## Component verification

- [Machine Expert tests](../platforms/machine-expert/tests/README_EN.md) — 10 executed offline extraction checks, 47 source-matched objects and the IDE/runtime verification plan.

- [Control Expert environment](../platforms/control-expert/tests/control_expert_environment_en.md) — procedure and actual initial report for compilation, the local simulator and OPC UA.

- [DRV, VLVD and VLVA examples](lvl2_examples_en.md) — configurations, outputs, feedback, modes, timing, simulation and parameters.

- [Equipment state machines](equipment_state_machine_en.md) — type states and transitions, actions, modes, quality, timing, alarms and recovery; separate from engine testing.

- [Procedural components](procedural_components_en.md) — individual types, engines, aggregators, resource allocation, packing, sequencers and historical mechanisms.

- [Procedural control](procedural_control_en.md) — lifecycle, steps, modes, commands, CM/resource interaction; separate scenarios for current-engine deviations.

- [Common LVL2 program elements](lvl2_common_en.md) — core, state engine, signal commands, I/O diagnostics, acknowledgment, parameter exchange and checksum; aggregation has its own existing plan.

- [CM LVL2](lvl2_en.md) — object isolation, commands, outputs, diagnostics, acknowledgment, parameters and a separate drive-example check.

- [CM LVL1](lvl1_en.md) — seven variable types, quality, modes, scaling, time processing, outputs and service representation.

- [TASKFN](taskfn_en.md) — TFN scenarios: task context, timing services, commands and local area snapshots.
- [PLCFN coordinator](plcfn_en.md) — PFN scenarios: external publication and command distribution; RTI: interaction with TASKFN and scan order.
- [Legacy PLCFN test review](plcfn_legacy_review_en.md) — all 10 old checks, platform sources, completeness, defects and migration decisions.
- [PLCFN test implementation for Control Expert](../platforms/control-expert/tests/plcfn_control_expert_en.md) — working document for discussing each test; [agent and import](../platforms/control-expert/tests/plcfn_agent/README_EN.md), [first live command-transport PASS](../platforms/control-expert/tests/plcfn_agent/validation_en.md) through a direct Python OPC UA client in the author's corrected project. A complete export of these corrections has not yet been reconciled.
- [EQ_TO_PLCSTAT](eq_to_plcstat_en.md) — area contributions and interaction with TASKFN and PLCFN.
- [Preparation plant](simulation/plant_en.md) — verifying a port of the simulator and individual input forcing.

## Organization rule

A component's purpose, contract and implementation example belong in its thematic document. Keep detailed testing separate: shared criteria and scenarios under `tests/`, concrete implementation checks and results under `platforms/<platform>/tests/`. Component and package descriptions link to them. Do not maintain two independent copies of one procedure.

Each component verification plan must include:

- purpose, environment, dependencies and initial conditions;
- behavior under test and acceptance criteria;
- actions, expected results and repeat-run procedure;
- boundary cases and verification limits;
- how actual results and deviations are recorded.

Separate contract checks from checks of a particular implementation mechanism. For example, time-base accuracy is a service property, whereas a 5 ms helper-task period is specific to an example.

## Test types and code examples

Distinguish individual-component tests, integration of several components and verification on the target platform. Simulator testing does not replace accuracy and diagnostics checks on the actual runtime.

Test code in Markdown is an example. Its presence does not mean automatic execution has been configured. Keep executable platform tests, run instructions, test imports and results together under `platforms/<platform>/tests/`, grouped by component where useful. Do not create empty directories for suites that have not been implemented.

## Results

A procedure, test code and execution report are distinct artifacts. The report records component version, platform, conditions, actual values and conclusion. Do not mark a test as passed without executing it.

Private protocols, installation information and raw project results remain in local context excluded from Git. Publish only results suitable for distribution and free of private data.

## Relation to IT practice

A separate `tests/` directory is a common way to separate tests from implementation; [pytest documentation](https://docs.pytest.org/en/stable/explanation/goodpractices.html) discusses this arrangement. The [Robot Framework User Guide](https://robotframework.org/robotframework/latest/RobotFrameworkUserGuide.html) describes grouping tests into suite files and directories. These are organizational examples, not requirements to apply those tools to PLC code. PFw2 also uses this approach for procedures performed manually or on the controller.
