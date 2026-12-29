(* Test 1: command transport. No equipment command handler is tested. *)
IF ENABLE AND PhaseOK AND (REPORT.STATE = 1) AND (REPORT.TEST_ID = 1) THEN
    CASE REPORT.STEP1 OF
    1:
        IF PHASE = 0 THEN
            IF HMI.CMD <> 0 THEN
                REPORT.STATE := 3;
                REPORT.ERROR_ID := 10;
                REPORT.ACTUAL := HMI.CMD;
            ELSIF PLC.CMDHMI <> 0 THEN
                REPORT.STATE := 3;
                REPORT.ERROR_ID := 11;
                REPORT.ACTUAL := PLC.CMDHMI;
            ELSE
                HMI.CMD := Code;
                REPORT.STEP1 := 2;
            END_IF;
        END_IF;
    2:
        IF PHASE = 1 THEN
            IF HMI.CMD <> 0 THEN
                REPORT.STATE := 3;
                REPORT.ERROR_ID := 12;
                REPORT.ACTUAL := HMI.CMD;
            ELSIF PLC.CMDHMI <> Code THEN
                REPORT.STATE := 3;
                REPORT.ERROR_ID := 13;
                REPORT.EXPECTED := Code;
                REPORT.ACTUAL := PLC.CMDHMI;
            ELSE
                REPORT.CHECKS := REPORT.CHECKS + 2;
                REPORT.STEP1 := 3;
            END_IF;
        END_IF;
    3:
        IF PHASE = 0 THEN
            IF HMI.CMD <> 0 THEN
                REPORT.STATE := 3;
                REPORT.ERROR_ID := 14;
                REPORT.ACTUAL := HMI.CMD;
            ELSIF PLC.CMDHMI <> Code THEN
                REPORT.STATE := 3;
                REPORT.ERROR_ID := 15;
                REPORT.EXPECTED := Code;
                REPORT.ACTUAL := PLC.CMDHMI;
            ELSE
                REPORT.CHECKS := REPORT.CHECKS + 2;
                REPORT.STEP1 := 4;
            END_IF;
        END_IF;
    4:
        IF PHASE = 1 THEN
            IF HMI.CMD <> 0 THEN
                REPORT.STATE := 3;
                REPORT.ERROR_ID := 16;
                REPORT.ACTUAL := HMI.CMD;
            ELSIF PLC.CMDHMI <> 0 THEN
                REPORT.STATE := 3;
                REPORT.ERROR_ID := 17;
                REPORT.ACTUAL := PLC.CMDHMI;
            ELSE
                REPORT.CHECKS := REPORT.CHECKS + 2;
                REPORT.STATE := 2;
                REPORT.STEP1 := 5;
            END_IF;
        END_IF;
    END_CASE;
END_IF;
