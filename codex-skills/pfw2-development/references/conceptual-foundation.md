# PFw2 Conceptual Foundation

PFw2 inherits the purpose and core engineering ideas of PACFramework while changing several implementation mechanisms. Use these principles to reason about architecture and new functionality; do not treat PFw1 data structures as PFw2 requirements.

## Purpose

Device is an accepted separate model of hardware configuration and interfaces, without an additional LVL. CM classification, historical LVL0 analogies and mappings to ISA/AML are discussion only, not working architecture rules; see [device-model.md](device-model.md).

For the separate Device view of hardware types, installed instances, interfaces and signal bindings, read [device-model.md](device-model.md). It complements the Equipment role hierarchy and platform/HAL view. A separate named data type per device type is the intended design rule, not a claim that every current mapping already implements it. Detailed addressing and masterdata mapping remain under development.

PFw2 is a reusable application framework for PLC/PAC-based control systems and their SCADA/HMI, diagnostic, and integration layers. It is intended to:

- reduce repetitive engineering and human error;
- give teams a shared vocabulary and repeatable object behavior;
- improve commissioning, troubleshooting, maintenance, and operator training;
- make large, evolving projects reproducible from structured project data;
- support continuous, discrete, and batch-oriented applications without coupling the framework to one plant or hardware platform;
- provide stable functional objects to upper-level systems instead of exposing only raw PLC signals.

The framework is a set of architectural rules, data contracts, and reusable behavior. A platform library or generated project is one implementation of the framework, not the framework itself.

When comparing versions, state the LVL2 package boundary explicitly: PACFramework v1 platform libraries shipped typical drive and valve handlers alongside common mechanisms. PFw2 does not include a ready-made catalog of concrete LVL2 types as a mandatory framework component. Applications implement the required types using common construction and interaction principles; an additional library may supply reusable implementations. Type patterns and checked project examples are not that ready-made library. The human comparison is maintained in `CHANGELOG_UA.md` and `PFw2_changes_from_PACFramework_UA.md` in the documentation repository.

## Object and Context Model

### Functional model and ontology direction

A general functional model is a further development direction: connect PFw functions, program elements, data and interfaces using multiple levels of detail. Distinguish data flows, commands, calls and ownership. The focused platform abstraction model remains a view of platform dependence, not the complete functional model.

The documentation repository is also intended as the conceptual foundation for a possible PFw ontology, potentially represented in OWL. Keep concepts distinct from their implementations; give definitions, scope, named relationships, examples and maturity status. A program element implementing a function, an equipment object having a technological role, and a signal being represented by a variable are different relationships. Do not claim an implemented OWL ontology or invent agreed OWL classes/properties from this direction alone.

For the dedicated Equipment hierarchy description, agreed scope and proposed intermediate levels, read [equipment-hierarchy.md](equipment-hierarchy.md).

### Working concept: related models and program elements

PFw retains ISA-88 CM semantics for CM LVL2 equipment (including composite/nested CM) and CM LVL1 technological variables, without own procedural control. Only CM LVL0 was removed. Aggregation alone does not create an EM or another LVL; see [equipment-hierarchy.md](equipment-hierarchy.md).

The **Equipment model** denotes the entire hierarchical equipment role model. Its scope is not limited to LVL2 equipment objects. The exact levels, their names, and relationship rules remain to be elaborated; this terminology does not establish implemented higher-level objects.

Present the complete Equipment hierarchy starting at **Enterprise** to explain the equipment's overall context. **Work Center is the highest equipment-model level within PFw's scope**; higher levels provide its context in the complete hierarchy. These are boundaries of the working concept, not evidence that corresponding program objects are implemented. Intermediate levels and their names still require elaboration; do not invent a mandatory chain of levels.

The working concept dated 2026-11-23 distinguishes the equipment role model, the procedural model, and the platform abstraction model (Ukrainian: «Модель абстрагування від платформи»; diagram caption: «Межа платформної залежності PFw»). The scope remains provisional. Program elements implement functions and interfaces in the context of these related models; do not assume a one-to-one mapping between program elements and model objects. A valve may implement equipment behavior and exchange interfaces while being used by a procedural phase, without becoming a procedural object itself.

The platform abstraction model focuses on controller/runtime capabilities, the HAL boundary and its interfaces, and the PFw functional elements consuming these capabilities. It is not a complete functional decomposition of PFw. HAL is a boundary concept, not a separate model or necessarily a single module. Show PLC services (`PLCFN` with `PLC_CFG` and related adapters) and signal processing (`VARS` with LVL1 functions and I/O mappings) only as relevant to platform interaction: time, execution cycle, I/O, diagnostics, and system services. `VARS` alone is data storage, not the whole signal-processing function. Exact boundary placement still requires elaboration; do not claim the current implementation already has a fully isolated HAL.

Information semantics and exchange interfaces belong in the descriptions of their program elements. Distinguish data meaning from its transport. A separate framework-wide information or exchange model is not introduced at this stage; introduce an additional view only when a concrete need is established.

Functional elements denote responsibilities within an implementation (for example control, signal processing, diagnostics, parameterization, and exchange), not necessarily separate FBs. A function can use several program elements or a shared service. Exact program-element boundaries remain open.

