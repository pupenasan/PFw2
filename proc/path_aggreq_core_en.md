[PFw2](../README.md) > [procedural control](README_EN.md) > [List of entities](program_entities_en.md)

# PATH_AGGREQ_CORE — CM's contribution to the path state

[English](path_aggreq_core_en.md) | [Українська](path_aggreq_core_uk.md)

> **Deferred.** Final agreement on [the scope of procedural, recipe and coordination control](README_EN.md) is pending.

## Purpose and use

The function adds the actual state of one CM to an independent path aggregate. This allows you to check the entire transport path and at the same time preserve the own logic of each mechanism.

The material flow model is separated from the active phase algorithm. A path collects the states of its part of the circuit; the route connects the required paths. These objects are required where there is a self-contained aggregated state, route selection, or sharing, rather than for each physical site.

**Status.** Description of the available component; example tested by static analysis of export from 12 November 2026.

## Data and interface

Table 1. Interface `PATH_AGGREQ_CORE`.

| Direction | The argument | type |
| --- | --- | --- |
| Entrance | `EXCL` | `WORD` |
| IN_OUT | `PATH` | `PATH_CFG` |
| IN_OUT | `CORE` | `MACHCORE` |

Nominal result: `UINT`. The content and applicability of the result is explained below; `IN_OUT` means change of transferred data.

## Behavior

RDY accumulates AND, BLCK and AL1…AL3 — OR. If the corresponding bit of EXCL is not set, RMTREADY, AUTO through RMT AND NOT MAN, STRTD and STPD are added. EXCL.0 excludes RMTREADY, .1 excludes AUTO, .2 excludes both STRTD and STPD.

## Application rules

For each CM, justify the contributions by its technological role. The mask EXCL_ALL=7 excludes only the three named groups, not RDY, BLCK, or ALM. The boundary mechanism can be added to two units without duplicating the CM itself.

## An example of implementation

The example reproduces the corresponding mechanism of the proven basis of Machine Expert. Comments shortened, design of ST agreed; technological names in adapted fragments are conditional. This text is not a compilation or execution protocol. Dependencies on types and services must be provided by the application.

```st
FUNCTION PATH_AGGREQ_CORE : UINT
VAR_INPUT
    EXCL : WORD := 0;
END_VAR
VAR_IN_OUT
    PATH : PATH_CFG;
    CORE : MACHCORE;
END_VAR

PATH.STA.RDY :=
    PATH.STA.RDY
    AND CORE.STA.RDY;

PATH.STA.BLCK :=
    PATH.STA.BLCK
    OR CORE.STA.BLCK;

PATH.STA.AL1 :=
    PATH.STA.AL1
    OR CORE.ALM.AL1;

PATH.STA.AL2 :=
    PATH.STA.AL2
    OR CORE.ALM.AL2;

PATH.STA.AL3 :=
    PATH.STA.AL3
    OR CORE.ALM.AL3;

IF NOT EXCL.0 THEN
    PATH.STA.RMTREADY  :=
        PATH.STA.RMTREADY
        AND CORE.STA.RMTREADY;
END_IF

IF NOT EXCL.1 THEN
    PATH.STA.AUTO :=
        PATH.STA.AUTO
        AND CORE.STA.RMT
        AND NOT CORE.STA.MAN;
END_IF

IF NOT EXCL.2 THEN
    PATH.STA.STRTD :=
        PATH.STA.STRTD
        AND CORE.STA.STRTD;

    PATH.STA.STPD :=
        PATH.STA.STPD
        AND CORE.STA.STPD;
END_IF

PATH_AGGREQ_CORE := 0;
END_FUNCTION
```

## Features and limits

Does not calculate OPND/CLSD and does not determine who can control CM. Result UINT in example 0; the required data is changed via IN_OUT. The criterion RDY should not be replaced by the general NOT ALM.

[Interaction model](control_model_en.md), [list of components](program_entities_en.md).

## Checks

The criteria and procedures for this component are given in [the plan of inspections of procedural components](../tests/procedural_components_en.md). Integration scenarios — in [in general](../tests/procedural_control_en.md). Runtime checks were not performed during description preparation.
