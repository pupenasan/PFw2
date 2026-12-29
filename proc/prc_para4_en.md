[PFw2](../README.md) > [procedural control](README_EN.md) > [List of entities](program_entities_en.md)

# PRC_PARA4 — applied phase parameters

[English](prc_para4_en.md) | [Українська](prc_para4_uk.md)

> **Deferred.** Final agreement on [the scope of procedural, recipe and coordination control](README_EN.md) is pending.

## Purpose and use

The medium contains four numerical parameters so that one type of hardware operation can be performed with different tasks. It does not represent a recipe or product formula per se.

The equipment phase has separate internal memory, external representation, and application parameters. A recipe or operator request starts the job, and the actual states of the equipment confirm its result. The numerical representation and fields of the training Batch interface CMD/STA/MODE are not identical to this contract.

**Status.** Description of the available component; example tested by static analysis of export from 12 November 2026.

## Data and interface

Table 1. Fields `PRC_PARA4`.

| field | type | Content and terms of use |
| --- | --- | --- |
| `PARA1` | `REAL` | Position 1 parametric medium. The name, units, permissible limits and moment of application are specified by the specific phase type. |
| `PARA2` | `REAL` | Position 2 parametric medium. The name, units, permissible limits and moment of application are specified by the specific phase type. |
| `PARA3` | `REAL` | Position 3 parametric medium. The name, units, permissible limits and moment of application are specified by the specific phase type. |
| `PARA4` | `REAL` | Position 4 parametric medium. The name, units, permissible limits and moment of application are specified by the specific phase type. |

## Behavior

In the packing phase, the parameters of the transition from rough to accurate set and target mass are used; in other phases, the same position may mean a time exposure. The type REAL does not contain units and does not limit the value.

## Application rules

Before starting, check technologically permissible limits and consistency of parameters. If the values ​​change during operation, explicitly describe whether the new value takes effect immediately or from a new start. Do not call the position in the operator interface only PARA1.

## An example of implementation

The example reproduces the corresponding mechanism of the proven basis of Machine Expert. Comments shortened, design of ST agreed; technological names in adapted fragments are conditional. This text is not a compilation or execution protocol. Dependencies on types and services must be provided by the application.

```st
TYPE PRC_PARA4 :
STRUCT
    PARA1 : REAL;
    PARA2 : REAL;
    PARA3 : REAL;
    PARA4 : REAL;
END_STRUCT
END_TYPE
```

## Features and limits

A shared validator or atomic loading of all four positions does not follow from the declaration. Mass units must be matched with SCALE.WT of a specific type, and the time setting in seconds must be converted to milliseconds before comparing with T_STEP2.

[Applied phase](phase_en.md), [HMI](proc_hmi_en.md).

## Checks

The criteria and procedures for this component are given in [the plan of inspections of procedural components](../tests/procedural_components_en.md). Integration scenarios — in [in general](../tests/procedural_control_en.md). Runtime checks were not performed during description preparation.
