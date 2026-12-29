[PFw2](../README.md) > [procedural control](README_EN.md) > [List of entities](program_entities_en.md)

# PATH_CTRL and PATH sequencers are a historical mechanism

[English](path_ctrl_legacy_en.md) | [Українська](path_ctrl_legacy_uk.md)

> **Deferred.** Final agreement on [the scope of procedural, recipe and coordination control](README_EN.md) is pending.

## Purpose and use

The historical automaton shows an earlier way of actively controlling the path: the input CMD is converted to REQ for a specialized executor. Its description is needed to understand the existing artifacts and prevent mixing of architectures.

The material flow model is separated from the active phase algorithm. A path collects the states of its part of the circuit; the route connects the required paths. These objects are required where there is a self-contained aggregated state, route selection, or sharing, rather than for each physical site.

**Status.** Historical implementation in template; not a description of an active mandatory component of the current architecture.

## Data and interface

PATH_CTRL has IN_OUT PATH: PATH_CFG, local canOperate: BOOL and returns UINT. In the unprovided state, it returns 0; at the end is the current STEP1. STEP1 handles start/stop, STEP2 handles opening/closing. The template also has a pair of specialized SEQ_STRT_PATH_*/SEQ_STP_PATH_* that use SEQ_TRANS_A.

## Behavior

First, the term of delivery is checked. Without it, the function terminates; for the current grant clears REQ, processes ABORT, executes two CASEs, and consumes CMD. The main codes of both machines are: 0 - Initialize, 10 - Stopped/Closed, 20 - Start/Open, 30 - Run/Open, 40 - Stop/Close, 50 - Interrupt, 60 - Aborted.

## Application rules

Do not enter this automaton as the required command level of the current PFw. The passive PATH aggregates and the phase and ROUTE sequencer commands the CM. Residual direct calls must be distinguished from text in comments; declarations or local calls do not prove that the entire branch is involved.

## An example of implementation

The example reproduces the corresponding mechanism of the proven basis of Machine Expert. Comments shortened, design of ST agreed; technological names in adapted fragments are conditional. This text is not a compilation or execution protocol. Dependencies on types and services must be provided by the application.

