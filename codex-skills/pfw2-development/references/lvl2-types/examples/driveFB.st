FUNCTION_BLOCK driveFB
VAR_INPUT
    ID : UDINT;
END_VAR
VAR_IN_OUT
    EQCFG : drive_CFG;
    EQHMI : drive_HMI;
    RMT : DIVAR;
    LRUN : DIVAR;
    QYS : DIVAR;
    CSTRT : DQVAR;
    RUN : DIVAR;
    RDY : DIVAR;
END_VAR
VAR
    REQBUF_READ : BOOL;
    REQBUF_WRITE : BOOL;
    EQBUF : EQ_BUF;
    D0 : DINT;
    R0 : REAL;
    W0 : WORD;
    STEP1_PREV : UINT;
    dT1 : UDINT;
    bAuto : BOOL;
    bMan : BOOL;
    cmdStart : BOOL;
    cmdStop : BOOL;
    cmdLoadToBuf : BOOL;
    cmdWriteFromBuf : BOOL;
    alcrit_prev : BOOL;
    alwrn_prev : BOOL;
    albad_prev : BOOL;
    bRDY : BOOL;
    bQYS : BOOL;
    bRUN : BOOL;
    bRMT : BOOL;
    bLRUN : BOOL;
    bSPDC : BOOL;
    bLSA : BOOL;
    bCSTRT : BOOL;
END_VAR

// ініціалізація
IF SYS.PLCCFG.STA.SCN1 THEN
    ;
END_IF;
EQBUF := HMI.EQBUF;
EQCFG.ID := ID;

//запис попередніх станів для статистики
alcrit_prev := EQCFG.C.ALM.AL1;
alwrn_prev := EQCFG.C.ALM.AL2;
albad_prev := EQCFG.C.ALM.AL3;

// ---------------------- активація змінних
RDY.STA.ENBL   := TRUE;
RUN.STA.ENBL   := TRUE;
QYS.STA.ENBL   := TRUE;
RMT.STA.ENBL   := TRUE;
CSTRT.STA.ENBL := TRUE;
LRUN.STA.ENBL  := NOT EQCFG.PRM.3;


// ---------------------- IO аналіз
bRDY := RDY.STA.ENBL AND RDY.STA.V AND NOT RDY.STA.ALBAD;
bRUN := RUN.STA.ENBL AND RUN.STA.V AND NOT RUN.STA.ALBAD;
bQYS := QYS.STA.ENBL AND QYS.STA.V AND NOT QYS.STA.ALBAD;
bRMT := RMT.STA.ENBL AND RMT.STA.V AND NOT RMT.STA.ALBAD;
bLRUN := LRUN.STA.ENBL AND LRUN.STA.V AND NOT LRUN.STA.ALBAD;
bSPDC := TRUE;
bCSTRT := CSTRT.STA.ENBL AND CSTRT.STA.V AND NOT CSTRT.STA.ALBAD;
bLSA := FALSE;

IF RDY.STA.DUMMY THEN
    bRDY := TRUE;
END_IF
IF QYS.STA.DUMMY THEN
    bQYS := TRUE;
END_IF
IF RMT.STA.DUMMY THEN
    bRMT := TRUE;
END_IF

IF RDY.STA.DUMMY AND RUN.STA.DUMMY AND CSTRT.STA.DUMMY THEN
    bRUN := bQYS;
    bCSTRT := bQYS;
END_IF



// -------------- автомат станів
//0	ініціалізація
EQCFG.C.TRANS[0,1] := NOT bRUN;
EQCFG.C.TRANS[0,2] := bRUN;
//1	зупинена
EQCFG.C.TRANS[1,2] := bCSTRT AND bRUN;
EQCFG.C.TRANS[1,4] := bCSTRT AND NOT bRUN;
//2	запущена
EQCFG.C.TRANS[2,1] := NOT bCSTRT AND NOT bRUN;
EQCFG.C.TRANS[2,3] := NOT bCSTRT AND bRUN;
//3	зупиняється
EQCFG.C.TRANS[3,1] := NOT bCSTRT AND NOT bRUN;
EQCFG.C.TRANS[3,2] := bCSTRT AND bRUN;
//4	запускається
EQCFG.C.TRANS[4,1] := NOT bCSTRT AND NOT bRUN;
EQCFG.C.TRANS[4,2] := bCSTRT AND bRUN;
//5-7
EQCFG.C.TRANS[5,0] := TRUE;
EQCFG.C.TRANS[6,0] := TRUE;
EQCFG.C.TRANS[7,0] := TRUE;

STEP1_PREV := MachEngFN (EQCFG.C);
dT1 := SYS.PLCCFG.TQMS - EQCFG.C.T_PREV;

