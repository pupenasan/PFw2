[CM LVL2](lvl2_en.md) > VAR_TO_EQSTAIO

# VAR_TO_EQSTAIO — diagnosis of equipment signals

[English](var_to_eqstaio_en.md) | [Українська](var_to_eqstaio_uk.md)




## Purpose

The function converts the state of a single LVL1 signal into its compact hardware representation and contributes to the LVL2 common features. It helps to see which signal caused forcing, inactivity or service failure.

## Interface

Table 1. Interface

| The argument | Type, direction | Purpose |
| --- | --- | --- |
| `N` | `USINT`, INPUT | Signal number starting with 1 |
| `VARSTA` | `VAR_STA`, IN_OUT | Signal status; the given body only reads it |
| `EQHMISTA` | `DWORD`, IN_OUT | The selected word is IOSTA equipment |
| `EQCORE` | `MACHCORE`, IN_OUT | Core to which DSBL, FRC and AL3 are added |

The result of BOOL in the given body is not set. Significant results are changed word and kernel aggregates.

## The word format is IOSTA

The position within the group is defined as `b = (N − 1) MOD 8`.

Table 2. The word format is IOSTA

| position | Real signal | Dummy signal |
| --- | --- | --- |
| `b` | `VARSTA.V` | FALSE |
| `b + 8` | `VARSTA.FRC` | FALSE |
| `b + 16` | `VARSTA.ALBADL` | FALSE |
| `b + 24` | FALSE | TRUE |

For signals 1...8, the first word is selected, for 9...16 - the second. The function **does not select a word according to N**: it is passed as an argument. Therefore, a 9 signal erroneously transmitted in the first word will overwrite the position of the 1 signal. A null N has no specified content and should not be transmitted.

Diagnostic word capacity and command addressing are different: being able to show a 16 signal does not mean that it can be addressed by the 4 bit number in the current EQCMD_TO_VAR. Extension requires team format agreement.

## Aggregation

For a real signal, logical OR is performed: `DSBL` from `NOT ENBL`, `FRC` from FRC of the signal, `AL3` from ALBADL. The dummy signal only receives a special representation in the word and does not add these contributions.

DSBL means disabled participation of real variable LVL1 in equipment logic. Its value and quality should not generate dependent technological alarms; the signal itself continues basic LVL1 processing. This helper only collects signs: the given unconditional contribution of ALBADL does not prove the required selection for ENBL. Compliance with the rule is ensured by signal handlers and equipment and checked by integration tests.

Before fully traversing its signals, the equipment handler clears the aggregates, and after all calls it uses the current result. Clearing between signals will lose previous contributions. The other bits of EQHMISTA are not changed by this call, so the non-updating positions must be initialized according to the type contract.

```st
EQCFG.C.STA.DSBL := FALSE;
EQCFG.C.STA.FRC := FALSE;
EQCFG.C.ALM.AL3 := FALSE;
VAR_TO_EQSTAIO(N := 1, VARSTA := Ready.STA,
    EQHMISTA := EQHMI.IOSTA1, EQCORE := EQCFG.C);
VAR_TO_EQSTAIO(N := 9, VARSTA := Pressure.STA,
    EQHMISTA := EQHMI.IOSTA2, EQCORE := EQCFG.C);
```

The example assumes an equipment type with two words IOSTA. The general rules require that an inactive signal does not create an incompatible technological alarm. The given function itself **does not check ENBL when adding ALBADL**. Clearing the fault memory by the LVL1 handler and the order of calls may affect the transient result; the desired selection is not guaranteed by the helper name alone.

## An example of implementation

are used [VAR_STA](lvl1_en.md#common-elements-of-implementation-examples), [MACHCORE](machcore_en.md) and the following bit set operation.

```st
FUNCTION VAR_TO_EQSTAIO : BOOL
VAR_INPUT
    N : USINT;
END_VAR
VAR
    BitNo : USINT;
END_VAR
VAR_IN_OUT
    VARSTA : VAR_STA;
    EQHMISTA : DWORD;
    EQCORE : MACHCORE;
END_VAR

BitNo := (n - 1) MOD 8 ;
IF VARSTA.DUMMY THEN
    SetBitDWord (BitNo, FALSE, EQHMISTA);
    SetBitDWord (BitNo + 8, FALSE, EQHMISTA);
    SetBitDWord (BitNo + 16, FALSE, EQHMISTA);
    SetBitDWord (BitNo + 24, TRUE, EQHMISTA);
ELSE
    SetBitDWord (BitNo, VARSTA.V, EQHMISTA);
    SetBitDWord (BitNo + 8, VARSTA.FRC, EQHMISTA);
    SetBitDWord (BitNo + 16, VARSTA.ALBADL, EQHMISTA);
    SetBitDWord (BitNo + 24, FALSE, EQHMISTA);
    EQCORE.STA.DSBL := EQCORE.STA.DSBL OR NOT VARSTA.ENBL;
    EQCORE.STA.FRC := EQCORE.STA.FRC OR VARSTA.FRC;
     EQCORE.ALM.AL3:= EQCORE.ALM.AL3 OR VARSTA.ALBADL;
END_IF
END_FUNCTION
```

### SetBitDWord dependency

The operation changes exactly one bit of the transmitted DWORD and returns the resulting word. The valid bit number for this use is 0…31.

```st
FUNCTION SetBitDWord : DWORD
VAR_INPUT
    BitNo : USINT;
    V : BOOL;
END_VAR
VAR_IN_OUT
    DWValue : DWORD;
END_VAR

IF V THEN
    DWValue := DWValue OR SHL(DWORD#1, BitNo);
ELSE
    DWValue := DWValue AND NOT SHL(DWORD#1, BitNo);
END_IF
SetBitDWord := DWValue;
END_FUNCTION
```

## Verification

[I/O Representation and Aggregation Checks Plan](../tests/lvl2_common_en.md#signal-representation).
