(* PHASE: 0 = BEGIN, 1 = END. Publish must execute last. *)
IF REPORT.REVISION >= 16#FFFF_FFFE THEN
    REPORT.REVISION := 0;
END_IF;
REPORT.REVISION := REPORT.REVISION + 1;

ExpectedPhase := NextPhase;
SequenceFault := (PHASE > 1) OR (PHASE <> ExpectedPhase);
PhaseOK := NOT SequenceFault;
IF PHASE = 0 THEN
    NextPhase := 1;
ELSE
    NextPhase := 0;
END_IF;
IF SequenceFault THEN
    IF REPORT.SEQUENCE_ERRORS = 16#FFFF_FFFF THEN
        REPORT.SEQUENCE_ERRORS := 0;
    ELSE
        REPORT.SEQUENCE_ERRORS := REPORT.SEQUENCE_ERRORS + 1;
    END_IF;
    IF REPORT.STATE = 1 THEN
        REPORT.STATE := 3;
        REPORT.ERROR_ID := 20;
        REPORT.EXPECTED := ExpectedPhase;
        REPORT.ACTUAL := PHASE;
    END_IF;
END_IF;

(* Requests are accepted/rejected only at BEGIN. CMD=1: start test 1. *)
IF (PHASE = 0) AND (CTRL.REQ_ID <> REPORT.ACK_ID) THEN
    REPORT.ACK_ID := CTRL.REQ_ID;
    REPORT.REQ_ERROR := 0;
    IF REPORT.STATE = 1 THEN
        REPORT.REQ_ERROR := 1; (* Already running; request rejected. *)
    ELSIF CTRL.CMD <> 1 THEN
        REPORT.REQ_ERROR := 2;
    ELSIF NOT ENABLE OR NOT PhaseOK THEN
        REPORT.REQ_ERROR := 3;
    ELSIF (CTRL.TEST_CODE = 0) OR (CTRL.TEST_CODE = 16#0001)
        OR (CTRL.TEST_CODE = 16#7007) THEN
        REPORT.REQ_ERROR := 4; (* No neutral code configured. *)
    ELSE
        Code := CTRL.TEST_CODE;
        REPORT.RUN_ID := CTRL.REQ_ID;
        REPORT.TEST_ID := 1;
        REPORT.STATE := 1;
        REPORT.STEP1 := 1;
        REPORT.ERROR_ID := 0;
        REPORT.EXPECTED := 0;
        REPORT.ACTUAL := 0;
        REPORT.CHECKS := 0;
    END_IF;
END_IF;
IF (REPORT.STATE = 1) AND NOT ENABLE THEN
    REPORT.STATE := 3;
    REPORT.ERROR_ID := 21; (* Disabled during test; no rollback writes. *)
END_IF;
