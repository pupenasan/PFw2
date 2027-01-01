# DRV is a drive mechanism

[English](drv_en.md) | [Українська](drv_uk.md)

## Purpose and basis of the example

DRV is an example of CM LVL2 for a drive mechanism with a discrete start command: pump, fan, auger or conveyor. The facility combines command acceptance, pre-launch warning, control, work evaluation, alarm, statistics and operator interface.

The ready-made `driveFB` is taken as a basis. Its algorithm, `drive_CFG` / `drive_HMI` types, and `driveSml` simulator are carried over from the verified export without changing the executable statements. The description refers to a discrete drive; there is no analog speed task in the `driveFB` interface. The related `driveAtvFB` and `driveAtsFB` have the same matrix of the main machine tested, but their additional functions are not transferred here.

General principles — [CM LVL2](lvl2_en.md), a method of describing behavior — [machines equipment](../general/FSM_EN.md), navigation — [examples LVL2](lvl2_examples_en.md).

## Interface and own data

`driveFB` has input `ID : UDINT`. Object data, HMI and signals are transmitted via `VAR_IN_OUT`. The memory of state, prestart, mode, alarm and statistics is stored in the data of the specific equipment. FB local boolean variables are intermediate calculations of the current call.

Table 1. Parameters VAR_IN_OUT of the driveFB handler

| Parameter | type | Purpose |
| --- | --- | --- |
| EQCFG | drive_CFG | Own data equipment, core, settings and statistics |
| EQHMI | drive_HMI | Operator command, status word and signal diagnostics |
| RMT | DIVAR | Remote control |
| LRUN | DIVAR | Local job request |
| QYS | DIVAR | Food / permit on site |
| CSTRT | DQVAR | Held start output |
| RUN | DIVAR | Confirmation of work |
| RDY | DIVAR | Readiness of the control circuit |

The handler activates RDY, RUN, QYS, RMT, and CSTRT. For LRUN, the engagement is set to `NOT EQCFG.PRM.3`. Field `drive_CFG.PRM : DWORD` is a parameter of this type and is not the same as the deprecated old `MACHCORE.PRM`.

The input and output data of the LVL1 are processed by their own functions. `driveFB` forms `CSTRT.V`, and for evaluation the automaton reads `CSTRT.STA.V`. These are different fields and different phases of the cycle: the graph should not be interpreted as an immediate reaction to the just received command HMI.

## Preparation of values for the automaton

For a normal enabled signal, the handler calculates the Boolean value as `STA.ENBL AND STA.V AND NOT STA.ALBAD`. In particular:

```st
bRUN := RUN.STA.ENBL AND RUN.STA.V AND NOT RUN.STA.ALBAD;
bCSTRT := CSTRT.STA.ENBL AND CSTRT.STA.V AND NOT CSTRT.STA.ALBAD;
```

In the column below `C = bCSTRT`, `R = bRUN`. There is no separate general flag Q, which stops all transitions due to poor quality. An unreliable signal gives a false Boolean score; service diagnostics is collected separately.

There are obvious configuration exceptions: dummy RDY, QYS and RMT give the corresponding permission to TRUE. If RDY, RUN and CSTRT are dummy at the same time, the values ​​of bRUN and bCSTRT are assumed equal to bQYS. This is the specific behavior of this example, not a general rule for a missing sensor in any CM.

## Operating state machine

This graph describes only the operational state of the drive. Modes, prelaunch, blocking and alarm are not its nodes. The automaton evaluates already available controls and confirmations. It does not form CSTRT or select a command source. Prestart, modes and alarm are processed separately.

Table 2. State driveFB

| Code | Condition | Public sign |
| --- | --- | --- |
| 0 | Initialization | None of the four operational features have yet been established |
| 1 | Stopped | STPD |
| 2 | Works | STRTD |
| 3 | It stops | STPING |
| 4 | Starts up | STRTING |

![Automatic ready-made drive driveFB](media/lvl2/driveFB-states_EN.svg)

Figure 1. driveFB operating state machine: initial and working transitions

Table 3. Complete list of driveFB transitions for states 0–4

| Rib | From where → where | condition |
| --- | --- | --- |
| T01 | 0 → 1 | NOT R |
| T02 | 0 → 2 | R |
| T12 | 1 → 2 | C AND R |
| T14 | 1 → 4 | C AND NOT R |
| T21 | 2 → 1 | NOT C AND NOT R |
| T23 | 2 → 3 | NOT C AND R |
| T31 | 3 → 1 | NOT C AND NOT R |
| T32 | 3 → 2 | C AND R |
| T41 | 4 → 1 | NOT C AND NOT R |
| T42 | 4 → 2 | C AND R |

