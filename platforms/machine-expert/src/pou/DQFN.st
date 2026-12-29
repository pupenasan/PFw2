(* PFw2 Machine Expert: DQFN
   Generated reading view of src/pou/DQFN.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

FUNCTION DQFN : BOOL
VAR_INPUT
	ID : UDINT :=0;
	CHBAD: BOOL;
END_VAR
VAR_IN_OUT
	VARCFG : DQVAR;
	VARHMI: VARHMI;
END_VAR;
VAR_OUTPUT
	DQ : BOOL;
END_VAR
VAR
	dT1 : UDINT ;
END_VAR

(* Implementation *)
(*ініціалізація змінної на першому циклі обробки*)
IF SYS.PLCCFG.STA.SCN1 THEN
    VARCFG.T_PREV := SYS.PLCCFG.TQMS; (*збереження часу виклику*)
    (*запис сирого значення з каналу для подальшої обробки*)
    VARCFG.T_STEP1 := 0; (*онулення часу кроку*)
	VARCFG.STA.ENBL := TRUE;
END_IF;
 //визначення часу між викликами функції по різниці між мілісікундним лічильником та часом який пройшов з попереднього виклику 
dT1 := SYS.PLCCFG.TQMS - VARCFG.T_PREV;

IF VARHMI.STA.13 THEN // - форсувати
	VARCFG.STA.FRC := TRUE;
END_IF
IF VARHMI.STA.14 THEN // - дефорсувати
	VARCFG.STA.FRC := FALSE;
END_IF
IF VARCFG.STA.FRC THEN
	IF VARHMI.STA.11 THEN //команда MIN при форсуванні
        VARCFG.STA.VPREV := FALSE;
    END_IF;
    IF VARHMI.STA.12 THEN // команда MAX при форсуванні
        VARCFG.STA.VPREV := TRUE;
    END_IF;
END_IF;

IF VARCFG.STA.FRC THEN
	IF VARCFG.STA.SET THEN // з LVL2
		IF VARCFG.V <> VARCFG.STA.V THEN
			VARCFG.T_STEP1 := 0;
		END_IF	
		VARCFG.V := VARCFG.STA.V;	
	ELSE 
		VARCFG.V := VARCFG.STA.VPREV;
	END_IF	
ELSE 
	IF VARCFG.V <> VARCFG.STA.VPREV THEN
		VARCFG.T_STEP1 := 0;
	END_IF
END_IF
DQ := VARCFG.V;
VARCFG.STA.VPREV := DQ; 


VARCFG.STA.V := VARCFG.V; 
VARCFG.STA.SML := FALSE;
VARCFG.STA.SET := FALSE;
VARCFG.STA.ALBAD := CHBAD; 

VARHMI.STA := VARSTA_TO_HMI(VARCFG.STA);

VARCFG.T_STEP1 := VARCFG.T_STEP1 + dT1;
IF VARCFG.T_STEP1 > 16#7FFF_FFFF THEN
    VARCFG.T_STEP1 := 16#7FFF_FFFF;
END_IF;
VARCFG.T_PREV := SYS.PLCCFG.TQMS;

//latch ALBAD
IF (VARCFG.STA.ENBL AND VARCFG.STA.ALBAD AND SYS.PLCCFG.TQ>=10) THEN 
	VARCFG.STA.ALBADL := TRUE;
ELSIF NOT VARCFG.STA.ENBL OR VARCFG.STA.CMDACK THEN
	VARCFG.STA.ALBADL := FALSE;
END_IF; 
VARCFG.STA.CMDACK := FALSE;

//to HMI
VARHMI.STA := VARSTA_TO_HMI(VARCFG.STA);
VARHMI.V := BOOL_TO_REAL (VARCFG.STA.V);
END_FUNCTION
