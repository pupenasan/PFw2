[PFw2](../README.md) > [Procedural control](README_EN.md) > [Entity inventory](program_entities_en.md)

# SEQ_TRANS_A — a simple sequence transition

[English](seq_trans_a_en.md) | [Українська](seq_trans_a_uk.md)

> **Deferred.** Final agreement on [the scope of procedural, recipe and coordination control](README_EN.md) is pending.

## Purpose and use

The helper changes the supplied step number and returns a sequence-completion flag. It helps explain the legacy PATH sequencers and differs from the mode-dependent phase transition.

The material-flow model is separate from the active phase algorithm. A path collects the states of its part of the scheme; a route combines the required paths. These objects are needed where there is an independent aggregate state, direction selection or shared use, rather than for every physical segment.

**Status.** Description of an existing component; the example was checked by static analysis of the export dated 12 November 2026.

## Data and interface

Table 1. Interface of `SEQ_TRANS_A`.

| Direction | Argument | Type |
| --- | --- | --- |
| Input | `COND` | `BOOL` |
| Input | `TOSTEP` | `UINT` |
| IN_OUT | `STEP_NMB` | `UINT` |
| IN_OUT | `T_STEP` | `UDINT` |

Nominal result: `BOOL`. Its meaning and applicability are explained below; `IN_OUT` means that the supplied data can be changed.

## Behavior

The result is initially FALSE. If COND is true, assigns STEP_NMB=TOSTEP, clears T_STEP and returns TOSTEP=1. Without COND, step and time memory remain unchanged.

## Application rules

Target 1 is the completion convention; other numbers are ordinary steps. There is no MAN/SEMI or HMI NEXT processing. A transition to TOSTEP=0 also resets time; the calling algorithm validates the target.

## Implementation example

The example reproduces the corresponding mechanism of the checked Machine Expert basis. Comments are shortened and ST formatting is aligned; technological names in adapted fragments are illustrative. This text is not a compilation or execution report. The application must supply the required types and services.

```st
FUNCTION SEQ_TRANS_A : BOOL
VAR_INPUT
    COND : BOOL;
    TOSTEP : UINT;
END_VAR
VAR_IN_OUT
    STEP_NMB : UINT;
    T_STEP : UDINT;
END_VAR

SEQ_TRANS_A := FALSE;

IF COND THEN
    STEP_NMB := TOSTEP;
    T_STEP := 0;

    SEQ_TRANS_A := TOSTEP = 1;
END_IF
END_FUNCTION
```

## Specifics and limits

Direct calls were found in the residual pair of PATH sequencers, for which no active direct callers were found. The presence of the function does not prove that this branch executes in the cycle.

[Interaction model](control_model_en.md), [component inventory](program_entities_en.md).

## Verification

Criteria and procedures for this component are in the [procedural-component verification plan](../tests/procedural_components_en.md). Integration scenarios are in the [general plan](../tests/procedural_control_en.md). No runtime checks were performed while preparing this description.
