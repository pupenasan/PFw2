# Class TASK: task

[English](task_en.md) | [Українська](task_uk.md)




> Historical draft. This document does not define the current PFw2 contract; see the [main documentation](../../../README.md) for current rules.


**CLSID=16#011x**

## General description

Represents a problem model in the context of which the processing of program elements is called. It is implemented through the function block `TASKFN`, which is called by the task for which it is responsible and the corresponding element of the array `TASK`.   

Not intended to be exchanged with the HMI, all necessary information is read and written by the `PLCFN` function, which provides coordination and exchange with the HMI.

## A note about the 2 version

In PACFramework version 1, TASK did not exist, all functions were implemented in function PLC. 

## TASKFN functional requirements

The processing function `TASKFN` provides the following functions for the entities processed in the context of the task:  

- confirmation of broadcast commands (passes through itself a broadcast command for one cycle) issued by PLC
- fixes the first scan of the task - sets the corresponding bit in 1 for one cycle during the first scan
- implements bit pulses and meanders that can be used in the same task (TASK) where the function is launched
- shows the beginning of the hour, day, 
- counts the number of alarms, manual VM states, forcings, etc. by zones, starting from 0 to `A` 
- shows current (last task time and maximum in ms)

## Requirements for the implementation of the interface and the user program

`TASKFN` should be implemented as a functional block because it is necessary to save intermediate data. At the input INOUT, it accepts the argument `TASK`. Each PLC task must have its own `TASKFN` call with a `TASK` variable transfer. `TASK` variables are supposed to be an array.

The processing function `TASKFN` must be run at the beginning of each task. This is necessary for the correct processing of the status and alarm bits. 

```pascal
TASKCFN0 (TASKS[0]);
```

## Structure and variable TASK

`A` - number of zones - 1 

Table 1. Structure and variable TASK

