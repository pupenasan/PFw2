[PFw2](../README.md) > [Procedural control](README_EN.md) > [Entity inventory](program_entities_en.md)

# ROUTE_AGGR_INIT — start of route processing

[English](route_aggr_init_en.md) | [Українська](route_aggr_init_uk.md)

> **Deferred.** Final agreement on [the scope of procedural, recipe and coordination control](README_EN.md) is pending.

## Purpose and use

The function prepares aggregation for a specific route option before its paths are added. It neither selects a route for the operator nor starts transport.

The material-flow model is separate from the active phase algorithm. A path collects the states of its part of the scheme; a route combines the required paths. These objects are needed where there is an independent aggregate state, direction selection or shared use, rather than for every physical segment.

**Status.** Description of an existing component; the example was checked by static analysis of the export dated 12 November 2026.

## Data and interface

Table 1. Interface of `ROUTE_AGGR_INIT`.

| Direction | Argument | Type |
| --- | --- | --- |
| IN_OUT | `ROUTE` | `PATH_CFG` |

Nominal result: `UINT`. Its meaning and applicability are explained below; `IN_OUT` means that the supplied data can be changed.

## Behavior

Updates time and sets TRUE for the AND-aggregated flags RDY/RMTREADY/AUTO/STRTD/STPD/OPND/CLSD/ALLOCATED/EMPTY/ISCLEAN/ESTABLISHED. Sets FALSE for the OR-aggregated flags BLCK/AL1…AL3/NEEDTOCLEAN/CLEANING. CANALLOC starts from ROUTE.ID<>0. SELECTED and ACTIVE are preserved.

## Application rules

Call once per cycle before path contributions. Set the specific ESTABLISHED condition before the contributions in which it affects STRTD/OPND. Do not treat an empty composition as a confirmed ready route.

## Implementation example

The example reproduces the corresponding mechanism of the checked Machine Expert basis. Comments are shortened and ST formatting is aligned; technological names in adapted fragments are illustrative. This text is not a compilation or execution report. The application must supply the required types and services.

```st
FUNCTION ROUTE_AGGR_INIT : UINT
VAR_IN_OUT
    ROUTE : PATH_CFG;
END_VAR

PATH_TIME_UPDATE(CFG := ROUTE);

ROUTE.STA.RDY         := TRUE;
ROUTE.STA.RMTREADY    := TRUE;
ROUTE.STA.AUTO        := TRUE;
ROUTE.STA.STRTD       := TRUE;
ROUTE.STA.STPD        := TRUE;
ROUTE.STA.OPND        := TRUE;
ROUTE.STA.CLSD        := TRUE;
ROUTE.STA.ALLOCATED   := TRUE;
ROUTE.STA.EMPTY       := TRUE;
ROUTE.STA.ISCLEAN     := TRUE;
ROUTE.STA.ESTABLISHED := TRUE;

ROUTE.STA.BLCK        := FALSE;
ROUTE.STA.AL1         := FALSE;
ROUTE.STA.AL2         := FALSE;
ROUTE.STA.AL3         := FALSE;
ROUTE.STA.NEEDTOCLEAN := FALSE;
ROUTE.STA.CLEANING    := FALSE;
ROUTE.STA.CANALLOC    := ROUTE.ID <> 0;

ROUTE_AGGR_INIT := 0;
END_FUNCTION
```

## Specifics and limits

Unlike PATH_AGGR_INIT, this handler does not call PATH_ALLOC_CTRL for ROUTE itself. The route owns paths; its ALLOCATED state is calculated from its components. The UINT result is 0.

[Interaction model](control_model_en.md), [component inventory](program_entities_en.md).

## Verification

Criteria and procedures for this component are in the [procedural-component verification plan](../tests/procedural_components_en.md). Integration scenarios are in the [general plan](../tests/procedural_control_en.md). No runtime checks were performed while preparing this description.
