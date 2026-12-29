[CM LVL1](lvl1_en.md) > AQVAR

# AQVAR is an analog output variable

[English](aqvar_en.md) | [Українська](aqvar_uk.md)

## Purpose and use

`AQVAR` represents an analog task from equipment: speed, position or other control value. LVL2 forms `V` in engineering units, and LVL1 converts it to output channel code. Type belongs to CM LVL1; technological formation of the task remains the responsibility of equipment.

The task and the measured position or velocity are different signals. Can be used for feedback [AIVAR](aivar_en.md) or other types. [Common rules](lvl1_en.md) explain data ownership, quality, sharing and engagement.

## Data and interface

Table 1. Data and interface

| field | type | Purpose |
| --- | --- | --- |
| `V` | `REAL` | Initial task in engineering units |
| `STA` | `VAR_STA` | Signs and service status |
| `LORAW`, `HIRAW` | `INT` | Codes corresponding to the ends of the technical scale |
| `LOENG`, `HIENG` | `REAL` | The ends of the technical scale |
| `T_PREV` | `UDINT` | Pre-call time |
| `STEP1` | `UINT` | Internal storage of raw source code with a limit for negative values |
| `T_STEP1` | `UDINT` | Internal time logger from code change |

`AQFN` accepts `ID : UDINT`, `CHBAD : BOOL`; has `IN_OUT VARCFG : AQVAR`, `VARHMI : VARHMI` and output `AQ : INT`. In the structure of the example, the initial scale points are 4000...20000 and 0...100; the project must set the scale of its channel.

## Signal processing

After the initial time setting, the handler checks the scale. With an almost zero technical width, it replaces 0...100, and with a raw width less than 1000 - 0...20000. This is the protective behavior of the example, not a requirement for all analog outputs.

With active forcing, the set-value command accepts `VARHMI.V`, MIN/MAX select the numerical minimum/maximum of the technical scale. If forcing is absent and `ENBL = FALSE` is set, `V := LOENG` is set. Next, `V` is limited to the numerical limits of the scale and transformed into:

```text
AQ = roundToINT((V − LOENG) × (HIRAW − LORAW) / (HIENG − LOENG) + LORAW)
```

The exact rounding rules and conversion acceptability depend on the target platform. On the reverse scale, `LOENG` can be a numerically larger limit: the idle output goes exactly to the point `LOENG`, and not necessarily to the smallest number.

`SML` does not create physical output separation branches and resets at the end. Physical channel emulation or shutdown must be arranged at the agreed I/O boundary. Filtering and limiting the rate of task change are not implemented in this handler.

## Status, time and service view

`ALBAD` follows `CHBAD` only when `SML = FALSE` and the stored fault is handled by [common rule](lvl1_en.md). `STA.V` indicates a position above 5 % of the scale. `VARHMI.V` contains the technical value, `VPRC` is the percentage with the limit 0…100, `STA` is the packed state. `SET` reports service installation accepted.

`AQFN` continues to return the computed command via `VAR_OUTPUT` during simulation. The project must provide any required physical isolation.

**Quality during simulation.** With `STA.SML = TRUE`, preserve the model's `STA.ALBAD` by skipping the assignment from `CHBAD`. Clear `STA.SML` after processing. On the next call without simulation, sample channel quality again. Forcing alone does not override quality. The earlier ST example below copies quality unconditionally and requires adaptation.

`T_STEP1` resets when `AQ` changes relative to `STEP1` memory, then accumulates time; `T_PREV` is updated each call. The negative code is stored in `STEP1` as 0. Therefore, for negative outputs, this memory does not represent the complete previous code and the time accumulation has a limit. It cannot be used as a general technological timer.

For example, LVL2 of the control valve specifies 25 %, and the scale 0…100 % → 4000…20000 gives the code 8000. This is a request to the channel, not a proof of actual valve position. Checks for scaling, safe point, forcing, and timing are given in [plan LVL1](../tests/lvl1_en.md).

## An example of implementation

