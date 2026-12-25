# PFw2

[English](README.md) | [Українська](README_UA.md)

PFw2 (PACFramework V2) is a set of rules, recommendations, data structures, and software components for developing PLC/PAC application software. In this repository the current machine-readable PFw2 rules are maintained as a Codex skill.

## Current Sources

- [Program structure (UA)](general/program_structure_UA.md) - task-cycle organization, handler order, data ownership and latency; overall application structure.
- [Runtime services (UA)](runtime/README.md) - PLCFN, equipment-state aggregation and PLC statistics; these services are distinct from equipment CM.
- [Control modules (UA)](cm/README.md) - CM LVL1, CM LVL2 and their supporting mechanisms.

- [Приклади типів LVL2 (UA)](cm/lvl2_examples_uk.md) — початковий набір DRV, VLVD і VLVA на основі першої версії; призначення та стан підготовки прикладів.

- [Автомати станів обладнання (UA)](general/FSM.md) — функціональні елементи, операційні стани, режими, тривоги, переходи, дії та час; приклад діаграми й матриці переходів.

- [Джерела для опрацювання концепції PFw2 (UA)](general/references_UA.md) — бібліографія, авторські аналітичні роботи та межі їх застосовності.

- [Фізичні активи та зв'язки з PFw2 (UA)](general/physical_assets_UA.md) — зовнішня модель Physical Asset; опціональні посилання з майстерданих та інших описів реалізації, без включення обліку активів до каркасу.

- [Модель апаратної конфігурації та інтерфейсів (Device, UA)](general/device_model_UA.md) — окрема модель, робочий опис пристроїв, даних і прив'язок; дослідницькі зіставлення зібрані в окремому розділі роздумів.

- [Представлення майстерданих (UA)](masterdata/README.md) — погоджений перелік таблиць-аркушів і поступове означення обов'язкових полів та зв'язків.

- [Правила декомпозиції обладнання (UA)](general/equipment_decomposition_UA.md) — критерії меж об'єктів, склад і спільне використання, відокремлення процедур та результати для типів і майстерданих.

- [Процедурне керування (UA)](proc/README.md) — принципи, апаратурні процедурні елементи, команди, режими, взаємодія з CM та межі поточної реалізації.

- [ЖЦ розроблення ПЗ з використанням PFw2 (UA)](lifecycle/README.md) — результати, ресурси, учасники, керування ітераціями й технічні роботи на демонстраційній установці T1/T2 і D1/D2; робоче керівництво.

- [Naming rules and recommendations (UA)](general/naming_UA.md) - equipment and signal names, IO suffixes, reserves versus dummy variables, current type names and rename consequences.

- [CM LVL2 — загальний опис і навігація](cm/lvl2_uk.md) — таблиця посилань на всі спільні програмні елементи на початку документа; далі принципи побудови, інтерфейси, команди, стани, тривоги, обмін та імітація.

- [CM LVL1 (UA)](cm/lvl1_uk.md) - signal-processing purpose, common contracts, seven type descriptions, implementation examples and links to verification plans.

- [Common program entities (UA)](general/common_program_entities_UA.md) - working inventory of common concepts, data and interfaces, optional extensions, and implementation boundaries for documentation and ontology development.

- [PLC statistics and status bits (UA)](runtime/plc_statistics_uk.md) - counter meanings, per-cycle aggregation, snapshots, status/alarm bits and time indicators.

- [Object data, configuration and exchange (UA)](general/object_data_and_exchange_UA.md) - the main explanation of internal `CFG` data, compact HMI interfaces, parameter buffers, identity/type and persistent configuration.

- [Equipment hierarchy (UA)](general/equipment_hierarchy_UA.md) - the complete role model, PFw boundaries, proposed intermediate levels, interaction and HMI guidance.

- [CHANGELOG_UA.md](CHANGELOG_UA.md) - human-readable Ukrainian overview of changes from PACFramework v1, retained concepts, implementation limits, and possible extensions.
- [codex-skills/pfw2-development/SKILL.md](codex-skills/pfw2-development/SKILL.md) - reusable public Codex skill, including its supporting references.
- [PFw2_guide_UA.md](PFw2_guide_UA.md) - Ukrainian human-readable guide to PFw2 architecture and implementation rules.
- `PFw2_changes_from_PACFramework_UA.md` - current Ukrainian summary of key PFw2 differences from classical PACFramework.
- [runtime/plcfn_uk.md](runtime/plcfn_uk.md) - the consolidated PLCFN reference: HAL role, interfaces, structures, a Machine Expert implementation example and proposed task/AREA extensions.
- [runtime/eq_to_plcstat_uk.md](runtime/eq_to_plcstat_uk.md) - equipment-state aggregation for PLCFN: purpose, interface and implementation example.
- [tests/README.md](tests/README.md) - testing rules, component test plans, procedures, acceptance criteria and test-code examples.
- `general/` - working notes for general mechanisms such as buffers and FSM.
- [Models and program elements — working concept (UA)](general/models_working_UA.md) - related models, role-bearing signals, reserves, and functional responsibilities; a working concept, not an implementation specification.

The PFw2 skill separates platform-independent framework rules from implementation examples. Platform references, such as the EcoStruxure Machine Expert example, demonstrate how PFw2 contracts can be represented in a particular environment; they do not define the PFw2 core.

- [Platform abstraction model (UA)](general/platform_abstraction_UA.md) - HAL purpose, common PLC abstractions, program entities and diagrams; a working conceptual model.

- [Платформні реалізації](platforms/README.md) — бібліотеки й приклади для окремих середовищ; [Control Expert](platforms/control-expert/README.md) містить завдання на базову бібліотеку та три прості типи LVL2.

## Legacy Material

`legacy/early-pfw2-drafts` contains older PFw/PFw2 draft documents. They are kept for migration context and to explain why older scripts or structures were created, but they are not current PFw2 rules.

In particular, documents that describe `LVL0`, channel maps, old `AIVARHMI`/`AIVARCFG` HMI models, `MODULES/CH`, or the old `TASK` model must not override the current PFw2 rules in `codex-skills/pfw2-development`.

## Using the Skill from Projects

Projects that implement PFw2 should treat this repository as the source of reusable framework rules and keep project-specific facts in their own `AGENTS.md`, masterdata, generators, and exported PLC artifacts. Do not add local project paths, tag lists, equipment counts, or generated snapshots to the reusable skill.

### Installing the Skill

Clone or download this repository, then copy the entire `codex-skills/pfw2-development` directory, including `references/` and `LICENSE.txt`, into your Codex skills directory. The resulting entry point is `$CODEX_HOME/skills/pfw2-development/SKILL.md` when `CODEX_HOME` is configured, otherwise `~/.codex/skills/pfw2-development/SKILL.md`. For a project-local installation, place the same directory at `.agents/skills/pfw2-development` in the consuming project.

Read [SKILL.md](codex-skills/pfw2-development/SKILL.md) for scope and reference routing. The skill does not require access to the author's local projects. Supply your own project artifacts when applying implementation-specific rules. Review an existing installation before replacing it; updates should include the supporting references as well as the entry point.

The copied folder contains reusable rules and ST examples; it is not a ready-to-import PLC library. Full human descriptions, workflow examples, platform imports and detailed test procedures remain in this repository. Links from the installed skill to those materials use public GitHub URLs; repository-relative paths mentioned in text refer to this repository, not the consuming project. Keep a matching checkout when working offline or when reproducibility requires a fixed revision. Local file existence does not mean that an unpublished change is already available on GitHub.

The independently installed package includes the [MIT license](codex-skills/pfw2-development/LICENSE.txt). Keep it with redistributed copies.

### Public Content and Local Authoring

Усі рисунки, схеми й таблиці в описах повинні мати видимі підписи з номером і змістовною назвою, зокрема SVG, Mermaid та текстові схеми. Альтернативний текст зображення або назва всередині рисунка підпису не замінюють. Повне позначення виду й номера має бути унікальним у межах документа; наскрізна нумерація між документами не потрібна. Наприклад: «Рис. 1. Склад установки», «Таблиця 1. Перелік сигналів». Схеми можна нумерувати разом із рисунками або окремо. Підпис таблиці розміщують перед нею, рисунка чи схеми — після; за зміни складу матеріалів перевіряють нумерацію та посилання в тексті.

Published documentation, examples, and reusable skill instructions belong in version control. Links must target files within this repository or public web resources. Keep local filesystem paths, private project evidence, draft conversations, and skill-maintenance discussions outside the published content.

Root `AGENTS.md`, `.local/`, `.agents/`, and `.codex/` are reserved for local authoring context and configuration and are ignored by Git. They are not required to use the public skill and are not distributed with a normal clone. Git ignore rules do not remove files already tracked or protect files included manually in an archive.
