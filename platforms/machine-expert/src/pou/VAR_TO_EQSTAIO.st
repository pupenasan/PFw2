(* PFw2 Machine Expert: VAR_TO_EQSTAIO
   Generated reading view of src/pou/VAR_TO_EQSTAIO.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

FUNCTION VAR_TO_EQSTAIO : bool
VAR_INPUT
	N: USINT; //номер IO 
END_VAR
VAR
	BitNo : USINT;
END_VAR
VAR_IN_OUT
	VARSTA : VAR_STA;
	EQHMISTA: DWORD;
	EQCORE: MACHCORE; 
END_VAR

(* Implementation *)
BitNo := (n - 1) MOD 8 ;
IF VARSTA.DUMMY THEN
	SetBitDWord (BitNo, FALSE, EQHMISTA);
	SetBitDWord (BitNo + 8, FALSE, EQHMISTA);
	SetBitDWord (BitNo + 16, FALSE, EQHMISTA);
	SetBitDWord (BitNo + 24, TRUE, EQHMISTA);
ELSE 
	SetBitDWord (BitNo, VARSTA.V, EQHMISTA);
	SetBitDWord (BitNo + 8, VARSTA.FRC, EQHMISTA);
	SetBitDWord (BitNo + 16, VARSTA.ALBADL, EQHMISTA);
	SetBitDWord (BitNo + 24, FALSE, EQHMISTA);
	EQCORE.STA.DSBL := EQCORE.STA.DSBL OR NOT VARSTA.ENBL;
	EQCORE.STA.FRC := EQCORE.STA.FRC OR VARSTA.FRC;
 	EQCORE.ALM.AL3:= EQCORE.ALM.AL3 OR VARSTA.ALBADL; 
END_IF
END_FUNCTION