These are two initial and eight working arrows. If neither condition is true for the current state, it is saved. In particular, for `C AND NOT R`, the state of 2 does not go back to 4: the disappearance of RUN during operation is processed by alarm USTP. Likewise, there are no direct transitions 3 → 4, 4 → 3 or 1 → 3. They should not be drawn by analogy with the universal classification C/R.

Processes the prepared matrix [MachEngFN](machengfn_en.md). At most one transition is performed per call; state time is reset on transition. The function returns the previous STEP1, and public tokens are formed from the new `EQCFG.C.STEP1`. In state 0, the driver clears the rows of transitions 1–7; the handler fills them in again on the next call.

## Commands, prelaunch and control

`EQCFG.C.CMD.START` and `STOP` are used for automatic mode. For manual mode, HMI transmits `16#2011` - start, `16#2012` - stop. Commands `16#2031`, `16#2032`, `16#2033` respectively enable manual mode, automatic mode or switch them. Local request LRUN is a separate control branch.

`cmdStop` combines the stop of the selected source and BLCK. `PRESTART_CTRL` skips automatic START without prestart. In manual mode, it starts the `T_PRESTART_SP` timeout, issues a one-cycle warning tone request, and after the timeout returns a start enable pulse. STOP, blocking or unreadiness cancel prestart. The feature PRESTART is not an additional step of the main state machine.

After an accepted start, CSTRT.V is held: in the absence of a new assignment condition, the previous value is not changed. This is a held output, not a self-pickup via STRTING/STRTD.

```st
IF (cmdStart AND EQCFG.C.STA.RMTREADY AND NOT cmdStop) OR (bLRUN AND NOT bRMT) THEN
    CSTRT.V := TRUE;
ELSIF cmdStop OR NOT EQCFG.C.STA.RMTREADY AND NOT bLRUN THEN
    CSTRT.V := FALSE;
END_IF;
```

Remote readiness forms `ReadyRmtCtrl` with RDY, QYS and RMT, taking into account dummy and idle signals. The specific order of calculations and the influence of the local branch are listed below among the implementation features.

## alarm and statistics

`EQ_ALM_MOTOR` is called after updating operational characteristics. It captures the causes and AL1 collects as their logical OR. In this handler, bSPDC is set to TRUE, bLSA is set to FALSE; the interface does not contain physical speed control and support signals.

Table 4. Drive control in call EQ_ALM_MOTOR

| The reason | Installation condition |
| --- | --- |
| NSTRT | STRTING, T_STEP1 > 2000 ms, no bRUN |
| NSTP | STPD or STPING, T_STEP1 > 2000 ms, bRUN active |
| USTP | STRTD, bCSTRT active, bRUN gone |
| FLWBLCK | STRTING or STRTD and the CMD.FLWBLCK command |
| SPD | STRTD, T_STEP1 > 5000 ms, no bSPDC; in this example bSPDC=TRUE |
| LSAH | STRTING or STRTD and bLSA; in this example, bLSA=FALSE |

The exact time limit is `>`, not `>=`. The timer is taken from the operational state, not from the added separate "fault proof" timer. Drops the reasons [EQALM_ACK](eqalm_ack_en.md) with unblock command `16#2007` or general command `16#7007`. After that, current conditions can set the cause again in the same call. This describes the earlier source shown below. The new contract selects broadcast acknowledgment and unblocking through independent bits 1 and 2 of `16#7010..16#7017`; `16#7007` is unsupported.

MTHR increments by one per pulse P1S in state STRTD: field units — seconds despite the name. STRSCNT is incremented upon actual entry into state 2; this is not the number of button presses START. Overflow, nonvolatility, and the full reset interface are not set by these operators.

## HMI, I/O and parametric buffer

RDY, RUN, QYS, RMT, LRUN and CSTRT have respectively I/O-numbers 1, 2, 3, 4, 5 and 7. Number 6 is not occupied in this example. This numbering is the same for signal commands and IOSTA1 packaging. ACK is delivered via EQCMD_TO_VAR before the command core cleanup.

The word HMI shows four operational states, PRESTART, power, mode, forcing, blocking, ready, idle signals, groups, and individual alarm causes. The specific bit positions are given in the full code below; they are the interface of this example, not the arbitrary LVL2. This type publishes `PRESTART` at `EQHMI.STA.6` and uses four of the six operational state bits `STA.0..5`.