| name          | type/bit                  | descr                                                        |      | note                        |
| ------------- | ------------------------- | ------------------------------------------------------------ | ---- | --------------------------- |
| ID            | UINT                      | The unique number of the task, the same number in the array of tasks. It is set in `PLCFN` at the first scan of the main task. <br />0 is the main cyclic/periodic task in which `PLCFN` is started, the others are chosen arbitrarily | M    |                             |
| STA           | ARRAY [0...A] of TASK_STA | A bit set of type TASK_STA                                    | M    | `A` = `кількість зон` - `1` |
|               | BLK                       | =1 – there is at least one blocked VM for the entire PAC, issued from `PLCFN` |      |                             |
|               | ALDIS                     | =1 – there is at least one disabled alarm for the entire PAC, issued from `PLCFN` |      |                             |
|               | DBLCKALL                  | =1 - all drives are unlocked for the entire PAC, issued from `PLCFN` |      |                             |
|               | FRC                       | =1 – at least one variable forced (or manual mode) at any level for the entire PAC, set from `PLCFN` |      |                             |
|               | SMLALL                    | =1 – all in simulation mode, forces all CM to switch to simulation mode on all PAC, displayed with `PLCFN` |      |                             |
|               | SML                       | =1 – at least one object in simulation mode for the entire PAC, exhibited from `PLCFN` |      |                             |
|               | DISP                      | =1 – at least one element in manual control mode for all PAC, issued from `PLCFN` |      |                             |
|               | FRC1                      | =1 – at least one forced variable (level 1) for the entire PAC, set from `PLCFN` |      |                             |
|               | FRC0                      | =1 – at least one forced variable (level 0) for the entire PAC, set from `PLCFN` |      |                             |
|               | SCN1                      | =1 – the first task scan after starting PAC in RUN              |      |                             |
|               | CMDACK                    | =1 when a command is received is reset to 0 before parsing as confirmation of the command, the command has gone through the entire task cycle and has been received by all |      |                             |
|               | ALM                       | =1, there is at least one emergency level alarm for the entire PAC, issued from `PLCFN` |      |                             |
|               | NWALM                     | =1, a new emergency level alarm in the task (CM is set, `TASKFN` is reset) |      |                             |
|               | WRN                       | =1, there is at least one warning level alarm for the entire PAC, issued from `PLCFN` |      |                             |
|               | NWWRN                     | =1, a new warning level alarm in the task (CM is set, `TASKFN` is reset) |      |                             |
|               | BAD                       | =1, there is at least one inauthenticity alarm for the entire PAC, issued from `PLCFN` |      |                             |
|               | NWBAD                     | =1, a new inauthenticity alarm in the task (CM is issued, `TASKFN` is reset) |      |                             |
| CMD           | UINT                      | Commands from HMI - are received from `PLCFN` only if they are non-zero, see the list of commands. in `PLCFN` | M    |                             |
| PLS           | PLS                       | A set of pulse bits                                       | M    |                             |
|               | P100MS                    | pulse for one cycle of the task with a periodicity of 100 ms (will work adequately only for cycles <50ms) |      |                             |
|               | P200MS                    | 200ms (will only work adequately for <100ms cycles)      |      |                             |
|               | P500MS                    | 500ms (will only work adequately for cycles <250ms)      |      |                             |
|               | P1S                       | 1 p                                                          |      |                             |
|               | P2S                       | 2 p                                                          |      |                             |
|               | P5S                       | 5 p                                                          |      |                             |
|               | P10S                      | 10 p                                                         |      |                             |
|               | P60S                      | 1 min                                                         |      |                             |
|               | M1S                       | meander with a period of 1 s (0.5 s + 0.5 s) is displayed with `PLCFN` |      |                             |
|               | M2S                       | meander with a period of 2 s (1 s + 1 s) is displayed with `PLCFN`    |      |                             |
|               | NEWMIN                    | =1 (for one task cycle) – the beginning of the minute                   |      |                             |
|               | NEWHR                     | =1 (for one cycle of the task) - the beginning of the hour                    |      |                             |
|               | NEWDAY                    | =1 (for one task cycle) – the beginning of the day |      |                             |
| CNTALM        | ARRAY [0...A] of UINT     | the number of active alarms "accident" at the end of the task          | O    |                             |
| CNTWRN        | ARRAY [0...A] of UINT     | the number of active alarm "warnings" at the end of the task    | O    |                             |
| CNTBAD        | ARRAY [0...A] of UINT     | the number of active "unreliability" alarms at the end of the task | O    |                             |
| CNTMAN        | ARRAY [0...A] of UINT     | the number of VMs in manual mode at the end of the task               | O    |                             |
| CNTFRC0       | ARRAY [0...A] of UINT     | the number of forced LVL0 objects at the end of the task          | O    |                             |
| CNTFRC1       | ARRAY [0...A] of UINT     | the number of forced LVL1 objects at the end of the task          | O    |                             |
| CNTBLK        | ARRAY [0...A] of UINT     | the number of blocked VMs at the end of the task                   | O    |                             |
| CNTALDIS      | ARRAY [0...A] of UINT     | the number of disabled alarms at the end of the task                | O    |                             |
| CNTDISP       | ARRAY [0...A] of UINT     | the number of VMs in manual dispatch control mode at the end of the task | O    |                             |
| CNTSML        | ARRAY [0...A] of UINT     | number of objects in simulation mode                         | O    |                             |
| CNTMNBX       | ARRAY [0...A] of UINT     | the number of VMs in manual mode from the control panel at the end of the task | O    |                             |
| CNTALM_ACUM   | ARRAY [0...A] of UINT     | accumulator of the number of active alarms "accident"               | O    |                             |
| CNTWRN_ACUM   | ARRAY [0...A] of UINT     | accumulator of the number of active alarms "warnings"         | O    |                             |
| CNTBAD_ACUM   | ARRAY [0...A] of UINT     | accumulator of the number of active alarm "unreliability"      | O    |                             |
| CNTMAN_ACUM   | ARRAY [0...A] of UINT     | storage of the number of VMs in manual mode                    | O    |                             |
| CNTFRC0_ACUM  | ARRAY [0...A] of UINT     | accumulator of the number of forced objects LVL0               | O    |                             |
| CNTFRC1_ACUM  | ARRAY [0...A] of UINT     | accumulator of the number of forced objects LVL1               | O    |                             |
| CNTBLK_ACUM   | ARRAY [0...A] of UINT     | accumulator of the number of blocked VMs                        | O    |                             |
| CNTALDIS_ACUM | ARRAY [0...A] of UINT     | accumulator of the number of disabled alarms                     | O    |                             |
| CNTDISP_ACUM  | ARRAY [0...A] of UINT     | storage of the number of VMs in manual (dispatcher control) mode | O    |                             |
| CNTSML_ACUM   | ARRAY [0...A] of UINT     | accumulator of the number of objects in the simulation mode             | O    |                             |
| CNTMNBX_ACUM  | ARRAY [0...A] of UINT     | storage of the number of VMs in manual mode from the control panel at the end of the task | O    |                             |
| TSK_LTIME     | UINT                      | current (last) task time in milliseconds, calculated from outside `TASKFN` | O    |                             |
| TSK_MAXTIME   | UINT                      | maximum task time in milliseconds, calculated from outside `TASKFN` | O    |                             |
| TQ            | UDINT                     | total time from the beginning of the 1th controller cycle (in seconds) - set from `PLCFN` | M    |                             |
| TQM           | UDINT                     | total operating time of the PLC since the first start-up (in minutes) - set with `PLCFN` | O    |                             |
| TQMS          | UDINT                     | millisecond counter, reset at start or after overflow, for each task separately; <br /> can be the only one for everyone, if you provide accurate pulse counting in the most frequently called task, then it is billed with `PLCFN` | M    |                             |
| TQMS_PREV     | UDINT                     | value of the millisecond counter in the previous call of the task | M    |                             |
| NOW           | ARRAY[0..5] of INT        | current time astronomical time: <br />NOW[0] seconds<br />NOW[1] hour, <br />NOW[2] minute <br />NOW[3] month, <br />NOW[4] day; <br />NOW[5] year, | O    | billed with `PLCFN`     |

