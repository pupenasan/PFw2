(* PFw2 Machine Expert: AIVAR
   Generated reading view of src/dut/AIVAR.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

TYPE AIVAR :
STRUCT
	STA: VAR_STA;
	V: REAL;
	LORAW: INT := 4000;
	HIRAW: INT :=20000;
	LOENG: REAL := 0.0;
	HIENG: REAL := 100.0;
	T_FLTSP : REAL;  // AI - час фільтрації в секундах
	T_PREV: UDINT;
	STEP1: UINT;
	T_STEP1: UDINT;  
END_STRUCT
END_TYPE
