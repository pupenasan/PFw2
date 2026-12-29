(* PFw2 Machine Expert: A_FLTR
   Generated reading view of src/pou/A_FLTR.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

FUNCTION A_FLTR : REAL
VAR_INPUT
	IN: REAL;
	dT1: UDINT; //час між викликами в мс
	T_FLT:REAL; //час фільтрації в c
	VALPRV: REAL; //значення з поепереднього та для наступного виклику
END_VAR
VAR
	dTr: REAL;
END_VAR
VAR_IN_OUT
	
END_VAR

(* Implementation *)
IF T_FLT <= 0.0 THEN
    A_FLTR := IN;
ELSE
    dTr := UDINT_TO_REAL(dT1);
    A_FLTR := VALPRV + dTr / (T_FLT * 0.001 + dTr) * (IN - VALPRV);
END_IF;
END_FUNCTION
