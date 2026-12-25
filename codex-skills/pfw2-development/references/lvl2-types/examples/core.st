(* Example dependency: current documented common types, without obsolete PRM.
   Reuse the project definitions instead when they match; do not import duplicates. *)
TYPE EQ_STA :
STRUCT
    P0 : BOOL;
    RMT : BOOL;
    MAN : BOOL;
    OPNING : BOOL;
    CLSING : BOOL;
    STRTING : BOOL;
    STPING : BOOL;
    OPND : BOOL;
    OPND30 : BOOL;
    OPND70 : BOOL;
    CLSD : BOOL;
    STRTD : BOOL;
    STPD : BOOL;
    SMLON : BOOL;
    RDY : BOOL;
    ISDBG : BOOL;
    ISBLCKM : BOOL;
    BLCK : BOOL;
    FRC : BOOL;
    QYS : BOOL;
    RMTREADY : BOOL;
    DSBL : BOOL;
    PRODIN : BOOL;
    PRODOUT : BOOL;
    INROUTE : BOOL;
    PRESTART : BOOL;
    RVRSREQ : BOOL;
    MVNGTO : BOOL;
    LSH : BOOL;
    LSM : BOOL;
    LSL : BOOL;
    NEEDTOCLEAN : BOOL;
    CLEANING : BOOL;
    ISCLEAN : BOOL;
    STA33 : BOOL;
    STA34 : BOOL;
    STA35 : BOOL;
    STA36 : BOOL;
END_STRUCT
END_TYPE

TYPE EQ_CMD :
STRUCT
    START : BOOL := FALSE;
    STRTRVRS : BOOL := FALSE;
    STOP : BOOL := FALSE;
    OPEN : BOOL := FALSE;
    OPEN30 : BOOL := FALSE;
    OPEN70 : BOOL := FALSE;
    CLOSE : BOOL := FALSE;
    MOVETO : BOOL := FALSE;
    TOMAN : BOOL := FALSE;
    TOAUTO : BOOL := FALSE;
    SIRENON : BOOL := FALSE;
    SIRENOFF : BOOL := FALSE;
    FLWBLCK : BOOL := FALSE;
    ACK : BOOL := FALSE;
    TTLRST : BOOL := FALSE;
END_STRUCT
END_TYPE

TYPE EQ_ALM :
STRUCT
    AL1 : BOOL;
    AL2 : BOOL;
    AL3 : BOOL;
    NOPN : BOOL;
    NCLS : BOOL;
    NSTRT : BOOL;
    NSTP : BOOL;
    SPD : BOOL;
    LSAH : BOOL;
    LSAL : BOOL;
    LSA4 : BOOL;
    ZSAH : BOOL;
    ZSAL : BOOL;
    CURH : BOOL;
    CURHH : BOOL;
    SNSR : BOOL;
    LSH : BOOL;
    USTP : BOOL;
    PSA : BOOL;
    BPS : BOOL;
    FLWBLCK : BOOL;
    PSAH : BOOL;
    PSAL : BOOL;
    HAL : BOOL;
    NATSRT : BOOL;
    NATSTP : BOOL;
    UATS : BOOL;
END_STRUCT
END_TYPE

TYPE MACHCORE :
STRUCT
    STA : EQ_STA;
    ALM : EQ_ALM;
    CMD : EQ_CMD;
    STEP1 : UINT;
    T_STEP1 : UDINT;
    T_PREV : UDINT;
    TRANS : ARRAY [0..7, 0..7] OF BOOL;
END_STRUCT
END_TYPE
