(* PFw2 Machine Expert: DIVAR
   Generated reading view of src/dut/DIVAR.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

TYPE DIVAR :
STRUCT
	STA: VAR_STA;
	PRM: VAR_PRM;
	V: BOOL;
	T_FLTSP : UINT := 5;     // час фільтрації в 0.1 сек
	T_PREV: UDINT;
	T_STEP1: UDINT;  
END_STRUCT
END_TYPE