## Testing `TASKFN`

This section describes the procedure for testing the function of the TASK in manual and/or automated mode. 

### List of tests

Table 2. List of tests

| Number | Name                                                 | When to check                        | Place of inspection   |
| ----- | ----------------------------------------------------- | -------------------------------------- | ----------------- |
| 1     | first scan                                           | after implementing the function               | simulator, PLC    |
| 2     | bit pulses                                       | after implementing the function together with PLCFN | simulator, PLC    |
| 3     | pulses of the beginning of the hour, day                         | after implementing the function together with PLCFN | simulator, PLC    |
| 4     | counters (alarm and others)                           | after implementing the function together with PLCFN | simulator or PLC |
| 5     | displaying the minimum and maximum cycle time | after implementing the function together with PLCFN | PLC               |
| 6     | reset commands after one cycle                      | after implementing the function               | simulator or PLC |

### 1 First scan test

The idea of the test involves determining that the bit is triggered once only at the beginning of the task scan. It is necessary to check on several tasks. Test variables must retain their values ​​when the PLC is stopped (retain). 

- before starting the check, the PLC must be in STOP
- before calling the PLCFN function, the cycle counter variable `TST.C_TSKS[0]` must be incremented (where the index is the number of the task being tested), which before starting the PLC must =0
- after calling function PLCFN provided that bit `SCN1=TRUE`:
  - increment variable `TST.C1_TSKS[0]` (number of "first cycle" calls) to 1 
  - assign to the variable `TST.NB_TSK[0] := TST.C_TSKS[0]` (the last cycle number when the first cycle bit is activated)

```pascal
TST.C_TSKS[0] := TST.C_TSKS[0] + 1;
TASK0_FN_DB (TASK:=SYS.TASKS[0]);
if SYS.TASKS[0].STA.SCN1 then
   TST.C1_TSKS[0] := TST.C1_TSKS[0] + 1;
   TST.NB_TSK[0] := TST.C_TSKS[0];
end_if;
```

- after starting the PLC, `TST.CCLS[0]` should increase, and `TST.SCN1CLC[0]=1`, `TST.NBCLC[0]=1`

Table 3. 1 First scan test

| step | action to check                       | result                                                    |
| ---- | --------------------------------------- | ------------------------------------------------------------ |
| 1    | reset the test variables to zero if necessary |                                                              |
| 2    | run PLC (simulator)                |                                                              |
| 3    | check the variables                       | `TST.C_TSKS[0]` increases, `TST.C1_TSKS=1, TST.NB_TSK=1`  |
| 4    | stop the PLC                            | counters will freeze                                      |
| 5    | start the PLC                           | `TST.C_TSKS[0]` increases, `TST.C1_TSKS=2, TST.NB_TSK=значення при зупинці + 1` |

