# Using a PFw2 implementation package across the lifecycle

[English](lifecycle_en.md) | [Українська](lifecycle_uk.md)

> **Deferred.** The general lifecycle method is under review. This document describes platform packages.

## Purpose

An [implementation package](README_EN.md) provides software components and integration instructions. This document connects them with project data and application-development deliverables. It supplements the [shared lifecycle guide](../lifecycle/README_EN.md); these activities recur in relevant iterations rather than requiring every stage in a fixed sequence.

Platform guidance adds environment-specific actions, dependencies and available tools. Start with Machine Expert / Logic Builder using the implementation verified at an operating site; the extracted package will have its own verification status.

## Component selection and data preparation

Use the [equipment model](../lifecycle/02_equipment_model_en.md) and [interface and behavior contracts](../lifecycle/03_interfaces_and_behavior_en.md) to select package components, develop missing types and define instances. A library does not replace equipment or application-algorithm design.

Maintain [masterdata](../masterdata/README_EN.md) as the coordinated source of project objects, signals, types and bindings within the agreed scope. Data can accumulate across activities; [project-data preparation](../lifecycle/04_project_data_en.md) consolidates and checks it for deployment. Open schema questions remain open; library CFG structures and an old generator format do not automatically define the masterdata contract.

The package explains how agreed data becomes instances, initialization, calls and exchange on the platform. Refine hardware bindings in the [separate hardware activity](../lifecycle/hardware_configuration_en.md); simulated signals allow logic verification before physical I/O is complete.

## Manual and automated deployment

Every platform includes at least the shared [plant example](../lifecycle/example_en.md). Platform documentation must first explain masterdata adaptation: what changes, why, how data relates to configuration and how to check the result. Before deployment instructions start, that description must already have been read and the data prepared. Platform differences do not introduce new process requirements or settle open general masterdata-schema questions.

Example reproduction sequence:

1. Read the masterdata-adaptation description and prepare data for the platform.
2. Import the initial plant-simulator project and prepared execution configuration from the repository; apply explicitly listed external settings. Supply hardware configuration in the project where supported by the platform format.
3. Import the matching whole PFw2 library into that project.
4. Choose one route: manually create instances, initialization, bindings and calls from prepared masterdata, or generate them automatically from the same data.
5. Run applicable checks and record results. Delivery verification must reproduce both routes and check their conformance to the shared example.

The initial import contains the simulator and prepared project base; a completed example with deployed control may be an additional artifact. Describe their purpose and contents separately. Both routes are a delivery requirement for the shared example even though a user chooses one. Providing automation does not make a generator mandatory for manual work or other PFw2 applications.

The basic manual route includes environment preparation, whole-library import, project instances and bindings, initialization, call organization and applicable HMI connections. Shared guidance is in [application implementation](../lifecycle/05_implementation_en.md) and [program structure](../general/program_structure_EN.md); environment commands belong in platform instructions.

Where a generator is available, describe its version, availability, inputs, outputs, execution and regeneration boundaries. Distinguish editable sources from generated results and explain preservation of manual additions. Reconcile project-data changes with their authoritative source; local exports are snapshots. A generator is not a prerequisite for PFw2 use and does not replace ready whole-package import.

Do not assume old PACFramework tools are compatible with PFw2 without checking formats and contracts. Manual and automated routes should produce consistent results within their declared scope.

## Verification, handover and changes

Separate package verification from [application verification and commissioning](../lifecycle/06_verification_and_commissioning_en.md). Successful import does not prove correct hardware bindings or plant process algorithms. Keep shared criteria under [tests](../tests/README_EN.md), and concrete platform procedures, code, imports and results under `platforms/<platform>/tests/`.

Distinguish a plan, an executable test and a result record. Use existing [Control Expert environment results](control-expert/tests/control_expert_environment_en.md) and the [first PLCFN command-transport test](control-expert/tests/plcfn_agent/validation_en.md) only within their recorded limits. Add actual package/example import, manual-route and automated-route results linked to verified revisions.

For reproduction and handover, record compatible package, PLC, HMI, masterdata, generator where used, documentation and verification revisions. Preserve required artifacts, dependencies and recovery instructions; agree the actual version-recording method within the project.

During [maintenance](../lifecycle/07_operation_and_changes_en.md), assess package changes against types, instances, HMI interfaces, parameters and retained data. Upgrade instructions explain repeated-import name conflicts, component replacement, required application changes and restoration of the previous version. A library upgrade must not silently overwrite project data or manually written application code.

## Skill use

Agent guidance is available in [pfw2-development](../codex-skills/pfw2-development/SKILL.md), including [implementation packages](../codex-skills/pfw2-development/references/implementation-packages.md) and [Machine Expert](../codex-skills/pfw2-development/references/example-machine-expert.md). Installation instructions are in the [README](../README.md).

Skill, documentation and software-package revisions must match the contracts in use. Supply project context and actual verification evidence separately; the skill itself does not contain the working project, plant masterdata or a ready PLC library. Manual package use does not require installing the skill.
