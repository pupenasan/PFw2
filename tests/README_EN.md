# PFw2 testing

[English](README_EN.md) | [Українська](README.md)




This folder holds verification plans, acceptance criteria, manual and automated test procedures, and test examples for framework components.

## Component verification

- [Control Expert environment](control_expert_environment_en.md) — procedure and actual initial report for compilation, the local simulator and OPC UA.

- [DRV, VLVD and VLVA examples](lvl2_examples_en.md) — configurations, outputs, feedback, modes, timing, simulation and parameters.

- [Equipment state machines](equipment_state_machine_en.md) — type states and transitions, actions, modes, quality, timing, alarms and recovery; separate from engine testing.

- [Procedural components](procedural_components_en.md) — individual types, engines, aggregators, resource allocation, packing, sequencers and historical mechanisms.

- [Procedural control](procedural_control_en.md) — lifecycle, steps, modes, commands, CM/resource interaction; separate scenarios for current-engine deviations.

- [Common LVL2 program elements](lvl2_common_en.md) — core, state engine, signal commands, I/O diagnostics, acknowledgment, parameter exchange and checksum; aggregation has its own existing plan.

- [CM LVL2](lvl2_en.md) — object isolation, commands, outputs, diagnostics, acknowledgment, parameters and a separate drive-example check.

- [CM LVL1](lvl1_en.md) — seven variable types, quality, modes, scaling, time processing, outputs and service representation.

- [PLCFN](plcfn_en.md) — time services, initialization, commands, statistics publication and a test-program example.
- [Legacy PLCFN test review](plcfn_legacy_review_en.md) — all 10 old checks, platform sources, completeness, defects and migration decisions.
- [PLCFN test implementation for Control Expert](plcfn_control_expert_en.md) — working document for discussing each test; [agent and import](control-expert/plcfn_agent/README_EN.md), [first live command-transport PASS](control-expert/plcfn_agent/validation_en.md) through a direct Python OPC UA client in the author's corrected project. A complete export of these corrections has not yet been reconciled.
- [EQ_TO_PLCSTAT](eq_to_plcstat_en.md) — equipment contributions, new alarm groups and PLCFN interaction.

## Organization rule

A component's purpose, contract and implementation example belong in its thematic document. Detailed testing is kept separately in `tests/`; the component document retains a short section with a link. Do not maintain two independent copies of one procedure.

Each component verification plan must include:

- purpose, environment, dependencies and initial conditions;
- behavior under test and acceptance criteria;
- actions, expected results and repeat-run procedure;
- boundary cases and verification limits;
- how actual results and deviations are recorded.

Separate contract checks from checks of a particular implementation mechanism. For example, time-base accuracy is a service property, whereas a 5 ms helper-task period is specific to an example.

## Test types and code examples

Distinguish individual-component tests, integration of several components and verification on the target platform. Simulator testing does not replace accuracy and diagnostics checks on the actual runtime.

Test code in Markdown is an example. Its presence does not mean automatic execution has been configured. When separate executable files become available, keep them under `tests/`, grouped by component or platform with run instructions. Do not create empty directories for suites that have not been implemented.

## Results

A procedure, test code and execution report are distinct artifacts. The report records component version, platform, conditions, actual values and conclusion. Do not mark a test as passed without executing it.

Private protocols, installation information and raw project results remain in local context excluded from Git. Publish only results suitable for distribution and free of private data.

## Relation to IT practice

A separate `tests/` directory is a common way to separate tests from implementation; [pytest documentation](https://docs.pytest.org/en/stable/explanation/goodpractices.html) discusses this arrangement. The [Robot Framework User Guide](https://robotframework.org/robotframework/latest/RobotFrameworkUserGuide.html) describes grouping tests into suite files and directories. These are organizational examples, not requirements to apply those tools to PLC code. PFw2 also uses this approach for procedures performed manually or on the controller.
