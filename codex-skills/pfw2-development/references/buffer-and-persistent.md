# Buffers and Persistent Parameters

For field categories and the distinction between internal `CFG`, HMI contracts and configuration, read [object-data-and-exchange.md](object-data-and-exchange.md).

PFw2 buffer exchange is data transport. The buffer is not owned by a client and does not hold session state.

Use request identifiers and hashes to protect consistency. Data is accepted only after checking request identity, hash, consistency, and commit conditions.

In the verified example, `EQ_BUF` is the type and `EQBUF` is the handler parameter. Read clients validate expected `ID`, `REQID = RESPID`, and the hash before accepting a local copy. A marker different from the last accepted one detects a changed version, not guaranteed chronological freshness across restart/wrap. Integrity checks do not replace parameter range/application validation. Shared transport does not itself arbitrate concurrent writers.

`F_EQBUF_HASH` in this example covers `ID`, `REQID`, `CMD`, both `PRM` slots, and all 32 `R_PRM` slots; REAL values are converted via `REAL_TO_DINT(value * 1000.0)`. Clients must match this algorithm rather than hash raw REAL bytes or omit `CMD`. These details are not a platform-independent requirement.

## EQBUF Pattern

For exact EQ_BUF, F_EQBUF_HASH and F_HASH_ADD_DWORD semantics, read [lvl2-common-elements.md](lvl2-common-elements.md). CMD is included in the hash: clearing CMD during write acknowledgement may invalidate the old HASH. Do not apply READ-snapshot acceptance blindly to that acknowledgement; read back applied values or use an explicit response contract. Validate every REAL slot for the hash conversion before hashing. The minimal patterns below show source mapping and do not themselves add parameter-domain checks, concurrency arbitration or an error-response protocol.

A typical parameter read fills `EQBUF` from `EQCFG`, calculates `HASH`, and then updates `RESPID`:

```st
IF REQBUF_READ THEN
    EQBUF.ID := ID;
    EQBUF.REQID := EQBUF.REQID + 1;
    IF EQBUF.REQID >= 16#7FFF_FFFF THEN
        EQBUF.REQID := 1;
    END_IF
    EQBUF.CMD := 0;
    EQBUF.PRM[0] := EQCFG.PRM;
    EQBUF.HASH := F_EQBUF_HASH(EQBUF);
    EQBUF.RESPID := EQBUF.REQID;
END_IF
```

A write from buffer should be symmetric with read fields:

```st
REQBUF_WRITE :=
    cmdWriteFromBuf
    AND EQBUF.ID = ID
    AND EQBUF.REQID <> EQBUF.RESPID
    AND EQBUF.HASH = F_EQBUF_HASH(EQBUF);

IF REQBUF_WRITE THEN
    EQCFG.PRM := EQBUF.PRM[0];
    EQBUF.CMD := 0;
    EQBUF.RESPID := EQBUF.REQID;
END_IF
```

If read publishes REAL parameters through `R_PRM`, write must read the same indexes back. Example:

```st
EQBUF.PRM[0] := EQCFG.PRM;
EQBUF.R_PRM[0] := EQCFG.ECUR_NOM;
EQBUF.R_PRM[1] := EQCFG.ECUR_HISP;
EQBUF.R_PRM[2] := EQCFG.ECUR_HIHISP;
```

and:

```st
EQCFG.PRM := EQBUF.PRM[0];
EQCFG.ECUR_NOM := EQBUF.R_PRM[0];
EQCFG.ECUR_HISP := EQBUF.R_PRM[1];
EQCFG.ECUR_HIHISP := EQBUF.R_PRM[2];
```

Do not count a `*_CFG` field as persistent/config-buffer data just because it exists in the structure. Count fields that are actually exchanged or intentionally designed for exchange through `PRM[]` / `R_PRM[]`.

## Persistent Storage Counting

When estimating persistent arrays, inspect actual ST assignments:

- `EQBUF.PRM[n] := EQCFG...` and `EQCFG... := EQBUF.PRM[n]` count as DWORD-like slots.
- `EQBUF.R_PRM[n] := EQCFG...` and `EQCFG... := EQBUF.R_PRM[n]` count as REAL slots.

Keep runtime, statistics, and implementation memory out of persistent-configuration counts: examples include `ID`, `C`, `CULTURE_ID`, `MTHR`, `STRSCNT`, current values such as `ECUR`, `SPD`, `POS`, `WT`, `FT`, previous values, and private timers.
