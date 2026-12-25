# PFw2

[English](README.md) | [Українська](README_UA.md)

**Translation status.** The English translation is under editorial review and contains known inaccuracies. Check technical details against the Ukrainian version.

> **Translation status:** working bilingual edition. English versions are available, but editorial review is incomplete and some terminology remains inaccurate. Structural validation does not imply completed language review or execution of runtime tests.


PFw2 (PACFramework V2) is a set of rules, recommendations, data structures, and software components for developing PLC/PAC application software. This repository maintains the current agent-readable PFw2 rules as a Codex skill.

## Current materials

- [Program structure](general/program_structure_EN.md)—task-cycle organization, handler order, data ownership, and delays; the overall application structure.
- [Runtime services](runtime/README_EN.md)—PLCFN, equipment-state aggregation, and PLC statistics; these services are separate from equipment CM.
- [Control modules](cm/README_EN.md)—CM LVL1, CM LVL2, and supporting mechanisms.
- [LVL2 type examples](cm/lvl2_examples_en.md)—an initial DRV, VLVD, and VLVA set based on the first version; purpose and preparation status of the examples.
- [Equipment state machines](general/FSM_EN.md)—functional elements, operational states, modes, alarms, transitions, actions, and time; a transition diagram and matrix example.
- [Sources for developing the PFw2 concept](general/references_EN.md)—bibliography, the author's analytical work, and applicability limits.
- [Physical assets and links to PFw2](general/physical_assets_EN.md)—the external Physical Asset model; optional references from masterdata and other implementation descriptions, without bringing asset accounting into the framework.
- [Hardware configuration and interface model (Device)](general/device_model_EN.md)—a separate model and working description of devices, data, and bindings; research comparisons are collected in a separate discussion section.
- [Masterdata representation](masterdata/README_EN.md)—the agreed list of worksheets and gradual definition of required fields and relationships.
- [Equipment decomposition rules](general/equipment_decomposition_EN.md)—object-boundary criteria, composition and sharing, separation of procedures, and results for types and masterdata.
- [Procedural control](proc/README_EN.md)—principles, equipment procedural elements, commands, modes, CM interaction, and current implementation boundaries.
- [Software development lifecycle using PFw2](lifecycle/README_EN.md)—deliverables, resources, participants, iteration management, and technical work on the T1/T2 and D1/D2 demonstration installation; a working guide.
- [Naming rules and recommendations](general/naming_EN.md)—equipment and signal names, I/O suffixes, reserves and DUMMY variables, current type names, and renaming consequences.
- [CM LVL2—general description and navigation](cm/lvl2_en.md)—a table linking all shared software elements at the start, followed by construction principles, interfaces, commands, states, alarms, exchange, and simulation.
- [CM LVL1](cm/lvl1_en.md)—signal-processing purpose, common contracts, descriptions of seven types, implementation examples, and links to test plans.
- [Common software entities](general/common_program_entities_EN.md)—a working list of shared concepts, data, and interfaces, optional extensions, and implementation boundaries for documentation and ontology development.
- [PLC statistics and status bits](runtime/plc_statistics_en.md)—counter meanings, per-cycle aggregation, snapshots, state and alarm bits, and timing indicators.
- [Object data, configuration, and exchange](general/object_data_and_exchange_EN.md)—the core explanation of internal `CFG` data, compact HMI interfaces, parameter buffers, identity and type, and retained configuration.
- [Equipment hierarchy](general/equipment_hierarchy_EN.md)—the full role model, PFw boundaries, proposed intermediate levels, interaction, and HMI recommendations.
- [Change overview](CHANGELOG_EN.md)—changes from PACFramework v1, retained concepts, implementation limitations, and possible extensions.
- [Codex skill for PFw2](codex-skills/pfw2-development/SKILL.md)—a public reusable skill with supporting `references/` materials.
- [PFw2 guide](PFw2_guide_EN.md)—a human-readable guide to PFw2 architecture and implementation rules.
- [Differences between PFw2 and PACFramework](PFw2_changes_from_PACFramework_EN.md)—a current overview of the main differences from classic PACFramework.
- [PLCFN](runtime/plcfn_en.md)—a consolidated description: HAL role, interfaces, structures, Machine Expert implementation example, and proposed extensions for tasks and AREA.
- [EQ_TO_PLCSTAT](runtime/eq_to_plcstat_en.md)—equipment-state aggregation for PLCFN: purpose, interface, and implementation example.
- [Verification](tests/README_EN.md)—testing rules, component test plans, procedures, acceptance criteria, and test-code examples.
- `general/`—working descriptions of common mechanisms, including buffers and state machines.
- [Models and software elements—working concept](general/models_working_EN.md)—related models, signals with a process role, reserves, and functional responsibilities; a working concept rather than an implementation specification.
- [Platform abstraction model](general/platform_abstraction_EN.md)—HAL purpose, common PLC abstractions, software entities, and diagrams; a working conceptual model.
- [Platform implementations](platforms/README_EN.md)—libraries and examples for individual environments; [Control Expert](platforms/control-expert/README_EN.md) contains tasks for the base library and three simple LVL2 types.

