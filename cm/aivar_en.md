[CM LVL1](lvl1_en.md) > AIVAR

# AIVAR is an analog input variable

[English](aivar_en.md) | [Українська](aivar_uk.md)

## Purpose and use

`AIVAR` represents the measured value in engineering units: pressure, temperature, level, flow, etc. Raw code transformations and filtering are performed before the equipment value is used. This allows the LVL2 to work with the magnitude and its quality through a consistent interface.

The signal is CM LVL1. Technological thresholds, hysteresis alarm and consequences of unreliable measurement belong to LVL2; in `AIVAR`, a separate object of technological signaling is not introduced. [Common description](lvl1_en.md) explains interaction, engagement, forcing, and service browsing.

## Data and interface

Table 1. Data and interface

| field | type | Purpose |
| --- | --- | --- |
| `V` | `REAL` | Processed value in engineering units |
| `STA` | `VAR_STA` | Signs and service status |
| `LORAW`, `HIRAW` | `INT` | The lower and upper points of the raw code |
| `LOENG`, `HIENG` | `REAL` | Corresponding scale points in engineering units |
| `T_FLTSP` | `REAL` | Analog filter parameter; example units need reconciliation, see below |
| `T_PREV` | `UDINT` | Handler time base memory |

`AIFN` accepts `ID : UDINT`, `CHBAD : BOOL`, `AI : INT`; through `IN_OUT` receives `VARCFG : AIVAR` and `VARHMI : VARHMI`. The result is stored in `V`.

## Scaling

A linear transformation is defined by two pairs of points:

```text
VnoFilter = (AI − LORAW) × (HIENG − LOENG) / (HIRAW − LORAW) + LOENG
```

For example, with a raw-code range of 4000…20000 and an engineering scale of 0…10 bar, raw code 12000 corresponds to 5 bar before filtering. Outside the given raw range, the formula extrapolates the value; there is no limit `V` to scale limits or separate diagnostics for such an output in the tested handler.

In the example, if `ABS(HIENG − LOENG) < 0.0001`, the scale is replaced by 0…100. If `ABS(HIRAW − LORAW) < 1000`, the raw range is replaced by 0…20000. These are protective assignments of a specific code; they can change the transmitted settings and are not the universal limits of the PFw analog signal.

## Forcing and simulation

Forcing replaces the value available to equipment with an explicit service value. Simulation provides values ​​from the equipment model. These modes must maintain an agreed priority: active forcing must not be overridden by an emulator or physical input read. The impact of the final value on the alarm is evaluated by LVL2.

## Features of the implementation of the filter and modes

Without forcing and simulation, `AIFN` scales the input and passes the result to `A_FLTR`. Per `T_FLTSP <= 0`, this function returns the input without a filter. For the positive parameter in the tested code, the following is used:

```text
Vnew = Vprev + dT / (T_FLTSP × 0.001 + dT) × (VnoFilter − Vprev)
```

This is the exact expression of the example, not the recommended definition of constant filter units. `dT` is taken as a millisecond base difference. Also, in the tested `AIFN`, `T_PREV` is written on the first scan, but not updated at the end of the call. Therefore, `dT` is not guaranteed to be the interval between adjacent calls, and the units of the coefficient and the actual time constant must be checked before applying the filter. It is impossible to attribute to this code the already ensured independence of the filter from the task period.

For `FRC = TRUE`, the priority is forcing: the set-value command takes `VARHMI.V`, MIN/MAX sets `LOENG`/`HIENG`. a forced value does not undergo normal scaling and filtering. If `FRC = FALSE` but `SML = TRUE`, the normal input read is skipped and the simulated `V` is retained. After the call, `SML` is reset; the simulator must consider the processing order.

## Quality and service display

`ALBAD` is copied from `CHBAD` only when `SML = FALSE`; the stored fault is processed by [common rule](lvl1_en.md). A value in itself does not become reliable because of what lies within the scale.

**Quality during simulation.** With `STA.SML = TRUE`, preserve the model's `STA.ALBAD` by skipping the assignment from `CHBAD`. Clear `STA.SML` after processing. On the next call without simulation, sample channel quality again. Forcing alone does not override quality. The earlier ST example below copies quality unconditionally and requires adaptation.

