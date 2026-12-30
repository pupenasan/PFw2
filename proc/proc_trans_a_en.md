[PFw2](../README.md) > [procedural control](README_EN.md) > [List of entities](program_entities_en.md)

# PROC_TRANS_A — transitions between steps and states

[English](proc_trans_a_en.md) | [Українська](proc_trans_a_uk.md)

> [Equipment procedural control contract](README_EN.md). Recipe control and routing are deferred.

## Purpose and use

`PROC_TRANS_A` evaluates the transition condition according to the control mode. It can signal completion of the current state's logic to `PROC_MACH` (`TOSTEP = 1`) or move the procedural element directly to a specified step (`TOSTEP > 1`).

### Why direct transitions are supported

A direct transition to a step in another state is a standard PFw2 mechanism. It addresses two separate design questions.

**Which state should come next?** The shared `PROC_MACH` graph cannot cover every process situation. For example, during `STARTING` the conveyor is already running but the receiving bin is full. The feed must stay closed. The example engine accepts `PAUSE` only in `RUNNING`. A direct transition to `3000` selects the `PAUSING` logic that closes the feed and verifies the closed position without first entering `RUNNING`.

**Which step should run first?** A state can have several entry points. For example, after a normal start, `PROC_MACH` enters `RUNNING` at step `2000`. If the feed has already been restored and confirmed while leaving the paused state, the application can specify `TOSTEP = 2001`. This allows execution to continue at the appropriate step when the initial actions have already been completed.

Each state has a range of 1,000 step numbers. `STEP2 = STEP1 × 1000 + local step number`, where the local number ranges from 0 to 999. The developer chooses the numbering within the range. A state need not have a sequence of distinct process steps.

For a triggered transition with `TOSTEP > 1`, `PROC_TRANS_A` immediately writes the target step to `STEP2` and the integer quotient of that number divided by 1000 to `STEP1`. It does not validate the transition against the `PROC_MACH` graph. The application defines permitted transitions and checks the prerequisites for entering the selected step.

**Status.** Description of the available component; example tested by static analysis of export from 12 November 2026.

## Data and interface

Table 1. Interface `PROC_TRANS_A`.

| Direction | The argument | type |
| --- | --- | --- |
| Input | `COND` | `BOOL` |
| Input | `TOSTEP` | `UINT` |
| Output | `CMDNEXT` | `BOOL` |
| IN_OUT | `CFG` | `PROC_CFG` |
| IN_OUT | `HMI` | `PROC_HMI` |

Nominal result: `UINT`. The content and applicability of the result is explained below; `IN_OUT` means change of transferred data.

## Behavior

In `AUTO` the trigger is `COND`, in `MAN` it is `NEXT` and in `SEMI` it is `COND OR NEXT`. When triggered, `CMDNEXT` becomes `TRUE` and `T_STEP2` resets to zero. The next call to `PROC_MACH` updates the state flags in `STA`. Until then, `STEP1` may indicate the new state while `STA` still reflects the previous one.

Under the PFw2 contract, `PROC_TRANS_A` treats an operator response to a message (`OK` or `CANCEL`) as a normal transition condition (`COND`). Application logic specifies which response satisfies each transition. The example does not yet implement response handling.

In the example, the handler clears `ENCMD_OK` and `ENCMD_CANCEL`. It also clears `ENCMD_NEXT` when a transition fires.

In `MAN` and `SEMI`, neither acceptance of `NEXT` nor HMI button availability (`STA.ENCMD_NEXT`) depends on `CMD.ENBL`. The procedure’s application logic checks whether the transition to the specific step is permitted. This allows an operator to advance through shutdown steps manually after losing permission to start.

**Example deviation.** When `CMD.ENBL = FALSE`, `PROC_MACH` clears `STA.ENCMD_NEXT` even though `PROC_TRANS_A` accepts `NEXT` without checking this permission. Button availability can therefore depend on call order.

## Application rules

After computing `CMDNEXT`, `PROC_TRANS_A` clears `HMI.CMD` when it accepts `NEXT` (`16#0200`) in `MAN` or `SEMI`. This also applies when `COND` is true at the same time in `SEMI`. One `NEXT` can trigger at most one transition. Independent transitions on `COND` remain possible.

When `PROC_TRANS_A` uses an `OK` or `CANCEL` response for a transition, it immediately clears `HMI.CMD` so the next step cannot reuse that response. The handler leaves unused responses unchanged.The only other command the handler clears is an accepted `NEXT`.

Call in process step to PROC_MACH. Do not equate SEMI with recipe mode PFC or logic COND AND NEXT. With simultaneous MAN and SEMI, the MAN branch wins. CM protective restrictions must retain their own effect.

## Implementation example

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

In this example only `PROC_MACH` clears `NEXT`. Two transition handlers can read the same command before that call. The example needs adaptation to meet the single-use rule. With `TOSTEP = 0` the timer can reset without a step change. Check the `CMDNEXT` output or data changes because the example never assigns the `UINT` return value.

[Interaction model](control_model_en.md), [list of components](program_entities_en.md).

## Checks

The criteria and procedures for this component are given in [the plan of inspections of procedural components](../tests/procedural_components_en.md). Integration scenarios — in [in general](../tests/procedural_control_en.md). Runtime checks were not performed during description preparation.
