(* PFw2 Machine Expert: AIFN
   Generated reading view of src/pou/AIFN.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

FUNCTION AIFN : BOOL
VAR_INPUT
	ID : UDINT :=0;
	CHBAD: BOOL;
	AI : INT;
END_VAR
VAR_IN_OUT
	VARCFG : AIVAR;
	VARHMI: VARHMI;
END_VAR;
VAR
	VALPRC: REAL; 
	REQBUF_READ: BOOL; //запит на заповнення буферу
	REQBUF_WRITE: BOOL; //запит на запис в буфер
	VARBUF: VAR_BUF; 
	VNOFLT: REAL;
	dT1: UDINT;
	bSetFromHMI : BOOL;
END_VAR

(* Implementation *)
(*ініціалізація змінної на першому циклі обробки*)
IF SYS.PLCCFG.STA.SCN1 THEN
    VARCFG.T_PREV := SYS.PLCCFG.TQMS; (*збереження часу виклику*)
    (*запис сирого значення з каналу для подальшої обробки*)
END_IF;
 // у даній версії PFW2 керування станами та тривогами проводиться ззовні
 // тут - масштабування, та типові функції vars 
 // визначення часу між викликами функції по різниці між мілісікундним лічильником та часом який пройшов з попереднього виклику 
dT1 := SYS.PLCCFG.TQMS - VARCFG.T_PREV;

(* нормалізація *)	
IF ABS(VARCFG.HIENG - VARCFG.LOENG) < 0.0001 THEN
	VARCFG.LOENG := 0.0;
   	VARCFG.HIENG := 100.0;
END_IF;
IF ABS(VARCFG.HIRAW - VARCFG.LORAW) < 1000 THEN
	VARCFG.LORAW := 0;	
	VARCFG.HIRAW := 20000;	
END_IF;

(*команди HMI*)
IF VARHMI.STA.13 THEN // - форсувати
	VARCFG.STA.FRC := TRUE;
END_IF
IF VARHMI.STA.14 THEN // - дефорсувати
	VARCFG.STA.FRC := FALSE;
END_IF
bSetFromHMI := FALSE;
IF VARCFG.STA.FRC THEN
	IF VARHMI.STA.10 THEN //команда виставити вказане значення при форсуванні
		bSetFromHMI := TRUE;
	END_IF; 
	IF VARHMI.STA.11 THEN //команда MIN при форсуванні
		VARHMI.V := VARCFG.LOENG;
		bSetFromHMI := TRUE;
	END_IF; 
	IF VARHMI.STA.12 THEN // команда MAX при форсуванні
		VARHMI.V := VARCFG.HIENG;
		bSetFromHMI := TRUE;
	END_IF; 
END_IF;
	
IF VARCFG.STA.FRC THEN
    IF bSetFromHMI THEN 
        VARCFG.V := VARHMI.V;
    END_IF;  		
ELSIF NOT VARCFG.STA.SML THEN
	VNOFLT := SCALEIN (INT_TO_REAL(AI), INT_TO_REAL(VARCFG.LORAW), INT_TO_REAL(VARCFG.HIRAW), VARCFG.LOENG, VARCFG.HIENG);
	VARCFG.V := A_FLTR (VNOFLT, dT1, VARCFG.T_FLTSP ,VARCFG.V);
END_IF
VARHMI.V := VARCFG.V;


VALPRC := (VARCFG.V-VARCFG.LOENG)*100.0/(VARCFG.HIENG - VARCFG.LOENG);
VARCFG.STA.V := VALPRC > 5.0; 
VARCFG.STA.SET := bSetFromHMI;
VARCFG.STA.ALBAD := CHBAD; 
VARCFG.STA.SML := FALSE;

//latch ALBAD
IF (VARCFG.STA.ENBL AND VARCFG.STA.ALBAD AND SYS.PLCCFG.TQ>=10) THEN 
	VARCFG.STA.ALBADL := TRUE;
ELSIF NOT VARCFG.STA.ENBL OR VARCFG.STA.CMDACK THEN
	VARCFG.STA.ALBADL := FALSE;
END_IF; 
VARCFG.STA.CMDACK := FALSE;

//to HMI
VARHMI.STA := VARSTA_TO_HMI(VARCFG.STA);
END_FUNCTION
