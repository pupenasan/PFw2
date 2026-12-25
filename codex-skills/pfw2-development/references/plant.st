(* PFw2 demonstration plant. Simulation only. One call per 100 ms.
   Adapted from PACFramework, Copyright (c) - 2017 Oleksandr Pupena.
   MIT license, see LICENSE.txt at repository or package root. *)

FUNCTION_BLOCK smValve
VAR_INPUT
    INIT : BOOL;
    Target : INT; (* 0..10000 *)
END_VAR
VAR_OUTPUT
    stOPN : BOOL;
    stCLS : BOOL;
    Kf : REAL;
END_VAR
VAR
    Position : INT;
    Demand : INT;
END_VAR

Demand := LIMIT(0, Target, 10000);
IF INIT THEN
    Position := 0;
ELSIF Position < Demand THEN
    Position := MIN(Position + 100, Demand);
ELSIF Position > Demand THEN
    Position := MAX(Position - 100, Demand);
END_IF;
stOPN := Position = 10000;
stCLS := Position = 0;
Kf := INT_TO_REAL(Position) / 10000.0;
END_FUNCTION_BLOCK

FUNCTION_BLOCK smLevelCyl1
VAR_INPUT
    INIT : BOOL;
    Fin : REAL; (* L/s *)
    Fout : REAL;
END_VAR
VAR_OUTPUT
    LSH : BOOL;
    LSL : BOOL;
    Volume : REAL; (* L *)
END_VAR

IF INIT THEN
    Volume := 0.0;
ELSE
    Volume := LIMIT(0.0, Volume + 0.1 * (Fin - Fout), 50.0);
END_IF;
LSH := Volume / 50.0 > 0.999;
LSL := Volume / 50.0 > 0.001;
END_FUNCTION_BLOCK

FUNCTION_BLOCK smTankT
VAR_INPUT
    INIT : BOOL;
    Fin : REAL; (* m3/s *)
    Fout : REAL;
    Fa : REAL;
END_VAR
VAR_OUTPUT
    Volume : REAL; (* m3, cross section 1 m2 *)
    T : REAL; (* product, deg C *)
    Ta : REAL; (* jacket, deg C *)
END_VAR
VAR
    Previous : REAL;
    Area : REAL;
    HeatFactor : REAL;
END_VAR

IF INIT THEN
    Volume := 0.0;
    T := 20.0;
    Ta := 20.0;
ELSE
    Previous := Volume;
    Volume := LIMIT(0.0, Previous + 0.1 * (Fin - Fout), 10.0);
    (* Legacy area law. Both media use rho = 1000 and Cp = 4.19. *)
    Area := MAX(1.0, Volume) * 10.0;
    HeatFactor := 2.0 * Area / (1000.0 * 4.19);
    IF Volume > 0.01 THEN
        IF Volume < 10.0 THEN
            T := T * (Previous / Volume) + (0.1 / Volume) *
                (Fin * 20.0 + HeatFactor * (Ta - T) - Fout * T);
        ELSE
            T := T + 0.01 * HeatFactor * (Ta - T);
        END_IF;
        (* Jacket volume 1 m3. Use the updated product temperature. *)
        Ta := Ta + 0.1 * (Fa * (90.0 - Ta) - HeatFactor * (Ta - T));
    ELSE
        T := 20.0;
        Ta := Ta + 0.1 * Fa * (90.0 - Ta);
    END_IF;
END_IF;
END_FUNCTION_BLOCK

FUNCTION_BLOCK smObject1
VAR_INPUT
    INIT : BOOL;
    cmdOPN_Vnabor_T1 : BOOL;
    cmdOPN_Vsliv_T1 : BOOL;
    cmdPOS_Vnagrev_T1 : INT;
    cmdON_MixerT1 : BOOL;
    cmdOPN_Vnabor_T2 : BOOL;
    cmdOPN_Vsliv_T2 : BOOL;
    cmdPOS_Vnagrev_T2 : INT;
    cmdON_MixerT2 : BOOL;
    cmdOPN_Vnabor_D1 : BOOL;
    cmdOPN_Vsliv_D1 : BOOL;
    cmdOPN_Vnabor_D2 : BOOL;
    cmdOPN_Vsliv_D2 : BOOL;
    cndSEL_Vdoz_T1_T2 : BOOL; (* legacy spelling, TRUE selects T2 *)
