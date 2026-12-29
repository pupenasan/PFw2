# PFw2

[English](README.md) | [Українська](README_UA.md)

**Translation status.** The English edition follows the Ukrainian working edition. Editorial review continues. Consult the Ukrainian source if interpretations differ.

PFw2 (PACFramework V2) is a set of rules, recommendations, data structures, and software components for developing PLC/PAC application software. This repository contains a guide, topic references, examples, and a Codex skill for agents applying PFw2 rules.

## Start here

1. **[PFw2 guide](guide/README_EN.md)** — the main introduction to the framework: purpose, architecture, data, interfaces, and implementation rules. Start here if you are new to PFw2.
2. **[Practical development guide](lifecycle/README_EN.md)** — how to organize work and apply PFw2 using the T1/T2 and D1/D2 installation example. Select the activities needed for an individual iteration.
3. **The topic reference below** — detailed contracts and component descriptions for a particular task. The PFw2 guide explains the overall picture and directs readers to these materials.

The documentation distinguishes agreed PFw2 rules, implementation examples and test plans. The [task context and PLC coordinator](runtime/plcfn_en.md) are described separately from the earlier parameterized `PLCFN` block. AREA and multitasking remain untested designs.

## Deferred topics

A deferred decision applies only to the indicated scope. Previously agreed rules and recorded test results retain their status.

