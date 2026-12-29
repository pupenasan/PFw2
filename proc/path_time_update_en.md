[PFw2](../README.md) > [procedural control](README_EN.md) > [List of entities](program_entities_en.md)

# PATH_TIME_UPDATE is the step time of the flow model

[English](path_time_update_en.md) | [Українська](path_time_update_uk.md)

> **Deferred.** Final agreement on [the scope of procedural, recipe and coordination control](README_EN.md) is pending.

## Purpose and use

The function gives two sequences shared duration accounting on a millisecond basis without separate timer instances. It changes time fields, not step numbers.

The material flow model is separated from the active phase algorithm. A path collects the states of its part of the circuit; the route connects the required paths. These objects are required where there is a self-contained aggregated state, route selection, or sharing, rather than for each physical site.

**Status.** Description of the available component; example tested by static analysis of export from 12 November 2026.

## Data and interface

Table 1. Interface `PATH_TIME_UPDATE`.

| Direction | The argument | type |
| --- | --- | --- |
| IN_OUT | `CFG` | `PATH_CFG` |

Nominal result: `UINT`. The content and applicability of the result is explained below; `IN_OUT` means change of transferred data.

## Behavior

When T_PREV=0, the increment is assumed to be zero; otherwise it is TQMS-T_PREV. T_PREV is being updated. For a null STEP, the corresponding T_STEP is reset; for non-zero accumulates with the limit 16#7FFFFFFF.

## Application rules

Call once per cycle for one CFG. Changing the step to another non-zero is not automatically recognized: the transition algorithm must reset the time. Do not confuse this memory with the start marks of the old PATH_CTRL.

## An example of implementation

The example reproduces the corresponding mechanism of the proven basis of Machine Expert. Comments shortened, design of ST agreed; technological names in adapted fragments are conditional. This text is not a compilation or execution protocol. Dependencies on types and services must be provided by the application.

```st
FUNCTION PATH_TIME_UPDATE : UINT
VAR_IN_OUT
    CFG : PATH_CFG;
END_VAR
VAR
    dT1 : UDINT;
END_VAR

IF CFG.T_PREV = 0 THEN
    dt1 := 0;
ELSE
    dt1 := SYS.PLCCFG.TQMS - CFG.T_PREV;
END_IF

CFG.T_PREV := SYS.PLCCFG.TQMS;

IF CFG.STEP1 = 0 THEN
    CFG.T_STEP1 := 0;
ELSIF CFG.T_STEP1 < (16#7FFF_FFFF - dt1) THEN
    CFG.T_STEP1 := CFG.T_STEP1 + dt1;
ELSE
    CFG.T_STEP1 := 16#7FFF_FFFF;
END_IF

IF CFG.STEP2 = 0 THEN
    CFG.T_STEP2 := 0;
ELSIF CFG.T_STEP2 < (16#7FFF_FFFF - dt1) THEN
    CFG.T_STEP2 := CFG.T_STEP2 + dt1;
ELSE
    CFG.T_STEP2 := 16#7FFF_FFFF;
END_IF

PATH_TIME_UPDATE := 0;
END_FUNCTION
```

## Features and limits

Zero T_PREV is used as a first call indication, so operation near zero or time base overflow needs to be checked. The expression of the marginal accumulation is calculated for the agreed range dt1; an arbitrary anomalous difference is not covered by a single comparison.

[Interaction model](control_model_en.md), [list of components](program_entities_en.md).

## Checks

The criteria and procedures for this component are given in [the plan of inspections of procedural components](../tests/procedural_components_en.md). Integration scenarios — in [in general](../tests/procedural_control_en.md). Runtime checks were not performed during description preparation.
