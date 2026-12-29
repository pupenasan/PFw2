[PFw2](../README.md) > [Procedural control](README_EN.md) > [Entity inventory](program_entities_en.md)

# ROUTE_AGGREQ_PATH — a path contribution to a route

[English](route_aggreq_path_en.md) | [Українська](route_aggreq_path_uk.md)

> **Deferred.** Final agreement on [the scope of procedural, recipe and coordination control](README_EN.md) is pending.

## Purpose and use

The function combines the states of individual flow segments into the aggregate state of the selected route. It also distinguishes resources allocated to this route from resources occupied by other users.

The material-flow model is separate from the active phase algorithm. A path collects the states of its part of the scheme; a route combines the required paths. These objects are needed where there is an independent aggregate state, direction selection or shared use, rather than for every physical segment.

**Status.** Description of an existing component; the example was checked by static analysis of the export dated 12 November 2026.

## Data and interface

Table 1. Interface of `ROUTE_AGGREQ_PATH`.

| Direction | Argument | Type |
| --- | --- | --- |
| IN_OUT | `ROUTE` | `PATH_CFG` |
| IN_OUT | `PATH` | `PATH_CFG` |

Nominal result: `UINT`. Its meaning and applicability are explained below; `IN_OUT` means that the supplied data can be changed.

## Behavior

RDY/RMTREADY/AUTO/STPD/CLSD/EMPTY/ISCLEAN are accumulated with AND. STRTD and OPND additionally require ROUTE.ESTABLISHED. ALLOCATED requires PATH.ALLOCATED and OWNER_ID=ROUTE.ID. BLCK, AL1…AL3, NEEDTOCLEAN and CLEANING are accumulated with OR; CANALLOC incorporates PATH_CAN_ALLOCATE.

## Application rules

Pass every required path in the agreed composition. At branches, distinguish alternative options from simultaneous outgoing flows. ESTABLISHED must be current before the contribution; a later change does not recalculate flags already accumulated.

## Implementation example

The example reproduces the corresponding mechanism of the checked Machine Expert basis. Comments are shortened and ST formatting is aligned; technological names in adapted fragments are illustrative. This text is not a compilation or execution report. The application must supply the required types and services.

```st
FUNCTION ROUTE_AGGREQ_PATH : UINT
VAR_IN_OUT
    ROUTE : PATH_CFG;
    PATH : PATH_CFG;
END_VAR

ROUTE.STA.RDY := ROUTE.STA.RDY AND PATH.STA.RDY;
ROUTE.STA.RMTREADY := ROUTE.STA.RMTREADY AND PATH.STA.RMTREADY;
ROUTE.STA.AUTO     := ROUTE.STA.AUTO     AND PATH.STA.AUTO;
ROUTE.STA.STRTD    := ROUTE.STA.STRTD    AND PATH.STA.STRTD AND ROUTE.STA.ESTABLISHED;
ROUTE.STA.STPD     := ROUTE.STA.STPD     AND PATH.STA.STPD;
ROUTE.STA.OPND     := ROUTE.STA.OPND     AND PATH.STA.OPND AND ROUTE.STA.ESTABLISHED;
ROUTE.STA.CLSD     := ROUTE.STA.CLSD     AND PATH.STA.CLSD;
ROUTE.STA.ALLOCATED := ROUTE.STA.ALLOCATED
    AND PATH.STA.ALLOCATED
    AND (PATH.OWNER_ID = ROUTE.ID);
ROUTE.STA.EMPTY    := ROUTE.STA.EMPTY    AND PATH.STA.EMPTY;
ROUTE.STA.ISCLEAN  := ROUTE.STA.ISCLEAN  AND PATH.STA.ISCLEAN;

ROUTE.STA.BLCK := ROUTE.STA.BLCK OR PATH.STA.BLCK;
ROUTE.STA.AL1  := ROUTE.STA.AL1  OR PATH.STA.AL1;
ROUTE.STA.AL2  := ROUTE.STA.AL2  OR PATH.STA.AL2;
ROUTE.STA.AL3  := ROUTE.STA.AL3  OR PATH.STA.AL3;

ROUTE.STA.NEEDTOCLEAN := ROUTE.STA.NEEDTOCLEAN OR PATH.STA.NEEDTOCLEAN;
ROUTE.STA.CLEANING    := ROUTE.STA.CLEANING    OR PATH.STA.CLEANING;

ROUTE.STA.CANALLOC :=
    ROUTE.STA.CANALLOC
    AND PATH_CAN_ALLOCATE(
        OWNER_ID := ROUTE.ID,
        PATH     := PATH
    );
ROUTE_AGGREQ_PATH := 0;
END_FUNCTION
```

## Specifics and limits

The function neither allocates a resource nor atomically locks all paths. CANALLOC evaluates the current state. ROUTE.ALLOCATED alone does not prove that equipment has started. The UINT result is 0.

[Interaction model](control_model_en.md), [component inventory](program_entities_en.md).

## Verification

Criteria and procedures for this component are in the [procedural-component verification plan](../tests/procedural_components_en.md). Integration scenarios are in the [general plan](../tests/procedural_control_en.md). No runtime checks were performed while preparing this description.
