[PFw2](../README.md) > [procedural control](README_EN.md) > [List of entities](program_entities_en.md)

# PATH_CAN_ALLOCATE — resource availability check

[English](path_can_allocate_en.md) | [Українська](path_can_allocate_uk.md)

> **Deferred.** Final agreement on [the scope of procedural, recipe and coordination control](README_EN.md) is pending.

## Purpose and use

The function returns whether the given route can get the specific path now without changing the owner and timestamp. A repeat request by the current owner must be eligible for renewal.

The material flow model is separated from the active phase algorithm. A path collects the states of its part of the circuit; the route connects the required paths. These objects are required where there is a self-contained aggregated state, route selection, or sharing, rather than for each physical site.

**Status.** Description of the available component; example tested by static analysis of export from 12 November 2026.

## Data and interface

Table 1. Interface `PATH_CAN_ALLOCATE`.

| Direction | The argument | type |
| --- | --- | --- |
| Entrance | `OWNER_ID` | `UINT` |
| IN_OUT | `PATH` | `PATH_CFG` |

Nominal result: `BOOL`. The content and applicability of the result is explained below; `IN_OUT` means change of transferred data.

## Behavior

TRUE is returned for non-zero OWNER_ID when PATH.OWNER_ID=0 or equal to requested. A different owner and a null request return FALSE.

## Application rules

OWNER_ID stands for ROUTE.ID, not the phase number. Prior to the inspection, the service of the allocation period must be completed; an expired non-zero owner will otherwise still appear busy. After verification, the actual result of the allocation must still be verified.

## An example of implementation

The example reproduces the corresponding mechanism of the proven basis of Machine Expert. Comments shortened, design of ST agreed; technological names in adapted fragments are conditional. This text is not a compilation or execution protocol. Dependencies on types and services must be provided by the application.

```st
FUNCTION PATH_CAN_ALLOCATE : BOOL
VAR_INPUT
    OWNER_ID : UINT;
END_VAR
VAR_IN_OUT
    PATH : PATH_CFG;
END_VAR

PATH_CAN_ALLOCATE := (OWNER_ID <> 0) AND (
        (PATH.OWNER_ID = 0)
        OR (PATH.OWNER_ID = OWNER_ID)
);
END_FUNCTION
```

## Features and limits

Does not check RMTREADY, BLCK, ESTABLISHED or mechanism positions; the availability of the resource is not the same as the readiness of the technological process. This particular handler does not check for ALLOC_T.

[Interaction model](control_model_en.md), [list of components](program_entities_en.md).

## Checks

The criteria and procedures for this component are given in [the plan of inspections of procedural components](../tests/procedural_components_en.md). Integration scenarios — in [in general](../tests/procedural_control_en.md). Runtime checks were not performed during description preparation.
