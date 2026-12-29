(* PFw2 Machine Expert: MachEngFN
   Generated reading view of src/pou/MachEngFN.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

FUNCTION MachEngFN : UINT;
VAR_INPUT
END_VAR
VAR_IN_OUT
	CORE: MACHCORE;
END_VAR
VAR
	dT1: UDINT; //час з попереднього виклику в мс
	n: UINT; //максимальний номер кроку
    STEP1_PREV: UINT; //попередній крок
	i: UINT;
	j: UINT;
	isdbg: BOOL;
END_VAR

(* Implementation *)
//функція для обробки автомату стану до n станів на базі переходів
//0-й стан завжди вважати як стан ініціалізації
n:=7;
CORE.STA.P0 := FALSE;
STEP1_PREV:= CORE.STEP1;

//визначення часу між викликами функції по різниці між мілісікундним лічильником та часом який пройшов з попереднього виклику 
dT1 := SYS.PLCCFG.TQMS - CORE.T_PREV;
//підрахунок часу стану та обмеження його по верхній межі діапазону
CORE.T_STEP1 := CORE.T_STEP1 + dT1;

IF CORE.STEP1>n THEN CORE.STEP1:=0; END_IF;
//обробка переходів
//чистка усіх переходів крім початкового
IF (CORE.STEP1 = 0) THEN 
	FOR i:=1 TO n DO
		FOR j:=1 TO n DO
			CORE.TRANS[i,j]:=FALSE;
		END_FOR
	END_FOR
END_IF;
FOR i:=1 TO n DO
	IF CORE.STEP1 = i THEN CONTINUE; END_IF;
	IF CORE.TRANS[CORE.STEP1, i] THEN 
		CORE.STA.P0:=TRUE;
		CORE.T_STEP1:=0;
		CORE.STEP1:=i;
		EXIT ;
	END_IF
END_FOR


IF CORE.T_STEP1 > 16#7FFF_FFFF THEN
    CORE.T_STEP1 := 16#7FFF_FFFF;
END_IF;
CORE.T_PREV := SYS.PLCCFG.TQMS;

MachEngFN := STEP1_PREV;
END_FUNCTION
