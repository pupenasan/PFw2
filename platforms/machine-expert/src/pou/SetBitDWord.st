(* PFw2 Machine Expert: SetBitDWord
   Generated reading view of src/pou/SetBitDWord.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

FUNCTION SetBitDWord : DWORD
VAR_INPUT
	BitNo : USINT;
    V : BOOL;
END_VAR
VAR_IN_OUT
	DWValue : DWORD;
END_VAR

(* Implementation *)
IF V THEN
    DWValue := DWValue OR SHL(DWORD#1, BitNo);
ELSE
    DWValue := DWValue AND NOT SHL(DWORD#1, BitNo);
END_IF;
SetBitDWord := DWValue;
END_FUNCTION
