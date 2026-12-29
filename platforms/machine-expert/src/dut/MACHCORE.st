(* PFw2 Machine Expert: MACHCORE
   Generated reading view of src/dut/MACHCORE.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

TYPE MACHCORE :
STRUCT
	STA: EQ_STA; //бітові статуси
	ALM: EQ_ALM; //бітові тривоги
	CMD: EQ_CMD; //бітові команди
	PRM: VAR_PRM; //бітові параметри
	STEP1: UINT; // номер стану
	T_STEP1: UDINT; // час стану
	T_PREV: UDINT; // попередній час виклику в мс
	TRANS: ARRAY [0..7,0..7] OF BOOL; // спрацюв умов переходу з кроку i на j
END_STRUCT
END_TYPE
