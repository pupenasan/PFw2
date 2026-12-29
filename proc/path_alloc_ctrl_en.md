[PFw2](../README.md) > [procedural control](README_EN.md) > [List of entities](program_entities_en.md)

# PATH_ALLOC_CTRL — control of the allocation timeout

[English](path_alloc_ctrl_en.md) | [Українська](path_alloc_ctrl_uk.md)

> **Deferred.** Final agreement on [the scope of procedural, recipe and coordination control](README_EN.md) is pending.

## Purpose and use

The handler releases the path if no route supports a valid grant. This is the maintenance of the right of use, not a technological stop sequence.

The material flow model is separated from the active phase algorithm. A path collects the states of its part of the circuit; the route connects the required paths. These objects are required where there is a self-contained aggregated state, route selection, or sharing, rather than for each physical site.

**Status.** Description of the available component; example tested by static analysis of export from 12 November 2026.

## Data and interface

Table 1. Interface `PATH_ALLOC_CTRL`.

| Direction | The argument | type |
| --- | --- | --- |
| IN_OUT | `PATH` | `PATH_CFG` |

Nominal result: `UINT`. The content and applicability of the result is explained below; `IN_OUT` means change of transferred data.

## Behavior

ALLOCATED is equal to OWNER_ID<>0 AND (TQMS-ALLOC_T)<ALLOC_TIMEOUT. If the condition is false, OWNER_ID, REQ, CMD, and both STEP are cleared. The ALLOC_Ts themselves, temps, and material fields are not cleared by these entries.

## Application rules

Summon regularly, particularly via PATH_AGGR_INIT. A strict limit means a loss even with a difference equal to the timeout. After the loss of the right phase must have a defined technological reaction; freeing memory itself does not stop CM.

## An example of implementation

The example reproduces the corresponding mechanism of the proven basis of Machine Expert. Comments shortened, design of ST agreed; technological names in adapted fragments are conditional. This text is not a compilation or execution protocol. Dependencies on types and services must be provided by the application.

```st
FUNCTION PATH_ALLOC_CTRL : UINT
VAR_IN_OUT
    PATH : PATH_CFG;
END_VAR

PATH.STA.ALLOCATED := (PATH.OWNER_ID <> 0) AND ( (SYS.PLCCFG.TQMS - PATH.ALLOC_T) < PATHCONST.ALLOC_TIMEOUT);
IF NOT PATH.STA.ALLOCATED THEN
    PATH.OWNER_ID := 0;
    PATH.REQ.START := FALSE;
    PATH.REQ.OPEN  := FALSE;
    PATH.REQ.CLOSE := FALSE;
    PATH.REQ.STOP  := FALSE;
    PATH.REQ.ABORT := FALSE;

    PATH.CMD.START := FALSE;
    PATH.CMD.OPEN  := FALSE;
    PATH.CMD.CLOSE := FALSE;
    PATH.CMD.STOP  := FALSE;
    PATH.CMD.ABORT := FALSE;
    PATH.CMD.RESET := FALSE;

    PATH.STEP1 := 0;
    PATH.STEP2 := 0;
END_IF

PATH_ALLOC_CTRL := 0;
END_FUNCTION
```

## Features and limits

The name PATHFN appears in the text of the previous rules; the actual handler for this job is PATH_ALLOC_CTRL. UDINT boundary time crossing and zero time base require platform validation. The result of UINT is equal to 0.

[Interaction model](control_model_en.md), [list of components](program_entities_en.md).

## Checks

The criteria and procedures for this component are given in [the plan of inspections of procedural components](../tests/procedural_components_en.md). Integration scenarios — in [in general](../tests/procedural_control_en.md). Runtime checks were not performed during description preparation.
