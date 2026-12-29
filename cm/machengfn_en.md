[CM LVL2](lvl2_en.md) > [MACHCORE](machcore_en.md) > MachEngFN

# MachEngFN is a state machine handler

[English](machengfn_en.md) | [Українська](machengfn_uk.md)

## Purpose

The construction of the automaton itself — the selection of states, conditions, actions and interaction with modes and alarms — is described separately: [state machines equipment](../general/FSM_EN.md).

The `MachEngFN` performs the common part of the automaton: selects an allowed transition, updates the state number, and keeps track of the time. The technological content of states and conditions of transitions is prepared by the handler equipment. The function should not itself indicate a start command or directly control physical outputs.

## Interface and data

The single argument to `CORE : MACHCORE` is passed as `IN_OUT`. The function changes `STEP1`, `T_STEP1`, `T_PREV`, `STA.P0` and in the initialization part of `TRANS`. The result of `UINT` is the **previous state number** and the current state is contained in `CORE.STEP1` after the call.

The `TASK_CFG.TQMS` (`SYS.PLCCFG.TQMS` in the example) time base has units of milliseconds and is provided [PLC services](../runtime/plcfn_en.md). `T_PREV` represents the previous call, not the start of the state. `T_STEP1` accumulates its duration. The first call of the object must have an agreed initialization of the temporary memory; a later introduced object cannot be initialized only by the old first scan PLC.

## Work order

1. Reset the `P0` pulse and remember the previous `STEP1`.
2. Add time base difference to `T_STEP1`.
3. If the status number is greater than 7, change it to 0.
4. In state 0, clear the matrix for rows and columns 1…7. The initial line 0 remains available for transition selection.
5. Iterate over the target states from 1 to 7, skipping the self-transition. Perform the first allowed transition and stop the search.
6. During the transition, set `P0`, reset the duration and record the new state.
7. Limit storage and update `T_PREV`; return the memorized previous number.

A lower target state number takes precedence over concurrent TRUEs. One call performs at most one transition. Transition to state 0 is not performed by this search cycle. If the starting number was invalid, the result of the function still contains its old value—this is a feature of the given basis.

## Use in the object

The handler forms all the necessary transition conditions, calls the driver once for its core, and then forms the operational attributes. Conditions remaining TRUE from a previous pass may cause an unwanted transition; the completeness of their update is provided by the equipment type.

```st
// Умови переходів означуються алгоритмом типу до цього місця.
previousStep := MachEngFN(CORE := EQCFG.C);
enteredStep := EQCFG.C.STA.P0;
currentStep := EQCFG.C.STEP1;
```

`previousStep`, `enteredStep`, `currentStep` are the local results of the current call of the respective types. Independent objects are processed by separate calls with their own kernels in the specified order of the same task.

## An example of implementation

It is used [current MACHCORE](machcore_en.md). The syntax of the proven base ST is given; Arithmetic and time context specifics need to be aligned with the platform.

```st
FUNCTION MachEngFN : UINT
VAR_IN_OUT
    CORE : MACHCORE;
END_VAR
VAR
    dT1 : UDINT;
    n : UINT;
    STEP1_PREV : UINT;
    i : UINT;
    j : UINT;
END_VAR

n:=7;
CORE.STA.P0 := FALSE;
STEP1_PREV:= CORE.STEP1;

dT1 := SYS.PLCCFG.TQMS - CORE.T_PREV;

CORE.T_STEP1 := CORE.T_STEP1 + dT1;

IF CORE.STEP1>n THEN CORE.STEP1:=0; END_IF

IF (CORE.STEP1 = 0) THEN
    FOR i:=1 TO n DO
        FOR j:=1 TO n DO
            CORE.TRANS[i,j]:=FALSE;
        END_FOR
    END_FOR
END_IF
FOR i:=1 TO n DO
    IF CORE.STEP1 = i THEN CONTINUE; END_IF
    IF CORE.TRANS[CORE.STEP1, i] THEN
        CORE.STA.P0:=TRUE;
        CORE.T_STEP1:=0;
        CORE.STEP1:=i;
        EXIT ;
    END_IF
END_FOR

IF CORE.T_STEP1 > 16#7FFF_FFFF THEN
    CORE.T_STEP1 := 16#7FFF_FFFF;
END_IF
CORE.T_PREV := SYS.PLCCFG.TQMS;

MachEngFN := STEP1_PREV;
END_FUNCTION
```

Limitation `16#7FFF_FFFF` applies after addition. It does not protect against arbitrary overflow of the interim amount or unlimited service pause. Rules for rotation of the time base and permissible intervals are given in the description of PLCFN. The maximum of 7 and the size of the matrix are parameters of this method of implementation; changing one without the other is unacceptable.

## Verification

[MachEngFN Test Plan](../tests/lvl2_common_en.md#state-engine). A static code build is not a substitute for running on the target platform.
