[PFw2](../README.md) > [procedural control](README_EN.md) > [List of entities](program_entities_en.md)

# PROC_MACH is a phase lifecycle handler

[English](proc_mach_en.md) | [Українська](proc_mach_uk.md)

> [Equipment procedural control contract](README_EN.md). Recipe control and routing are deferred.

## Purpose and use

The shared driver handles equipment phase status, typical commands, indication, and timing checks. It allows the process phase to focus on equipment actions without repeating the same lifecycle processing.

The equipment phase has separate internal memory, external representation, and application parameters. A recipe or operator request starts the job, and the actual states of the equipment confirm its result. The numerical representation and fields of the training Batch interface CMD/STA/MODE are not identical to this contract.

**Status.** Description of the available component; example tested by static analysis of export from 12 November 2026.

## Data and interface

Table 1. External arguments.

| Direction | The argument | Contents |
| --- | --- | --- |
| IN_OUT | CFG: PROC_CFG | Internal phase data. |
| IN_OUT | HMI: PROC_HMI | External command and status posting. |

Dependencies: SYS.PLCCFG.STA.SCN1, SYS.PLCCFG.TQ and STAPRC_TO_DWORD. The nominal INT-result in the body is not assigned; it is not a success or current state contract.

## Behavior

The engine handles the first scan, partially filters HMI commands, combines them with program requests, and handles mode changes. CMD_ABORT before CASE converts STEP1 to 11. The state branch is executed next, followed by STA generation, command cleanup, HMI publication, and time updates.

`STA.ALM` indicates any alarm of the procedural element. `PROC_MACH` computes it as `TMINERR OR TMAXERR` and copies it to bit 10 of `PROC_HMI.STA`. This overwrites any application alarm written before the call. After the call, the application may OR its own alarm conditions into the freshly computed flag. In that case, update bit 10 from the final value in the same scan, preserving all other bits.

See [CMDPRC](cmdprc_en.md) for acknowledgment sources. After processing, `PROC_MACH` clears `CFG.CMD.ACK`.

The general acknowledgment rule applies to alarms originating in a procedural element. Command `16#2004` acknowledges alarms and clears latched causes, including `TMINERR` and `TMAXERR`. Returning to `IDLE` alone does not clear them. Acknowledgment leaves the procedural state, step and accumulated time unchanged. If a cause remains active on re-evaluation, include it again in `STA.ALM` and update bit 10 of `PROC_HMI.STA`.

The earlier `PROC_MACH` example clears both timing errors in `IDLE`. To implement the contract, handle acknowledgment before clearing the received command and replace the automatic clearing in `IDLE`.

An equipment procedural element contributes its own alarms to the `AREA` of the equipment it belongs to. As with equipment, each active group at a source contributes once per scan. If a phase merely reports a pump alarm, only the pump contributes that alarm. If the phase also detects that its own execution time has exceeded the limit, the phase is the source of that separate condition.

The summary flag `STA.ALM` alone cannot distinguish alarm categories or sources. The built-in process alarms are `TMINERR` and `TMAXERR`. The developer defines any additional causes. By default, `STA.ALM` for the element's own alarms counts as `AL1`. Either or both timing errors contribute one count per scan to `CNTALM` in the element's `AREA`. Projects may change the classification. If `STA.ALM` combines different groups or sources, calculate each group's contribution from the element's own causes. Aggregation of procedural alarms by `AREA` has not yet been tested.

Table 2. Actual transitions of main branches; the list reflects the order of checks.

| Current state | Terms and objectives |
| --- | --- |
| 1 IDLE | START AND ENBL → 13 |
| 13 STARTING | STARTING_CMPLT → 2; regular completion → 14; HOLD → 5; STOP → 9 |
| 2 RUNNING | regular completion → 14; PAUSE → 3; HOLD → 5; STOP → 9 |
| 14 COMPLETING | COMPLETING_CMPLT → 8; STOP → 9; software START → 13 |
| 3 PAUSING | PAUSING_CMPLT → 4; HOLD → 5; STOP → 9; standard completion → 14 |
| 4 PAUSED | RESUME → 2; regular completion → 14; HOLD → 5; STOP → 9 |
| 5 HOLDING | HOLDING_CMPLT → 6; STOP → 9; standard completion → 14 |
| 6 HELD | RESTART → 7; STOP → 9; standard completion → 14 |
| 7 RESTARTING | RESTARTING_CMPLT or regular completion first → 2; HOLD → 5; STOP → 9; regular completion later → 14 |
| 8 COMPLETE | RESET → 1 |
| 9 STOPPING | STOPPING_CMPLT or service termination → 10; software START → 13 |
| 10 STOPPED | RESET → 1 |
| 11 ABORTING | ABORTING_CMPLT or T_STEP2>3000 or service termination → 12 |
| 12 ABORTED | RESET or START → 1 |

