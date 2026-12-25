---
name: pfw2-development
description: Design, analyze, review, implement, and document platform-independent PACFramework/PFw2 control systems, including the object hierarchy, LVL1 signal processing, LVL2 equipment, HMI and communication models, alarms, parameters, simulation, masterdata, and generated artifacts. Use for PFw2 architecture and its platform implementations; do not use for unrelated PLC frameworks.
metadata:
  short-description: PFw2 PLC framework rules
---

# PFw2 Development

Use this skill when working on PFw2/PACFramework-v2 concepts, architecture, data contracts, masterdata, generated artifacts, LVL1/LVL2 implementation, procedural control, equipment behavior, HMI/debug buffers, parameter buffers, alarms, blocking, or simulation.

PFw2 is platform-independent. Treat PLC programming environments, controller families, code-generation formats, libraries, and platform-specific syntax as implementation adapters or examples, not as parts of the PFw2 core. Preserve the reusable object semantics and contracts while adapting their representation to the selected platform.

## Public Package Boundary

Maintain Ukrainian and English versions of public human-readable documentation as paired files with reciprocal language links. When changing a document, update both versions with the same semantics, decision status and verification limits. Do not translate technical identifiers or executable example code; historical material retains its status in both languages. This rule concerns human documentation, not a requirement to duplicate this agent-readable skill package.

Every figure, diagram and table in descriptions must have a visible caption containing a number and a meaningful title, including SVG, Mermaid and text diagrams. Image alt text or a title inside an SVG does not replace the document caption. Keep the full kind-and-number designation unique within each document; cross-document numbering is unnecessary. Diagrams may share figure numbering or have their own sequence. Place table captions before tables and figure/diagram captions after their content. Recheck numbering and in-text references when adding or moving material. The human authoring rule is also recorded in the documentation repository's README.

Component descriptions must be understandable without prior knowledge of masterdata. Explain object data, relationships and interfaces directly. Masterdata format, maintenance and generation belong to a separate contract; do not present them as an already familiar prerequisite or substitute for an object contract.

Write component documentation about PFw itself: purpose, data, interfaces, behavior and use. Use a verified platform implementation as the technical basis, not as the subject of every paragraph. Present applicable verified mechanisms as framework descriptions; isolate platform-specific details, evidence provenance and implementation deviations. Avoid repeatedly framing type lists and algorithms as a Machine Expert example. Do not generalize implementation defects into framework requirements or hide unresolved differences.

This directory is a reusable public skill. Keep its instructions and supporting references self-contained. Do not include author conversations, private implementation locations, machine-specific paths, or access assumptions. Keep maintenance discussions and private evidence in the consuming project's local, untracked authoring context; include only the resulting reusable technical guidance here. Documentation links must resolve within the public repository or point to public web resources.

## Installed package and companion documentation

