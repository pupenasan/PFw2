[PFw2](../README.md) > [procedural control](README_EN.md) > [List of entities](program_entities_en.md)

# PATH_STA — aggregate flow states

[English](path_sta_en.md) | [Українська](path_sta_uk.md)

> **Deferred.** Final agreement on [the scope of procedural, recipe and coordination control](README_EN.md) is pending.

## Purpose and use

The structure explains whether the equipment is prepared, the direction is set, the resource is obtained, and whether the flow is running. These properties are required simultaneously and do not replace each other.

The material flow model is separated from the active phase algorithm. A path collects the states of its part of the circuit; the route connects the required paths. These objects are required where there is a self-contained aggregated state, route selection, or sharing, rather than for each physical site.

**Status.** Description of the available component; example tested by static analysis of export from 12 November 2026.

## Data and interface

Table 1. Fields `PATH_STA`.

| field | type | Content and terms of use |
| --- | --- | --- |
| `RDY` | `BOOL` | External preparation of components; does not automatically include ALM/BLCK/AUTO. |
| `RMTREADY` | `BOOL` | Preparedness for remote control according to the states of components, taking into account exceptions. |
| `AUTO` | `BOOL` | All considered CM in remote mode and not MAN. |
| `STRTD` | `BOOL` | The final state of operation of the considered equipment; not the launch command. |
| `OPND` | `BOOL` | The product path is available according to the criteria defined for the path. |
| `ALLOCATED` | `BOOL` | The allocation is current; in ROUTE, all paths are also checked to belong to this particular route. |
| `BLCK` | `BOOL` | There is blocking of at least one considered CM/path. |
| `AL1` | `BOOL` | The presence of the AL1 group in at least one component; not the number of alarm. |
| `AL2` | `BOOL` | The presence of the AL2 group in at least one component; not the number of alarm. |
| `AL3` | `BOOL` | The presence of the AL3 group in at least one component; not the number of alarm. |
| `EMPTY` | `BOOL` | Applied sign of emptying. |
| `NEEDTOCLEAN` | `BOOL` | Needs cleaning. |
| `CLEANING` | `BOOL` | Cleaning in progress. |
| `ISCLEAN` | `BOOL` | Purity confirmed. |
| `STPD` | `BOOL` | The final status of the stop of the considered equipment. |
| `CLSD` | `BOOL` | The passage is blocked; not necessarily simple NOT OPND in all mechanisms. |
| `B14` | `BOOL` | A backup item that also packs in PATHHMI. |
| `B15` | `BOOL` | A backup item that also packs in PATHHMI. |
| `ESTABLISHED` | `BOOL` | The regulations and other conditions correspond to the desired route. |
| `SELECTED` | `BOOL` | Selected option; formed by phase logic, not reset ROUTE_AGGR_INIT. |
| `ACTIVE` | `BOOL` | The option is used; the condition depends on the life cycle of a specific phase. |
| `CANALLOC` | `BOOL` | The current ability to provide a route by its ID and route owners; not a guarantee of atomic receipt. |

## Behavior

Readiness, operation, and part of material states are aggregated by AND, and blocking and alarm groups are aggregated by OR. The state of passage of a separate PATH is set by applied logic; PATH_AGGREQ_CORE does not calculate it by valves. In the route, STRTD and OPND also depend on ESTABLISHED.

## Application rules

For a continuous connection without an overlap body, set OPND=TRUE and CLSD=FALSE. For a manual, adjustable or three-position gate, the presence of a passage in the rules of the example is evaluated according to NOT CLSD; it is not a confirmation of a specific working position. Prevent conflicting OPND and CLSD. For the rotary gate, check compliance with the selected direction.

## An example of implementation

The example reproduces the corresponding mechanism of the proven basis of Machine Expert. Comments shortened, design of ST agreed; technological names in adapted fragments are conditional. This text is not a compilation or execution protocol. Dependencies on types and services must be provided by the application.

```st
TYPE PATH_STA :
STRUCT
    RDY : BOOL;
    RMTREADY : BOOL;
    AUTO : BOOL;
    STRTD : BOOL;
    OPND : BOOL;
    ALLOCATED : BOOL;
    BLCK : BOOL;
    AL1 : BOOL;
    AL2 : BOOL;
    AL3 : BOOL;
    EMPTY : BOOL;
    NEEDTOCLEAN : BOOL;
    CLEANING : BOOL;
    ISCLEAN : BOOL;
    STPD : BOOL;
    CLSD : BOOL;
    B14 : BOOL;
    B15 : BOOL;
    ESTABLISHED : BOOL;
    SELECTED : BOOL;
    ACTIVE : BOOL;
    CANALLOC : BOOL;
END_STRUCT
END_TYPE
```

## Features and limits

The initial TRUEs in the AND-aggregator do not mean a ready-made empty route. Material and cleaning features require separate sources and rules; the type itself does not implement product traceability.

[Aggregation CM](path_aggreq_core_en.md), [path aggregation](route_aggreq_path_en.md), [HMI](path_to_hmi_en.md).

## Checks

The criteria and procedures for this component are given in [the plan of inspections of procedural components](../tests/procedural_components_en.md). Integration scenarios — in [in general](../tests/procedural_control_en.md). Runtime checks were not performed during description preparation.
