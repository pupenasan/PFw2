# PFw2 parametric buffer

[English](bufer_EN.md) | [Українська](bufer.md)




The buffer transfers the selected parameters between the PLC and the client. The client stores the read data locally; the buffer is not held by it as a session property. Purpose and difference from HMI and internal data is explained in [the main thematic document](object_data_and_exchange_EN.md).

## An example of reading

`EQ_BUF` represents the buffer structure, and `EQBUF` below is the name of the handler argument:

```iecst
TYPE EQ_BUF :
STRUCT
    ID     : UDINT;
    REQID  : UDINT;   // маркер запиту або версії відповіді
    CMD    : UINT;
    PRM    : ARRAY [0..1] OF DWORD;
    R_PRM  : ARRAY [0..31] OF REAL;
    HASH   : UDINT;
    RESPID : UDINT;   // дубль REQID, пишеться останнім
END_STRUCT
END_TYPE
```

Array sizes are an example implementation. The correspondence of the slots to the equipment fields indicates a contract of its type. The buffer is not a complete copy of `CFG`.

Table 1. An example of reading

| field | Direction and content |
| --- | --- |
| `ID` | The addressee of the request or the owner of the published parameters |
| `REQID` | Request or data version marker; its difference from RESPID is used for the record not yet processed |
| `CMD` | Exchange command: in the given interface 16#0011 — record; the completed reading is published with CMD = 0 |
| `PRM`, `R_PRM` | Aligned bit/integer and real parameter slots |
| `HASH` | The result [F_EQBUF_HASH](../cm/f_eqbuf_hash_en.md) according to an agreed set of fields |
| `RESPID` | Completion marker; recorded after data transfer |

Slot values, units, ranges, and when the change is applied are published by the description of the equipment type. ID alone is not enough to interpret the parameters. Internal state, statistics, and the entire structure of CFG do not become buffer parameters automatically.

PLC with READ executes the following sequence (pseudocode):

```text
REQID := REQID + 1
if REQID >= 16#7FFF_FFFF, return it to 1
BUF.ID := Equipment.ID
BUF.REQID := REQID
BUF.CMD := 0
fill the agreed BUF.PRM and BUF.R_PRM slots from CFG fields
BUF.HASH := F_EQBUF_HASH(BUF)
BUF.RESPID := REQID
```

After reading the buffer, SCADA accepts it in LOCAL only if:

```text
BUF.ID = Equipment.ID
BUF.REQID = BUF.RESPID
BUF.REQID <> LOCAL.REQID
F_EQBUF_HASH(BUF) = BUF.HASH
```

That is:

```text
REQID = response version
RESPID = confirmation that response publication is complete
LOCAL.REQID = last valid version
```

The difference in markers reveals a different version; it does not guarantee chronological freshness after restarting or rotating the counter.

## Record

The client edits the local copy, transfers the prepared parameters to a buffer with the required `ID`, the command and the new `REQID`, which is different from `RESPID`, and generates the corresponding hash. In the verified handler, the acceptance conditions are as follows:

```text
cmdWriteFromBuf
AND EQBUF.ID = ID
AND EQBUF.REQID <> EQBUF.RESPID
AND EQBUF.HASH = F_EQBUF_HASH(EQBUF)
```

After transferring parameters, the handler clears `CMD` and writes `RESPID := REQID`. The parameter indices must correspond to the reading. Conditions of admissibility and application of values ​​are described in the algorithm of the corresponding equipment.

CMD is included in the checksum. Therefore, after clearing CMD in a completed record, the old HASH may no longer match the contents of the buffer. The criterion of acceptance of a completed READ snapshot should not be automatically applied to such confirmation. A separate read or an explicitly defined write-response contract is required to verify the settings actually applied. The present completion token itself does not report the detailed reason for the failure: the format of such diagnostic responses is not set here.

## Checksum and mechanism limits

