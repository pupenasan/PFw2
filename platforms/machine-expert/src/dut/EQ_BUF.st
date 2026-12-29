(* PFw2 Machine Expert: EQ_BUF
   Generated reading view of src/dut/EQ_BUF.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

TYPE EQ_BUF :
STRUCT
    ID : UDINT;         	// 0 Унікальний ідентифікатор завантаженої в буфер змінної
    REQID: UDINT;       	// 2 Ідентифікатор запиту (рандомайзом від клієнту)
	CMD : UINT;         	// 4 команда 
	PRM: ARRAY [0..1] OF DWORD;			// 6,8 бітові параметри 
	R_PRM: ARRAY [0..31] OF REAL ; //10 
	HASH   : UDINT;
	RESPID : UDINT;     	// 74 ідентифікатор відповіді, дубль REQID для перевірки цілісності
END_STRUCT
END_TYPE
