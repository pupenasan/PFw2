[PFw2](../README.md) > [Procedural control](README_EN.md) > [Entity inventory](program_entities_en.md)

# PROC_BUF, PH_1 and PHFN_UNLOAD — declaration, prototype and scaffold

[English](procedural_legacy_en.md) | [Українська](procedural_legacy_uk.md)

> **Deferred.** Final agreement on [the scope of procedural, recipe and coordination control](README_EN.md) is pending.

## Purpose and use

The description distinguishes three kinds of program artifacts: a data type without confirmed exchange, a populated prototype with no detected integration, and an invoked handler without a technological body. This distinction matters when assessing application readiness.

An equipment phase has separate internal memory, external representation and application parameters. A recipe or operator request starts its work, while actual equipment states confirm its result. The numeric representation and CMD/STA/MODE fields of the educational Batch interface are not identical to this contract.

**Status.** Historical and incomplete artifacts are present; functional readiness has not been established.

## Data and interface

Table 1. Fields of `PROC_BUF`.

| Field | Type | Meaning and usage rules |
| --- | --- | --- |
| `ID` | `INT` | INT identifier of the addressed element in the legacy buffer. |
| `CLSID` | `INT` | Legacy class designation, INT. |
| `STA` | `WORD` | WORD status word; neither a copy of STAPRC nor the complete DWORD of PROC_HMI. |
| `ALM` | `WORD` | Separate WORD of buffer alarms. |
| `CMD` | `INT` | INT command of the legacy exchange. |
| `PRM` | `WORD` | WORD of parameter flags. |
| `STEP1` | `UINT` | State code in the buffer representation. |
| `STEP2` | `UINT` | Step in the buffer representation. |
| `T_STEP1` | `UDINT` | Execution time, UDINT. |
| `T_STEP2` | `UDINT` | Step time, UDINT. |
| `T_DELAY` | `UDINT` | Time setting. |
| `TMIN` | `UDINT` | Minimum duration. |
| `TMAX` | `UDINT` | Maximum duration. |
| `T_PREV` | `UDINT` | Internal timing memory; its presence does not make it a configurable parameter. |

PH_1 has ID, ENBL, CFG, HMI and PARA1; it is a handler prototype. PHFN_UNLOAD appears in the call programs, but its ST body is empty.

## Behavior

Table 2. Actual interface of the empty PHFN_UNLOAD scaffold.

| Direction | Argument | Type |
| --- | --- | --- |
| INPUT | ID | UINT |
| INPUT | ENBL | BOOL |
| IN_OUT | CFG | PROC_CFG |
| IN_OUT | HMI | PROC_HMI |
| IN_OUT | PARA1 | PRC_PARA4 |
| IN_OUT | BIN | feedBin_CFG |
| IN_OUT | GATE | zasEl2pos_CFG |

The function declares a UINT result but has no executable ST body. This is the complete available declaration contract, not an example of an implemented unloading algorithm. Adding technological code in place of the missing example would invent functionality.

PH_1 advances through its lifecycle using timing conditions, calls PROC_TRANS_A and finally PROC_MACH. It sets CFG.CMD.ENBL to TRUE and automatically resets COMPLETE/ABORTED after a delay. These prototype simplifications must not be transferred to every technological phase. This analysis has not established a complete read/write path for PROC_BUF. The empty PHFN_UNLOAD performs no unloading.

## Application rules

Buffer exchange requires addressing, read/write rules, validity and integrity checks, and a transaction owner. Do not replace it by directly copying the incompatible PROC_CFG/PROC_BUF structures. Use the prototype as a historical example of section order, not as a ready technological implementation.

## Implementation example

The example reproduces the corresponding mechanism of the checked Machine Expert basis. Comments are shortened and ST formatting is aligned; technological names in adapted fragments are illustrative. This text is not a compilation or execution report. The application must supply the required types and services.

```st
TYPE PROC_BUF :
STRUCT
    ID : INT;
    CLSID : INT;
    STA : WORD;
    ALM : WORD;
    CMD : INT;
    PRM : WORD;
    STEP1 : UINT;
    STEP2 : UINT;
    T_STEP1 : UDINT;
    T_STEP2 : UDINT;
    T_DELAY : UDINT;
    TMIN : UDINT;
    TMAX : UDINT;
    T_PREV : UDINT;
END_STRUCT
END_TYPE

// Адаптований фрагмент фактичного PH_1.
IF CFG.STA.STARTING THEN
    CASE CFG.STEP2 OF
        13000:
            CFG.STEP2 := 13001;
            CFG.T_STEP2 := 0;
        13001:
            PROC_TRANS_A(COND := CFG.T_STEP2 > 5000,
                TOSTEP := 1, CFG := CFG, HMI := HMI);
        ELSE
            CFG.STEP2 := 13000;
            CFG.T_STEP2 := 0;
    END_CASE
END_IF
// Інші стани прототипу — перед рушієм.
PROC_MACH(ID := ID, CFG := CFG, HMI := HMI);
```

## Specifics and limits

No active direct calls to PH_1 were found. The fragment shown is not an implementation of PHFN_UNLOAD. Keep the distinction between a nominal type, a call and actual behavior explicit. This document does not authorize deleting declarations or adding missing technological functionality to the current PLC project.

[Constructing a working phase](phase_en.md), [data](proc_cfg_en.md), [parameter context](../general/object_data_and_exchange_EN.md).

## Verification

Criteria and procedures for this component are in the [procedural-component verification plan](../tests/procedural_components_en.md). Integration scenarios are in the [general plan](../tests/procedural_control_en.md). No runtime checks were performed while preparing this description.
