[PFw2](../README.md) > [procedural control](README_EN.md) > [List of entities](program_entities_en.md)

# PRMPRC — parametric phase characteristics

[English](prmprc_en.md) | [Українська](prmprc_uk.md)

> **Deferred.** Final agreement on [the scope of procedural, recipe and coordination control](README_EN.md) is pending.

## Purpose and use

The type specifies permissions for temporary diagnostics, separating its settings from operational commands and alarms.

The equipment phase has separate internal memory, external representation, and application parameters. A recipe or operator request starts the job, and the actual states of the equipment confirm its result. The numerical representation and fields of the training Batch interface CMD/STA/MODE are not identical to this contract.

**Status.** Description of the available component; example tested by static analysis of export from 12 November 2026.

## Data and interface

Table 1. Fields `PRMPRC`.

| field | type | Content and terms of use |
| --- | --- | --- |
| `AMAXENBL` | `BOOL` | Enable control of TMAX in RUNNING. |
| `AMINENBL` | `BOOL` | Enable monitoring of TMIN at regular termination from STARTING/RUNNING. |
| `PRM2` | `BOOL` | Reserve position; the declaration itself does not specify additional behavior. |
| `PRM3` | `BOOL` | Reserve position; the declaration itself does not specify additional behavior. |
| `PRM4` | `BOOL` | Reserve position; the declaration itself does not specify additional behavior. |
| `PRM5` | `BOOL` | Reserve position; the declaration itself does not specify additional behavior. |
| `PRM6` | `BOOL` | Reserve position; the declaration itself does not specify additional behavior. |
| `PRM7` | `BOOL` | Reserve position; the declaration itself does not specify additional behavior. |
| `PRM8` | `BOOL` | Reserve position; the declaration itself does not specify additional behavior. |
| `PRM9` | `BOOL` | Reserve position; the declaration itself does not specify additional behavior. |
| `PRM10` | `BOOL` | Reserve position; the declaration itself does not specify additional behavior. |
| `PRM11` | `BOOL` | Reserve position; the declaration itself does not specify additional behavior. |
| `PRM12` | `BOOL` | Reserve position; the declaration itself does not specify additional behavior. |
| `PRM13` | `BOOL` | Reserve position; the declaration itself does not specify additional behavior. |
| `PRM14` | `BOOL` | Reserve position; the declaration itself does not specify additional behavior. |
| `PRM15` | `BOOL` | Reserve position; the declaration itself does not specify additional behavior. |
| `PRM16` | `BOOL` | Reserve position; the declaration itself does not specify additional behavior. |
| `PRM17` | `BOOL` | Reserve position; the declaration itself does not specify additional behavior. |
| `PRM18` | `BOOL` | Reserve position; the declaration itself does not specify additional behavior. |
| `PRM19` | `BOOL` | Reserve position; the declaration itself does not specify additional behavior. |
| `PRM20` | `BOOL` | Reserve position; the declaration itself does not specify additional behavior. |
| `PRM21` | `BOOL` | Reserve position; the declaration itself does not specify additional behavior. |
| `PRM22` | `BOOL` | Reserve position; the declaration itself does not specify additional behavior. |
| `PRM23` | `BOOL` | Reserve position; the declaration itself does not specify additional behavior. |
| `PRM24` | `BOOL` | Reserve position; the declaration itself does not specify additional behavior. |
| `PRM25` | `BOOL` | Reserve position; the declaration itself does not specify additional behavior. |
| `PRM26` | `BOOL` | Reserve position; the declaration itself does not specify additional behavior. |
| `PRM27` | `BOOL` | Reserve position; the declaration itself does not specify additional behavior. |
| `PRM28` | `BOOL` | Reserve position; the declaration itself does not specify additional behavior. |
| `PRM29` | `BOOL` | Reserve position; the declaration itself does not specify additional behavior. |
| `PRM30` | `BOOL` | Reserve position; the declaration itself does not specify additional behavior. |
| `PRM31` | `BOOL` | Reserve position; the declaration itself does not specify additional behavior. |

## Behavior

For AMAXENBL, the driver fixes TMAXERR when T_STEP1 >= TMAX. For AMINENBL fixes TMINERR when T_STEP1 < TMIN in the corresponding transitions to COMPLETING. Timing errors are not automatically raised by HOLD or STOP.

## Application rules

Describe the limits in milliseconds and take into account the second discreteness of the current timer. Reserve PRM2...PRM31 should not be used for undescribed functions and should not be considered as a ready-made external WORD contract.

## An example of implementation

The example reproduces the corresponding mechanism of the proven basis of Machine Expert. Comments shortened, design of ST agreed; technological names in adapted fragments are conditional. This text is not a compilation or execution protocol. Dependencies on types and services must be provided by the application.

```st
TYPE PRMPRC :
STRUCT
    AMAXENBL : BOOL;
    AMINENBL : BOOL;
    PRM2 : BOOL;
    PRM3 : BOOL;
    PRM4 : BOOL;
    PRM5 : BOOL;
    PRM6 : BOOL;
    PRM7 : BOOL;
    PRM8 : BOOL;
    PRM9 : BOOL;
    PRM10 : BOOL;
    PRM11 : BOOL;
    PRM12 : BOOL;
    PRM13 : BOOL;
    PRM14 : BOOL;
    PRM15 : BOOL;
    PRM16 : BOOL;
    PRM17 : BOOL;
    PRM18 : BOOL;
    PRM19 : BOOL;
    PRM20 : BOOL;
    PRM21 : BOOL;
    PRM22 : BOOL;
    PRM23 : BOOL;
    PRM24 : BOOL;
    PRM25 : BOOL;
    PRM26 : BOOL;
    PRM27 : BOOL;
    PRM28 : BOOL;
    PRM29 : BOOL;
    PRM30 : BOOL;
    PRM31 : BOOL;
END_STRUCT
END_TYPE
```

## Features and limits

PROC_HMI.PRM is of type WORD, while PRMPRC is a structure of BOOL; direct binary identification is invalid. A new assignment of the reserve requires an explicit contract.

[Internal memory](proc_cfg_en.md), [move](proc_mach_en.md).

## Checks

The criteria and procedures for this component are given in [the plan of inspections of procedural components](../tests/procedural_components_en.md). Integration scenarios — in [in general](../tests/procedural_control_en.md). Runtime checks were not performed during description preparation.
