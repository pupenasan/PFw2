[PFw2](../README.md) > [Procedural control](README_EN.md) > [Entity inventory](program_entities_en.md)

# STAPRC — phase state and modes

[English](staprc_en.md) | [Українська](staprc_uk.md)

> **Deferred.** Final agreement on [the scope of procedural, recipe and coordination control](README_EN.md) is pending.

## Purpose and use

The structure provides logical flags to the application algorithm without repeatedly decoding the numeric STEP1. It also contains command permissions and diagnostics.

An equipment phase has separate internal memory, external representation and application parameters. A recipe or operator request starts its work, while actual equipment states confirm its result. The numeric representation and CMD/STA/MODE fields of the educational Batch interface are not identical to this contract.

**Status.** Description of an existing component; the example was checked by static analysis of the export dated 12 November 2026.

## Data and interface

Table 1. Fields of `STAPRC`.

| Field | Type | Meaning and usage rules |
| --- | --- | --- |
| `ENCMD_START` | `BOOL` | Availability of the corresponding HMI command; this represents permission, not command execution. |
| `ENCMD_PAUSE` | `BOOL` | Availability of the corresponding HMI command; this represents permission, not command execution. |
| `ENCMD_RESET` | `BOOL` | Availability of the corresponding HMI command; this represents permission, not command execution. |
| `ENCMD_HOLD` | `BOOL` | Availability of the corresponding HMI command; this represents permission, not command execution. |
| `ENCMD_STOP` | `BOOL` | Availability of the corresponding HMI command; this represents permission, not command execution. |
| `ENCMD_CANCEL` | `BOOL` | Availability of an application action; PROC_TRANS_A controls NEXT and disables OK/CANCEL. |
| `ENCMD_NEXT` | `BOOL` | Availability of an application action; PROC_TRANS_A controls NEXT and disables OK/CANCEL. |
| `ENCMD_OK` | `BOOL` | Availability of an application action; PROC_TRANS_A controls NEXT and disables OK/CANCEL. |
| `TMAXERR` | `BOOL` | Latched TMAX overrun error; reset in IDLE. |
| `TMINERR` | `BOOL` | Latched premature-completion error; reset in IDLE. |
| `ALM` | `BOOL` | In PROC_MACH, the OR of two timing errors; an additional technological alarm is not automatically retained. |
| `SEMI` | `BOOL` | Semiautomatic step advancement: condition OR NEXT. |
| `INBUF` | `BOOL` | Declared buffer flag; its declaration does not establish implemented buffer exchange. |
| `MAN` | `BOOL` | Manual step advancement: NEXT. AUTO means NOT MAN AND NOT SEMI. |
| `ENBL` | `BOOL` | Representation of CMD.ENBL; start permission differs from CM readiness. |
| `CMD_BUF` | `BOOL` | Declared service flag of the external representation; not evidence of buffer-command processing. |
| `RUNNING` | `BOOL` | Flag of the RUNNING state; updated by the engine from STEP1. |
| `IDLE` | `BOOL` | Flag of the IDLE state; updated by the engine from STEP1. |
| `PAUSING` | `BOOL` | Flag of the PAUSING state; updated by the engine from STEP1. |
| `PAUSED` | `BOOL` | Flag of the PAUSED state; updated by the engine from STEP1. |
| `HOLDING` | `BOOL` | Flag of the HOLDING state; updated by the engine from STEP1. |
| `HELD` | `BOOL` | Flag of the HELD state; updated by the engine from STEP1. |
| `RESTARTING` | `BOOL` | Flag of the RESTARTING state; updated by the engine from STEP1. |
| `COMPLETE` | `BOOL` | Flag of the COMPLETE state; updated by the engine from STEP1. |
| `STOPPING` | `BOOL` | Flag of the STOPPING state; updated by the engine from STEP1. |
| `STOPPED` | `BOOL` | Flag of the STOPPED state; updated by the engine from STEP1. |
| `ABORTING` | `BOOL` | Flag of the ABORTING state; updated by the engine from STEP1. |
| `ABORTED` | `BOOL` | Flag of the ABORTED state; updated by the engine from STEP1. |
| `STARTING` | `BOOL` | Flag of the STARTING state; updated by the engine from STEP1. |
| `COMPLETING` | `BOOL` | Flag of the COMPLETING state; updated by the engine from STEP1. |
| `WRK` | `BOOL` | STARTING OR RUNNING OR COMPLETING OR RESTARTING. |
| `NOTWRK` | `BOOL` | IDLE OR COMPLETE OR STOPPED OR ABORTED; not the logical complement of WRK. |

## Behavior

PROC_MACH forms lifecycle flags after transitions and calculates WRK/NOTWRK and button availability. PROC_TRANS_A can change STEP1 before the engine updates these flags; account for this order within a single call.

## Application rules

Do not transmit the structure to an external consumer as a ready DWORD without explicit packing. Do not replace WRK with NOT NOTWRK: pause, hold and some transitional states belong to neither group. The PLC checks final command acceptance.

## Implementation example

The example reproduces the corresponding mechanism of the checked Machine Expert basis. Comments are shortened and ST formatting is aligned; technological names in adapted fragments are illustrative. This text is not a compilation or execution report. The application must supply the required types and services.

```st
TYPE STAPRC :
STRUCT
    ENCMD_START : BOOL;
    ENCMD_PAUSE : BOOL;
    ENCMD_RESET : BOOL;
    ENCMD_HOLD : BOOL;
    ENCMD_STOP : BOOL;
    ENCMD_CANCEL : BOOL;
    ENCMD_NEXT : BOOL;
    ENCMD_OK : BOOL;
    TMAXERR : BOOL;
    TMINERR : BOOL;
    ALM : BOOL;
    SEMI : BOOL;
    INBUF : BOOL;
    MAN : BOOL;
    ENBL : BOOL;
    CMD_BUF : BOOL;
    RUNNING : BOOL;
    IDLE : BOOL;
    PAUSING : BOOL;
    PAUSED : BOOL;
    HOLDING : BOOL;
    HELD : BOOL;
    RESTARTING : BOOL;
    COMPLETE : BOOL;
    STOPPING : BOOL;
    STOPPED : BOOL;
    ABORTING : BOOL;
    ABORTED : BOOL;
    STARTING : BOOL;
    COMPLETING : BOOL;
    WRK : BOOL;
    NOTWRK : BOOL;
END_STRUCT
END_TYPE
```

## Specifics and limits

The current engine can make START available again after its initial masking by ENBL. This is an indication discrepancy, not a rule allowing a prohibited start.

[Packing](staprc_to_dword_en.md), [engine](proc_mach_en.md).

## Verification

Criteria and procedures for this component are in the [procedural-component verification plan](../tests/procedural_components_en.md). Integration scenarios are in the [general plan](../tests/procedural_control_en.md). No runtime checks were performed while preparing this description.