Below is the data structure and full text of the `AQFN` handler in the ST language. Common types and auxiliary functions (`VAR_STA`, `VARHMI`, `VARSTA_TO_HMI`, `SCALEOUT`) are listed in [to the general description of LVL1](lvl1_en.md#common-elements-of-implementation-examples). In an environment with separate editors for declarations and function bodies, the corresponding parts of the text are entered separately.

The composition of the structure corresponds to the current description of PFw. The code reproduces the algorithm described above and its limitations; differences and conditions of use of the common base are given in the general description.

### Data structure

```st
TYPE AQVAR :
STRUCT
    STA : VAR_STA;
    V : REAL;
    LORAW : INT := 4000;
    HIRAW : INT := 20000;
    LOENG : REAL := 0.0;
    HIENG : REAL := 100.0;
    T_PREV : UDINT;
    STEP1 : UINT;
    T_STEP1 : UDINT;
END_STRUCT
END_TYPE
```

### Handler AQFN

```st
FUNCTION AQFN : BOOL
VAR_INPUT
    ID : UDINT := 0;
    CHBAD : BOOL;
END_VAR
VAR_IN_OUT
    VARCFG : AQVAR;
    VARHMI : VARHMI;
END_VAR
VAR_OUTPUT
    AQ : INT;
END_VAR
VAR
    VALPRC : REAL;
    dT1 : UDINT;
    bSetFromHMI : BOOL;
    vMin : REAL;
    vMax : REAL;
END_VAR

// Початкове налаштування часової пам’яті.
IF SYS.PLCCFG.STA.SCN1 THEN
    VARCFG.T_PREV := SYS.PLCCFG.TQMS;
    VARCFG.T_STEP1 := 0;
END_IF

dT1 := SYS.PLCCFG.TQMS - VARCFG.T_PREV;

IF ABS(VARCFG.HIENG - VARCFG.LOENG) < 0.0001 THEN
    VARCFG.LOENG := 0.0;
    VARCFG.HIENG := 100.0;
END_IF

IF ABS(VARCFG.HIRAW - VARCFG.LORAW) < 1000 THEN
    VARCFG.LORAW := 0;
    VARCFG.HIRAW := 20000;
END_IF

IF VARCFG.LOENG <= VARCFG.HIENG THEN
    vMin := VARCFG.LOENG;
    vMax := VARCFG.HIENG;
ELSE
    vMin := VARCFG.HIENG;
    vMax := VARCFG.LOENG;
END_IF

// Сервісні команди форсування та повернення до звичайного оброблення.
IF VARHMI.STA.13 THEN
    VARCFG.STA.FRC := TRUE;
END_IF

IF VARHMI.STA.14 THEN
    VARCFG.STA.FRC := FALSE;
END_IF

bSetFromHMI := FALSE;

IF VARCFG.STA.FRC THEN
    IF VARHMI.STA.10 THEN
        bSetFromHMI := TRUE;
    END_IF

    IF VARHMI.STA.11 THEN
        VARHMI.V := vMin;
        bSetFromHMI := TRUE;
    END_IF

    IF VARHMI.STA.12 THEN
        VARHMI.V := vMax;
        bSetFromHMI := TRUE;
    END_IF

    IF bSetFromHMI THEN
        VARCFG.V := VARHMI.V;
    END_IF
ELSIF NOT VARCFG.STA.ENBL THEN
    VARCFG.V := VARCFG.LOENG;
END_IF

IF VARCFG.V < vMin THEN
    VARCFG.V := vMin;
ELSIF VARCFG.V > vMax THEN
    VARCFG.V := vMax;
END_IF

AQ := SCALEOUT(SCALEIN := VARCFG.V, RAWMIN := VARCFG.LORAW, RAWMAX := VARCFG.HIRAW, SCALEMIN := VARCFG.LOENG, SCALEMAX := VARCFG.HIENG);

IF AQ <> UINT_TO_INT(VARCFG.STEP1) THEN
    VARCFG.T_STEP1 := 0;
END_IF

IF AQ < 0 THEN
    VARCFG.STEP1 := 0;
ELSE
    VARCFG.STEP1 := INT_TO_UINT(AQ);
END_IF

VALPRC := (VARCFG.V - VARCFG.LOENG) * 100.0 / (VARCFG.HIENG - VARCFG.LOENG);

IF VALPRC < 0.0 THEN
    VALPRC := 0.0;
ELSIF VALPRC > 100.0 THEN
    VALPRC := 100.0;
END_IF

VARCFG.STA.V := VALPRC > 5.0;
VARCFG.STA.SET := bSetFromHMI;
// Поточна якість надходить від адаптера I/O.
VARCFG.STA.ALBAD := CHBAD;
VARCFG.STA.SML := FALSE;

VARHMI.V := VARCFG.V;
VARHMI.VPRC := REAL_TO_UINT(VALPRC);
VARHMI.STA := VARSTA_TO_HMI(VARCFG.STA);

VARCFG.T_STEP1 := VARCFG.T_STEP1 + dT1;
IF VARCFG.T_STEP1 > 16#7FFF_FFFF THEN
    VARCFG.T_STEP1 := 16#7FFF_FFFF;
END_IF

// Запам’ятовування несправності та оброблення квітування.
IF (VARCFG.STA.ENBL AND VARCFG.STA.ALBAD AND SYS.PLCCFG.TQ>=10) THEN
    VARCFG.STA.ALBADL := TRUE;
ELSIF NOT VARCFG.STA.ENBL OR VARCFG.STA.CMDACK THEN
    VARCFG.STA.ALBADL := FALSE;
END_IF
VARCFG.STA.CMDACK := FALSE;

VARCFG.T_PREV := SYS.PLCCFG.TQMS;
AQFN := TRUE;
END_FUNCTION
```
