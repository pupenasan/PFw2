[PFw2](../README.md) > [procedural control](README_EN.md) > [List of entities](program_entities_en.md)

# CMDPRC — phase software commands

[English](cmdprc_en.md) | [Українська](cmdprc_uk.md)

> [Equipment procedural control contract](README_EN.md). Recipe control and routing are deferred.

## Purpose and use

This type combines external program requests and notification of the engine's application algorithm about the end of state operation. A command starts an action, and a completion sign lets you move on.

The equipment phase has separate internal memory, external representation, and application parameters. A recipe or operator request starts the job, and the actual states of the equipment confirm its result. The numerical representation and fields of the training Batch interface CMD/STA/MODE are not identical to this contract.

**Status.** Description of the available component; example tested by static analysis of export from 12 November 2026.

## Data and interface

Table 1. Fields `CMDPRC`.

| field | type | Content and terms of use |
| --- | --- | --- |
| `ACK` | `BOOL` | One-shot alarm acknowledgment request. `PROC_MACH` clears it after processing. |
| `ABORT` | `BOOL` | Program request ABORT; is consumed and cleared by the phase handler in this call. |
| `HOLD` | `BOOL` | Program request HOLD; is consumed and cleared by the phase handler in this call. |
| `PAUSE` | `BOOL` | Program request PAUSE; is consumed and cleared by the phase handler in this call. |
| `RESET` | `BOOL` | Program request RESET; is consumed and cleared by the phase handler in this call. |
| `RESTART` | `BOOL` | Program request RESTART; is consumed and cleared by the phase handler in this call. |
| `RESUME` | `BOOL` | Program request RESUME; is consumed and cleared by the phase handler in this call. |
| `START` | `BOOL` | Program request START; is consumed and cleared by the phase handler in this call. |
| `STOP` | `BOOL` | Program request STOP; is consumed and cleared by the phase handler in this call. |
| `CMPLT` | `BOOL` | Separate existing field; not to be identified with local CMD_CMPLT in PROC_MACH, which is formed from RUNING_CMPLT and HMI-code 9. |
| `ENBL` | `BOOL` | Required for `START`, `RESUME` and `RESTART`. Does not affect `PAUSE` or `RESET`. Remains set when pulse commands are cleared. |
| `PAUSING_CMPLT` | `BOOL` | Completion of the algorithm of the corresponding state; is formed by applied logic and cleared by the engine. |
| `RUNING_CMPLT` | `BOOL` | Statutory condition of completion of execution; the spelling of the name with one N is saved by the implementation. |
| `HL_RUNNING_CMPLT` | `BOOL` | Top-level request for full-time termination; the application logic moves it to RUNING_CMPLT. |
| `RESTARTING_CMPLT` | `BOOL` | Completion of the algorithm of the corresponding state; is formed by applied logic and cleared by the engine. |
| `HOLDING_CMPLT` | `BOOL` | Completion of the algorithm of the corresponding state; is formed by applied logic and cleared by the engine. |
| `STOPPING_CMPLT` | `BOOL` | Completion of the algorithm of the corresponding state; is formed by applied logic and cleared by the engine. |
| `ABORTING_CMPLT` | `BOOL` | Completion of the algorithm of the corresponding state; is formed by applied logic and cleared by the engine. |
| `STARTING_CMPLT` | `BOOL` | Completion of the algorithm of the corresponding state; is formed by applied logic and cleared by the engine. |
| `COMPLETING_CMPLT` | `BOOL` | Completion of the algorithm of the corresponding state; is formed by applied logic and cleared by the engine. |

## Behavior

A procedural element can receive an alarm acknowledgment from four sources. These are a program request via `CFG.CMD.ACK`, command `16#2004` in `PROC_HMI.CMD`, a controller-wide or matching `AREA` acknowledgment, and a group acknowledgment addressed to the equipment the element belongs to. `RESET` remains a procedural state machine command.

If the application latches its own alarm causes, it needs access to the acknowledgment before the request is cleared. For example, combine the requests in `CFG.CMD.ACK` and handle application causes before calling `PROC_MACH`. The engine clears `CFG.CMD.ACK` after processing the acknowledgment. Include any causes that remain active in the final `STA.ALM`.

All necessary requests must be made to PROC_MACH. At the end, the driver clears commands and completion flags; the next cycle should generate new needs. The upper HL_RUNNING_CMPLT request is processed by the phase itself, not automatically by each driver branch.

## Application rules

Record the owner of each command and the order of its delivery. Soft START is not a combined button of HMI, which also performs RESET/RESUME/RESTART. Don't hold a request for many cycles if it should only be processed once.

## Implementation example

The earlier example below predates the addition of `ACK`.

The example reproduces the corresponding mechanism of the proven basis of Machine Expert. Comments shortened, design of ST agreed; technological names in adapted fragments are conditional. This text is not a compilation or execution protocol. Dependencies on types and services must be provided by the application.

```st
TYPE CMDPRC :
STRUCT
    ABORT : BOOL;
    HOLD : BOOL;
    PAUSE : BOOL;
    RESET : BOOL;
    RESTART : BOOL;
    RESUME : BOOL;
    START : BOOL;
    STOP : BOOL;
    CMPLT : BOOL;
    ENBL : BOOL;
    PAUSING_CMPLT : BOOL;
    RUNING_CMPLT : BOOL;
    HL_RUNNING_CMPLT : BOOL;
    RESTARTING_CMPLT : BOOL;
    HOLDING_CMPLT : BOOL;
    STOPPING_CMPLT : BOOL;
    ABORTING_CMPLT : BOOL;
    STARTING_CMPLT : BOOL;
    COMPLETING_CMPLT : BOOL;
END_STRUCT
END_TYPE
```

## Features and limits

Multiple independent IFs in a current engine may overlap each other's outputs; the full priority matrix should be read by code. It is the ENBL that does not react to the loss of readiness during operation.

[Move and transition](proc_mach_en.md), [phase structure](phase_en.md).

## Checks

The criteria and procedures for this component are given in [the plan of inspections of procedural components](../tests/procedural_components_en.md). Integration scenarios — in [in general](../tests/procedural_control_en.md). Runtime checks were not performed during description preparation.
