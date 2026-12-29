[PFw2](../README.md) > [procedural control](README_EN.md) > [List of entities](program_entities_en.md)

# PATH_TO_HMI is the external state of the path

[English](path_to_hmi_en.md) | [Українська](path_to_hmi_uk.md)

> **Deferred.** Final agreement on [the scope of procedural, recipe and coordination control](README_EN.md) is pending.

## Purpose and use

The packer provides the external system with a compact and well-defined representation of the logical state of the path. It separates the internal BOOL structure from the network word.

The material flow model is separated from the active phase algorithm. A path collects the states of its part of the circuit; the route connects the required paths. These objects are required where there is a self-contained aggregated state, route selection, or sharing, rather than for each physical site.

**Status.** Description of the available component; example tested by static analysis of export from 12 November 2026.

## Data and interface

Table 1. Interface `PATH_TO_HMI`.

| Direction | The argument | type |
| --- | --- | --- |
| IN_OUT | `PATH` | `PATH_CFG` |
| IN_OUT | `PATHHMI` | `DWORD` |

Nominal result: `BOOL`. The content and applicability of the result is explained below; `IN_OUT` means change of transferred data.

## Behavior

First resets DWORD, then writes bits 0…20: RDY, RMTREADY, AUTO, STRTD, OPND, ALLOCATED, BLCK, AL1, AL2, AL3, EMPTY, NEEDTOCLEAN, CLEANING, ISCLEAN, B14, B15, STPD, CLSD, ESTABLISHED, SELECTED, ACTIVE.

## Application rules

Call after the completion of the formation of states. PATHHMI is DWORD, not a memory copy of PATH_STA. A separate operator faceplate PATH is optional; a route is usually displayed in the context of a phase.

## An example of implementation

The example reproduces the corresponding mechanism of the proven basis of Machine Expert. Comments shortened, design of ST agreed; technological names in adapted fragments are conditional. This text is not a compilation or execution protocol. Dependencies on types and services must be provided by the application.

```st
FUNCTION PATH_TO_HMI : BOOL
VAR_IN_OUT
    PATH : PATH_CFG;
    PATHHMI : DWORD;
END_VAR

PATHHMI := 0;

PATHHMI.0  := PATH.STA.RDY;
PATHHMI.1  := PATH.STA.RMTREADY;
PATHHMI.2  := PATH.STA.AUTO;
PATHHMI.3  := PATH.STA.STRTD;
PATHHMI.4  := PATH.STA.OPND;
PATHHMI.5  := PATH.STA.ALLOCATED;
PATHHMI.6  := PATH.STA.BLCK;
PATHHMI.7  := PATH.STA.AL1;
PATHHMI.8  := PATH.STA.AL2;
PATHHMI.9  := PATH.STA.AL3;
PATHHMI.10 := PATH.STA.EMPTY;
PATHHMI.11 := PATH.STA.NEEDTOCLEAN;
PATHHMI.12 := PATH.STA.CLEANING;
PATHHMI.13 := PATH.STA.ISCLEAN;
PATHHMI.14 := PATH.STA.B14;
PATHHMI.15 := PATH.STA.B15;

PATHHMI.16 := PATH.STA.STPD;
PATHHMI.17 := PATH.STA.CLSD;
PATHHMI.18 := PATH.STA.ESTABLISHED;
PATHHMI.19 := PATH.STA.SELECTED;
PATHHMI.20 := PATH.STA.ACTIVE;

PATH_TO_HMI := FALSE;
END_FUNCTION
```

## Features and limits

CANALLOC and OWNER_ID are not included in this word; they cannot be read from an arbitrarily chosen reserve bit. Bits 21…31 are zero after the call. BOOL - The result in the verified code is always FALSE, it is not a packaging success status.

[Interaction model](control_model_en.md), [list of components](program_entities_en.md).

## Checks

The criteria and procedures for this component are given in [the plan of inspections of procedural components](../tests/procedural_components_en.md). Integration scenarios — in [in general](../tests/procedural_control_en.md). Runtime checks were not performed during description preparation.