The "status completion" here is a local CMD_CMPLT formed from CFG.CMD.RUNING_CMPLT or HMI-code 9. A single CASE has independent IFs running, so a later true entry can overwrite an earlier one. The table describes the actual code, not the recommended universal priority matrix.

The time increment is (TQ-T_PREV)*1000. T_STEP1 accumulates only with the final RUNNING, resets in IDLE/HELD; T_STEP2 is accumulated outside of idle time and reset during transitions. HMI gets the time before the current addition. AMINENBL/AMAXENBL checks catch timing errors without automatic STOP/HOLD.

## Application rules

By default, `CMPLT` can trigger a transition to `COMPLETING` only from `RUNNING`, `PAUSED` and `HELD`. In `PAUSED` and `HELD`, completion requires no prior `RESUME` or `RESTART`.

The `PROC_MACH` example also allows this transition from `STARTING`, `PAUSING`, `HOLDING` and `RESTARTING`. This can interrupt the current state algorithm, so the developer explicitly defines any such exceptions in the project.

By default, accept `START` only in `IDLE`. In `COMPLETING` and `STOPPING`, it does not interrupt completion or stopping. The developer may explicitly define project-specific exceptions for these two states. In the example, a programmatic `START` takes the procedure directly from `COMPLETING` or `STOPPING` to `STARTING`, or from `ABORTED` to `IDLE`. All three transitions differ from the default rule.

When commands arrive together, consider only those permitted in the current state. Their priority from highest to lowest is `ABORT → STOP → HOLD → PAUSE → CMPLT → RESUME/RESTART`. In `PAUSED`, `CMPLT` takes priority over `RESUME`. In `HELD`, it takes priority over `RESTART`. In either case, select `COMPLETING` unless a higher-priority command applies. This rule adds no transitions and does not rank other commands.

Prefer selecting one transition per PROC_MACH call before executing any transition actions. In RUNNING, simultaneous STOP and CMPLT select STOPPING. The rejected completion must not set TMINERR.

In the example, a later CMPLT check in HELD can override STOP. ABORT sets STEP1 = 11 before CASE, so the HELD branch is skipped. This deviates from the agreed priority.

The `ENCMD_*` flags must reflect the transitions allowed from the current state for the actions assigned to the HMI buttons. For a multifunction button, check the action it performs in that state.

For both program and HMI commands, `START` from `IDLE`, `RESUME` from `PAUSED` and `RESTART` from `HELD` require `CMD.ENBL = TRUE`. In `COMPLETE`, `STOPPED` and `ABORTED`, `RESET` is independent of `CMD.ENBL`. Apply the same rule to `STA.ENCMD_START` based on the current action of HMI button code 1. In `RUNNING`, both program and HMI commands can request `PAUSE` regardless of `CMD.ENBL`. Loss of permission alone does not initiate a pause.

**Example deviation.** When `CMD.ENBL = FALSE`, the input filter rejects code 1 even for `RESET`, although dedicated code 4 still permits a reset. At the end of the call, the engine computes `STA.ENCMD_START` from state alone. Programmatic `RESUME` and `RESTART` and their respective HMI codes 2 and 5 bypass the `CMD.ENBL` check. When `CMD.ENBL = FALSE`, the example clears `STA.ENCMD_PAUSE` before checking HMI code 3, so it rejects the request even in `RUNNING`. The programmatic `CFG.CMD.PAUSE` remains available. This differs from the contract.

In `MAN` and `SEMI`, neither acceptance of `NEXT` nor HMI button availability (`STA.ENCMD_NEXT`) depends on `CMD.ENBL`. The procedure’s application logic checks whether the transition to the specific step is permitted. This allows an operator to advance through shutdown steps manually after losing permission to start.

**Example deviation.** When `CMD.ENBL = FALSE`, `PROC_MACH` clears `STA.ENCMD_NEXT` even though `PROC_TRANS_A` accepts `NEXT` without checking this permission. Button availability can therefore depend on call order.