The installed package consists of this entry point, `references/` (including the ST examples) and [LICENSE.txt](LICENSE.txt). Relative links within the package resolve from the file containing them. Paths such as `runtime/`, `cm/`, `masterdata/`, `proc/`, `lifecycle/` and `tests/` denote companion materials in the [PFw2 documentation repository](https://github.com/pupenasan/PFw2), not directories in the consuming project or mandatory files in the installed skill. Use a matching repository checkout or its public GitHub documents when the task needs a full component description, workflow example, platform import or test procedure. Do not combine mismatched revisions without checking the affected contract.

The references contain the reusable rules and example limits needed to apply the skill. Companion documentation and platform imports are not bundled as an executable PLC library. If a task requires an unavailable companion artifact, identify that limitation instead of reconstructing its contents. Keep project-specific artifacts and runtime evidence separate from the package.

## Routing

- For application/task-cycle organization, handler order, data age/ownership and the runtime/CM documentation boundary, read [references/program-structure.md](references/program-structure.md). PLCFN, PLC aggregation and PLC statistics belong to runtime services, not equipment CM; human descriptions are under `runtime/`.

- For external Physical Asset concepts, their distinction from Equipment/Device, and optional asset references in masterdata or implementation-related entities, read [references/physical-assets.md](references/physical-assets.md). Asset management is outside PFw2; no mandatory asset schema or runtime fields are introduced.

- For the accepted separate Device model of hardware configuration/interfaces, device types, project instances and signal bindings, read [references/device-model.md](references/device-model.md). It includes the agreed devtp minimum and target rule of a separate named data type per device type; distinguish this target from shared WORD mappings in the current example. Human descriptions are `general/device_model_UA.md` and `masterdata/devtp_uk.md`. CM/LVL0 interpretations and ISA/AML mappings are discussion only, not working rules or new architecture levels.

- For the agreed masterdata table inventory, mandatory equipment-type and equipment-instance fields, additional-field inventories and the boundary between agreed rules and open schema decisions, read [references/masterdata.md](references/masterdata.md). The human contract is `masterdata/README.md` in the documentation repository. Remaining table fields are under discussion; do not infer them from generation code or runtime CFG structures.

- For equipment decomposition criteria, object-boundary rationale, belonging versus shared use, optional KPI/scheduling criteria, equipment versus procedure decomposition and type/instance deliverables, read [references/equipment-decomposition.md](references/equipment-decomposition.md). The human explanation is `general/equipment_decomposition_UA.md` in the documentation repository. Use together with the Equipment role hierarchy; do not require every CM to have a step engine, production scheduling or KPI.

- For procedural control, equipment versus recipe procedures, cyclic processing, PROC_CFG/PROC_HMI, PROC_MACH, PROC_TRANS_A, modes, commands, timing and verified implementation deviations, read [references/procedural-control.md](references/procedural-control.md). The human section is `proc/README.md` in the documentation repository. Keep recipe/Batch/EM ownership proposals separate from checked procedural behavior.
- For the adapted procedural explanation connecting theory and practice, phase versus sequencer, passive PATH/ROUTE versus active CM commands, shared resources and a worked separation-process example, use the same reference and `proc/control_model_uk.md` in the documentation repository. Keep application patterns distinct from mandatory framework entities.
- For separate procedural/route component descriptions and their documentation map, read [references/procedural-components.md](references/procedural-components.md) together with the procedural-control reference. Table 4 of `proc/program_entities_uk.md` links all 30 filled descriptions. PHREQ_ASPIRATION is project-specific and excluded. Described legacy artifacts are not thereby active framework components; runtime validation and code corrections remain separate.

- To port the T1/T2 and D1/D2 demonstration plant, follow [simulation guidance](references/simulation.md).
- For the software-development lifecycle of control systems using PFw2, use `lifecycle/README.md` in the documentation repository: deliverables, inputs/resources, participants, iterative management, shared work and technical activity navigation. It develops one demonstration with tanks T1/T2, dosers D1/D2 and a shared selector valve. This is a working guide, not a completed implementation or a finalization of all masterdata schemas. It does not assume a ready-made LVL2 type library; detailed tests remain in `tests/`. If the documentation repository is unavailable, do not infer missing example requirements or treat its working choices as framework rules.

- For the shared LVL2 elements (MACHCORE and its substructures, MachEngFN, EQCMD_TO_VAR, VAR_TO_EQSTAIO, EQALM_ACK, EQ_TO_PLCSTAT, EQ_BUF handling and F_EQBUF_HASH), read [references/lvl2-common-elements.md](references/lvl2-common-elements.md). It distinguishes data types from handlers, defines actual helper contracts and routes to the human component descriptions.

- For the seven checked CM LVL1 types, actual DQVAR/AQVAR naming, field layouts, per-type behavior, quality/debug mapping and implementation limitations, read [references/lvl1-types.md](references/lvl1-types.md) together with [references/lvl1-vars.md](references/lvl1-vars.md). Human component descriptions cover data, processing and exchange as well as equipment roles.

- For the working inventory of common program entities, data and interfaces, application-dependent extensions, and concept/type/instance/container distinctions, read [references/common-program-entities.md](references/common-program-entities.md). Use it for component descriptions, functional modeling and ontology preparation; do not promote implementation examples into mandatory core entities.

- For the distinction between internal `CFG` data, runtime state, configuration, HMI contracts, identity/type and parameter exchange, read [references/object-data-and-exchange.md](references/object-data-and-exchange.md). Keep this explanation consistent with the human documentation when changing these rules.

- For the complete Equipment role hierarchy, PFw scope at Work Center, proposed intermediate levels, role belonging versus program interaction, and HMI navigation, read [references/equipment-hierarchy.md](references/equipment-hierarchy.md).

Read only the references relevant to the current task. For the Equipment model as the entire equipment role hierarchy, start with [references/conceptual-foundation.md](references/conceptual-foundation.md).

- For PFw2 purpose, framework invariants, object-oriented control model, observability, hierarchy, integration, and the boundary between inherited PACFramework concepts and retired PFw1 mechanisms, read [references/conceptual-foundation.md](references/conceptual-foundation.md).
- For hierarchy, object model, PLC-level objects, and source-of-truth rules, read [references/architecture.md](references/architecture.md).
- For the PLC platform abstraction model, HAL interface inventory and diagram rules, read [references/platform-abstraction.md](references/platform-abstraction.md).
- For naming rules for ST identifiers, equipment types, LVL1 variables, IO suffixes, reserves and generated names, read [references/naming.md](references/naming.md). The human explanation is [general/naming_UA.md](https://github.com/pupenasan/PFw2/blob/main/general/naming_UA.md); distinguish general recommendations from project-specific naming conventions.
- For LVL1 variable handling, `VARHMI`, dummy variables, forcing, and I/O quality, read [references/lvl1-vars.md](references/lvl1-vars.md).
- For the general CM LVL2 object description, common data and interfaces, task/call boundaries, memory ownership, commands/ACK, diagnostics, HMI, parameters and simulation, start with [references/lvl2-equipment.md](references/lvl2-equipment.md). It routes to detailed construction, CORE and type patterns; the human overview is `cm/lvl2_uk.md` in the PFw2 documentation repository.
- PFw2 has no fixed LVL2 equipment-type catalog. Concrete types and domain behavior are supplied by applications, implementation libraries or industry standards; the common framework specifies construction and interaction principles. Treat type patterns as examples, not mandatory core objects.
- The initial framework example set is DRV, VLVD and VLVA, based on first-version types. Separate self-contained type descriptions are [DRV](references/lvl2-types/drv.md), [VLVD](references/lvl2-types/vlvd.md) and [VLVA](references/lvl2-types/vlva.md). DRV now uses the existing driveFB verified against the implementation export; do not replace its sparse transition list with a universal state classifier. The valve examples remain authored illustrations, not validated by this drive review. VLVA uses an analog positioner output, not discrete open/close outputs. Read [references/lvl2-types/README.md](references/lvl2-types/README.md) for scope/status; the human index is `cm/lvl2_examples_uk.md`. Inclusion as an example does not establish a completed or runtime-tested library.
- For a full LVL2 object code construction template, section order, command placement, and AL3 aggregation sequence, read [references/lvl2-object-construction.md](references/lvl2-object-construction.md).
- For equipment state-machine design, functional elements, operational states versus modes/alarms, guards/actions, time and initialization, read [references/equipment-state-machines.md](references/equipment-state-machines.md). The human document is `general/FSM.md`.
- For CORE/common structure, state-engine construction, transition matrix usage, and ACK/latched-state responsibilities, read [references/lvl2-core.md](references/lvl2-core.md).
- For reusable LVL2 equipment type patterns such as drives, VFD drives, two-position valves/gates, positioning valves/gates, scales, and tanks, read [references/lvl2-types/README.md](references/lvl2-types/README.md) and then the relevant type pattern.
- For `EQBUF`, `PRM`, `R_PRM`, persistent configuration, and buffer integrity rules, read [references/buffer-and-persistent.md](references/buffer-and-persistent.md).
- For `AL1/AL2/AL3`, `ALBAD`, `ALBADL`, `BLCK`, `ACK`, and PLC alarm aggregation, read [references/alarms-and-blocking.md](references/alarms-and-blocking.md).
- For LVL2 simulation patterns, read [references/simulation.md](references/simulation.md).

## Implementation Examples

- For the Control Expert 16.4 / M580 platform decisions, DDT/DFB representation, explicit result outputs, memory ownership, initial time-adapter design and native import artifacts, read [references/example-control-expert.md](references/example-control-expert.md). These are implementation decisions pending component-stage verification, not portable-core rules.

- The planned Control Expert package includes the common services and three illustrative LVL2 types: a discrete valve, a modulating valve and a mixer drive with discrete start and analog speed reference. These are package examples, not a mandatory PFw2 equipment catalog or evidence of completed implementation. The documentation repository's `platforms/control-expert/README.md` records scope and status; do not infer missing interfaces or compiler/runtime validation from this plan.

Read an implementation example only when the user or project selects that platform, or when an example is useful for comparison. Do not generalize its syntax, controller assumptions, project layout, or tool artifacts into PFw2 requirements.

- For the EcoStruxure Machine Expert / Logic Builder example, including current ST syntax conventions and generated PLCopen XML handling, read [references/example-machine-expert.md](references/example-machine-expert.md). This example reflects experience with Modicon M251/M262-class projects; it does not define the PFw2 architecture and must not be applied to Machine Expert - HVAC/M172.

## Core Behavior

Keep lifecycle documents organized by work type, not as a mandatory waterfall. Describe alternative iteration entry conditions and a bounded result in each activity description: a new task, partial data, an existing component/application, or an issue found in verification. Select only relevant work; do not require completing the entire demonstration or every previous document. Equipment modeling may start with a small CM LVL2 mechanism/type list before detailed CM LVL1 tags and higher-level decomposition. Preserve explicit unknowns and distinguish partial design, implementation, simulation and commissioned readiness.

Explain lifecycle processes as recurring technical work (requirements, design, implementation, integration, verification/validation, deployment and maintenance), work management (iteration planning, responsibilities/resources, progress and change decisions), and consistency work (configuration/version control, masterdata/documentation, verification records). These are practical process groups, not a claim of a complete standards taxonomy. Iterations need only the activities and artifacts relevant to their result. Document/artifact sets can differ across iterations; aim to complete the first iteration promptly with sufficient inputs and evidence rather than delaying it for all future documentation. Check results, revise work or the task as necessary, record accepted results/open issues and select the next task.

For practical collaboration, recommend a shared Google Drive folder or comparable service for project materials, with a shared task list and discussion channel. Agree on folder structure, filenames, access and authoritative locations. GitHub/GitLab or similar code-versioning and collaboration platforms are options when the team has the relevant skills, not prerequisites for using PFw2. Tools may be combined, but identify the authoritative location for each artifact category and avoid divergent copies.

Use iterative-incremental development as the working lifecycle recommendation: technical activities recur within iterations, rather than being single-pass mandatory phases. For an iteration identify the task, expected result, responsible participant, affected artifacts and verification conditions. Record results/open issues and a coordinated checkpoint where appropriate. A checkpoint identifies compatible PLC, SCADA/HMI, masterdata, required tool/generator and documentation revisions with verification evidence and limitations; it can be intermediate and does not itself establish commissioning readiness. Assess dependent instances when changing reusable components or generators. Project-specific scope, responsibilities and delivery contents are agreed by participants; one person may hold multiple roles. Keep this guidance practical and scale recordkeeping to the project.

Multiple developers may work across the lifecycle concurrently. Prefer shared, access-controlled project resources and one authoritative masterdata source representing current project data and development state. Google Sheets is a suitable collaboration option, not a required PFw platform. Treat local exports as snapshots; reconcile changes back to the authoritative source rather than allowing divergent working truths. Distinguish proposed, agreed, implemented and verified decisions without inventing mandatory status columns. An updated masterdata record does not prove deployment. Record the masterdata revision used for deployment and link it to PLC/HMI versions, documentation and verification results. Human guidance: the shared-work section of `lifecycle/README.md` and the introduction of `masterdata/README.md` in the documentation repository.

Treat PLC hardware configuration and physical/network signal binding as a separate workflow activity whose timing is flexible. An I/O list and PLC hardware/channel/address map may arrive as inputs, be produced in parallel, or be refined after interface design. Logical tags and equipment masterdata need not wait for addresses; do not invent missing addresses. Late hardware results update masterdata and trigger rechecking the affected deployment data. Actual physical exchange and commissioning require the relevant completed bindings; simulation alone does not establish them. This engineering map does not restore CM LVL0 or the legacy PLC Map service. Human workflow navigation: `lifecycle/hardware_configuration_uk.md` in the documentation repository.

In the application workflow, masterdata artifacts can accumulate during requirements analysis, equipment decomposition and interface design. The project-data chapter consolidates and checks the accumulated results for manual or automated deployment; do not defer all data authoring to that chapter. This workflow does not establish a finalized table schema or require generation. Keep equipment composition distinct from process/procedure decomposition: tanks, dosing vessels and mechanisms are equipment; preparation, dosing and heating are actions using equipment. A procedure using an apparatus does not by itself classify that apparatus as an EM or a procedural object. Follow the Equipment role model when assigning roles.

Workflow step 2 produces a type-and-instance inventory: working type identifiers and names, purpose/distinguishing characteristics, assigned instances, known signals and explicit open questions. Step 3 produces each type's interface and behavior contract: process signals, commands, observable states/modes, parameters, diagnostics and reaction rules, plus instance signal bindings. Interface/behavior design may justify revising step-2 type boundaries; update the inventory and masterdata together. Step 4 consolidates and checks these results; step 5 implements handlers/FBs and platform data structures. Example type identifiers are application proposals, not an existing PFw LVL2 library catalog.

Keep detailed test plans, procedures, acceptance criteria and test-code examples in the documentation repository's `tests/` directory, grouped by component or platform as needed. Component descriptions keep a short testing section linking to the relevant test document. Do not duplicate procedures in both places. Distinguish contract checks, implementation-specific checks, test examples and actual execution reports; example code does not imply an automated runner or a passed test. Keep private installation results in local untracked context.

Process equipment program entities independently, without nesting object handlers along the equipment hierarchy, expecting the same task context for their interaction. Account for execution order; cross-task interaction needs an explicit exchange/consistency contract. See [references/equipment-hierarchy.md](references/equipment-hierarchy.md).

Preserve the CM hierarchy invariant: ISA-88 CM includes **CM LVL2** basic-control equipment (including nested/composite CM) and **CM LVL1** technological variables. These CM have no own ISA-88 procedural control. Only the former **CM LVL0** channel layer was removed. Aggregation alone does not create an EM or a new LVL. For classification, read [references/equipment-hierarchy.md](references/equipment-hierarchy.md).

Prefer the project’s current `AGENTS.md`, masterdata, generator, and native implementation artifacts as the project-specific source of truth. A native artifact may be PLCopen XML, another export format, or source files maintained directly by the selected platform. This skill supplies reusable PFw2 rules, not project-specific tag lists, object counts, platform configuration, or generated code snapshots.

When analyzing generated code, distinguish three layers:

- What exists in the data model or `*_CFG` structures.
- What is actually exchanged through HMI/debug/config buffers.
- What is runtime state, statistics, or implementation memory and should not be treated as configurable persistent data.

When uncertain, inspect the project’s actual source data, generator, and native artifacts before generalizing an implementation detail into a PFw2 rule.


Current PFw has no dynamic runtime channel mapping/rebinding. Bindings are established during application preparation. Input channels allow non-exclusive reading by several LVL1 variables; do not infer exclusive ownership of an input from an equipment link. Preserve single-writer/explicit-arbitration rules for outputs. See references/lvl1-vars.md and references/masterdata.md.
