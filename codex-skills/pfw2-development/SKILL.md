---
name: pfw2-development
description: Develop, analyze, review, and document PACFramework/PFw2 control projects in Schneider Electric EcoStruxure Machine Expert with IEC 61131-3 ST, LVL1 variables, LVL2 equipment objects, HMI/debug buffers, alarms, persistent parameters, and simulation patterns. Use for PFw2 architecture and implementation; do not use for unrelated PLC frameworks.
metadata:
  short-description: PFw2 PLC framework rules
---

# PFw2 Development

Use this skill when working on PFw2/PACFramework-v2 architecture, ST code, PLCopen XML exports, generated LVL1/LVL2 artifacts, equipment function blocks, HMI/debug buffers, parameter buffers, alarms, blocking, or simulation.

PFw2 is a framework pattern for Schneider Electric EcoStruxure Machine Expert / Logic Builder projects, currently used with Modicon M251/M262-class projects. Do not infer M172 / Machine Expert - HVAC hardware, library, or project assumptions from similarly named skills.

## Routing

Read only the references relevant to the current task:

- For hierarchy, object model, PLC-level objects, and source-of-truth rules, read [references/architecture.md](references/architecture.md).
- For LVL1 variable handling, `VARHMI`, dummy variables, forcing, and I/O quality, read [references/lvl1-vars.md](references/lvl1-vars.md).
- For LVL2 equipment FB rules, local FB instance constraints, command ownership, drive/valve patterns, and HMI state conventions, read [references/lvl2-equipment.md](references/lvl2-equipment.md).
- For `EQBUF`, `PRM`, `R_PRM`, persistent configuration, and buffer integrity rules, read [references/buffer-and-persistent.md](references/buffer-and-persistent.md).
- For `AL1/AL2/AL3`, `ALBAD`, `ALBADL`, `BLCK`, `ACK`, and PLC alarm aggregation, read [references/alarms-and-blocking.md](references/alarms-and-blocking.md).
- For LVL2 simulation patterns, read [references/simulation.md](references/simulation.md).
- For ST style in Machine Expert projects, read [references/st-style-machine-expert.md](references/st-style-machine-expert.md).

## Core Behavior

Prefer the project’s current `AGENTS.md`, `masterdata`, generator, and PLCopen XML export as the project-specific source of truth. This skill supplies reusable PFw2 rules, not project-specific tag lists, object counts, or generated code snapshots.

When analyzing generated code, distinguish three layers:

- What exists in the data model or `*_CFG` structures.
- What is actually exchanged through HMI/debug/config buffers.
- What is runtime state, statistics, or implementation memory and should not be treated as configurable persistent data.

When uncertain, inspect the actual generated ST/XML and the generator before generalizing a rule.
