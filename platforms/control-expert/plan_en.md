# Implementing PFw2 in Control Expert

[English](plan_en.md) | [Українська](plan_uk.md)

## Starting point

The target is a reproducible [T1/T2 demonstration](demo_en.md) in Control Expert 16.4 for M580 BME P58 3040 / 04.60 on the local simulator. Use the [platform decisions](implementation_en.md) with the [core contract](../../runtime/plcfn_en.md). The contract takes precedence over older exports. Check the [artifact inventory](artifacts_en.md) before reusing files.

**First assignment for a new agent.** Create a minimal PFw2 project with MAST and one area. Prepare the DDTs, coordinator section, task DFB and a probe object with a known area contribution. Trace one command and one snapshot using [CE01](tests/acceptance_en.md). Keep new sources separate from existing exports. Deliver a reproducible import, build log and observed values by scan. This verifies only the first integration step.

## Prerequisites

- Read the [PFw2 skill](../../codex-skills/pfw2-development/SKILL.md) and [Control Expert reference](../../codex-skills/pfw2-development/references/example-control-expert.md). The repository is sufficient for design and ST drafting without private projects or chat history.
- For automated engineering, provide the separate `control-expert` skill and Control Expert MCP/UDE. Remote operation also needs configured access and the `virtual-machine-access` skill. Manual import and full builds can use the Control Expert editor. Keep the VM editor visible to the developer.
- Execution needs Control Expert, the simulator and a project with Data dictionary enabled. For symbolic exchange configure OPC UA and a local client following the [environment checks](tests/control_expert_environment_en.md). Recheck connectivity. Keep endpoints, keys and credentials outside Git.
- Work on a project copy. Verify the local simulator target before transfer. Without a bench, prepare sources and check file structure. Record compilation and runtime as unverified.

## Work sequence and completion criteria

1. **Exchange and context.** Complete the first assignment above. Pass CE01 and reproduce the import without the previous library.
2. **Task and area services.** Implement timing, first scan, diagnostics, commands, aggregation and acknowledgment. Run [core checks](../../tests/plcfn_en.md) and CE02. Verify that counts do not accumulate twice.
3. **LVL1.** Connect simulated signals, discrete and analog I/O and numeric variables. Check quality, scaling, forcing and simulation using the [LVL1 plan](../../tests/lvl1_en.md).
4. **LVL2.** Implement shared handlers, valves and the drive. Check [common behavior](../../tests/lvl2_common_en.md), independence of two instances, feedback, faults and recovery. Test parameter exchange and signal inspection separately against the [library scope](README_EN.md).
5. **T1/T2 integration.** Connect the simulator, equipment and application sequence. Run CE03–CE04. Record assumptions made for the model. Recipe automation and generic routing remain deferred.
6. **Reproducible deployment.** Preserve components, import order, task configuration and dependency versions. Run CE05 in a clean project. Add a report to [platform tests](tests/README_EN.md).

### Multitasking considerations

**Untested.** After single-task validation, check multiple contexts, inter-task exchange and multiple areas separately. A FAST clock alone does not exercise this architecture.