- [Design principles](general/principles_EN.md) — complete list and rationale.
- [Functional model](general/common_program_entities_EN.md) — decomposition of functions and their relationships.
- [Procedural, recipe and coordination control](proc/README_EN.md) — interaction of equipment, procedures and recipes, including [EM and Unit interfaces and concurrent resource use](general/equipment_hierarchy_EN.md#open-questions).
- [Master data](masterdata/README_EN.md) — final schema, validation and generation.
- [Lifecycle](lifecycle/README_EN.md) — methods, deliverables and change management.
- [Channel assignment](general/device_model_EN.md) — assignment granularity and platform-specific checks.

## Topic reference

### Models and architecture

- [Design principles](general/principles_EN.md) — allowing for future expansion.

PFw2 describes a system through related models. Platform abstraction explains the use of PLC and runtime capabilities through common interfaces. Equipment describes equipment purpose, composition, control functions, behavior, data, and interfaces. Device explains hardware configuration, device interfaces, and signal bindings. Procedural control organizes process actions using equipment. Program elements implement functions and interfaces in the context of these related views.

The [overview of models and software elements](general/models_working_EN.md) explains their relationships and boundaries. It is a working overview distinguishing accepted principles from open questions.

- [Platform abstraction model](general/platform_abstraction_EN.md) — PLC and runtime capabilities and common interfaces for using them.
- [Equipment model](general/equipment_hierarchy_EN.md) — equipment purpose, composition, role hierarchy, behavior, and interfaces; object descriptions provide detailed contracts.
- [Device model](general/device_model_EN.md) — device types and instances, hardware configuration, interfaces, and signal bindings.
- [Procedural control model](proc/README_EN.md) — process actions, their coordination, and interaction with equipment.

### Equipment and control

- [Equipment decomposition rules](general/equipment_decomposition_EN.md)—object-boundary criteria, composition and sharing, separation of procedures, and results for types and masterdata.
- [Control modules](cm/README_EN.md)—CM LVL1, CM LVL2, and supporting mechanisms.
- [CM LVL1](cm/lvl1_en.md)—signal-processing purpose, common contracts, descriptions of seven types, implementation examples, and links to test plans.
- [CM LVL2—general description and navigation](cm/lvl2_en.md)—a table linking all shared software elements at the start, followed by construction principles, interfaces, commands, states, alarms, exchange, and simulation.
- [Interaction between levels](general/hierarchy_EN.md) — signal ownership, consumers and forcing.
- [CM LVL2 simulation](cm/lvl2_simulation_en.md), [preparation plant example](examples/simulation/README_EN.md) and [verification scenarios](tests/simulation/plant_en.md).
- [LVL2 type examples](cm/lvl2_examples_en.md)—an initial DRV, VLVD, and VLVA set based on the first version; purpose and preparation status of the examples.
- [Equipment state machines](general/FSM_EN.md)—functional elements, operational states, modes, alarms, transitions, actions, and time; a transition diagram and matrix example.
- [Procedures and routes](proc/control_model_en.md) — the relationship between phases, equipment, paths, routes, and sequencers, with a worked process example.

### Program execution and exchange

- [Common software entities](general/common_program_entities_EN.md)—a working list of shared concepts, data, and interfaces, optional extensions, and implementation boundaries for documentation and ontology development.
- [Program structure](general/program_structure_EN.md)—task-cycle organization, handler order, data ownership, and delays; the overall application structure.
- [Object data, configuration, and exchange](general/object_data_and_exchange_EN.md)—the core explanation of internal `CFG` data, compact HMI interfaces, parameter buffers, identity and type, and retained configuration.
- [Runtime services](runtime/README_EN.md) — task context, area statistics and PLC coordination.
- [TASKFN and PLCFN](runtime/plcfn_en.md) — responsibilities, interfaces, call order and earlier implementation.
- [EQ_TO_PLCSTAT](runtime/eq_to_plcstat_en.md) — equipment contributions to area snapshots.
- [PLC statistics and status bits](runtime/plc_statistics_en.md)—counter meanings, per-cycle aggregation, snapshots, state and alarm bits, and timing indicators.
- [Naming rules and recommendations](general/naming_EN.md)—equipment and signal names, I/O suffixes, reserves and DUMMY variables, current type names, and renaming consequences.

### Implementation and verification

- [Masterdata representation](masterdata/README_EN.md)—the agreed list of worksheets and gradual definition of required fields and relationships.
- [Platform implementations](platforms/README_EN.md)—libraries and examples for individual environments; [Control Expert](platforms/control-expert/README_EN.md) contains tasks for the base library and three simple LVL2 types.
- [Verification](tests/README_EN.md)—testing rules, component test plans, procedures, acceptance criteria, and test-code examples.

### External models and integration

- [Physical assets and links to PFw2](general/physical_assets_EN.md)—the external Physical Asset model; optional references from masterdata and other implementation descriptions, without bringing asset accounting into the framework.

### Origins and development of PFw2

- [Sources for developing the PFw2 concept](general/references_EN.md)—bibliography, the author's analytical work, and applicability limits.
- [Change overview](CHANGELOG_EN.md)—changes from PACFramework v1, retained concepts, implementation limitations, and possible extensions.
- [Differences between PFw2 and PACFramework](PFw2_changes_from_PACFramework_EN.md)—a current overview of the main differences from classic PACFramework.

General descriptions explain platform-independent PFw2 contracts. Platform packages show their implementation in a particular environment and record their own readiness status.

## Historical materials

[Early PFw2 drafts](legacy/early-pfw2-drafts/README.md) document the origins of older scripts and structures. Use them for historical context only.

In particular, documents describing `LVL0`, channel maps, old HMI models `AIVARHMI`/`AIVARCFG`, `MODULES/CH`, or the old `TASK` model must not override the current rules in `codex-skills/pfw2-development`.

## Using the skill in projects

[Codex skill for PFw2](codex-skills/pfw2-development/SKILL.md) is a separate entry point for agents, with reusable rules and routing to topic references. Human readers should start with the guide above.

Projects implementing PFw2 use this repository as a source of reusable framework rules. Facts about a particular project belong in its own `AGENTS.md`, masterdata, generators, and exported PLC artifacts. Do not add local project paths, tag lists, equipment counts, or generated snapshots to the general skill.

### Installing the skill

For local development, the skill folder in the repository can be exposed through a directory link; on Windows, a directory junction is suitable. The installed and repository paths then access the same files without copying changes separately. Before replacing an existing installed copy, compare its entire contents with the source, review differences, and retain a backup outside skill discovery directories. After linking, verify the target and access to `SKILL.md` and `references/` through the installed path.

Clone or download this repository, then copy the entire `codex-skills/pfw2-development` folder, including `references/` and `LICENSE.txt`, into the Codex skills directory. If `CODEX_HOME` is configured, the entry point is `$CODEX_HOME/skills/pfw2-development/SKILL.md`; otherwise it is `~/.codex/skills/pfw2-development/SKILL.md`. For installation in one project only, place the folder at `.agents/skills/pfw2-development` in the consuming project.

Purpose and navigation are provided in [SKILL.md](codex-skills/pfw2-development/SKILL.md). The skill does not require access to the author's local projects. Supply your own project artifacts to apply implementation-specific rules. Review the existing installation before replacing it; update both the entry point and all supporting materials.

The copied folder contains reusable rules and ST examples; it is not a ready-to-import PLC library. Full human-readable descriptions, workflow examples, platform imports, and detailed verification procedures remain in this repository. Links from the installed skill to these materials use public GitHub URLs; relative paths mentioned in the text refer to this repository, not the consuming project. For offline work or reproduction at a fixed revision, retain the corresponding local repository copy. A file's local existence does not mean an unpublished change is already available on GitHub.

The standalone installation package includes the [MIT license](codex-skills/pfw2-development/LICENSE.txt). Retain it with the copies you distribute.

### Public materials and local working context

Use impersonal exposition throughout project documentation rather than first-person plural narration ("we distinguish", "we record"). In Ukrainian, use forms such as "сигнали об'єднують", "результати фіксують", and "межі перевіряють"; for recommendations, use "слід розрізняти", "варто перевірити", or "доцільно виділити". Choose wording that preserves whether a statement describes an approach or recommends an action; do not turn descriptions into new requirements. Name a concrete actor directly when appropriate: "the valve processes the command" or "the procedure takes the state into account". Apply the same neutral style in English without forcing passive constructions.

For Ukrainian text, use straight double quotation marks U+0022 (`"..."`). Do not use guillemets or typographic quotation marks.

Maintain human-readable documentation in Ukrainian and English as separate files with reciprocal language-switch links. When a document changes, update both versions, preserving meaning, decision status, and verification boundaries. Do not translate technical identifiers or executable example code. Historical materials retain their status in both languages. The agent-readable `codex-skills/pfw2-development` package is maintained separately.

Every documentation section folder must contain a `media/` subfolder for figure, diagram, and other illustration files. Keep text documents in the section folder and illustration files in its `media/`, using relative links from the documents. Apply this layout to all documentation sections, including the `guide/` directory. Track an empty subfolder in Git with `.gitkeep`.

All figures, diagrams, and tables in descriptions must have visible numbered captions with meaningful titles, including SVG, Mermaid, and text diagrams. Image alternative text or a title inside an illustration does not replace its caption. Each full kind-and-number designation must be unique within the document; numbering across documents is not required. Examples: “Figure 1. Installation layout” and “Table 1. Signal list.” Diagrams may share figure numbering or have a separate sequence. Place table captions before tables and figure/diagram captions after them; when materials change, check numbering and references in the text.

Published documentation, examples, and general skill instructions are version-controlled. Links must point to files in this repository or public web resources. Local filesystem paths, private project details, discussion drafts, and internal skill-maintenance notes remain outside public materials.

The root `AGENTS.md` and directories `.local/`, `.agents/`, and `.codex/` hold local working context and settings and are ignored by Git. They are not needed to use the public skill and are absent from a normal repository clone. Git ignore rules neither remove already tracked files nor protect files manually added to an archive.