The PFw2 skill separates platform-independent framework rules from implementation examples. Platform materials, including the EcoStruxure Machine Expert example, show how to represent PFw2 contracts in a particular environment; they do not define the PFw2 core.

## Historical materials

`legacy/early-pfw2-drafts` contains early PFw/PFw2 drafts. They explain migration context and the origins of old scripts or structures, but are not current PFw2 rules.

In particular, documents describing `LVL0`, channel maps, old HMI models `AIVARHMI`/`AIVARCFG`, `MODULES/CH`, or the old `TASK` model must not override the current rules in `codex-skills/pfw2-development`.

## Using the skill in projects

Projects implementing PFw2 use this repository as a source of reusable framework rules. Facts about a particular project belong in its own `AGENTS.md`, masterdata, generators, and exported PLC artifacts. Do not add local project paths, tag lists, equipment counts, or generated snapshots to the general skill.

### Installing the skill

Clone or download this repository, then copy the entire `codex-skills/pfw2-development` folder, including `references/` and `LICENSE.txt`, into the Codex skills directory. If `CODEX_HOME` is configured, the entry point is `$CODEX_HOME/skills/pfw2-development/SKILL.md`; otherwise it is `~/.codex/skills/pfw2-development/SKILL.md`. For installation in one project only, place the folder at `.agents/skills/pfw2-development` in the consuming project.

Purpose and navigation are provided in [SKILL.md](codex-skills/pfw2-development/SKILL.md). The skill does not require access to the author's local projects. Supply your own project artifacts to apply implementation-specific rules. Review the existing installation before replacing it; update both the entry point and all supporting materials.

The copied folder contains reusable rules and ST examples; it is not a ready-to-import PLC library. Full human-readable descriptions, workflow examples, platform imports, and detailed verification procedures remain in this repository. Links from the installed skill to these materials use public GitHub URLs; relative paths mentioned in the text refer to this repository, not the consuming project. For offline work or reproduction at a fixed revision, retain the corresponding local repository copy. A file's local existence does not mean an unpublished change is already available on GitHub.

The standalone installation package includes the [MIT license](codex-skills/pfw2-development/LICENSE.txt). Retain it with the copies you distribute.

### Public materials and local working context

Maintain human-readable documentation in Ukrainian and English as separate files with reciprocal language-switch links. When a document changes, update both versions, preserving meaning, decision status, and verification boundaries. Do not translate technical identifiers or executable example code. Historical materials retain their status in both languages. The agent-readable `codex-skills/pfw2-development` package is maintained separately.

All figures, diagrams, and tables in descriptions must have visible numbered captions with meaningful titles, including SVG, Mermaid, and text diagrams. Image alternative text or a title inside an illustration does not replace its caption. Each full kind-and-number designation must be unique within the document; numbering across documents is not required. Examples: “Figure 1. Installation layout” and “Table 1. Signal list.” Diagrams may share figure numbering or have a separate sequence. Place table captions before tables and figure/diagram captions after them; when materials change, check numbering and references in the text.

Published documentation, examples, and general skill instructions are version-controlled. Links must point to files in this repository or public web resources. Local filesystem paths, private project details, discussion drafts, and internal skill-maintenance notes remain outside public materials.

The root `AGENTS.md` and directories `.local/`, `.agents/`, and `.codex/` hold local working context and settings and are ignored by Git. They are not needed to use the public skill and are absent from a normal repository clone. Git ignore rules neither remove already tracked files nor protect files manually added to an archive.
