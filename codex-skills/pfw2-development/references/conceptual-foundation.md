# PFw2 Conceptual Foundation

PFw2 inherits the purpose and core engineering ideas of PACFramework while changing several implementation mechanisms. Use these principles to reason about architecture and new functionality; do not treat PFw1 data structures as PFw2 requirements.

## Purpose

PFw2 is a reusable application framework for PLC/PAC-based control systems and their SCADA/HMI, diagnostic, and integration layers. It is intended to:

- reduce repetitive engineering and human error;
- give teams a shared vocabulary and repeatable object behavior;
- improve commissioning, troubleshooting, maintenance, and operator training;
- make large, evolving projects reproducible from structured project data;
- support continuous, discrete, and batch-oriented applications without coupling the framework to one plant or hardware platform;
- provide stable functional objects to upper-level systems instead of exposing only raw PLC signals.

The framework is a set of architectural rules, data contracts, and reusable behavior. A platform library or generated project is one implementation of the framework, not the framework itself.

## Object and Context Model

Represent the controlled system as coherent objects with data and behavior, not as a flat tag collection. An object should expose the context needed to use it correctly, including relevant value, state, mode, command result, quality, alarm, blocking, simulation, forcing, and diagnostic information.

Process raw data as close as practical to the controlled equipment. PLC-side objects should turn signals into meaningful equipment state and diagnostics so SCADA/HMI, historians, MES/MOM, and other consumers do not have to reconstruct essential control semantics independently.

Structured context improves situational awareness. A displayed value without quality, operating state, limits, or equipment context can be technically current but operationally misleading.

## Functional Hierarchy and Ownership

Use a functional hierarchy inspired by ISA-88/ISA-95 equipment concepts, adapted to the actual project. In the current PFw2 core:

```text
physical I/O -> LVL1 signal processing -> LVL2 equipment -> higher control/procedure layers when needed
```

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
