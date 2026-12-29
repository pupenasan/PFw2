[PFw2](../README.md) > [Procedural control](README_EN.md) > [Entity inventory](program_entities_en.md)

# ROUTE_ALLOC_PATH — allocate a path to a route

[English](route_alloc_path_en.md) | [Українська](route_alloc_path_uk.md)

> **Deferred.** Final agreement on [the scope of procedural, recipe and coordination control](README_EN.md) is pending.

## Purpose and use

This handler connects the route state to the allocation service for an individual path. It preserves the rule that ROUTE owns PATH.

The material-flow model is separate from the active phase algorithm. A path collects the states of its part of the scheme; a route combines the required paths. These objects are needed where there is an independent aggregate state, direction selection or shared use, rather than for every physical segment.

**Status.** Description of an existing component; the example was checked by static analysis of the export dated 12 November 2026.

## Data and interface

Table 1. Interface of `ROUTE_ALLOC_PATH`.

| Direction | Argument | Type |
| --- | --- | --- |
| IN_OUT | `ROUTE` | `PATH_CFG` |
| IN_OUT | `PATH` | `PATH_CFG` |

Nominal result: `BOOL`. Its meaning and applicability are explained below; `IN_OUT` means that the supplied data can be changed.

## Behavior

When ROUTE.STA.ACTIVE AND ROUTE.STA.CANALLOC is true, calls PATH_ALLOCATE with OWNER_ID=ROUTE.ID and returns its BOOL result. Otherwise returns FALSE.

## Application rules

Call for each route component whose allocation must be maintained. Application phase logic forms ACTIVE; do not assume that it equals WRK. In several phases, activity is retained until entry into IDLE, including terminal states.

## Implementation example

The example reproduces the corresponding mechanism of the checked Machine Expert basis. Comments are shortened and ST formatting is aligned; technological names in adapted fragments are illustrative. This text is not a compilation or execution report. The application must supply the required types and services.

```st
FUNCTION ROUTE_ALLOC_PATH : BOOL
VAR_IN_OUT
    ROUTE : PATH_CFG;
    PATH : PATH_CFG;
END_VAR

IF ROUTE.STA.ACTIVE AND ROUTE.STA.CANALLOC THEN
    ROUTE_ALLOC_PATH := PATH_ALLOCATE(
        OWNER_ID := ROUTE.ID,
        PATH     := PATH
    );
ELSE
    ROUTE_ALLOC_PATH := FALSE;
END_IF
END_FUNCTION
```

## Specifics and limits

FALSE can indicate either an unmet prerequisite or rejection by PATH_ALLOCATE; the function returns no separate reason. Omitting calls does not release the resource immediately: it stops renewal until timeout.

[Interaction model](control_model_en.md), [component inventory](program_entities_en.md).

## Verification

Criteria and procedures for this component are in the [procedural-component verification plan](../tests/procedural_components_en.md). Integration scenarios are in the [general plan](../tests/procedural_control_en.md). No runtime checks were performed while preparing this description.
