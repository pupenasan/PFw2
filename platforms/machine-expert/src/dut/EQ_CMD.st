(* PFw2 Machine Expert: EQ_CMD
   Generated reading view of src/dut/EQ_CMD.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

TYPE EQ_CMD :
STRUCT
	START: BOOL :=FALSE;
	STRTRVRS: BOOL := FALSE;
	STOP: BOOL :=FALSE;
	OPEN: BOOL :=FALSE; // відкрити на 100 %
	OPEN30: BOOL :=FALSE; // відкрити на 30 %
	OPEN70: BOOL :=FALSE; // відкрити на 70 %
	CLOSE: BOOL :=FALSE;
	MOVETO: BOOL := FALSE; //рухатися до вказаної позиції
	TOMAN: BOOL :=FALSE;
	TOAUTO: BOOL :=FALSE;
	SIRENON : BOOL :=FALSE; // включити сирену
	SIRENOFF : BOOL :=FALSE; // виключити сирену
	FLWBLCK: BOOL := FALSE; //заблокувати за потоком
	ACK: BOOL := FALSE; // відправити команду підтвердження
	TTLRST: BOOL := FALSE; //команда обнулення лічильника 
END_STRUCT
END_TYPE
