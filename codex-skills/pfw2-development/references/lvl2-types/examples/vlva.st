FUNCTION EX_VLVA : BOOL
VAR_IN_OUT E : EX_VLVA_DATA; END_VAR
VAR_INPUT I : EX_VLVA_INPUT; DT_MS : UDINT; INIT : BOOL; END_VAR
VAR
    Requested : REAL;
    RequestQ : BOOL;
    Error : REAL;
    Next : UINT;
    Changed : BOOL;
    ApplyOutput : BOOL;
    TimerDT : UDINT;
END_VAR
E.CONFIG_OK := (E.SP_MIN >= 0.0) AND (E.SP_MAX <= 100.0) AND
    (E.SP_MIN <= E.SP_MAX) AND (E.D_IN >= 0.0) AND (E.D_OUT > E.D_IN) AND
    (E.CHANGE_BAND > 0.0) AND (E.FAULT_SP >= E.SP_MIN) AND (E.FAULT_SP <= E.SP_MAX);
IF INIT THEN
    E.C.STEP1 := 0;
    E.C.T_STEP1 := 0;
    E.C.STA.MAN := TRUE;
    (* A valid configuration is required before enabling the physical output. *)
    IF E.CONFIG_OK THEN E.CPOS := E.FAULT_SP; E.SP := E.FAULT_SP; END_IF;
    E.COUNT_BASE := E.SP;
    E.SIGNIFICANT_CHANGES := 0;
END_IF;
TimerDT := DT_MS;
IF INIT THEN TimerDT := 0; END_IF;
E.ACK_TO_IO := I.MODE.ACK OR E.C.CMD.ACK;
IF E.C.CMD.TOMAN THEN E.C.STA.MAN := TRUE;
ELSIF E.C.CMD.TOAUTO THEN E.C.STA.MAN := FALSE; END_IF;
E.C.STA.RMT := I.MODE.RMT;
IF E.C.STA.MAN THEN Requested := I.MAN_SP; RequestQ := I.MAN_SP_Q;
ELSE Requested := I.AUTO_SP; RequestQ := I.AUTO_SP_Q; END_IF;
(* RequestQ must include finite-number validation by the platform adapter. *)
E.REJECTED := NOT RequestQ;
E.VALID := E.USE_POS AND I.POS_Q;
E.C.ALM.AL3 := NOT E.CONFIG_OK OR E.REJECTED OR (E.USE_POS AND NOT I.POS_Q);
E.C.ALM.AL1 := FALSE; (* no technological alarm checks in this base example *)
E.C.ALM.AL2 := FALSE;
E.C.STA.BLCK := I.MODE.BLOCK OR E.C.ALM.AL3;
E.C.STA.RDY := E.CONFIG_OK AND NOT E.C.ALM.AL3;
E.C.STA.RMTREADY := I.MODE.RMT AND E.C.STA.RDY AND NOT I.MODE.BLOCK;
ApplyOutput := E.C.STA.RMTREADY;
IF ApplyOutput THEN
    IF Requested < E.SP_MIN THEN Requested := E.SP_MIN; END_IF;
    IF Requested > E.SP_MAX THEN Requested := E.SP_MAX; END_IF;
    E.SP := Requested;
    E.CPOS := Requested;
ELSIF E.CONFIG_OK AND I.MODE.RMT AND NOT E.HOLD_ON_BLOCK THEN
    E.CPOS := E.FAULT_SP;
END_IF;
(* Local mode always holds the remote output in this particular example. *)
IF NOT INIT AND ApplyOutput AND (ABS(E.SP - E.COUNT_BASE) > E.CHANGE_BAND) THEN
    E.SIGNIFICANT_CHANGES := EX_ADD(A := E.SIGNIFICANT_CHANGES, B := 1);
    E.COUNT_BASE := E.SP;
ELSIF INIT THEN E.COUNT_BASE := E.SP; END_IF;
(* Evaluate against actual issued CPOS, including a fault setpoint. *)
Next := E.C.STEP1;
IF NOT E.VALID OR NOT E.CONFIG_OK THEN
    Next := 0;
ELSE
    Error := ABS(I.POS - E.CPOS);
    IF E.C.STEP1 = 1 THEN
        IF Error > E.D_OUT THEN Next := 2; END_IF;
    ELSE
        IF Error <= E.D_IN THEN Next := 1; ELSE Next := 2; END_IF;
    END_IF;
END_IF;
Changed := EX_STATE(C := E.C, NEXT := Next, DT_MS := TimerDT);
(* 0 no valid estimate; 1 target reached; 2 awaiting position. *)
E.C.STA.MVNGTO := Next = 2;
(* No end switches are wired in this minimal implementation. *)
E.C.STA.OPND := FALSE;
E.C.STA.CLSD := FALSE;
E.C.CMD.TOMAN := FALSE;
E.C.CMD.TOAUTO := FALSE;
E.C.CMD.ACK := FALSE;
EX_VLVA := E.CONFIG_OK;
END_FUNCTION