**Implementation defect in the `PROC_MACH` example.** The state machine allows `STOP` to trigger `RESTARTING → STOPPING`, but the expression for `CFG.STA.ENCMD_STOP` omits `CFG.STA.RESTARTING`. In `RESTARTING` the HMI filter therefore clears command code 7 before evaluating `CMD_STOP`. The programmatic command `CFG.CMD.STOP` bypasses this filter. To correct the defect, include `OR CFG.STA.RESTARTING` in the expression for `CFG.STA.ENCMD_STOP`.

**Incorrect `CFG.STA.ENCMD_HOLD` calculation.** In `STARTING` and `RESTARTING`, the state machine accepts `HOLD` but the filter rejects HMI command code 6. In `COMPLETING`, the filter accepts that command even though no transition to `HOLDING` exists. To match the state machine, add `STARTING` and `RESTARTING` to the enable condition and remove `COMPLETING`.

**Note.** The project defines how each transition is implemented, taking into account process actions, synchronization with other procedural elements and SCADA/HMI event logging requirements. No common minimum duration applies to transitional states. In the example, `T_STEP2 > 3000` is one of several alternative conditions for leaving `ABORTING`. The transition may occur earlier, so an HMI polling periodically can miss this state.

Call after process logic once per cycle for individual CFG. Commands must be delivered to the clearing. The conditions of the accident and loss of readiness are formed by the phase. Show the operator the content of the wait; if a log is required, ensure that transitions are captured by a separate mechanism.

## Implementation example

