# Examples of types of equipment LVL2

[English](lvl2_examples_en.md) | [Українська](lvl2_examples_uk.md)




Included in PFw2 is a small set of LVL2 examples where you can trace the application of common rules, from signals and commands to control, states, alarms, parameters, HMI and simulation. The initial set is based on types that had separate descriptions in the first version of PACFramework.

These examples are part of the framework materials. The application itself selects the required types and can create others. The kit is not an exhaustive list of equipment or a requirement to use exactly these implementations.

## Initial set

Table 1. Types for PFw2 examples and limits of prepared materials

| type | Purpose of example | What he has to show | Current state |
| --- | --- | --- | --- |
| [DRV](drv_en.md) | Motor with discrete start | Ready driveFB: prestart, control, RUN, states, alarm, HMI, buffer and statistics | Code and graph are checked with export; added driveSml; new compilation and runtime checks are not performed |
| [VLVD](vlvd_en.md) | Valve or gate with discrete control | One or two control commands, end positions, intermediate states, motion control | There are descriptions for people and agents, a graph and a minimal ST handler; compilation and runtime checks have not yet been performed |
| [VLVA](vlva_en.md) | Valve or gate with analog control | Task position, actual position, range and tolerance, control of task achievement | There are descriptions for people and agents, a graph and a minimal ST handler; compilation and runtime checks have not yet been performed |

The notation is retained for reference to the previous framework. Specific names of program elements, composition of fields and configurations are defined in the description of each example. For the DRV, a ready-made driveFB from a verified export is provided; for VLVD/VLVA, the author's educational ST-handlers are provided so far, not verified with the finished implementation. The code is contained in the type documents; [shared files and connections](../examples/lvl2/README_EN.md) described separately. This is not yet a completed integrated library and not a protocol of performed runtime tests.

The old list also included `VLVS` — a valve with an MEO-type mechanism. There is no separate description of this type among the checked old documents. It remains a candidate for the next addition; its behavior should not be equated with the analog positioning of the `VLVA`.

## How to prepare an example

Each example should be understood as a complete object: purpose and supported configurations, interfaces, own data, commands and modes, formation of outputs, state machine, alarm and acknowledgment, HMI, parameter exchange and a separate simulator. Detailed checks are stored in `tests/` with a reference from the type description.

General rules set [description CM LVL2](lvl2_en.md). For behavior you need to apply [description of machines equipment](../general/FSM_EN.md): explain states, conditions and priorities of transitions, actions and time, mode interaction and alarm. It is not enough just to call `MachEngFN`.

Old documents are the basis for the content and method of explanation. Fields, command codes, HMI packaging, support functions and algorithms must be checked against the current PFw2 contracts. Historical settings and removed mechanisms are not automatically returned. If the example relies on the current implementation, its features and deviations are described separately from the purpose of the object.

## Descriptions for agents and supporting patterns

For each type there is a self-contained description for agents: [DRV](../codex-skills/pfw2-development/references/lvl2-types/drv.md), [VLVD](../codex-skills/pfw2-development/references/lvl2-types/vlvd.md), [VLVA](../codex-skills/pfw2-development/references/lvl2-types/vlva.md). Inspection plans — [separately in tests](../tests/lvl2_examples_en.md).

Auxiliary patterns [simple drive](../codex-skills/pfw2-development/references/lvl2-types/drive-basic.md) and [two-position mechanism](../codex-skills/pfw2-development/references/lvl2-types/valve-two-position.md) complement the descriptions. [Positioning mechanism with discrete movement outputs](../codex-skills/pfw2-development/references/lvl2-types/valve-positioner.md) describes a different circuit and is not an implementation of the analog VLVA.

Drive patterns with IF, weights, and capacitance can also be used in projects. Their presence does not automatically include these types in the initial set of framework examples.
