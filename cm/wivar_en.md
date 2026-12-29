[CM LVL1](lvl1_en.md) > WIVAR

# WIVAR is an input word variable

[English](wivar_en.md) | [Українська](wivar_uk.md)

## Purpose and use

`WIVAR` transmits to LVL2 an input 16-bit word: for example, a network drive status word or a device code. It stores the value as `WORD` and adds a quality attribute. The meaning of the bits and codes is interpreted by the equipment or the agreed device profile adapter, not by the universal word handler.

The variable is CM LVL1. The status word does not become a separate technological object HMI. [General description of LVL1](lvl1_en.md) explains the interaction with the LVL2 and the service view.

## Data and interface

Table 1. Data and interface

| field | type | Purpose |
| --- | --- | --- |
| `V` | `WORD` | Input bits or code |
| `STA` | `VAR_STA` | Signs and service status |

`WIFN` accepts `ID : UDINT`, `CHBAD : BOOL`, `WI : WORD`, and through `IN_OUT`, `VARCFG : WIVAR`, `VARHMI : VARHMI`.

## Signal processing

Under the agreed contract, `WIVAR` supports the same service commands as `WQVAR`. While `STA.FRC` is active, `SET` converts a finite, DINT-representable `VARHMI.V` to `DINT`, clamps it to 0…65535 and stores it as `WORD`. `MIN` selects `16#0000` and `MAX` selects `16#FFFF`. Apply `SET`, `MIN` and `MAX` in that order. The last active command wins.

`STA.SET` reports whether any of the three commands was accepted during this call. With forcing active and no new command, retain the forced word regardless of `WI` or the simulated value.

With `STA.FRC = FALSE` and `STA.SML = TRUE`, `WIFN` preserves all 16 bits supplied by the model in `VARCFG.V` and skips sampling `WI`. Otherwise normal sampling uses `V := WI` without scaling, filtering or byte reordering. In all modes `STA.V` indicates `V <> 0`.

**Quality during simulation.** With `STA.SML = TRUE`, preserve the model's `STA.ALBAD` by skipping the assignment from `CHBAD`. Clear `STA.SML` after processing. On the next call without simulation, sample channel quality again. Forcing alone does not override quality. The earlier ST example below copies quality unconditionally and requires adaptation.

**Implementation difference.** The example below always executes `V := WI` and clears `SML` and `SET`. It still needs both value forcing and simulation hold.

## Quality and service display

`VARHMI.V` is formed as an unsigned numerical value of the word, 0…65535; in `REAL`, this range is given accurately. `STA` contains a shared packaged representation; `VPRC` is not updated. A non-zero word doesn't automatically mean "the device is working": it's just a rule of compact `STA.V`.

For example, `16#0005` can mean two bits are set. What states they represent is defined by the device profile. Lack of communication should be conveyed through quality; the numeric value 0 is not a sufficient indication of failure by itself.

See the [LVL1 tests](../tests/lvl1_en.md) for sampling, forcing and quality checks.

## An example of implementation

Below is the data structure and full text of the `WIFN` handler in the ST language. Common types and auxiliary functions (`VAR_STA`, `VARHMI`, `VARSTA_TO_HMI`) are listed in [to the general description of LVL1](lvl1_en.md#common-elements-of-implementation-examples). In an environment with separate editors for declarations and function bodies, the corresponding parts of the text are entered separately.

The composition of the structure corresponds to the current description of PFw. The code reproduces the algorithm described above and its limitations; differences and conditions of use of the common base are given in the general description.

### Data structure

```st
TYPE WIVAR :
STRUCT
    STA : VAR_STA;
    V : WORD;
END_STRUCT
END_TYPE
```

### Handler WIFN

```st
FUNCTION WIFN : BOOL
VAR_INPUT
    ID : UDINT := 0;
    CHBAD : BOOL;
    WI : WORD;
END_VAR
VAR_IN_OUT
    VARCFG : WIVAR;
    VARHMI : VARHMI;
END_VAR

VARCFG.V := WI;
VARHMI.V := UINT_TO_REAL(WORD_TO_UINT(VARCFG.V));

VARCFG.STA.V := VARCFG.V <> 0;
VARCFG.STA.SET := FALSE;
// Поточна якість надходить від адаптера I/O.
VARCFG.STA.ALBAD := CHBAD;
VARCFG.STA.SML := FALSE;

// Запам’ятовування несправності та оброблення квітування.
IF (VARCFG.STA.ENBL AND VARCFG.STA.ALBAD AND SYS.PLCCFG.TQ >= 10) THEN
    VARCFG.STA.ALBADL := TRUE;
ELSIF NOT VARCFG.STA.ENBL OR VARCFG.STA.CMDACK THEN
    VARCFG.STA.ALBADL := FALSE;
END_IF

VARCFG.STA.CMDACK := FALSE;

VARHMI.STA := VARSTA_TO_HMI(VARCFG.STA);

WIFN := TRUE;
END_FUNCTION
```
