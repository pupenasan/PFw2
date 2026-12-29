(* PFw2 Machine Expert: ANVAR_FORCE_FROM_HMI
   Generated reading view of src/pou/ANVAR_FORCE_FROM_HMI.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

FUNCTION ANVAR_FORCE_FROM_HMI : BOOL
VAR_INPUT
    HMI_VALUE : REAL;
    EPS : REAL := 0.01;
END_VAR
VAR_IN_OUT
    STA : VAR_STA;
    V : REAL;
END_VAR

(* Implementation *)
IF STA.FRC AND NOT STA.SET AND ABS(V - HMI_VALUE) > EPS THEN
    V := HMI_VALUE;
    STA.SET := TRUE;
    ANVAR_FORCE_FROM_HMI := TRUE;
ELSE
    ANVAR_FORCE_FROM_HMI := FALSE;
END_IF
END_FUNCTION
