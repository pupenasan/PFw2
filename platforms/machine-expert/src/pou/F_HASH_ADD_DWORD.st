(* PFw2 Machine Expert: F_HASH_ADD_DWORD
   Generated reading view of src/pou/F_HASH_ADD_DWORD.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

FUNCTION F_HASH_ADD_DWORD : UDINT
VAR_INPUT
    h : UDINT;
    v : DWORD;
END_VAR
VAR
    r1 : UDINT;
END_VAR

(* Implementation *)
r1 := (h XOR DWORD_TO_UDINT(v AND 16#0000FFFF)) * 16#01000193;
r1 := (r1 XOR DWORD_TO_UDINT(SHR(v, 16) AND 16#0000FFFF)) * 16#01000193;

F_HASH_ADD_DWORD := r1;
END_FUNCTION
