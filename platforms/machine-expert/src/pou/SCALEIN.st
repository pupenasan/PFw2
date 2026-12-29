(* PFw2 Machine Expert: SCALEIN
   Generated reading view of src/pou/SCALEIN.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

FUNCTION SCALEIN : REAL
VAR_INPUT
	RAWIN: REAL;
	RAWMIN: REAL;
	RAWMAX: REAL;
	SCALEMIN: REAL;
	SCALEMAX: REAL;
END_VAR
VAR
END_VAR

(* Implementation *)
SCALEIN := (RAWIN - RAWMIN) * (SCALEMAX - SCALEMIN)/(RAWMAX - RAWMIN) + SCALEMIN;
END_FUNCTION