END_VAR
VAR_OUTPUT
    stOPN_Vnabor_T1 : BOOL;
    stCLS_Vnabor_T1 : BOOL;
    stOPN_Vsliv_T1 : BOOL;
    stCLS_Vsliv_T1 : BOOL;
    stLE_T1 : INT;
    stTE_T1 : INT;
    stON_MixerT1 : BOOL;
    stOPN_Vnabor_T2 : BOOL;
    stCLS_Vnabor_T2 : BOOL;
    stOPN_Vsliv_T2 : BOOL;
    stCLS_Vsliv_T2 : BOOL;
    stLE_T2 : INT;
    stTE_T2 : INT;
    stON_MixerT2 : BOOL;
    stCLS_Vnabor_D1 : BOOL;
    stCLS_Vsliv_D1 : BOOL;
    stLSH_D1 : BOOL;
    stLSL_D1 : BOOL;
    stCLS_Vnabor_D2 : BOOL;
    stCLS_Vsliv_D2 : BOOL;
    stLSH_D2 : BOOL;
    stLSL_D2 : BOOL;
    stOPN_Vdoz_T1 : BOOL;
    stOPN_Vdoz_T2 : BOOL;
END_VAR
VAR
    smVnaborT1 : smValve;
    smVslivT1 : smValve;
    smVnagrevT1 : smValve;
    smTank1 : smTankT;
    smVnaborT2 : smValve;
    smVslivT2 : smValve;
    smVnagrevT2 : smValve;
    smTank2 : smTankT;
    smVnaborD1 : smValve;
    smVslivD1 : smValve;
    smD1 : smLevelCyl1;
    smVnaborD2 : smValve;
    smVslivD2 : smValve;
    smD2 : smLevelCyl1;
    smVdoz_T1_T2 : smValve;
END_VAR

smVnaborT1(INIT := INIT, Target := SEL(cmdOPN_Vnabor_T1, 0, 10000));
smVslivT1(INIT := INIT, Target := SEL(cmdOPN_Vsliv_T1, 0, 10000));
smVnagrevT1(INIT := INIT, Target := cmdPOS_Vnagrev_T1);
smTank1(INIT := INIT,
    Fin := smVnaborT1.Kf * 0.025,
    Fout := smVslivT1.Kf * 0.025,
    Fa := smVnagrevT1.Kf * 0.035);

smVnaborT2(INIT := INIT, Target := SEL(cmdOPN_Vnabor_T2, 0, 10000));
smVslivT2(INIT := INIT, Target := SEL(cmdOPN_Vsliv_T2, 0, 10000));
smVnagrevT2(INIT := INIT, Target := cmdPOS_Vnagrev_T2);
smTank2(INIT := INIT,
    Fin := smVnaborT2.Kf * 0.025,
    Fout := smVslivT2.Kf * 0.025,
    Fa := smVnagrevT2.Kf * 0.035);

smVnaborD1(INIT := INIT, Target := SEL(cmdOPN_Vnabor_D1, 0, 10000));
smVslivD1(INIT := INIT, Target := SEL(cmdOPN_Vsliv_D1, 0, 10000));
smD1(INIT := INIT,
    Fin := smVnaborD1.Kf,
    Fout := smVslivD1.Kf);

smVnaborD2(INIT := INIT, Target := SEL(cmdOPN_Vnabor_D2, 0, 10000));
smVslivD2(INIT := INIT, Target := SEL(cmdOPN_Vsliv_D2, 0, 10000));
smD2(INIT := INIT,
    Fin := smVnaborD2.Kf,
    Fout := smVslivD2.Kf);

smVdoz_T1_T2(INIT := INIT, Target := SEL(cndSEL_Vdoz_T1_T2, 0, 10000));

stOPN_Vnabor_T1 := smVnaborT1.stOPN;
stCLS_Vnabor_T1 := smVnaborT1.stCLS;
stOPN_Vsliv_T1 := smVslivT1.stOPN;
stCLS_Vsliv_T1 := smVslivT1.stCLS;
stLE_T1 := REAL_TO_INT(smTank1.Volume * 1000.0);
stTE_T1 := REAL_TO_INT(smTank1.T * 100.0);
stON_MixerT1 := (NOT INIT) AND cmdON_MixerT1;

stOPN_Vnabor_T2 := smVnaborT2.stOPN;
stCLS_Vnabor_T2 := smVnaborT2.stCLS;
stOPN_Vsliv_T2 := smVslivT2.stOPN;
stCLS_Vsliv_T2 := smVslivT2.stCLS;
stLE_T2 := REAL_TO_INT(smTank2.Volume * 1000.0);
stTE_T2 := REAL_TO_INT(smTank2.T * 100.0);
stON_MixerT2 := (NOT INIT) AND cmdON_MixerT2;

