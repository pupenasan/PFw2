[PFw2](../README.md) > [procedural control](README_EN.md) > [List of entities](program_entities_en.md)

# PROC_TRANS_A — phase step transition

[English](proc_trans_a_en.md) | [Українська](proc_trans_a_uk.md)

> **Deferred.** Final agreement on [the scope of procedural, recipe and coordination control](README_EN.md) is pending.

## Purpose and use

The handler matches the technological transition condition with the manual advance mode, changes the step and prepares the completion of the state algorithm for PROC_MACH.

The equipment phase has separate internal memory, external representation, and application parameters. A recipe or operator request starts the job, and the actual states of the equipment confirm its result. The numerical representation and fields of the training Batch interface CMD/STA/MODE are not identical to this contract.

**Status.** Description of the available component; example tested by static analysis of export from 12 November 2026.

## Data and interface

Table 1. Interface `PROC_TRANS_A`.

| Direction | The argument | type |
| --- | --- | --- |
| Entrance | `COND` | `BOOL` |
| Entrance | `TOSTEP` | `UINT` |
| exit | `CMDNEXT` | `BOOL` |
| IN_OUT | `CFG` | `PROC_CFG` |
| IN_OUT | `HMI` | `PROC_HMI` |

Nominal result: `UINT`. The content and applicability of the result is explained below; `IN_OUT` means change of transferred data.

## Behavior

AUTO uses COND, MAN uses HMI NEXT, SEMI uses COND OR NEXT. CMDNEXT is the output of VAR_OUTPUT. When TOSTEP=1 is triggered, signs of completion of the current supported state are formed, TOSTEP>1 records STEP2 and STEP1=TOSTEP/1000. Step time is reset; availability of NEXT is turned off, OK/CANCEL are cleared.

## Application rules

Call in process step to PROC_MACH. Do not equate SEMI with recipe mode PFC or logic COND AND NEXT. With simultaneous MAN and SEMI, the MAN branch wins. CM protective restrictions must retain their own effect.

## An example of implementation

The example reproduces the corresponding mechanism of the proven basis of Machine Expert. Comments shortened, design of ST agreed; technological names in adapted fragments are conditional. This text is not a compilation or execution protocol. Dependencies on types and services must be provided by the application.

```st
FUNCTION PROC_TRANS_A : UINT
VAR_INPUT
    COND : BOOL;
    TOSTEP : UINT;
END_VAR
VAR_OUTPUT
    CMDNEXT : BOOL;
END_VAR
VAR_IN_OUT
    CFG : PROC_CFG;
    HMI : PROC_HMI;
END_VAR

CFG.STA.ENCMD_NEXT:=FALSE;
IF CFG.STA.MAN THEN
   CMDNEXT:= HMI.CMD = 16#200;
ELSIF CFG.STA.SEMI THEN
   CMDNEXT:= COND OR HMI.CMD = 16#200;
else
   CMDNEXT:= COND;
end_if

CFG.STA.ENCMD_NEXT:=CFG.STA.MAN OR CFG.STA.SEMI;
CFG.STA.ENCMD_OK := FALSE;
CFG.STA.ENCMD_CANCEL := FALSE;
if CMDNEXT then
   if TOSTEP=1 then
    CFG.CMD.PAUSING_CMPLT := CFG.STA.PAUSING;
    CFG.CMD.RUNING_CMPLT := CFG.STA.RUNNING;
    CFG.CMD.STARTING_CMPLT := CFG.STA.STARTING;
    CFG.CMD.COMPLETING_CMPLT := CFG.STA.COMPLETING;
    CFG.CMD.RESTARTING_CMPLT := CFG.STA.RESTARTING;
    CFG.CMD.HOLDING_CMPLT := CFG.STA.HOLDING;
    CFG.CMD.STOPPING_CMPLT := CFG.STA.STOPPING;
    CFG.CMD.ABORTING_CMPLT := CFG.STA.ABORTING;
   ELSIF TOSTEP>0 THEN
    CFG.STEP2 := TOSTEP;
    CFG.STEP1 := TOSTEP/1000;
   end_if
   CFG.T_STEP2 := 0;
   CFG.STA.ENCMD_NEXT := FALSE;
end_if

HMI.STA:=STAPRC_TO_DWORD (CFG.STA);
END_FUNCTION
```

## Features and limits

The nominal result of UINT in the checked body is not assigned; the fact that the transition is read from CMDNEXT or data, not from the function result. The previous description of CMDNEXT as a login has been corrected. With TOSTEP=0, the command can reset the time without changing the step. STA features will be updated by the driver later; two calls can see the same HMI command.

[Interaction model](control_model_en.md), [list of components](program_entities_en.md).

## Checks

The criteria and procedures for this component are given in [the plan of inspections of procedural components](../tests/procedural_components_en.md). Integration scenarios — in [in general](../tests/procedural_control_en.md). Runtime checks were not performed during description preparation.