```st
FUNCTION PATH_CTRL : UINT
VAR_IN_OUT
    PATH : PATH_CFG;
END_VAR
VAR
    canOperate : BOOL;
END_VAR

canOperate := PATH.STA.RMTREADY;

PATH_ALLOC_CTRL(PATH := PATH);

IF NOT PATH.STA.ALLOCATED THEN
    PATH_CTRL := 0;
    RETURN;
END_IF

PATH.REQ.START := FALSE;
PATH.REQ.OPEN  := FALSE;
PATH.REQ.CLOSE := FALSE;
PATH.REQ.STOP  := FALSE;
PATH.REQ.ABORT := FALSE;

IF PATH.CMD.ABORT THEN
    PATH.STEP1 := 50;
    PATH.T_STEP1 := SYS.PLCCFG.TQMS;

    PATH.STEP2 := 50;
    PATH.T_STEP2 := SYS.PLCCFG.TQMS;
END_IF

CASE PATH.STEP1 OF

    0:

        IF PATH.STA.STRTD THEN
            PATH.STEP1 := 30;
        ELSE
            PATH.STEP1 := 10;
        END_IF

        PATH.T_STEP1 := SYS.PLCCFG.TQMS;

    10:

        IF PATH.CMD.START AND canOperate THEN
            PATH.STEP1 := 20;
            PATH.T_STEP1 := SYS.PLCCFG.TQMS;
        END_IF

    20:

        PATH.REQ.START := TRUE;

        IF PATH.CMD.STOP THEN
            PATH.STEP1 := 40;
            PATH.T_STEP1 := SYS.PLCCFG.TQMS;

        ELSIF PATH.STA.STRTD THEN
            PATH.STEP1 := 30;
            PATH.T_STEP1 := SYS.PLCCFG.TQMS;
        END_IF

    30:

        IF PATH.CMD.STOP THEN
            PATH.STEP1 := 40;
            PATH.T_STEP1 := SYS.PLCCFG.TQMS;
        END_IF

    40:

        PATH.REQ.STOP := TRUE;

        IF PATH.STA.STPD THEN
            PATH.STEP1 := 10;
            PATH.T_STEP1 := SYS.PLCCFG.TQMS;
        END_IF

    50:

        PATH.REQ.ABORT := TRUE;

        IF PATH.STA.STPD THEN
            PATH.STEP1 := 60;
            PATH.T_STEP1 := SYS.PLCCFG.TQMS;
        END_IF

    60:

        IF PATH.CMD.RESET AND PATH.STA.STPD THEN
            PATH.STEP1 := 10;
            PATH.T_STEP1 := SYS.PLCCFG.TQMS;
        END_IF

ELSE

    PATH.STEP1 := 0;
    PATH.T_STEP1 := SYS.PLCCFG.TQMS;

END_CASE

CASE PATH.STEP2 OF

    0:

        IF PATH.STA.OPND THEN
            PATH.STEP2 := 30;
        ELSE
            PATH.STEP2 := 10;
        END_IF

        PATH.T_STEP2 := SYS.PLCCFG.TQMS;

    10:

        IF PATH.CMD.OPEN AND canOperate THEN
            PATH.STEP2 := 20;
            PATH.T_STEP2 := SYS.PLCCFG.TQMS;
        END_IF

    20:

        PATH.REQ.OPEN := TRUE;

        IF PATH.CMD.CLOSE THEN
            PATH.STEP2 := 40;
            PATH.T_STEP2 := SYS.PLCCFG.TQMS;

        ELSIF PATH.STA.OPND THEN
            PATH.STEP2 := 30;
            PATH.T_STEP2 := SYS.PLCCFG.TQMS;
        END_IF

    30:

        IF PATH.CMD.CLOSE THEN
            PATH.STEP2 := 40;
            PATH.T_STEP2 := SYS.PLCCFG.TQMS;
        END_IF

    40:

        PATH.REQ.CLOSE := TRUE;

        IF PATH.CMD.OPEN AND canOperate THEN
            PATH.STEP2 := 20;
            PATH.T_STEP2 := SYS.PLCCFG.TQMS;

        ELSIF PATH.STA.CLSD THEN
            PATH.STEP2 := 10;
            PATH.T_STEP2 := SYS.PLCCFG.TQMS;
        END_IF

    50:

        PATH.REQ.ABORT := TRUE;

        IF PATH.STA.CLSD THEN
            PATH.STEP2 := 60;
            PATH.T_STEP2 := SYS.PLCCFG.TQMS;
        END_IF

    60:

        IF PATH.CMD.RESET AND PATH.STA.CLSD THEN
            PATH.STEP2 := 10;
            PATH.T_STEP2 := SYS.PLCCFG.TQMS;
        END_IF

ELSE

    PATH.STEP2 := 0;
    PATH.T_STEP2 := SYS.PLCCFG.TQMS;

END_CASE

PATH.CMD.START := FALSE;
PATH.CMD.OPEN  := FALSE;
PATH.CMD.CLOSE := FALSE;
PATH.CMD.STOP  := FALSE;
PATH.CMD.ABORT := FALSE;
PATH.CMD.RESET := FALSE;

PATH_CTRL := PATH.STEP1;
END_FUNCTION
```

## Features and limits

The residual PATH sequencer uses the same simple stepping mechanism but has its own command logic. Below is an adaptation of its startup for a single-conveyor path; `sequenceDone` is the conditional name of the BOOL-result, the rest of the actions correspond to the tested sequence.

```st
sequenceDone := FALSE;
IF PATH.STA.STRTD THEN
    PATH.STEP1 := 1;
    PATH.T_STEP1 := 0;
    sequenceDone := TRUE;
ELSE
    CASE PATH.STEP1 OF
        1001:
            ReceiverConveyor.C.CMD.START := TRUE;
            sequenceDone := SEQ_TRANS_A(
                COND := ReceiverConveyor.C.STA.STRTD
                    AND (ReceiverConveyor.C.T_STEP1 >= 5000),
                TOSTEP := 1,
                STEP_NMB := PATH.STEP1, T_STEP := PATH.T_STEP1);
        ELSE
            SEQ_TRANS_A(COND := TRUE, TOSTEP := 1001,
                STEP_NMB := PATH.STEP1, T_STEP := PATH.T_STEP1);
    END_CASE
END_IF
```

No active direct calls of PATH_CTRL and the remaining pair of PATH sequencers were found in POU bodies. The T_STEP time is recorded here as a TQMS-tag, which is incompatible with the duration accumulation in PATH_TIME_UPDATE. The absence of a call is not permission to remove types, functions, or fields.

[Team types](path_commands_en.md), [simple transition](seq_trans_a_en.md), [current sequencers](sequencers_en.md).

## Checks

The criteria and procedures for this component are given in [the plan of inspections of procedural components](../tests/procedural_components_en.md). Integration scenarios — in [in general](../tests/procedural_control_en.md). Runtime checks were not performed during description preparation.
