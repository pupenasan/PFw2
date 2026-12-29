[PFw2](../README.md) > [procedural control](README_EN.md) > [List of entities](program_entities_en.md)

# PROC_HMI is an external phase interface

[English](proc_hmi_en.md) | [Українська](proc_hmi_uk.md)

> **Deferred.** Final agreement on [the scope of procedural, recipe and coordination control](README_EN.md) is pending.

## Purpose and use

An external representation allows an operator or coordinator to observe execution and issue commands without accessing the entire memory of the algorithm.

The equipment phase has separate internal memory, external representation, and application parameters. A recipe or operator request starts the job, and the actual states of the equipment confirm its result. The numerical representation and fields of the training Batch interface CMD/STA/MODE are not identical to this contract.

**Status.** Description of the available component; example tested by static analysis of export from 12 November 2026.

## Data and interface

Table 1. Fields `PROC_HMI`.

| field | type | Content and terms of use |
| --- | --- | --- |
| `STA` | `DWORD` | DWORD with clearly packaged features; the life cycle is also read from STEP1. |
| `CMD` | `UINT` | Numeric query; the process logic and transitions read it to clear in PROC_MACH. |
| `PRM` | `WORD` | An external parameter word is available; type does not prove automatic copying from PRMPRC. |
| `STEP1` | `UINT` | Numerical state of the life cycle. |
| `STEP2` | `UINT` | Number of the current technological step. |
| `T_STEP1` | `UDINT` | Time RUNNING, ms; is published before the current increment is added. |
| `T_STEP2` | `UDINT` | Step time, ms; zero is published in IDLE. |
| `IO` | `ARRAY [0..9] OF REAL` | Ten applied REAL for values ​​or indication; the content of each position describes the phase type. |

## Behavior

The driver combines HMI commands with software commands, filters part of commands by ENCMD_*, publishes status and time, and resets CMD. Application route selection commands and IO data are processed by the phase. The general button 1 can reset the final state or resume pause/hold; the next request after returning to IDLE is required to start from the final state.

## Application rules

The route is usually shown as an option in the faceplate of the phase, and not as a separate HMI object. Show the content of the step and the reason for the wait, the units of the parameters and the moment of their application. Packing whole bit sets into REAL needs to be checked for exact representation.

## An example of implementation

### Selection and display of routes

In the streaming example, the selection number is passed through IO[1], the active route number is passed through IO[2]. In IDLE, the selection is saved and the active number is zero. After accepting START, activity is held until returning to IDLE. Operator selection or reset is allowed only in IDLE; readiness, cleanliness, and busyness block START, not the selection of a valid option itself. An invalid stored number is normalized to zero.

The states of all alternatives are displayed regardless of the current selection. In the example, three attributes are passed for the variant: ESTABLISHED, STRTD and OPND AND STRTD. The active option already sets IO[2], so a separate ACTIVE bit for each alternative is not needed. This map IO is a convention of stream phases, not the value of all IO for any phase; the packing phase may use the positions differently.

According to the agreed representation for SCADA, PROC_HMI is occupied by 30 WORD, and neighboring PRC_PARA4 is occupied by 8 WORD; the next pair starts through 38 WORD. This is a platform example with 16-bit WORD, double-word DWORD/REAL, and proven layout. For another platform, do not copy the offset without checking the alignment. A parametric carrier does not need a separate faceplate. Specific addresses, number of phases, and operator form names are not a framework contract.

### An example of a structure

The example reproduces the corresponding mechanism of the proven basis of Machine Expert. Comments shortened, design of ST agreed; technological names in adapted fragments are conditional. This text is not a compilation or execution protocol. Dependencies on types and services must be provided by the application.

```st
TYPE PROC_HMI :
STRUCT
    STA : DWORD;
    CMD : UINT;
    PRM : WORD;
    STEP1 : UINT;
    STEP2 : UINT;
    T_STEP1 : UDINT;
    T_STEP2 : UDINT;
    IO : ARRAY [0..9] OF REAL;
END_STRUCT
END_TYPE
```

## Features and limits

The 9 service command can force a state action to terminate, so it is not a normal state termination command. Old buffer references and OK/CANCEL do not confirm that the respective exchange has completed. The recipe engine protocol requires a separate state and command adapter.

[Command and status codes](procedure_en.md), [packer](staprc_to_dword_en.md).

## Checks

The criteria and procedures for this component are given in [the plan of inspections of procedural components](../tests/procedural_components_en.md). Integration scenarios — in [in general](../tests/procedural_control_en.md). Runtime checks were not performed during description preparation.
