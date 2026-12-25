[CM LVL2](lvl2_en.md) > EQCMD_TO_VAR

# EQCMD_TO_VAR — transmission of commands to signals

[English](eqcmd_to_var_en.md) | [Українська](eqcmd_to_var_uk.md)




## Purpose

The function associates the command interface equipment with its named signals LVL1. It transmits acknowledgment and addresses service forcing commands to a specific signal. Technological start-up of equipment is not replaced by direct recording of its output.

## Interface

Table 1. Interface

| The argument | Type, direction | Meaning |
| --- | --- | --- |
| `N` | `UINT`, INPUT | Signal number in the equipment interface |
| `VMIN`, `VMAX` | `REAL`, INPUT | MIN/MAX value for numeric commands |
| `HMICMD` | `UINT`, IN_OUT | Coded command HMI; the given algorithm only reads it |
| `STA` | `VAR_STA`, IN_OUT | State of the addressed signal |
| `RVAL` | `REAL`, IN_OUT | An analog signal value or a local stub for another type |
| `DVAL`, `WVAL` | `DINT`/`WORD`, IN_OUT | Announced arguments; the given algorithm does not read or write them |
| `C` | `MACHCORE`, IN_OUT | Core equipment; function reads `C.CMD.ACK` |

The shell is declared as `BOOL`, but the body is clearly not assigning the result. It should not be taken as confirmation of the execution of the command. The effect is seen in `STA` and, for numeric commands, `RVAL`.

## acknowledgment

At the beginning, before the address of the HMI command is checked, `C.CMD.ACK` is transferred to `STA.CMDACK`. Therefore, ACK can be delivered to all subordinates by their individual summons. In this algorithm, it is also written before checking `DUMMY`.

The LVL2 handler calls the function for all required signals and only then clears the single-loop kernel instructions. Acknowledgment LVL1 will be executed during its next processing according to the specified order of the task. More details: [EQALM_ACK](eqalm_ack_en.md).

## Address commands

In the given encoding, the most significant byte has the value `16#21`, the next tetrad is the signal number, the least significant byte is the action code. For normal numbering from 1, this format addresses signals **1…15**. The argument UINT does not expand the capacity of the tetrad: the number 16 no longer fits into this encoding. For example, `16#2136` means enabling the 3 forcing signal.

Table 2. Address commands

| Action code | Behavior |
| --- | --- |
| `1` | For FRC: `STA.V := TRUE`, `RVAL := VMAX`, `SET := TRUE` |
| `2` | For FRC: `STA.V := FALSE`, `RVAL := VMIN`, `SET := TRUE` |
| `3` | For FRC: invert `STA.V`, in RVAL write the middle of VMIN...VMAX, set SET |
| `5` | Switch FRC |
| `6` | Install FRC |
| `7` | Reset FRC |

An incorrect prefix or number does not change the address data. Dummy signal does not accept the listed service actions. Other codes do not have a processing branch. The code 3 for an analog value means the middle of the scale, not the inversion of the number.

## Uses and Limits

The number of the signal must match its display in [VAR_TO_EQSTAIO](var_to_eqstaio_en.md). For an analog value, MIN/MAX are set in the engineering units of its scale, not always 0...1.

```st
EQCMD_TO_VAR(
    N := 3, VMIN := Pressure.LOENG, VMAX := Pressure.HIENG,
    HMICMD := EQHMI.CMD, STA := Pressure.STA,
    RVAL := Pressure.V, DVAL := D0, WVAL := W0, C := EQCFG.C
);
```

Here `Pressure : AIVAR`, `D0 : DINT`, `W0 : WORD`; the last two are local stub arguments of the current call. Installing FRC itself does not guarantee that any LVL1 handler will support the mode. The function does not set the DINT/WORD-value via DVAL/WVAL; the behavior of these types must be checked against their contract. HMICMD is cleared by the owner after all receivers.

## An example of implementation

are used [VAR_STA](lvl1_en.md#common-elements-of-implementation-examples) and [MACHCORE](machcore_en.md). The full text of ST is given without changing the confirmed algorithm.

```st
FUNCTION EQCMD_TO_VAR : BOOL
VAR_INPUT
    N : UINT;
    VMIN : REAL := 0.0;
    VMAX : REAL := 100.0;
END_VAR
VAR
    CMD : UINT;
END_VAR
VAR_IN_OUT
    HMICMD : UINT;
    STA : VAR_STA;
    RVAL : REAL;
    DVAL : DINT;
    WVAL : WORD;
    C : MACHCORE;
END_VAR

IF C.CMD.ACK THEN
    STA.CMDACK := TRUE;
END_IF

IF (HMICMD AND 16#FF00) <> 16#2100 THEN
    RETURN;
END_IF

IF (HMICMD AND 16#00F0) <> N*16#10 THEN
    RETURN;
END_IF
CMD := HMICMD AND 16#000F;
IF STA.DUMMY THEN
    RETURN;
END_IF
CASE CMD OF
    1:
        IF STA.FRC THEN
            STA.V := TRUE;
            RVAL := VMAX;
            STA.SET := TRUE;
        END_IF
    2:
        IF STA.FRC THEN
            STA.V := FALSE;
            RVAL := VMIN;
            STA.SET := TRUE;
        END_IF
    3:
        IF STA.FRC THEN
            STA.V := NOT STA.V;
            RVAL := VMIN + (VMAX - VMIN)/2.0;
            STA.SET := TRUE;
        END_IF
    5:
        STA.FRC := NOT STA.FRC;
    6:
        STA.FRC := TRUE;
    7:
        STA.FRC := FALSE;
END_CASE
END_FUNCTION
```

## Verification

[Plan of checks of command signals](../tests/lvl2_common_en.md#signal-commands).
