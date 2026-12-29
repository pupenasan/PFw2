[PFw2](../README.md) > [procedural control](README_EN.md) > [List of entities](program_entities_en.md)

# PATH_AGGR_INIT — start of path processing

[English](path_aggr_init_en.md) | [Українська](path_aggr_init_uk.md)

> **Deferred.** Final agreement on [the scope of procedural, recipe and coordination control](README_EN.md) is pending.

## Purpose and use

The function prepares the unit to add states to its CM. Without a new start of the cycle, the results of the previous pass would accumulate together with the new ones and lose their actual meaning.

The material flow model is separated from the active phase algorithm. A path collects the states of its part of the circuit; the route connects the required paths. These objects are required where there is a self-contained aggregated state, route selection, or sharing, rather than for each physical site.

**Status.** Description of the available component; example tested by static analysis of export from 12 November 2026.

## Data and interface

Table 1. Interface `PATH_AGGR_INIT`.

| Direction | The argument | type |
| --- | --- | --- |
| IN_OUT | `PATH` | `PATH_CFG` |

Nominal result: `UINT`. The content and applicability of the result is explained below; `IN_OUT` means change of transferred data.

## Behavior

Initially, the time is served via PATH_TIME_UPDATE and the allocation period via PATH_ALLOC_CTRL. RDY, RMTREADY, AUTO, STRTD, STPD get TRUE; BLCK and AL1…AL3 — FALSE. Other fields are not initialized with this list.

## Application rules

Call once before contributions of all CM this PATH. After that, form the applied OPND/CLSD and other required features and publish the result. Time loss can clear STEP1/STEP2 after time update.

## An example of implementation

The example reproduces the corresponding mechanism of the proven basis of Machine Expert. Comments shortened, design of ST agreed; technological names in adapted fragments are conditional. This text is not a compilation or execution protocol. Dependencies on types and services must be provided by the application.

```st
FUNCTION PATH_AGGR_INIT : UINT
VAR_IN_OUT
    PATH : PATH_CFG;
END_VAR

PATH_TIME_UPDATE(CFG := PATH);
PATH_ALLOC_CTRL(PATH := PATH);

PATH.STA.RDY := TRUE;
PATH.STA.RMTREADY := TRUE;
PATH.STA.AUTO := TRUE;
PATH.STA.STRTD := TRUE;
PATH.STA.STPD := TRUE;

PATH.STA.BLCK := FALSE;
PATH.STA.AL1 := FALSE;
PATH.STA.AL2 := FALSE;
PATH.STA.AL3 := FALSE;

PATH_AGGR_INIT := 0;
END_FUNCTION
```

## Features and limits

The function does not reset all of PATH_CFG and does not form CMD to equipment. EMPTY, cleanup and material context are not automatically calculated. The nominal result of UINT in the example is always 0.

[Interaction model](control_model_en.md), [list of components](program_entities_en.md).

## Checks

The criteria and procedures for this component are given in [the plan of inspections of procedural components](../tests/procedural_components_en.md). Integration scenarios — in [in general](../tests/procedural_control_en.md). Runtime checks were not performed during description preparation.
