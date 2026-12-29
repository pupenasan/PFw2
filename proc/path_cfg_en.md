[PFw2](../README.md) > [procedural control](README_EN.md) > [List of entities](program_entities_en.md)

# PATH_CFG — path and route data

[English](path_cfg_en.md) | [Українська](path_cfg_uk.md)

> **Deferred.** Final agreement on [the scope of procedural, recipe and coordination control](README_EN.md) is pending.

## Purpose and use

A common structure allows aggregating the states of a part of a stream and a composite route by the same means, leaving their composition and responsibility different.

The material flow model is separated from the active phase algorithm. A path collects the states of its part of the circuit; the route connects the required paths. These objects are required where there is a self-contained aggregated state, route selection, or sharing, rather than for each physical site.

**Status.** Description of the available component; example tested by static analysis of export from 12 November 2026.

## Data and interface

Table 1. Fields `PATH_CFG`.

| field | type | Content and terms of use |
| --- | --- | --- |
| `ID` | `UINT` | Path or route identifier; non-zero ROUTE.ID is used as the path owner. |
| `MATERIAL_TYPE` | `UINT` | Application sign of the type of material; state aggregators do not mean its universal reference. |
| `CULTURE_ID` | `UINT` | Applied numerical reference of the material context; do not assume the identity of the culture key in the database. |
| `STA` | `PATH_STA` | States of the passive model, availability and choice. |
| `CMD` | `PATH_CMD` | The command structure of the inherited active mechanism; its presence does not require PATH_CTRL. |
| `REQ` | `PATH_REQ` | Requests of the inherited mechanism; do not add an active performer by themselves. |
| `OWNER_ID` | `UINT` | The identifier of the route that received the path; zero - no owner. |
| `ALLOC_T` | `UDINT` | The time of the last update of the allocation from TQMS, ms. |
| `STEP1` | `UINT` | Number of the first sequence; its content depends on the algorithm involved. |
| `T_STEP1` | `UDINT` | The accumulated time of the first step in the mechanism PATH_TIME_UPDATE, ms. |
| `STEP2` | `UINT` | Number of the second sequence; it is not a STEP1 of the PROC_MACH lifecycle. |
| `T_STEP2` | `UDINT` | Accumulated time of the second step, ms. |
| `T_PREV` | `UDINT` | Previous TQMS, ms; zero has the service value of the first call. |

## Behavior

The path has a static composition without an alternative direction; the route consists of the necessary paths. The state is aggregated regardless of the active phase. The route identifier and its ACTIVE affect resource allocation, but do not replace the CM control algorithm itself.

## Application rules

equipment at the border of two paths can enter both units, keeping one instance of CM. Choosing a path does not mean the right to control it. Do not create PATH for a one-time group without independent semantics or mirror ROUTE without additional content.

## An example of implementation

The example reproduces the corresponding mechanism of the proven basis of Machine Expert. Comments shortened, design of ST agreed; technological names in adapted fragments are conditional. This text is not a compilation or execution protocol. Dependencies on types and services must be provided by the application.

```st
TYPE PATH_CFG :
STRUCT
    ID : UINT;
    MATERIAL_TYPE : UINT;
    CULTURE_ID : UINT;
    STA : PATH_STA;
    CMD : PATH_CMD;
    REQ : PATH_REQ;
    OWNER_ID : UINT;
    ALLOC_T : UDINT;
    STEP1 : UINT;
    T_STEP1 : UDINT;
    STEP2 : UINT;
    T_STEP2 : UDINT;
    T_PREV : UDINT;
END_STRUCT
END_TYPE
```

## Features and limits

In the old PATH_CTRL, time fields are used as TQMS labels, and PATH_TIME_UPDATE interprets them as accumulated durations. This is an incompatibility of residual mechanisms, not two interchangeable ways of reading the same active contract.

[stand up](path_sta_en.md), [providing](path_allocate_en.md), [historical automaton](path_ctrl_legacy_en.md).

## Checks

The criteria and procedures for this component are given in [the plan of inspections of procedural components](../tests/procedural_components_en.md). Integration scenarios — in [in general](../tests/procedural_control_en.md). Runtime checks were not performed during description preparation.