`STA.V` is set when the relative position of `V` in the scale exceeds 5 %. This is a compact Boolean feature, not a technological alarm and not a quality feature. `SET` indicates acceptance of installation service command. `VARHMI` publishes `V` and the packaged state; field `VPRC` in the checked `AIFN` is not written, although the percentage is calculated locally.

For pump outlet pressure, LVL2 receives `V` in bars and `ALBAD`, decides whether the value is allowed to be used, and generates the required process alarms. The procedure for matching the scale, time behavior and forcing is given in [plan LVL1](../tests/lvl1_en.md).

## An example of implementation

Below is the data structure and full text of the `AIFN` handler in the ST language. Common types and auxiliary functions (`VAR_STA`, `VARHMI`, `VARSTA_TO_HMI`, `SCALEIN`, `A_FLTR`) are listed in [to the general description of LVL1](lvl1_en.md#common-elements-of-implementation-examples). In an environment with separate editors for declarations and function bodies, the corresponding parts of the text are entered separately.

The composition of the structure corresponds to the current description of PFw. The code reproduces the algorithm described above and its limitations; differences and conditions of use of the common base are given in the general description.

### Data structure

```st
TYPE AIVAR :
STRUCT
    STA : VAR_STA;
    V : REAL;
    LORAW : INT := 4000;
    HIRAW : INT := 20000;
    LOENG : REAL := 0.0;
    HIENG : REAL := 100.0;
    T_FLTSP : REAL;
    T_PREV : UDINT;
END_STRUCT
END_TYPE
```

### Handler AIFN

```st
FUNCTION AIFN : BOOL
VAR_INPUT
    ID : UDINT := 0;
    CHBAD : BOOL;
    AI : INT;
END_VAR
VAR_IN_OUT
    VARCFG : AIVAR;
    VARHMI : VARHMI;
END_VAR
VAR
    VALPRC : REAL;
    VNOFLT : REAL;
    dT1 : UDINT;
    bSetFromHMI : BOOL;
END_VAR

// Початкове налаштування часової пам’яті.
IF SYS.PLCCFG.STA.SCN1 THEN
    VARCFG.T_PREV := SYS.PLCCFG.TQMS;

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
        VARHMI.V := VARCFG.LOENG;
        bSetFromHMI := TRUE;
    END_IF
    IF VARHMI.STA.12 THEN
        VARHMI.V := VARCFG.HIENG;
        bSetFromHMI := TRUE;
    END_IF
END_IF

IF VARCFG.STA.FRC THEN
    IF bSetFromHMI THEN
        VARCFG.V := VARHMI.V;
    END_IF
ELSIF NOT VARCFG.STA.SML THEN
    VNOFLT := SCALEIN (INT_TO_REAL(AI), INT_TO_REAL(VARCFG.LORAW), INT_TO_REAL(VARCFG.HIRAW), VARCFG.LOENG, VARCFG.HIENG);
    VARCFG.V := A_FLTR (VNOFLT, dT1, VARCFG.T_FLTSP ,VARCFG.V);
END_IF
VARHMI.V := VARCFG.V;

VALPRC := (VARCFG.V-VARCFG.LOENG)*100.0/(VARCFG.HIENG - VARCFG.LOENG);
VARCFG.STA.V := VALPRC > 5.0;
VARCFG.STA.SET := bSetFromHMI;
// Поточна якість надходить від адаптера I/O.
VARCFG.STA.ALBAD := CHBAD;
VARCFG.STA.SML := FALSE;

// Запам’ятовування несправності та оброблення квітування.
IF (VARCFG.STA.ENBL AND VARCFG.STA.ALBAD AND SYS.PLCCFG.TQ>=10) THEN
    VARCFG.STA.ALBADL := TRUE;
ELSIF NOT VARCFG.STA.ENBL OR VARCFG.STA.CMDACK THEN
    VARCFG.STA.ALBADL := FALSE;
END_IF
VARCFG.STA.CMDACK := FALSE;

VARHMI.STA := VARSTA_TO_HMI(VARCFG.STA);
END_FUNCTION
```
