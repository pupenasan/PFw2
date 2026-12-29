(* PFw2 Machine Expert: F_EQBUF_HASH
   Generated reading view of src/pou/F_EQBUF_HASH.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

FUNCTION F_EQBUF_HASH : UDINT
VAR_INPUT
	BUF : EQ_BUF;
END_VAR
VAR
    h : UDINT; 
    i : INT;
    x : DINT;
END_VAR

(* Implementation *)
h := 16#811C9DC5;
h := F_HASH_ADD_DWORD(h, UDINT_TO_DWORD(BUF.ID));
h := F_HASH_ADD_DWORD(h, UDINT_TO_DWORD(BUF.REQID));
h := (h XOR UINT_TO_UDINT(BUF.CMD)) * 16#01000193;
h := F_HASH_ADD_DWORD(h, BUF.PRM[0]);
h := F_HASH_ADD_DWORD(h, BUF.PRM[1]);

// R_PRM як фіксована точка, наприклад 0.001
FOR i := 0 TO 31 DO
    x := REAL_TO_DINT(BUF.R_PRM[i] * 1000.0);
    h := (h XOR DINT_TO_UDINT(x)) * 16#01000193;
END_FOR

F_EQBUF_HASH := h;
END_FUNCTION