//-> STA oper
EQCFG.C.STA.STPD := EQCFG.C.STEP1 = 1;
EQCFG.C.STA.STRTD := EQCFG.C.STEP1 = 2;
EQCFG.C.STA.STPING := EQCFG.C.STEP1 = 3;
EQCFG.C.STA.STRTING := EQCFG.C.STEP1 = 4;
// -> STA mode
EQCFG.C.STA.RDY := bRDY; // є живлення на щиті
EQCFG.C.STA.RMT := bRMT; // в режимі керування від системи керувння
EQCFG.C.STA.QYS := bQYS; // є живлення по місцю
EQCFG.C.STA.RMTREADY := ReadyRmtCtrl (RDY := RDY, QYS:=QYS,  RMT:= RMT);
//FRC та DSBL обробляються нижче

bAuto := NOT EQCFG.C.STA.MAN;
bMan := EQCFG.C.STA.MAN;

// ================================== Commands
// Команди  https://github.com/pupenasan/PFw2/blob/main/codex-skills/pfw2-development/references/lvl2-types/drv.md
// руч/авт
IF EQHMI.CMD = 16#2031 THEN
    EQCFG.C.STA.MAN := TRUE;
END_IF;
IF EQHMI.CMD = 16#2032 THEN
    EQCFG.C.STA.MAN := FALSE;
END_IF;
IF EQHMI.CMD = 16#2033 THEN
    EQCFG.C.STA.MAN := NOT EQCFG.C.STA.MAN;
END_IF;
cmdLoadToBuf	:= EQHMI.CMD = 16#0010;

// заблокувати
IF EQHMI.CMD = 16#2006 THEN
    EQCFG.C.STA.BLCK := TRUE;
END_IF
// розблокувати
IF EQHMI.CMD = 16#2007 OR SYS.PLCCFG.CMDHMI = 16#7007 THEN
    EQALM_ACK (EQCFG.C);
    EQCFG.C.STA.BLCK := FALSE;
END_IF

EQ_ALM_MOTOR(
    bRUN := bRUN,
    bCSTRT := bCSTRT,
    bSPDC := bSPDC,
    bLSA := bLSA,
    T_NSTRT_SP_MS := 2000,
    T_NSTP_SP_MS := 2000,
    T_SPD_SP_MS := 5000,
    C := EQCFG.C
);
EQCFG.C.ALM.AL2 := FALSE;
//EQCFG.C.ALM.AL3 обробляються ничже

// ================================== Auto Blocks
IF EQCFG.C.ALM.AL1 OR EQCFG.C.ALM.AL3 THEN
    EQCFG.C.STA.BLCK := TRUE;
END_IF;

 // ================================== Controls
