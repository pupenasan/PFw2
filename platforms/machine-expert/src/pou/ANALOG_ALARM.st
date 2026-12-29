(* PFw2 Machine Expert: ANALOG_ALARM
   Generated reading view of src/pou/ANALOG_ALARM.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

FUNCTION ANALOG_ALARM : bool
VAR_INPUT
	ENBL: BOOL; // включити перевірку тривоги
	HISP: REAL; 
	HIHISP: REAL; 
	LOSP: REAL;
	LOLOSP: REAL;
	HYS: REAL; 
	PRM: WORD;
	TSP_MS: UDINT;
END_VAR
VAR_IN_OUT
	AIVAR : AIVAR;
	ALM: ANALM;
END_VAR
VAR
	dT1: UDINT;
    bValid      : BOOL;
    useLOLO     : BOOL;
    useLO       : BOOL;
    useHI       : BOOL;
    useHIHI     : BOOL;
	newStep   : UINT;
	confirmed : BOOL;
END_VAR

(* Implementation *)
// PRM.0 = LOLO enabled
// PRM.1 = LO enabled
// PRM.2 = HI enabled
// PRM.3 = HIHI enabled

ANALOG_ALARM := FALSE;

ALM.LOLO := FALSE;
ALM.LO := FALSE;
ALM.HI := FALSE;
ALM.HIHI := FALSE;


useLOLO := PRM.0;
useLO   := PRM.1;
useHI   := PRM.2;
useHIHI := PRM.3;

bValid := ENBL AND AIVAR.STA.ENBL AND NOT AIVAR.STA.DISAL AND NOT AIVAR.STA.ALBAD;

IF NOT bValid THEN
    ALM.STEP1 := 0;
    ALM.T_STEP1 := 0;
    ALM.T_PREV := SYS.PLCCFG.TQMS;
    RETURN;
END_IF;

newStep := ALM.STEP1;

// Вихід з поточного стану з гістерезисом.
CASE ALM.STEP1 OF
    1: // LOLO
        IF (NOT useLOLO) OR (AIVAR.V > LOLOSP + HYS) THEN
            newStep := 0;
        END_IF;

    2: // LO
        IF (NOT useLO) OR (AIVAR.V > LOSP + HYS) THEN
            newStep := 0;
        END_IF;

    3: // HI
        IF (NOT useHI) OR (AIVAR.V < HISP - HYS) THEN
            newStep := 0;
        END_IF;

    4: // HIHI
        IF (NOT useHIHI) OR (AIVAR.V < HIHISP - HYS) THEN
            newStep := 0;
        END_IF;

ELSE
    newStep := 0;
END_CASE;

// Переоцінка поточного значення.
// Critical має пріоритет, тому можливий прямий перехід 0 -> LOLO / HIHI.
IF useHIHI AND (AIVAR.V >= HIHISP) THEN
    newStep := 4;
ELSIF useLOLO AND (AIVAR.V <= LOLOSP) THEN
    newStep := 1;
ELSIF useHI AND (AIVAR.V >= HISP) THEN
    newStep := 3;
ELSIF useLO AND (AIVAR.V <= LOSP) THEN
    newStep := 2;
ELSIF newStep = 0 THEN
    newStep := 0;
END_IF;

// T_STEP1 - час перебування в поточному STEP1, включно з STEP1 = 0.
IF newStep <> ALM.STEP1 THEN
    ALM.STEP1 := newStep;
    ALM.T_STEP1 := 0;
ELSE
    dT1 := SYS.PLCCFG.TQMS - ALM.T_PREV;
    ALM.T_STEP1 := ALM.T_STEP1 + dT1;

    IF ALM.T_STEP1 > 16#7FFF_FFFF THEN
        ALM.T_STEP1 := 16#7FFF_FFFF;
    END_IF;
END_IF;

ALM.T_PREV := SYS.PLCCFG.TQMS;

confirmed := (ALM.STEP1 <> 0) AND (ALM.T_STEP1 >= TSP_MS);

ALM.LOLO := confirmed AND (ALM.STEP1 = 1);
ALM.LO   := confirmed AND (ALM.STEP1 = 2);
ALM.HI   := confirmed AND (ALM.STEP1 = 3);
ALM.HIHI := confirmed AND (ALM.STEP1 = 4);


ANALOG_ALARM := ALM.LOLO OR ALM.LO OR ALM.HI OR ALM.HIHI;
END_FUNCTION