The earlier example uses the `ID` argument only to populate `CFG.ID`. With the [default PROC_CFG](proc_cfg_en.md#implementation-example), omit that argument from the engine declaration and calls and omit the assignments to `CFG.ID` and `CFG.CLSID`.

The example reproduces the corresponding mechanism of the proven basis of Machine Expert. Comments shortened, design of ST agreed; technological names in adapted fragments are conditional. This text is not a compilation or execution protocol. Dependencies on types and services must be provided by the application.

```st
FUNCTION PROC_MACH : INT
VAR_INPUT
    ID : UINT;
END_VAR
VAR_IN_OUT
    CFG : PROC_CFG;
    HMI : PROC_HMI;
END_VAR
VAR
    CMD_ABORT : BOOL;
    CMD_HOLD : BOOL;
    CMD_PAUSE : BOOL;
    CMD_RESET : BOOL;
    CMD_RESTART : BOOL;
    CMD_RESUME : BOOL;
    CMD_START : BOOL;
    CMD_STOP : BOOL;
    CMD_CMPLT : BOOL;
    T_STEPHMI : UINT;
    dt1 : UDINT;
END_VAR

CFG.ID:=ID;
CFG.CLSID := 16#3000;
IF sys.PLCCFG.STA.SCN1 THEN
    CFG.STEP2 := 0;
    CFG.STEP1 := 1;
END_IF

IF NOT CFG.CMD.ENBL THEN
   CFG.STA.ENCMD_START:=FALSE;
   CFG.STA.ENCMD_PAUSE:=FALSE;

   CFG.STA.ENCMD_CANCEL:=FALSE;
   CFG.STA.ENCMD_NEXT:=FALSE;
   CFG.STA.ENCMD_OK:=FALSE;
END_IF

IF NOT (
 (HMI.CMD=1 AND CFG.STA.ENCMD_START)
 OR HMI.CMD=2
 OR (HMI.CMD=3 AND CFG.STA.ENCMD_PAUSE)
 OR (HMI.CMD=4 AND CFG.STA.ENCMD_RESET)
 OR HMI.CMD=5
 OR (HMI.CMD=6 AND CFG.STA.ENCMD_HOLD)
 OR (HMI.CMD=7 AND CFG.STA.ENCMD_STOP)
 OR HMI.CMD =8
 OR HMI.CMD=9
 OR HMI.CMD>10)
     THEN
     HMI.CMD:=0;
END_IF

CMD_ABORT := CFG.CMD.ABORT OR HMI.CMD=8;
CMD_HOLD := CFG.CMD.HOLD OR HMI.CMD=6;
CMD_PAUSE :=CFG.CMD.PAUSE OR HMI.CMD=3;
CMD_RESET :=CFG.CMD.RESET OR HMI.CMD=4 OR HMI.CMD=1;
CMD_RESTART := CFG.CMD.RESTART OR HMI.CMD=5 OR HMI.CMD=1;
CMD_RESUME :=CFG.CMD.RESUME OR HMI.CMD=2 OR HMI.CMD=1;
CMD_START :=CFG.CMD.START OR HMI.CMD=1;
CMD_STOP :=CFG.CMD.STOP OR HMI.CMD=7;
CMD_CMPLT := CFG.CMD.RUNING_CMPLT OR HMI.CMD=9;

CASE HMI.CMD OF
 16#0102:
  CFG.STA.MAN:= FALSE;
  CFG.STA.SEMI:=FALSE;
 16#0103:
  CFG.STA.MAN:= TRUE;
  CFG.STA.SEMI:=FALSE;
 16#104:
  CFG.STA.MAN:= NOT CFG.STA.MAN;
  CFG.STA.SEMI:=FALSE;
 16#105:
  CFG.STA.MAN:= FALSE;
  CFG.STA.SEMI:=TRUE;
END_CASE

dt1 := (SYS.PLCCFG.TQ - CFG.T_PREV)*1000;

IF CMD_ABORT THEN CFG.STEP1:=11; END_IF
CASE CFG.STEP1 OF
 0:
   CFG.STEP1:=1;
 1:
      CFG.T_STEP1:=0; CFG.STA.TMAXERR:=FALSE; CFG.STA.TMINERR:=FALSE;
    IF CMD_START AND CFG.CMD.ENBL THEN
       CFG.STEP1:=13; CFG.STEP2:=13000; CFG.T_STEP2:=0;
    END_IF
    IF CFG.STEP2<1000 OR CFG.STEP2>1999 THEN
       CFG.STEP2:=1000;
    END_IF
 13:
    IF CFG.STEP2<13000 OR CFG.STEP2>13999 THEN
       CFG.STEP2:=13000;
    END_IF
    IF CFG.CMD.STARTING_CMPLT THEN
       CFG.STEP1:=2;CFG.STEP2:=2000;
       CFG.T_STEP2:=0;
    END_IF
    IF CMD_CMPLT THEN
       CFG.STEP1:=14;CFG.STEP2:=14000;
       CFG.T_STEP2:=0;
        IF CFG.PRM.AMINENBL AND CFG.T_STEP1<CFG.TMIN THEN
           CFG.STA.TMINERR:=TRUE;
        END_IF
    END_IF
    IF CMD_HOLD THEN
        CFG.STEP1:=5; CFG.STEP2:=5000;
        CFG.T_STEP2:=0;
    END_IF
    IF CMD_STOP THEN
        CFG.STEP1:=9; CFG.STEP2:=9000;
    CFG.T_STEP2:=0;
    END_IF
    IF CMD_ABORT THEN
        CFG.STEP1:=11; CFG.STEP2:=11000;
        CFG.T_STEP2:=0;
    END_IF
 2:
    IF CFG.STEP2<2000 OR CFG.STEP2>2999 THEN
       CFG.STEP2:=2000;
    END_IF
    IF CMD_CMPLT THEN
       CFG.STEP1:=14;CFG.STEP2:=14000;
       CFG.T_STEP2:=0;
        IF CFG.PRM.AMINENBL AND CFG.T_STEP1<CFG.TMIN THEN
           CFG.STA.TMINERR:=TRUE;
        END_IF
    END_IF
    IF CMD_PAUSE THEN
        CFG.STEP1:=3; CFG.STEP2:=3000;
        CFG.T_STEP2:=0;
    END_IF
    IF CMD_HOLD THEN
        CFG.STEP1:=5; CFG.STEP2:=5000;
        CFG.T_STEP2:=0;
    END_IF
    IF CMD_STOP THEN
        CFG.STEP1:=9; CFG.STEP2:=9000;
        CFG.T_STEP2:=0;
    END_IF
    IF CMD_ABORT THEN
        CFG.STEP1:=11; CFG.STEP2:=11000;
        CFG.T_STEP2:=0;
    END_IF
    IF CFG.PRM.AMAXENBL AND CFG.T_STEP1>=CFG.TMAX THEN
       CFG.STA.TMAXERR:=TRUE;
    END_IF
14:
    IF CFG.STEP2<14000 OR CFG.STEP2>14999 THEN
       CFG.STEP2:=14000;
    END_IF
    IF CFG.CMD.COMPLETING_CMPLT THEN
       CFG.STEP1:=8; CFG.STEP2:=8000;
       CFG.T_STEP2:=0;
    END_IF
    IF CMD_STOP THEN
        CFG.STEP1:=9; CFG.STEP2:=9000;
        CFG.T_STEP2:=0;
    END_IF
    IF CMD_ABORT THEN
        CFG.STEP1:=11;CFG.STEP2:=11000;
        CFG.T_STEP2:=0;
    END_IF
    IF CMD_START THEN
       CFG.STEP1:=13;CFG.STEP2:=13000;
       CFG.T_STEP2:=0;
    END_IF
3:
    IF CFG.STEP2<3000 OR CFG.STEP2>3999 THEN
       CFG.STEP2:=3000;
    END_IF
    IF CFG.CMD.PAUSING_CMPLT THEN
       CFG.STEP1:=4;CFG.STEP2:=4000;
       CFG.T_STEP2:=0;
    END_IF
    IF CMD_HOLD THEN
        CFG.STEP1:=5; CFG.STEP2:=5000;
        CFG.T_STEP2:=0;
    END_IF
    IF CMD_STOP THEN
        CFG.STEP1:=9; CFG.STEP2:=9000;
        CFG.T_STEP2:=0;
    END_IF
    IF CMD_CMPLT THEN
        CFG.STEP1:=14; CFG.STEP2:=14000;
        CFG.T_STEP2:=0;
    END_IF
    IF CMD_ABORT THEN
        CFG.STEP1:=11;CFG.STEP2:=11000;
        CFG.T_STEP2:=0;
    END_IF
4:
   CFG.CMD.PAUSING_CMPLT:=FALSE;
    IF CFG.STEP2<4000 OR CFG.STEP2>4999 THEN
       CFG.STEP2:=4000;
    END_IF
   IF CMD_RESUME THEN
        CFG.STEP1:=2;CFG.STEP2:=2000;
        CFG.T_STEP2:=0;
   END_IF
   IF CMD_CMPLT THEN
        CFG.STEP1 := 14; CFG.STEP2:=14000;
        CFG.T_STEP2:=0;
   END_IF
    IF CMD_HOLD THEN
        CFG.STEP1:=5; CFG.STEP2:=5000;
        CFG.T_STEP2:=0;
    END_IF
    IF CMD_STOP THEN
        CFG.STEP1:=9;CFG.STEP2:=9000;
        CFG.T_STEP2:=0;
    END_IF
    IF CMD_ABORT THEN
        CFG.STEP1:=11;CFG.STEP2:=11000;
        CFG.T_STEP2:=0;
    END_IF
5:
    IF CFG.STEP2<5000 OR CFG.STEP2>5999 THEN
       CFG.STEP2:=5000;
    END_IF
    IF CFG.CMD.HOLDING_CMPLT THEN
       CFG.STEP1:=6; CFG.STEP2:=6000;
       CFG.T_STEP2:=0;
    END_IF
    IF CMD_STOP THEN
        CFG.STEP1:=9; CFG.STEP2:=9000;
        CFG.T_STEP2:=0;
    END_IF
    IF CMD_CMPLT THEN
        CFG.STEP1:=14; CFG.STEP2:=14000;
        CFG.T_STEP2:=0;
    END_IF
    IF CMD_ABORT THEN
        CFG.STEP1:=11;CFG.STEP2:=11000;
        CFG.T_STEP2:=0;
    END_IF
6:
   CFG.T_STEP1:=0;
    IF CFG.STEP2<6000 OR CFG.STEP2>6999 THEN
       CFG.STEP2:=6000;
    END_IF
    IF CMD_RESTART THEN
        CFG.STEP1:=7;CFG.STEP2:=7000;
        CFG.T_STEP2:=0;
    END_IF
    IF CMD_STOP THEN
        CFG.STEP1:=9;CFG.STEP2:=9000;
        CFG.T_STEP2:=0;
    END_IF
    IF CMD_CMPLT THEN
        CFG.STEP1:=14; CFG.STEP2:=14000;
        CFG.T_STEP2:=0;
    END_IF
    IF CMD_ABORT THEN
        CFG.STEP1:=11;CFG.STEP2:=11000;
        CFG.T_STEP2:=0;
    END_IF
    IF CMD_CMPLT THEN
       CFG.STEP1:=14;CFG.STEP2:=14000;
       CFG.T_STEP2:=0;
    END_IF
7:
    IF CFG.STEP2<7000 OR CFG.STEP2>7999 THEN
       CFG.STEP2:=7000;
    END_IF
    IF CFG.CMD.RESTARTING_CMPLT  OR CMD_CMPLT THEN
       CFG.STEP1:=2;CFG.STEP2:=2000;
       CFG.T_STEP2:=0;
    END_IF
    IF CMD_HOLD THEN
        CFG.STEP1:=5; CFG.STEP2:=5000;
        CFG.T_STEP2:=0;
    END_IF
    IF CMD_STOP THEN
        CFG.STEP1:=9; CFG.STEP2:=9000;
        CFG.T_STEP2:=0;
    END_IF
    IF CMD_CMPLT THEN
        CFG.STEP1:=14; CFG.STEP2:=14000;
        CFG.T_STEP2:=0;
    END_IF
    IF CMD_ABORT THEN
        CFG.STEP1:=11;CFG.STEP2:=11000;
        CFG.T_STEP2:=0;
    END_IF
8:
    IF CFG.STEP2<8000 OR CFG.STEP2>8999 THEN
       CFG.STEP2:=8000;
    END_IF
    IF CMD_RESET THEN
        CFG.STEP1:=1; CFG.STEP2:=1000;
        CFG.T_STEP2:=0;
    END_IF
9:
    IF CFG.STEP2<9000 OR CFG.STEP2>9999 THEN
       CFG.STEP2:=9000;
    END_IF
    IF CMD_ABORT THEN
        CFG.STEP1:=11;CFG.STEP2:=11000;
        CFG.T_STEP2:=0;
    END_IF
    IF CFG.CMD.STOPPING_CMPLT OR CMD_CMPLT THEN
       CFG.STEP1:=10;CFG.STEP2:=10000;
       CFG.T_STEP2:=0;
    END_IF
    IF CMD_START THEN
       CMD_STOP:=FALSE;
       CFG.STEP1:=13;CFG.STEP2:=13000;
       CFG.T_STEP2:=0;
    END_IF
10:
   CFG.CMD.STOPPING_CMPLT:=FALSE;
    IF CFG.STEP2<10000 OR CFG.STEP2>10999 THEN
       CFG.STEP2:=10000;
    END_IF
    IF CMD_RESET THEN
        CFG.STEP1:=1;CFG.STEP2:=1000;
        CFG.T_STEP2:=0;
    END_IF
 11:
    IF CFG.STEP2<11000 OR CFG.STEP2>11999 THEN
       CFG.STEP2:=11000;
    END_IF
    IF CFG.CMD.ABORTING_CMPLT OR CFG.T_STEP2>3000  OR CMD_CMPLT THEN
       CFG.STEP1:=12;CFG.STEP2:=12000;
       CFG.T_STEP2:=0;
    END_IF
12:
    IF CFG.STEP2<11000 OR CFG.STEP2>11999 THEN
       CFG.STEP2:=11000;
    END_IF
    IF CMD_RESET OR CMD_START THEN
        CFG.STEP1:=1;CFG.STEP2:=1000;
        CFG.T_STEP2:=0;
    END_IF
ELSE
   CFG.STEP1:=0;CFG.STEP2:=0;
END_CASE

CFG.STA.IDLE:=(CFG.STEP1=1);
CFG.STA.RUNNING:=(CFG.STEP1=2);
CFG.STA.PAUSING:=(CFG.STEP1=3);
CFG.STA.PAUSED:=(CFG.STEP1=4);
CFG.STA.HOLDING:=(CFG.STEP1=5);
CFG.STA.HELD:=(CFG.STEP1=6);
CFG.STA.RESTARTING:=(CFG.STEP1=7);
CFG.STA.COMPLETE:=(CFG.STEP1=8);
CFG.STA.STOPPING:=(CFG.STEP1=9);
CFG.STA.STOPPED:=(CFG.STEP1=10);
CFG.STA.ABORTING:=(CFG.STEP1=11);
CFG.STA.ABORTED:=(CFG.STEP1=12);
CFG.STA.STARTING:=(CFG.STEP1=13);
CFG.STA.COMPLETING:=(CFG.STEP1=14);
CFG.STA.WRK :=CFG.STA.RUNNING OR CFG.STA.STARTING OR CFG.STA.COMPLETING OR CFG.STA.RESTARTING;
CFG.STA.NOTWRK :=CFG.STA.COMPLETE OR CFG.STA.STOPPED OR CFG.STA.ABORTED OR CFG.STA.IDLE;

CFG.STA.ENCMD_START:= CFG.STA.ABORTED OR CFG.STA.STOPPED OR CFG.STA.COMPLETE OR CFG.STA.HELD OR CFG.STA.PAUSED OR CFG.STA.IDLE;
CFG.STA.ENCMD_PAUSE:= CFG.STA.RUNNING;
CFG.STA.ENCMD_RESET:= CFG.STA.STOPPED OR CFG.STA.ABORTED OR CFG.STA.COMPLETE;
CFG.STA.ENCMD_HOLD:= CFG.STA.RUNNING OR cfg.STA.PAUSING OR cfg.STA.PAUSED OR cfg.STA.COMPLETING;
CFG.STA.ENCMD_STOP:= CFG.STA.STARTING OR CFG.STA.RUNNING OR CFG.STA.COMPLETING OR CFG.STA.PAUSING OR CFG.STA.PAUSED OR CFG.STA.HOLDING OR CFG.STA.HELD;

CFG.STA.ALM := CFG.STA.TMINERR OR CFG.STA.TMAXERR;
CFG.STA.ENBL := CFG.CMD.ENBL;

CFG.CMD.ABORT := FALSE;
CFG.CMD.HOLD := FALSE;
CFG.CMD.PAUSE := FALSE;
CFG.CMD.RESET := FALSE;
CFG.CMD.RESTART := FALSE;
CFG.CMD.RESUME := FALSE;
CFG.CMD.START := FALSE;
CFG.CMD.STOP := FALSE;

CFG.CMD.PAUSING_CMPLT:= FALSE;
CFG.CMD.RUNING_CMPLT:= FALSE;
CFG.CMD.HL_RUNNING_CMPLT:= FALSE;
CFG.CMD.RESTARTING_CMPLT:= FALSE;
CFG.CMD.HOLDING_CMPLT:= FALSE;
CFG.CMD.STOPPING_CMPLT:= FALSE;
CFG.CMD.ABORTING_CMPLT:= FALSE;
CFG.CMD.STARTING_CMPLT:= FALSE;
CFG.CMD.COMPLETING_CMPLT:= FALSE;

HMI.CMD:=0;
HMI.STA:=STAPRC_TO_DWORD (CFG.STA);
HMI.T_STEP1:=CFG.T_STEP1;
HMI.STEP1 :=CFG.STEP1;

IF NOT (CFG.STA.IDLE) THEN
   HMI.T_STEP2 :=CFG.T_STEP2;
ELSE
   HMI.T_STEP2 := 0;
END_IF
HMI.STEP2 :=CFG.STEP2;

CFG.T_PREV := SYS.PLCCFG.TQ;

IF CFG.STEP1=2 THEN
   CFG.T_STEP1:=CFG.T_STEP1+ dt1;
    IF CFG.T_STEP1>16#7fffffff THEN CFG.T_STEP1:=16#7fffffff;END_IF
END_IF

CFG.T_STEP2:=CFG.T_STEP2+dt1;
IF CFG.T_STEP2>16#7fffffff THEN CFG.T_STEP2:=16#7fffffff;END_IF

IF CFG.STA.IDLE THEN
   CFG.T_STEP2 := 0;
END_IF
END_FUNCTION
```

## Features and limits

A second base means a discreteness of 1000ms, even though the units of the timers are milliseconds. After resuming the pause, the step becomes 2000; arbitrary position is not automatically restored. ENBL does not mask all HMI commands; software START in STOPPING/COMPLETING has a separate branch not tested by this permission.

ABORTED falsely normalizes STEP2 to the range 11000…11999. The previous assignment of ABORT only sets STEP1; the previous T_STEP2 may affect the timeout of ABORTING already in this call. The application feature of technological alarm in STA.ALM overlaps OR time errors. Limiting timers after addition is not a complete proof of non-overflow. These are obvious features and defects of the base; no code correction was performed.

[Commands](cmdprc_en.md), [status](staprc_en.md), [deviation](implementation_en.md).

## Checks

The criteria and procedures for this component are given in [the plan of inspections of procedural components](../tests/procedural_components_en.md). Integration scenarios — in [in general](../tests/procedural_control_en.md). Runtime checks were not performed during description preparation.