Through [parameter buffer](../general/bufer_EN.md) command `16#0010` loads PRM into `PRM[0]`; command `16#0011` writes it back after checking ID, REQID/RESPID and HASH. `T_PRESTART_SP` is not buffered by this handler. The presence of a field in CFG does not mean that it is available through this exchange.

## Simulation

The main handler and `driveSml` share `ID`, `EQCFG`, `EQHMI`, `RMT`, `LRUN`, `QYS`, `CSTRT`, `RUN` and `RDY`. See [CM LVL2 simulation](lvl2_simulation_en.md). The example `driveSml` has a mirrored parametric interface and works with the same data. It sets SML to signals, sets RDY/QYS/RMT=TRUE, LRUN=FALSE and `RUN.V := CSTRT.V`. This way the model responds to the output and not to the private STEP1.

This is the simplest model with no lag, inertia, jamming or dropouts. Such scenarios require a separate model or managed test environment. The returned BOOL value of driveSml in the body is not assigned; it cannot be used as a sign of success.

## Features and deviations of implementation

The given code is saved as an existing example. The following observations are not recommended rules for all PFw2 objects:

- Automaton and Boolean evaluations are calculated to commands and new CSTRT.V. The state response depends on the subsequent processing of LVL1 and the order of calls.
- bAuto/bMan are calculated before MAN is changed by the HMI command; PRESTART_CTRL reads already updated STA.MAN. Because of this, different parts of the current call can see different phases of the mode change.
- blocking reads AL3 to its new assembly at the end of the handler. The new service state gets into this decision only on the next call.
- Condition `(bLRUN AND NOT bRMT)` is in the first branch of installation CSTRT.V. It can even take precedence over cmdStop or BLCK. This should not be described as an unconditional ban on any blocking.
- There are assignments to TRANS[5,0], [6,0], [7,0], but MachEngFN does not iterate over the 0 target. These lines do not provide the declared return from 5–7; they do not affect the working graph 0–4.
- dT1 is calculated after MachEngFN, which has already updated T_PREV, and FB is not used further on. The exact status depends on the time base; this expression is not an automaton timer.
- Buffer result READ and confirmation WRITE are not the same: clearing CMD after checking HASH changes the content for which the checksum was calculated. This should be taken into account by the customer under the buffer contract.

These locations require a separate fix solution. In this description, they are not fixed silently or changed in the source project.

## Implementation of ST and dependencies

[Complete driveFB.st](../codex-skills/pfw2-development/references/lvl2-types/examples/driveFB.st), [drive_CFG / drive_HMI types](../codex-skills/pfw2-development/references/lvl2-types/examples/drive-types.st), [driveSml.st](../codex-skills/pfw2-development/references/lvl2-types/examples/driveSml.st) and [four auxiliary handlers](../codex-skills/pfw2-development/references/lvl2-types/examples/drive-support.st) available as separate files. Connection and other dependencies — [examples LVL2](../examples/lvl2/README_EN.md).

Declarations have been restored from the structured export interface. References to a non-public document have been removed from comments, and outdated public references have been replaced with a link to an up-to-date type description; executable statements are left unchanged. This is a statically compiled example, not a new build or runtime test. Inspection plan — [separately in tests](../tests/lvl2_examples_en.md).

### Data structures

```st
TYPE drive_CFG :
STRUCT
    ID : UDINT;
    C : MACHCORE;
    CULTURE_ID : UINT;
    MTHR : UDINT;
    STRSCNT : UDINT;
    PRM : DWORD;
    T_PRESTART : UDINT;
    T_PRESTART_SP : UDINT := 5000;
END_STRUCT
END_TYPE

TYPE drive_HMI :
STRUCT
    ID : UDINT;
    STA : DWORD;
    IOSTA1 : DWORD;
    CMD : UINT;
    CULTUREID : UINT;
END_STRUCT
END_TYPE
```

### The driveFB handler

```st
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
```

### driveSml simulator

```st
FUNCTION driveSml : BOOL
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
    step1prev : UINT;
END_VAR

RMT.STA.SML := TRUE;
LRUN.STA.SML := TRUE;
QYS.STA.SML := TRUE;
CSTRT.STA.SML := TRUE;
RUN.STA.SML := TRUE;
RDY.STA.SML := TRUE;

RDY.V := TRUE;
QYS.V := TRUE;
RMT.V := TRUE;
LRUN.V := FALSE;
RUN.V := CSTRT.V;
END_FUNCTION
```