For this working role model, leaf objects are signals with an assigned technological role. A type such as `DIVAR` alone does not assign that role. Role assignment is distinct from current enablement and must not be inferred solely from `STA.ENBL`. A role-bearing signal need not have an intermediate LVL2 parent if its role belongs directly to a higher equipment object. Reserve variables can remain in the PLC variable registry and service views without a synthetic equipment parent or duplicated instances. Their contribution to PLC diagnostics requires a separate rule.

These are conceptual working decisions, not claims about implemented behavior or instructions to refactor code. The current implementation remains the evidence for runtime behavior. The human-readable working concept is maintained in `general/models_working_UA.md` in the PFw2 documentation repository; this summary is self-contained so the skill does not require that repository at runtime.

Represent the controlled system as coherent objects with data and behavior, not as a flat tag collection. An object should expose the context needed to use it correctly, including relevant value, state, mode, command result, quality, alarm, blocking, simulation, forcing, and diagnostic information.

Process raw data as close as practical to the controlled equipment. PLC-side objects should turn signals into meaningful equipment state and diagnostics so SCADA/HMI, historians, MES/MOM, and other consumers do not have to reconstruct essential control semantics independently.

Structured context improves situational awareness. A displayed value without quality, operating state, limits, or equipment context can be technically current but operationally misleading.

For the refined PLC-only HAL scope, inventory and diagram rules, read [platform-abstraction.md](platform-abstraction.md). Include software-generated timing and first-cycle services. TQMS is functionally part of PLCFN even when implemented separately. Mapping and conversions are implementation operations; field-device profiles are outside this view.

## Functional Hierarchy and Ownership

Use a functional hierarchy inspired by ISA-88/ISA-95 equipment concepts, adapted to the actual project. In the current PFw2 core:

```text
physical I/O -> LVL1 signal processing -> LVL2 equipment -> higher control/procedure layers when needed
```

Figure 1. I/O, signal processing, equipment and higher control interaction

LVL1 normalizes signals and isolates equipment logic from physical I/O details. LVL2 combines signals into an equipment object and owns its technological behavior. Higher layers coordinate equipment rather than taking over private LVL1 or LVL2 implementation state.

Give every command, state, and parameter one clear owner. Inter-layer interaction should use declared interfaces, command/state pairs, allocation, or another explicit contract. Avoid hidden writes across layers and avoid multiple writers to the same command.

PFw2 does not require every project to implement all ISA-88 hierarchy levels. Add equipment modules, units, procedural control, recipes, or production models only when the application needs them and the project defines their contracts.

## Data, Behavior, and Interfaces

Keep these concerns distinct even when a PLC platform stores them in related structures:

- runtime state describes what the object is doing now;
- configuration parameters define infrequently changed behavior;
- commands request transitions or actions;
- diagnostics explain quality, faults, and inability to act;
- statistics and implementation memory support operation but are not configuration;
- HMI and communication structures are external contracts, not automatic copies of internal memory.

State variables must not silently become configuration inputs. Commands should be transient requests or explicitly held commands according to the equipment contract; they must not create accidental second ownership of outputs.

## Observability, Diagnostics, and Alarms

Design objects so faults can be detected, localized, and explained. Propagate signal quality upward and let equipment logic decide its technological consequence. Treat a failed or disabled signal differently from a valid process alarm.

Technological alarms belong with the equipment or process behavior that provides their context. Signal or channel quality belongs to signal processing. Blocking is an equipment state and may remain latched after the initiating condition disappears until the defined acknowledgement or recovery action occurs.

Aggregate object states for plant-wide awareness: manual mode, forcing, simulation, warnings, critical alarms, bad quality, and blocking should be visible without losing the object-level cause.

## Commissioning and Simulation

Forcing, simulation, debug views, and contextual configuration are framework capabilities, not ad-hoc temporary code. They should allow engineers to test input handling, output paths, equipment reactions, abnormal conditions, and operator behavior without obscuring whether a value is real, forced, or simulated.

Simulation should reproduce observable equipment behavior through the same external signals and commands used by normal logic. This supports commissioning, automated checks, demonstrations, and operator training while keeping the production control contract intact.

## Reproducibility and Integration

Standardize object representation before automating project generation. Use masterdata to describe project instances and relationships; derive PLC declarations and calls, I/O mapping, HMI/IoT models, navigation, and documentation from that source where supported.

External integrations should consume stable object semantics and compact contracts. Communication protocols solve transport, but they do not by themselves define equipment meaning, data quality, ownership, or command behavior.

Use buffers for data that does not need continuous exchange, especially configuration and diagnostics. Protect request identity and data integrity, and keep client session state outside the shared PLC buffer.

## PFw1 Concepts That Are Not PFw2 Rules

The PACFramework v1 documentation is valuable for motivation and theory, but the following PFw1 mechanisms must not be reintroduced into PFw2 by inheritance alone:

- a separate `LVL0` channel-object layer, PLC map, or dynamic channel allocation;
- `CLSID` as the universal class and identity mechanism;
- LVL1 as an independent full HMI object;
- technological alarms owned by LVL1;
- a client taking persistent ownership of a shared configuration buffer;
- handwritten duplication of project data already represented by masterdata;
- a mandatory fixed catalog of equipment classes or hierarchy levels.

When a PFw1 concept appears useful, preserve its engineering goal and re-evaluate its mechanism against current PFw2 architecture, project evidence, and platform constraints.
