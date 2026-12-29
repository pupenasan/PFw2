[CM LVL1](lvl1_en.md) > WQVAR

# WQVAR is an output word variable

[English](wqvar_en.md) | [Українська](wqvar_uk.md)

## Purpose and use

The `WQVAR` transmits the 16-bit command word or code from the LVL2 to the I/O adapter. For example, equipment forms the control word for a network drive. The value of its bits belongs to the device profile; the universal handler does not mean start or crash reset commands for an arbitrary device.

Type is CM LVL1; the corresponding equipment LVL2 owns the source word. [Common rules](lvl1_en.md) describe ownership, quality, independent processing and service access.

## Data and interface

Table 1. Data and interface

| field | type | Purpose |
| --- | --- | --- |
| `V` | `WORD` | The starting word |
| `STA` | `VAR_STA` | Signs and service status |

`WQFN` takes `ID : UDINT`, `CHBAD : BOOL`, gets `VARCFG : WQVAR`, `VARHMI : VARHMI` through `IN_OUT` and forms `WQ : WORD`.

## Signal processing

Without forcing, `V` is used, formed by LVL2. If it is `ENBL = FALSE`, the value is reset to 0. After processing, `WQ := V` is executed.

With active forcing, the service installation converts `VARHMI.V` to `DINT`, limits the result to the range 0…65535, and writes `WORD`. MIN specifies 0, MAX specifies `16#FFFF`. For simultaneous commands, the order is: installation, MIN, MAX, so the last one is MAX. forcing takes precedence over branch `NOT ENBL`.

The post-conversion constraint does not guarantee the correctness of `REAL_TO_DINT` itself for an excessive, non-numeric, or otherwise invalid input value. The service interface must pass valid finite numbers; boundary transformations should be checked on the platform.

`STA.V` is formed as `V <> 0`, `SET` indicates the accepted set-value command, `ALBAD` is copied from `CHBAD` only when `SML = FALSE`, `SML` is reset. There is no separate output isolation branch in the simulation. The recorded malfunction is processed according to a common rule.

`WQFN` continues to return the computed command via `VAR_OUTPUT` during simulation. The project must provide any required physical isolation.

**Quality during simulation.** With `STA.SML = TRUE`, preserve the model's `STA.ALBAD` by skipping the assignment from `CHBAD`. Clear `STA.SML` after processing. On the next call without simulation, sample channel quality again. Forcing alone does not override quality. The earlier ST example below copies quality unconditionally and requires adaptation.

## Application and service display

`VARHMI.V` contains an unsigned number 0...65535, `STA` — packed characters; `VPRC` is not updated. MAX means set all bits, not a universal "start" command. For a real device, the admissibility of such a word should be evaluated by its profile and agreed service mode.

Zero is the actual value for the inactive output in this example. Whether it is safe for a particular device is determined by the integration. By itself, a typical word handler does not prove this.

For example, LVL2 forms the desired combination of bits in `CMD.V`, and `WQFN` passes the word to the adapter. Team confirmation comes separately [WIVAR](wivar_en.md) and evaluated equipment. Checks are given in [plan LVL1](../tests/lvl1_en.md).

## An example of implementation

Below is the data structure and full text of the `WQFN` handler in the ST language. Common types and auxiliary functions (`VAR_STA`, `VARHMI`, `VARSTA_TO_HMI`) are listed in [to the general description of LVL1](lvl1_en.md#common-elements-of-implementation-examples). In an environment with separate editors for declarations and function bodies, the corresponding parts of the text are entered separately.

The composition of the structure corresponds to the current description of PFw. The code reproduces the algorithm described above and its limitations; differences and conditions of use of the common base are given in the general description.

### Data structure

```st
TYPE WQVAR :
STRUCT
    STA : VAR_STA;
    V : WORD;
END_STRUCT
END_TYPE
```

### Handler WQFN

```st
FUNCTION WQFN : BOOL
VAR_INPUT
    ID : UDINT := 0;
    CHBAD : BOOL;
END_VAR
VAR_IN_OUT
    VARCFG : WQVAR;
    VARHMI : VARHMI;
END_VAR
VAR_OUTPUT
    WQ : WORD;
END_VAR
VAR
    dSetValue : DINT;
    bSetFromHMI : BOOL;
END_VAR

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
        dSetValue := REAL_TO_DINT(VARHMI.V);

        IF dSetValue < 0 THEN
            dSetValue := 0;
        ELSIF dSetValue > 65535 THEN
            dSetValue := 65535;
        END_IF

        VARCFG.V := UINT_TO_WORD(DINT_TO_UINT(dSetValue));
        bSetFromHMI := TRUE;
    END_IF

    IF VARHMI.STA.11 THEN
        VARCFG.V := 0;
        bSetFromHMI := TRUE;
    END_IF

    IF VARHMI.STA.12 THEN
        VARCFG.V := 16#FFFF;
        bSetFromHMI := TRUE;
    END_IF
ELSIF NOT VARCFG.STA.ENBL THEN
    VARCFG.V := 0;
END_IF

WQ := VARCFG.V;

VARCFG.STA.V := VARCFG.V <> 0;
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

VARHMI.V := UINT_TO_REAL(WORD_TO_UINT(VARCFG.V));
VARHMI.STA := VARSTA_TO_HMI(VARCFG.STA);

WQFN := TRUE;
END_FUNCTION
```
