[CM LVL2](lvl2_en.md) > [Parametric buffer](../general/bufer_EN.md) > F_EQBUF_HASH

# F_EQBUF_HASH is the checksum of the parametric buffer

[English](f_eqbuf_hash_en.md) | [Українська](f_eqbuf_hash_uk.md)




## Purpose

The function calculates the checksum of the agreed set of fields EQ_BUF. PLC and the client can compare the received value with HASH to verify the consistency of the passed set. Validation is not authentication, protection against tampering, or a guarantee that there are no collisions.

## Interface

The single argument `BUF : EQ_BUF` has direction INPUT; the result is `UDINT`. The function does not change the buffer, does not set RESPID, and does not decide whether parameters are valid. Buffer snapshot and acceptance rules provide [exchange contract](../general/bufer_EN.md).

## Data covered and order

1. The initial value of h is `16#811C9DC5`.
2. ID and REQID are added through F_HASH_ADD_DWORD.
3. Added CMD by operation XOR followed by multiplication.
4. PRM[0] and PRM[1] are added through F_HASH_ADD_DWORD.
5. For each R_PRM[0…31], `REAL_TO_DINT(value * 1000.0)` is performed, then XOR and multiplication.

The multiplier is `16#01000193`. The helper function adds DWORD by two 16-bit halves, first the low, then the high. This is not a REAL raw byte hash, nor is it an arbitrary standard implementation of hashing with similar constants.

HASH and RESPID are **not included** in the calculation. CMD is included, so changing the command after the calculation changes the expected result. All array slots participate, including those not used by a specific equipment type; their content must be consistent in the transmitted snapshot.

## Numerical compatibility

The calculation requires the same 32-bit arithmetic modulo 2³² and the same treatment of DINT/UDINT transformations. The external client must also reproduce the precision REAL, multiply by 1000 and rule REAL_TO_DINT of the target platform. You cannot simply replace it by cutting off the fractional part.

Quantization does not distinguish between all possible values ​​of REAL: different numbers can give the same DINT, and therefore the same checksum, other fields being constant. This mechanism does not guarantee the detection of any change in the lower digits of the number.

Before conversion, the value must be finite and suitable for DINT after scaling; range and non-numeric values ​​require separate validation. The function itself does not check them. The units of the parameter do not change due to the checksum multiplier.

## An example of implementation

First it is created [EQ_BUF](../general/bufer_EN.md), then the auxiliary function and the main one. The given code reproduces the proven algorithm; its numerical compatibility is checked for the selected platform.

```st
FUNCTION F_HASH_ADD_DWORD : UDINT
VAR_INPUT
    h : UDINT;
    v : DWORD;
END_VAR
VAR
    r1 : UDINT;
END_VAR

r1 := (h XOR DWORD_TO_UDINT(v AND 16#0000FFFF)) * 16#01000193;
r1 := (r1 XOR DWORD_TO_UDINT(SHR(v, 16) AND 16#0000FFFF)) * 16#01000193;

F_HASH_ADD_DWORD := r1;
END_FUNCTION
```

```st
FUNCTION F_EQBUF_HASH : UDINT
VAR_INPUT
    BUF : EQ_BUF;
END_VAR
VAR
    h : UDINT;
    i : INT;
    x : DINT;
END_VAR

h := 16#811C9DC5;
h := F_HASH_ADD_DWORD(h, UDINT_TO_DWORD(BUF.ID));
h := F_HASH_ADD_DWORD(h, UDINT_TO_DWORD(BUF.REQID));
h := (h XOR UINT_TO_UDINT(BUF.CMD)) * 16#01000193;
h := F_HASH_ADD_DWORD(h, BUF.PRM[0]);
h := F_HASH_ADD_DWORD(h, BUF.PRM[1]);

FOR i := 0 TO 31 DO
    x := REAL_TO_DINT(BUF.R_PRM[i] * 1000.0);
    h := (h XOR DINT_TO_UDINT(x)) * 16#01000193;
END_FOR

F_EQBUF_HASH := h;
END_FUNCTION
```

## Usage

```st
LocalBuf.HASH := F_EQBUF_HASH(BUF := LocalBuf);
validSnapshot := LocalBuf.HASH = F_EQBUF_HASH(BUF := LocalBuf);
```

LocalBuf is a single snapshot of type EQ_BUF. Reading a shared buffer in chunks while someone else writes is not made atomic by a single function call. Acceptance also requires the expected ID, tokens, and conditions of the appropriate direction of exchange.

## Verification

[Checksum check plan](../tests/lvl2_common_en.md#checksum). Execution of ST on PLC during documentation is not certified.
