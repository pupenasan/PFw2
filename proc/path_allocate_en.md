[PFw2](../README.md) > [procedural control](README_EN.md) > [List of entities](program_entities_en.md)

# PATH_ALLOCATE — path allocation and renewal

[English](path_allocate_en.md) | [Українська](path_allocate_uk.md)

> **Deferred.** Final agreement on [the scope of procedural, recipe and coordination control](README_EN.md) is pending.

## Purpose and use

The function fixes the right of a specific route to use the path and renews its term. Temporary renewal allows you to lose the right if the user has stopped supporting the request.

The material flow model is separated from the active phase algorithm. A path collects the states of its part of the circuit; the route connects the required paths. These objects are required where there is a self-contained aggregated state, route selection, or sharing, rather than for each physical site.

**Status.** Description of the available component; example tested by static analysis of export from 12 November 2026.

## Data and interface

Table 1. Interface `PATH_ALLOCATE`.

| Direction | The argument | type |
| --- | --- | --- |
| Entrance | `OWNER_ID` | `UINT` |
| IN_OUT | `PATH` | `PATH_CFG` |

Nominal result: `BOOL`. The content and applicability of the result is explained below; `IN_OUT` means change of transferred data.

## Behavior

For a non-zero requested owner and a free or already owned path, writes OWNER_ID and ALLOC_T=SYS.PLCCFG.TQMS, returns TRUE. Returns FALSE without replacing the owner if there is a conflict.

## Application rules

Renew cyclically during the period of need. When finished, the user stops the update and cleanup is performed by PATH_ALLOC_CTRL. Do not reset someone else's owner by direct entry. Choose the term taking into account the processing period and allowed delays.

## An example of implementation

The example reproduces the corresponding mechanism of the proven basis of Machine Expert. Comments shortened, design of ST agreed; technological names in adapted fragments are conditional. This text is not a compilation or execution protocol. Dependencies on types and services must be provided by the application.

```st
FUNCTION PATH_ALLOCATE : BOOL
VAR_INPUT
    OWNER_ID : UINT;
END_VAR
VAR_IN_OUT
    PATH : PATH_CFG;
END_VAR

IF (OWNER_ID <> 0)
AND ((PATH.OWNER_ID = 0) OR (PATH.OWNER_ID = OWNER_ID)) THEN
    PATH.OWNER_ID := OWNER_ID;
    PATH.ALLOC_T := SYS.PLCCFG.TQMS;
    PATH_ALLOCATE := TRUE;
ELSE
    PATH_ALLOCATE := FALSE;
END_IF
END_FUNCTION
```

## Features and limits

ALLOCATED is not directly set here: it is updated by the term control. For multiple PATH calls are sequential; the transaction or rollback of a partially provided set is not guaranteed with this code.

[Interaction model](control_model_en.md), [list of components](program_entities_en.md).

## Checks

The criteria and procedures for this component are given in [the plan of inspections of procedural components](../tests/procedural_components_en.md). Integration scenarios — in [in general](../tests/procedural_control_en.md). Runtime checks were not performed during description preparation.