stCLS_Vnabor_D1 := smVnaborD1.stCLS;
stCLS_Vsliv_D1 := smVslivD1.stCLS;
stLSH_D1 := smD1.LSH;
stLSL_D1 := smD1.LSL;
stCLS_Vnabor_D2 := smVnaborD2.stCLS;
stCLS_Vsliv_D2 := smVslivD2.stCLS;
stLSH_D2 := smD2.LSH;
stLSL_D2 := smD2.LSL;
stOPN_Vdoz_T1 := smVdoz_T1_T2.stCLS;
stOPN_Vdoz_T2 := smVdoz_T1_T2.stOPN;
END_FUNCTION_BLOCK

(* Optional simulation interface. Call smOutputs before smInputs.
   The embedded plant replaces the standalone smObject1 call. *)
FUNCTION_BLOCK smOutputs
VAR_INPUT
    INIT : BOOL;
    DQ : ARRAY[1..11] OF BOOL;
    AQ : ARRAY[0..1] OF INT;
END_VAR
VAR_OUTPUT
    RawDI : ARRAY[0..19] OF BOOL;
    RawAI : ARRAY[0..3] OF INT;
END_VAR
VAR
    Plant : smObject1;
END_VAR

Plant(INIT := INIT,
    cmdOPN_Vnabor_T1 := DQ[1],
    cmdOPN_Vsliv_T1 := DQ[2],
    cmdOPN_Vnabor_T2 := DQ[3],
    cmdOPN_Vsliv_T2 := DQ[4],
    cmdOPN_Vnabor_D1 := DQ[5],
    cmdOPN_Vnabor_D2 := DQ[6],
    cmdOPN_Vsliv_D1 := DQ[7],
    cmdOPN_Vsliv_D2 := DQ[8],
    cndSEL_Vdoz_T1_T2 := DQ[9],
    cmdON_MixerT1 := DQ[10],
    cmdON_MixerT2 := DQ[11],
    cmdPOS_Vnagrev_T1 := AQ[0],
    cmdPOS_Vnagrev_T2 := AQ[1]);

RawDI[0] := Plant.stOPN_Vnabor_T1;
RawDI[1] := Plant.stOPN_Vnabor_T2;
RawDI[2] := Plant.stOPN_Vsliv_T1;
RawDI[3] := Plant.stOPN_Vsliv_T2;
RawDI[4] := Plant.stCLS_Vnabor_T1;
RawDI[5] := Plant.stCLS_Vnabor_T2;
RawDI[6] := Plant.stCLS_Vsliv_T1;
RawDI[7] := Plant.stCLS_Vsliv_T2;
RawDI[8] := Plant.stCLS_Vnabor_D1;
RawDI[9] := Plant.stCLS_Vnabor_D2;
RawDI[10] := Plant.stCLS_Vsliv_D1;
RawDI[11] := Plant.stCLS_Vsliv_D2;
RawDI[12] := Plant.stLSH_D1;
RawDI[13] := Plant.stLSL_D1;
RawDI[14] := Plant.stLSH_D2;
RawDI[15] := Plant.stLSL_D2;
RawDI[16] := Plant.stOPN_Vdoz_T1;
RawDI[17] := Plant.stOPN_Vdoz_T2;
RawDI[18] := Plant.stON_MixerT1;
RawDI[19] := Plant.stON_MixerT2;
RawAI[0] := Plant.stLE_T1;
RawAI[1] := Plant.stLE_T2;
RawAI[2] := Plant.stTE_T1;
RawAI[3] := Plant.stTE_T2;
END_FUNCTION_BLOCK

FUNCTION_BLOCK smInputs
VAR_INPUT
    INIT : BOOL;
    RawDI : ARRAY[0..19] OF BOOL;
    RawAI : ARRAY[0..3] OF INT;
END_VAR
VAR_IN_OUT
    DIFRC : ARRAY[0..19] OF BOOL;
    AIFRC : ARRAY[0..3] OF BOOL;
    DI : ARRAY[0..19] OF BOOL;
    AI : ARRAY[0..3] OF INT;
END_VAR
VAR
    idx : INT;
END_VAR

(* HMI writes the effective value only while its force flag is set.
   A forced input holds its last value until edited or released. *)
FOR idx := 0 TO 19 DO
    IF INIT THEN
        DIFRC[idx] := FALSE;
    END_IF;
    IF NOT DIFRC[idx] THEN
        DI[idx] := RawDI[idx];
    END_IF;
END_FOR;
FOR idx := 0 TO 3 DO
    IF INIT THEN
        AIFRC[idx] := FALSE;
    END_IF;
    IF NOT AIFRC[idx] THEN
        AI[idx] := RawAI[idx];
    END_IF;
END_FOR;
END_FUNCTION_BLOCK
