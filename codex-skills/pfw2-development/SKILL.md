---
name: pfw2-development
description: Design, analyze, review, implement, and document platform-independent PACFramework/PFw2 control systems, including the object hierarchy, LVL1 signal processing, LVL2 equipment, HMI and communication models, alarms, parameters, simulation, masterdata, and generated artifacts. Use for PFw2 architecture and its platform implementations; do not use for unrelated PLC frameworks.
metadata:
  short-description: PFw2 PLC framework rules
---

# PFw2 Development

Use this skill when working on PFw2/PACFramework-v2 concepts, architecture, data contracts, masterdata, generated artifacts, LVL1/LVL2 implementation, equipment behavior, HMI/debug buffers, parameter buffers, alarms, blocking, or simulation.

PFw2 is platform-independent. Treat PLC programming environments, controller families, code-generation formats, libraries, and platform-specific syntax as implementation adapters or examples, not as parts of the PFw2 core. Preserve the reusable object semantics and contracts while adapting their representation to the selected platform.

## Routing

Read only the references relevant to the current task:

- For PFw2 purpose, framework invariants, object-oriented control model, observability, hierarchy, integration, and the boundary between inherited PACFramework concepts and retired PFw1 mechanisms, read [references/conceptual-foundation.md](references/conceptual-foundation.md).
- For hierarchy, object model, PLC-level objects, and source-of-truth rules, read [references/architecture.md](references/architecture.md).
- For naming rules for masterdata, ST identifiers, equipment types, LVL1 variables, IO suffixes, and generated names, read [references/naming.md](references/naming.md).
- For LVL1 variable handling, `VARHMI`, dummy variables, forcing, and I/O quality, read [references/lvl1-vars.md](references/lvl1-vars.md).
- For LVL2 equipment FB rules, local FB instance constraints, command ownership, drive/valve patterns, and HMI state conventions, read [references/lvl2-equipment.md](references/lvl2-equipment.md).
- For a full LVL2 object code construction template, section order, command placement, and AL3 aggregation sequence, read [references/lvl2-object-construction.md](references/lvl2-object-construction.md).
- For CORE/common structure, state-engine construction, transition matrix usage, and ACK/latched-state responsibilities, read [references/lvl2-core.md](references/lvl2-core.md).
- For reusable LVL2 equipment type patterns such as drives, VFD drives, two-position valves/gates, positioning valves/gates, scales, and tanks, read [references/lvl2-types/README.md](references/lvl2-types/README.md) and then the relevant type pattern.
- For `EQBUF`, `PRM`, `R_PRM`, persistent configuration, and buffer integrity rules, read [references/buffer-and-persistent.md](references/buffer-and-persistent.md).
- For `AL1/AL2/AL3`, `ALBAD`, `ALBADL`, `BLCK`, `ACK`, and PLC alarm aggregation, read [references/alarms-and-blocking.md](references/alarms-and-blocking.md).
- For LVL2 simulation patterns, read [references/simulation.md](references/simulation.md).

## Implementation Examples

Read an implementation example only when the user or project selects that platform, or when an example is useful for comparison. Do not generalize its syntax, controller assumptions, project layout, or tool artifacts into PFw2 requirements.

- For the EcoStruxure Machine Expert / Logic Builder example, including current ST syntax conventions and generated PLCopen XML handling, read [references/example-machine-expert.md](references/example-machine-expert.md). This example reflects experience with Modicon M251/M262-class projects; it does not define the PFw2 architecture and must not be applied to Machine Expert - HVAC/M172.

## Core Behavior

Prefer the project’s current `AGENTS.md`, masterdata, generator, and native implementation artifacts as the project-specific source of truth. A native artifact may be PLCopen XML, another export format, or source files maintained directly by the selected platform. This skill supplies reusable PFw2 rules, not project-specific tag lists, object counts, platform configuration, or generated code snapshots.

When analyzing generated code, distinguish three layers:

- What exists in the data model or `*_CFG` structures.
- What is actually exchanged through HMI/debug/config buffers.
- What is runtime state, statistics, or implementation memory and should not be treated as configurable persistent data.

When uncertain, inspect the project’s actual source data, generator, and native artifacts before generalizing an implementation detail into a PFw2 rule.
