(* PFw2 Machine Expert: SCALEOUT
   Generated reading view of src/pou/SCALEOUT.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

FUNCTION SCALEOUT : INT
VAR_INPUT
	SCALEIN: REAL;
	RAWMIN: INT;
	RAWMAX: INT;
	SCALEMIN: REAL;
	SCALEMAX: REAL;
END_VAR
VAR
	RAWMINr : REAL;
	RAWMAXr : REAL;
END_VAR

(* Implementation *)
IF ABS(SCALEMAX - SCALEMIN) < 0.0001 THEN
    SCALEOUT := RAWMIN;
ELSE
    RAWMINr := INT_TO_REAL(RAWMIN);
    RAWMAXr := INT_TO_REAL(RAWMAX);
    SCALEOUT := REAL_TO_INT(
        (SCALEIN - SCALEMIN) * (RAWMAXr - RAWMINr) / (SCALEMAX - SCALEMIN) + RAWMINr
    );
END_IF;
END_FUNCTION
