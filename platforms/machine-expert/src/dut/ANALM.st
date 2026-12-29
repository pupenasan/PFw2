(* PFw2 Machine Expert: ANALM
   Generated reading view of src/dut/ANALM.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

TYPE ANALM :
STRUCT
	LOLO : BOOL;
    LO   : BOOL;
    HI   : BOOL;
    HIHI : BOOL;
	STEP1    : UINT;   // 0 none, 1 LOLO, 2 LO, 3 HI, 4 HIHI
    T_STEP1  : UDINT;  // час у поточному STEP
    T_PREV  : UDINT;  // час попереднього виклику
END_STRUCT
END_TYPE
