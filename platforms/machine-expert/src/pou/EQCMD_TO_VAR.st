(* PFw2 Machine Expert: EQCMD_TO_VAR
   Generated reading view of src/pou/EQCMD_TO_VAR.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

FUNCTION EQCMD_TO_VAR : bool
VAR_INPUT
	N: UINT;
	VMIN: REAL :=0.0;
	VMAX: REAL :=100.0;
END_VAR
VAR
	CMD: UINT; 
END_VAR
VAR_IN_OUT
	HMICMD: UINT;
	STA: VAR_STA;
	RVAL: REAL;
	DVAL: DINT;
	WVAL: WORD;
	C: MACHCORE;
END_VAR

(* Implementation *)
IF C.CMD.ACK THEN
	STA.CMDACK := TRUE;
END_IF

//16#21xx - команди для VARS https://github.com/pupenasan/PFw2/blob/main/general/CMD.md#1621xx---%D0%BA%D0%BE%D0%BC%D0%B0%D0%BD%D0%B4%D0%B8-%D0%B4%D0%BB%D1%8F-vars
IF (HMICMD AND 16#FF00) <> 16#2100 THEN 
	RETURN;
END_IF
//16#21Nx - Команди для N-го VARS
IF (HMICMD AND 16#00F0) <> N*16#10 THEN 
	RETURN;
END_IF
CMD := HMICMD AND 16#000F;
IF STA.DUMMY THEN
	RETURN;
END_IF
CASE CMD OF
	1: //виставити в 1/MAX (при форсуванні)
		IF STA.FRC THEN 
			STA.V := TRUE;
			RVAL := VMAX;
			STA.SET := TRUE;
		END_IF
	2: //виставити в 0/MIN (при форсуванні)
		IF STA.FRC THEN 
			STA.V := FALSE;
			RVAL := VMIN;
			STA.SET := TRUE;
		END_IF	
	3: //TOGGLE (при форсуванні)
		IF STA.FRC THEN 
			STA.V := NOT STA.V;
			RVAL := VMIN + (VMAX - VMIN)/2.0;
			STA.SET := TRUE;
		END_IF	
	5: //перемкнути форсування
		STA.FRC := NOT STA.FRC;
	6: //ввімкнути форсування
		STA.FRC := TRUE;
	7: //вимкнути форсування
		STA.FRC := FALSE;
END_CASE
END_FUNCTION
