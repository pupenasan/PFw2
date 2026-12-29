[PFw2](../README.md) > [Procedural control](README_EN.md) > [Entity inventory](program_entities_en.md)

# STAPRC_TO_DWORD — packing the phase state

[English](staprc_to_dword_en.md) | [Українська](staprc_to_dword_uk.md)

> **Deferred.** Final agreement on [the scope of procedural, recipe and coordination control](README_EN.md) is pending.

## Purpose and use

The function maps internal phase flags to bits of the external word. Explicit packing makes the interface independent of the physical layout of BOOL fields in a structure.

An equipment phase has separate internal memory, external representation and application parameters. A recipe or operator request starts its work, while actual equipment states confirm its result. The numeric representation and CMD/STA/MODE fields of the educational Batch interface are not identical to this contract.

**Status.** Description of an existing component; the example was checked by static analysis of the export dated 12 November 2026.

## Data and interface

Table 1. Interface of `STAPRC_TO_DWORD`.

| Direction | Argument | Type |
| --- | --- | --- |
| Input | `STA` | `STAPRC` |

Nominal result: `DWORD`. Its meaning and applicability are explained below; `IN_OUT` means that the supplied data can be changed.

## Behavior

Bits 0…7 are ENCMD_START/PAUSE/RESET/HOLD/STOP/CANCEL/NEXT/OK; 8…10 are TMAXERR/TMINERR/ALM; 11…15 are SEMI/INBUF/MAN/ENBL/CMD_BUF. Returns DWORD.

## Application rules

Use it to form PROC_HMI.STA. The external consumer reads the lifecycle state from STEP1; internal RUNNING, IDLE, WRK and other flags have no assigned high bits in this body.

## Implementation example

The example reproduces the corresponding mechanism of the checked Machine Expert basis. Comments are shortened and ST formatting is aligned; technological names in adapted fragments are illustrative. This text is not a compilation or execution report. The application must supply the required types and services.

```st
FUNCTION STAPRC_TO_DWORD : DWORD
VAR_INPUT
    STA : STAPRC;
END_VAR

STAPRC_TO_DWORD.0:= STA.ENCMD_START;
STAPRC_TO_DWORD.1:= STA.ENCMD_PAUSE;
STAPRC_TO_DWORD.2:= STA.ENCMD_RESET;
STAPRC_TO_DWORD.3:= STA.ENCMD_HOLD;
STAPRC_TO_DWORD.4:= STA.ENCMD_STOP;
STAPRC_TO_DWORD.5:= STA.ENCMD_CANCEL;
STAPRC_TO_DWORD.6:= STA.ENCMD_NEXT;
STAPRC_TO_DWORD.7:= STA.ENCMD_OK;

STAPRC_TO_DWORD.8:= STA.TMAXERR;
STAPRC_TO_DWORD.9:= STA.TMINERR;
STAPRC_TO_DWORD.10:= STA.ALM;
STAPRC_TO_DWORD.11:= STA.SEMI;
STAPRC_TO_DWORD.12:= STA.INBUF;
STAPRC_TO_DWORD.13:= STA.MAN;
STAPRC_TO_DWORD.14:= STA.ENBL;
STAPRC_TO_DWORD.15:= STA.CMD_BUF;
END_FUNCTION
```

## Specifics and limits

The body does not explicitly initialize the entire word before its partial assignments. Do not assign semantics to high bits or promise that they are cleared without runtime verification. This differs from PATH_TO_HMI, which starts from zero.

[Interaction model](control_model_en.md), [component inventory](program_entities_en.md).

## Verification

Criteria and procedures for this component are in the [procedural-component verification plan](../tests/procedural_components_en.md). Integration scenarios are in the [general plan](../tests/procedural_control_en.md). No runtime checks were performed while preparing this description.