cmdStop := (bAuto AND EQCFG.C.CMD.STOP) OR (bMan AND EQHMI.CMD = 16#2012) OR EQCFG.C.STA.BLCK;
cmdStart := PRESTART_CTRL(
    CMD_START := (bAuto AND EQCFG.C.CMD.START) OR (bMan AND EQHMI.CMD = 16#2011),
    CMD_STOP := cmdStop,
    TSP_MS := EQCFG.T_PRESTART_SP,
    STA := EQCFG.C.STA,
    T_PRESTART := EQCFG.T_PRESTART
);
IF (cmdStart AND EQCFG.C.STA.RMTREADY AND NOT cmdStop) OR (bLRUN AND NOT bRMT)  THEN
    CSTRT.V :=	TRUE;
ELSIF cmdStop OR NOT EQCFG.C.STA.RMTREADY AND NOT bLRUN THEN
    CSTRT.V :=	FALSE;
END_IF;

//=================================== Статистика
IF sys.PLCCFG.PLS.P1S AND EQCFG.C.STA.STRTD THEN
    EQCFG.MTHR := EQCFG.MTHR + 1;
END_IF;
IF (EQCFG.C.STEP1 = 2 AND STEP1_PREV <> 2) THEN
    EQCFG.STRSCNT := EQCFG.STRSCNT + 1;
END_IF;

//================================== робота з буфером
REQBUF_READ := cmdLoadToBuf; (*запит на заповнення буферу*)
IF REQBUF_READ THEN
    EQBUF.ID := ID;
    EQBUF.REQID := EQBUF.REQID + 1;
    IF EQBUF.REQID >= 16#7FFF_FFFF THEN
        EQBUF.REQID :=1;
    END_IF
    EQBUF.CMD :=0;
    EQBUF.PRM[0] := EQCFG.PRM;
    EQBUF.HASH := F_EQBUF_HASH(EQBUF);
    EQBUF.RESPID := EQBUF.REQID;
END_IF
cmdWriteFromBuf	:= EQBUF.CMD = 16#0011;
REQBUF_WRITE :=
    cmdWriteFromBuf
    AND (EQBUF.ID = ID)
    AND (EQBUF.REQID <> EQBUF.RESPID)
    AND (EQBUF.HASH = F_EQBUF_HASH(EQBUF));
IF REQBUF_WRITE THEN
    EQCFG.PRM := EQBUF.PRM[0];
    EQBUF.CMD := 0;
    EQBUF.RESPID := EQBUF.REQID;
END_IF

// ================================== HMI
EQHMI.ID := ID;
// iovars
// Команди  https://github.com/pupenasan/PFw2/blob/main/codex-skills/pfw2-development/references/lvl2-types/drv.md
EQCMD_TO_VAR (1,0,1,EQHMI.CMD, RDY.STA, R0,D0,W0, EQCFG.C);
EQCMD_TO_VAR (2,0,1,EQHMI.CMD, RUN.STA, R0,D0,W0, EQCFG.C);
EQCMD_TO_VAR (3,0,1,EQHMI.CMD, QYS.STA, R0,D0,W0, EQCFG.C);
EQCMD_TO_VAR (4,0,1,EQHMI.CMD, RMT.STA, R0,D0,W0, EQCFG.C);
EQCMD_TO_VAR (5,0,1,EQHMI.CMD, LRUN.STA, R0,D0,W0, EQCFG.C);
//
EQCMD_TO_VAR (7,0,1,EQHMI.CMD, CSTRT.STA, R0,D0,W0, EQCFG.C);



EQCFG.C.ALM.AL3 := FALSE;
EQCFG.C.STA.FRC := FALSE;
EQCFG.C.STA.DSBL := FALSE;

VAR_TO_EQSTAIO (1,RDY.STA, EQHMI.IOSTA1, EQCFG.C);
VAR_TO_EQSTAIO (2,RUN.STA, EQHMI.IOSTA1, EQCFG.C);
VAR_TO_EQSTAIO (3,QYS.STA, EQHMI.IOSTA1, EQCFG.C);
VAR_TO_EQSTAIO (4,RMT.STA, EQHMI.IOSTA1, EQCFG.C);
VAR_TO_EQSTAIO (5,LRUN.STA, EQHMI.IOSTA1, EQCFG.C);
//
VAR_TO_EQSTAIO (7,CSTRT.STA, EQHMI.IOSTA1, EQCFG.C);

//скидання команд
EQCFG.C.CMD := sys.EQ_CMD_ZERO;
EQHMI.CMD := 0;
EQHMI.STA := 0;
EQHMI.STA.0 := EQCFG.C.STA.STRTD; 	// у роботі
EQHMI.STA.1 := EQCFG.C.STA.STRTING; 	// запускається
EQHMI.STA.2 := EQCFG.C.STA.STPING; 	// зупиняється
EQHMI.STA.3 := EQCFG.C.STA.STPD; 	// зупинений
EQHMI.STA.4 := FALSE;	//
EQHMI.STA.5 := FALSE;	//
EQHMI.STA.6 := EQCFG.C.STA.PRESTART; // передпускова затримка

EQHMI.STA.8 := NOT EQCFG.C.STA.QYS; 	// вікдлючене жвилення по місцю QYS
EQHMI.STA.9 := NOT EQCFG.C.STA.RDY; 	// немає жвилення на щиті QF1
EQHMI.STA.10 := NOT EQCFG.C.STA.RMT; 	// відключено за місцем
EQHMI.STA.11 := EQCFG.C.STA.MAN; 	// ручний режим зі SCADA
EQHMI.STA.12 := EQCFG.C.STA.FRC; 	// є форсовані канали
EQHMI.STA.13 := EQCFG.C.STA.BLCK; 	// заблокований
EQHMI.STA.14 := NOT EQCFG.C.STA.RMTREADY; 	// не готовий до керування з PLC/SCADA
EQHMI.STA.15 := EQCFG.C.STA.DSBL;

EQHMI.STA.16 := EQCFG.C.ALM.AL1; 	// є критична тривога 0x00010000
EQHMI.STA.17 := EQCFG.C.ALM.AL2; 	// є попредження 0x00020000
EQHMI.STA.18 := EQCFG.C.ALM.AL3; 	// є помилка наналу 0x00040000
EQHMI.STA.19 := EQCFG.C.ALM.SPD; 	// помилка по швидкості 0x00080000
EQHMI.STA.20 := EQCFG.C.ALM.NSTRT; 	// не запустився(немає зз з контактора) 0x00100000
EQHMI.STA.21 := EQCFG.C.ALM.NSTP; 	// не зупинився(немає зз з контактора) 0x00200000
EQHMI.STA.22 := EQCFG.C.ALM.LSAH; 	// помилка по підпору 0x00400000
EQHMI.STA.23 := FALSE; 	// високий струм - попередження
EQHMI.STA.24 := FALSE; 	// критично високий струм
EQHMI.STA.25 := EQCFG.C.ALM.USTP; 	// довільна зупинка / RUN зник без команди STOP
EQHMI.STA.26 := FALSE; //
EQHMI.STA.27 := FALSE; //
EQHMI.STA.28 := FALSE; //
EQHMI.STA.29 := FALSE; //
EQHMI.STA.30 := EQCFG.C.ALM.FLWBLCK; // блокування за потоком
EQHMI.STA.31 := FALSE; //

HMI.EQBUF := EQBUF;

EQ_TO_PLCSTAT (alcrit_prev := alcrit_prev, alwrn_prev := alwrn_prev, albad_prev := albad_prev, EQC:= EQCFG.C);
END_FUNCTION_BLOCK
