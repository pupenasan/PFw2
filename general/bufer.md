Тоді для READ я б робив так:

```iecst
TYPE EQ_BUF :
STRUCT
    ID     : UDINT;
    REQID  : UDINT;   // номер версії відповіді від PLC
    CMD    : UINT;
    PRM    : ARRAY [0..1] OF DWORD;
    R_PRM  : ARRAY [0..31] OF REAL;
    HASH   : UDINT;
    RESPID : UDINT;   // дубль REQID, пишеться останнім
END_STRUCT
END_TYPE
```

PLC при READ:

```text
REQID := REQID + 1
BUF.ID := Equipment.ID
BUF.REQID := REQID
BUF.CMD := 0
BUF.PRM := CFG.PRM
BUF.R_PRM := CFG.R_PRM
BUF.HASH := Hash(ID, REQID, PRM, R_PRM)
BUF.RESPID := REQID
```

SCADA після читання буфера приймає його в LOCAL тільки якщо:

```text
BUF.ID = Equipment.ID
BUF.REQID = BUF.RESPID
BUF.REQID <> LOCAL.REQID
Hash(BUF.ID, BUF.REQID, BUF.PRM, BUF.R_PRM) = BUF.HASH
```

Тобто:

```text
REQID = версія відповіді
RESPID = підтвердження, що відповідь дописана
LOCAL.REQID = остання валідна версія
```

Це компактно і вирішує саме читання.