### 2 Bit pulse test

- The operation of bit pulses `P100MS`, `P200MS`, `P500MS`, `P1S`, `P2S`, `P5S`, `P10S`, `P60S` is checked. The pulses must be triggered for one cycle with the specified frequency. Given the attachment to equipment, the correctness of work can be guaranteed only on real iron.
- Rechecking should be done after the implementation of the entire user program, since the volume of the program affects the cycle time. 

- One test counter `TST_P100MS`, `TST_P200MS`, `TST_P500MS`, `TST_P1S`, `TST_P2S`, `TST_P5S`, `TST_P10S`, `TST_P60S` is entered for each pulse. An additional variable `TST_PLSON` is also introduced, which provides the test interval. This variable is enabled to start the test and is disabled automatically when the test is stopped. 


- For testing, the variable `TQ` is used as a time indicator. But it will be more accurate to use the system time. The passage of 121 p. is checked. The approximate number of activations is estimated, taking into account the error.


If the number of pulses differs from the figure in the table below:

- check the correct implementation
- if the implementation is correct, then obviously the cycle time is longer than 2 bit pulse intervals, it is necessary to evaluate the feasibility of using these bits in the user program or check them on a real PLC (if a simulator was used before this)    

Table Test indicators for bit pulses.

Table 4. 2 Bit pulse test

| Counter  | Value (may vary) |
| ---------- | ---------------------------- |
| TST_P100MS | 1210                         |
| TST_P200MS | 605                          |
| TST_P500MS | 240                          |
| TST_P1S    | 120-121                      |
| TST_P2S    | 60                           |
| TST_P5S    | 24                           |
| TST_P10S   | 12                           |
| TST_P60S   | 2                            |

```pascal
PLCFN(PLC);
if TST_PLSON then
  if PLC.P100MS then TST_P100MS := TST_P100MS+1; end_if; 
  if PLC.P200MS then TST_P200MS := TST_P200MS +1; end_if;
  if PLC.P500MS then TST_P500MS := TST_P500MS +1; end_if;
  if PLC.P1S then TST_P1S := TST_P1S +1; end_if;
  if PLC.P2S then TST_P2S := TST_P2S +1; end_if;
  if PLC.P5S then TST_P5S := TST_P5S + 1; end_if;
  if PLC.P10S then TST_P10S := TST_P10S + 1; end_if;
  if PLC.P60S then TST_P60S := TST_P60S + 1; end_if;
  if PLC.TQ-TEST_TQPREV>=121 then 
     TST_PLSON:=false;
  end_if; 
else 
  TEST_TQPREV := PLC.TQ;
end_if;
```

Table 5. 2 Bit pulse test

| step | action to check                                       | result                                               |
| ---- | ------------------------------------------------------- | ------------------------------------------------------- |
| 1    | reset the test variables to zero if necessary                 |                                                         |
| 2    | start the PLC (simulator), set `TST_PLSON:=TRUE;` |                                                         |
| 3    | check the variables                                       | the result should be as in the table of test indicators |

### 3 Hour and day start pulse test

This test requires changing the time value in the PLC or simulator.

The `NEWHR` hour change check is checked at the first minute (triggers once per first minute), the `NEWDAY` day - at the first minute of the first hour of the day (triggers once per first minute). 

The variable `TST_CHHRCNT` is increased by 1 when the hour changes, `TST_CHDAYCNT` when the day changes.

### 4 Test counters 

All alarm bits as well as status bits must be reset after calling the function. The "_PERM" variables (`STA_PERM` and `ALM1_PERM`) retain their value until the next function call.

All counters must be reset.

### 5 Minimum and maximum cycle time display test

Check the coincidence of the minimum and maximum values of the task time.



### 6 Reset commands after one cycle

Check the completion of commands during one cycle of the task. This is required to intercept broadcast commands. 

After calling the function, the counter when `PLC.CMD<>0` is inserted. If the counter increases by 1 after each change to a non-zero value `TASKS[0].CMD` of the command call, everything is fine. 

```
IF "SYS".TASKS[0].CMD <> 0 THEN
    "TST".C_CMD[0] := "TST".C_CMD[0] + 1;
END_IF;
```
