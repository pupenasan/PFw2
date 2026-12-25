(* Illustrative PFw2 ST types. Import existing MACHCORE separately. *)
TYPE EX_SIG_BOOL :
STRUCT
    V : BOOL;
    Q : BOOL; (* TRUE = current value valid *)
END_STRUCT
END_TYPE

TYPE EX_MODE_INPUT :
STRUCT
    RMT : BOOL; (* normalized, valid remote authority *)
    BLOCK : BOOL; (* external blocking condition *)
    ACK : BOOL; (* alternative broadcast acknowledgement *)
END_STRUCT
END_TYPE

TYPE EX_VLVD_INPUT :
STRUCT
    MODE : EX_MODE_INPUT;
    SOPN : EX_SIG_BOOL;
    SCLS : EX_SIG_BOOL;
    AUTO_OPEN : BOOL;
    AUTO_CLOSE : BOOL;
END_STRUCT
END_TYPE

TYPE EX_VLVD_DATA :
STRUCT
    C : MACHCORE;
    USE_SOPN : BOOL := TRUE;
    USE_SCLS : BOOL := TRUE;
    TWO_OUTPUTS : BOOL := TRUE;
    HOLD_AT_END : BOOL;
    (* Single output: TRUE holds physical open direction; FALSE returns. *)
    BLOCK_OPEN : BOOL;
    OPEN_MS : UDINT := 10000;
    CLOSE_MS : UDINT := 10000;
    REVERSE_MS : UDINT := 250;
    TARGET : UINT; (* 0 = no remote motion, 1 = open, 2 = close *)
    DIRECTION : UINT;
    LAST_DIRECTION : UINT;
    REVERSE_ELAPSED : UDINT;
    OPEN_ELAPSED : UDINT;
    CLOSE_ELAPSED : UDINT;
    COPN : BOOL;
    CCLS : BOOL;
    VALID : BOOL;
    CONFLICT : BOOL;
    ACK_TO_IO : BOOL;
    PREV_REMOTE : BOOL;
    PREV_MAN : BOOL;
END_STRUCT
END_TYPE

TYPE EX_VLVA_INPUT :
STRUCT
    MODE : EX_MODE_INPUT;
    POS : REAL;
    POS_Q : BOOL;
    AUTO_SP : REAL;
    AUTO_SP_Q : BOOL;
    MAN_SP : REAL;
    MAN_SP_Q : BOOL;
END_STRUCT
END_TYPE

TYPE EX_VLVA_DATA :
STRUCT
    C : MACHCORE;
    USE_POS : BOOL := TRUE;
    SP_MIN : REAL := 0.0;
    SP_MAX : REAL := 100.0;
    D_IN : REAL := 1.0;
    D_OUT : REAL := 2.0;
    CHANGE_BAND : REAL := 0.5;
    HOLD_ON_BLOCK : BOOL;
    FAULT_SP : REAL := 0.0;
    SP : REAL;
    CPOS : REAL;
    COUNT_BASE : REAL;
    SIGNIFICANT_CHANGES : UDINT;
    REJECTED : BOOL;
    CONFIG_OK : BOOL;
    VALID : BOOL;
    ACK_TO_IO : BOOL;
END_STRUCT
END_TYPE