In the verified `F_EQBUF_HASH`, the checksum covers `ID`, `REQID`, `CMD`, both slots `PRM` and 32 slots `R_PRM`. REAL values ​​are converted via `REAL_TO_DINT(value * 1000.0)`. The client must reproduce this algorithm; raw byte hash REAL or omission `CMD` will give a different result. This is a feature of the example implementation, not the universal PFw2 format.

Hash and tokens check the consistency of transport data within this algorithm. They do not replace parameter range checks and do not arbitrate multiple clients' simultaneous entries. Such access requires an agreed procedure at the level of integration.

The full texts of the checksum and its auxiliary function are given in [a separate document](../cm/f_eqbuf_hash_en.md). All R_PRM's need to ensure that the numeric conversion is valid before the checksum is calculated, not just check the range of the variable after.

## An example of implementation of the parameter handler

Below is a training handler for one parametric word `ObjectPrm`. It shows read-write symmetry, but does not set the universal LVL2 parameter set. In this example, all bits of the word are valid; the real type may require additional masks, ranges, and application conditions.

The `EQBUF` argument must contain a local snapshot or be served in a negotiated access order. The code does not implement customer arbitration. Unused slots are reset to zero before reading so that the response does not depend on the previous object. Checking the numeric domain before the hash is an obvious addition to the tutorial; it should not be considered already present in every project handler.

The result of this example, TRUE, means that a read was performed or a write was accepted; FALSE — that the operation was not performed. It does not generate a detailed error code.

```st
FUNCTION EXAMPLE_EQBUF_PARAMS : BOOL
VAR_INPUT
    ID : UDINT;
    ReadRequest : BOOL;
END_VAR
VAR_IN_OUT
    ObjectPrm : DWORD;
    EQBUF : EQ_BUF;
END_VAR
VAR
    i : INT;
    numericDomainOK : BOOL;
END_VAR

EXAMPLE_EQBUF_PARAMS := FALSE;

IF ReadRequest THEN
    EQBUF.ID := ID;
    IF EQBUF.REQID >= 16#7FFF_FFFE THEN
        EQBUF.REQID := 1;
    ELSE
        EQBUF.REQID := EQBUF.REQID + 1;
    END_IF
    EQBUF.CMD := 0;
    FOR i := 0 TO 1 DO
        EQBUF.PRM[i] := 0;
    END_FOR
    FOR i := 0 TO 31 DO
        EQBUF.R_PRM[i] := 0.0;
    END_FOR
    EQBUF.PRM[0] := ObjectPrm;
    EQBUF.HASH := F_EQBUF_HASH(BUF := EQBUF);
    EQBUF.RESPID := EQBUF.REQID;
    EXAMPLE_EQBUF_PARAMS := TRUE;
    RETURN;
END_IF

IF EQBUF.CMD <> 16#0011 OR EQBUF.ID <> ID
    OR EQBUF.REQID = EQBUF.RESPID THEN
    RETURN;
END_IF

numericDomainOK := TRUE;
FOR i := 0 TO 31 DO
    // Консервативний діапазон для перетворення value * 1000 у DINT.
    // Порівняння також мають відхиляти нескінченність і NaN на платформі.
    IF NOT ((EQBUF.R_PRM[i] >= -2147483.0)
        AND (EQBUF.R_PRM[i] <= 2147483.0)) THEN
        numericDomainOK := FALSE;
    END_IF
END_FOR
IF NOT numericDomainOK THEN
    RETURN;
END_IF

IF EQBUF.HASH <> F_EQBUF_HASH(BUF := EQBUF) THEN
    RETURN;
END_IF

ObjectPrm := EQBUF.PRM[0];
EQBUF.CMD := 0;
EQBUF.RESPID := EQBUF.REQID;
EXAMPLE_EQBUF_PARAMS := TRUE;
END_FUNCTION
```

Once written, the parameter does not become non-volatile automatically. Its preservation and restoration belong to a separate contract. The example is written ST and uses EQ_BUF and F_EQBUF_HASH; platform syntax, arithmetic, and numeric conversion checks are required during porting.

## Verification

[Plan clipboard checks](../tests/lvl2_common_en.md#parameter-exchange). The document contains a contract and an example, not a compilation or execution protocol on PLC.
