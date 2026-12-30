
[English](aivar_en.md) | [Українська](aivar_uk.md)




> Historical draft. This document does not define the current PFw2 contract; see the [main documentation](../../../README.md) for current rules.

## Class AIVAR: analog process input variable 

**CLSID=16#1030**

function block, at least one instance per task





## Testing 

General requirements for testing are given in the document classes LVL1. Only special tests that differ from general ones are given here.

### List of tests

Table 1. List of tests

| Number | Name                                         | When to check          | Notes |
| ----- | --------------------------------------------- | ------------------------ | -------- |
| 1     | Commands for writing to the buffer                      | after implementing the function |          |
| 2     | Changing parameters and writing from the buffer            | after implementing the function |          |
| 3     | Changes to the logical channel number                 | after implementing the function |          |
| 4     | Algorithm TTL                                  | after implementing the function |          |
| 5     | Work in unforced mode                 | after implementing the function |          |
| 6     | Work in forced mode                   | after implementing the function |          |
| 7     | Sending broadcast commands for deforcing | after implementing the function |          |
| 8     | Operation in simulation mode                      | after implementing the function |          |
| 9     | Zoom function                          | after implementing the function |          |
| 10    | Filter function                            | after implementing the function |          |
| 11    | Decommissioning a variable              | after implementing the function |          |





### 1 Binding commands to the buffer

Table 2. 1 Binding commands to the buffer

| Number | Action to check                                            | Expected result                                         | Notes |
| ----- | ------------------------------------------------------------ | ------------------------------------------------------------ | -------- |
| 1     | Change STA.X15:=1 for one of the variables AIVAR_HMI           | VARBUF should load all content AIVAR_CFG<br />for AIVAR_HMI should STA.X15 = 0 <br />for AIVAR_HMI, AIVAR_CFG and VARBUF should STA.12(INBUF)=1 |          |
| 2     | Change the value of the physical channel AICH to which the technological variable is tied (for example, force) | the corresponding value will change in AVAR_HMI.VAL, AIVAR_CFG.VAL and VARBUF.VAL |          |
| 3     | Change STA.X15:=1 for another variable AIVAR_HMI               | the entire contents of AIVAR_CFG of another variable should be loaded into VARBUF |          |
| 4     | Change one of the configuration fields in VARBUF, for example VARBUF.CHID, and execute the command to write to the buffer (used to update the values) VARBUF.CMD:=16#100 | the changed variable VARBUF.CHID should change to its previous value |          |



### 2 Changing parameters and writing from the buffer

Table 3. 2 Changing parameters and writing from the buffer

| Number | Action to check                                            | Expected result                                         | Notes |
| ----- | ------------------------------------------------------------ | ------------------------------------------------------------ | -------- |
| 1     | Change STA.X15:=1 for one of the variables AIVAR_HMI           | VARBUF should load all content AIVAR_CFG<br />for AIVAR_HMI should STA.X15 = 0 <br />for AIVAR_HMI, AIVAR_CFG and VARBUF should STA.12(INBUF)=1 |          |
| 2     | Change one of the configuration fields in VARBUF, for example VARBUF.T_FLT, and execute the write command from the buffer VARBUF.CMD:=16#101 | the new value should appear in the variable AIVAR_CFG.T_FLT |          |
| 3     | Repeat step 2 for another parameter                           |                                                              |          |
|       |                                                              |                                                              |          |



### 3 Changes to the logical channel number

Table 4. 3 Changes to the logical channel number

| Number | Action to check                                            | Expected result                                         | Notes |
| ----- | ------------------------------------------------------------ | ------------------------------------------------------------ | -------- |
| 1     | Change STA.X15:=1 for one of the variables AIVAR_HMI           | VARBUF should load all content AIVAR_CFG<br />for AIVAR_HMI should STA.X15 = 0 <br />for AIVAR_HMI, AIVAR_CFG and VARBUF should STA.12(INBUF)=1 |          |
| 2     | Change the value of VARBUF.CHID to an arbitrary value within the existing physical channels and to the value of a free channel, <br /> and execute the write command from the buffer VARBUF.CMD:=16#101 | the variable AIVAR_CFG.CHID should display the new value, and VARBUF.MSG should display a message about the successful writing of the parameter VARBUF.MSG = 200 |          |
| 3     | Change the value of VARBUF.CHID to an arbitrary value within the existing physical channels and to the value of the occupied channel, <br /> and execute the write command from the buffer VARBUF.CMD:=16#101 | in the variable AIVAR_CFG.CHID the value should not change, VARBUF.CHID should return to the correct value, and VARBUF.MSG should display a busy channel error message VARBUF.MSG = 403 |          |
| 4     | Change the value of VARBUF.CHID to an arbitrary value that exceeds the limits of the existing physical channels, <br /> and execute the write command from the buffer VARBUF.CMD:=16#101 | in the variable AIVAR_CFG.CHID the value should not change, VARBUF.CHID should return to the correct value, and VARBUF.MSG should display a non-existent channel error message VARBUF.MSG = 404 |          |
| 5     | Activate the parameter static addressing of parameters AIVAR_CFG.PRM.STATICMAP:=1, which makes it impossible to change the logical channel number. <br />Change the value of VARBUF.CHID to an arbitrary value within the existing physical channels and to the value of a free channel, <br />and execute the write command from the buffer VARBUF.CMD:=16#101 | in the variable AIVAR_CFG.CHID the value should not change, VARBUF.CHID should return to the previous value, and VARBUF.MSG should display a message about static channel addressing VARBUF.MSG = 405 |          |
|       |                                                              |                                                              |          |





### 4 Algorithm TTL

Table 5. 4 Algorithm TTL

| Number | Action to check                                            | Expected result                                         | Notes |
| ----- | ------------------------------------------------------------ | ------------------------------------------------------------ | -------- |
| 1     | Check the value of the physical channel CHAI.VARID to which the test change AIVAR1 is bound | CHAI.VARID should show AIVAR1.ID, CHAI.STA_ULNK=1 and AIVAR1.STA.DLNK=1 |          |
| 2     | Write the value AIVAR1.CHID:=0                             | value AIVAR1.STA.DLNK=0 - the variable is not tied to the technological channel, <br />CHAI.VARID = 0 and CHAI.STA_ULNK=0 the technological variable is not tied to the channel |          |
| 3     | Write the previous value to AIVAR1.CHID                    | CHAI.VARID should show AIVAR1.ID, CHAI.STA_ULNK=1 and AIVAR1.STA.DLNK=1 |          |
| 4     | repeat the previous points for another technological variable   |                                                              |          |



### 5 Operation in unforced mode

Table 6. 5 Operation in unforced mode

| Number | Action to check                                            | Expected result                                         | Notes |
| ----- | ------------------------------------------------------------ | ------------------------------------------------------------ | -------- |
| 1     | Change STA.X15:=1 for one of the variables AIVAR_HMI           | VARBUF should load all content AIVAR_CFG<br />for AIVAR_HMI should STA.X15 = 0 <br />for AIVAR_HMI, AIVAR_CFG and VARBUF should STA.12(INBUF)=1 |          |
| 2     | Change the value of the physical channel AICH to which the technological variable is tied (for example, force) | the corresponding value will change in AIVAR_CFG.VRAW and VARBUF.VRAW and the scaled value will be displayed in AIVAR_CFG.VAL, VARBUF.VAL and AIVAR_HMI.VALPRCSTA2 |          |
| 3     | Change the value of the physical channel AICH to which the technological variable is tied to another (for example, force) | the corresponding value will change in AIVAR_CFG.VRAW and VARBUF.VRAW and the scaled value will be displayed in AIVAR_CFG.VAL, VARBUF.VAL and AIVAR_HMI.VAL |          |
| 4     | Adjust scaling parameters of ADC limit AIVARCFG.LORAW, AIVARCFG.HIRAW and measurement limit AIVARCFG.LOENG, AIVARCFG.HIENG |                                                              |          |
| 4     | Change the value of the physical channel AICH to which the technological variable is tied to another (for example, force) | From the scaled value should be reflected in the variables AIVARCFG.VAL and AIVARHMI.VAL. The scaled value must be displayed as a percentage (0-100%) in the high byte of the variable AIVARHMI.VALPRCSTA2. <br />Check the correct scaling in all variables mentioned above |          |
| 6     | Set parameter data source changes from outside, no scaling (for network and internal variables) AIVAR_CFG.PRM.NORAW to 1 and change the value of AIVAR_CFG.VAL to arbitrary | the value of AIVAR_CFG.VAL should appear in AIVAR_HMI.VAL and VARBUF.VAL |          |
| 7     | Change the value of the physical channel AICH to which the technological variable is tied to another (for example, force) | the corresponding value will change in AIVAR_CFG.VRAW and VARBUF.VRAW but will not appear in AIVAR_CFG.VAL, VARBUF.VAL and AIVAR_HMI.VAL |          |
| 8     | Set parameter data source changes from outside, no scaling (for network and internal variables) AIVAR_CFG.PRM.NORAW to 0 | the value from AIVAR_CFG.VRAW will be displayed scaled in AIVAR_CFG.VAL, VARBUF.VAL and AIVAR_HMI.VAL |          |



### 6 Operation in forced mode

Table 7. 6 Operation in forced mode

| Number | Action to check                                            | Expected result                                         | Notes |
| ----- | ------------------------------------------------------------ | ------------------------------------------------------------ | -------- |
| 1     | Change STA.X15:=1 for one of the variables AIVAR_HMI           | VARBUF should load all content AIVAR_CFG<br />for AIVAR_HMI should STA.X15 = 0 <br />for AIVAR_HMI, AIVAR_CFG and VARBUF should STA.12(INBUF)=1 |          |
| 2     | Send the command forcing VARBUF.CMD=16#0301             | bit STA.FRC must be equal to 1                            |          |
| 3     | Change the value of the physical channel AICH to which the technological variable is tied (for example, force) | the corresponding value will change in AIVAR_CFG.VRAW and VARBUF.VRAW but the listed value in AIVAR_CFG.VAL will not be written |          |
| 4     | Send the command 16#0001 (record the maximum range)     | the value of AIVAR_CFG.VAL should change to the maximum of the range |          |
| 5     | Send the command 16#0002 (write the minimum of the range)      | the value of AIVAR_CFG.VAL should change to the minimum of the range |          |
| 6     | Send the command 16#0003 (write the middle of the range)     | the value of AIVAR_CFG.VAL should change to the middle of the range |          |
| 7     | Change the value of `VARBUF.VALR`                               | the value of AIVAR_CFG.VAL should change to the specified value          |          |
| 8     | Send the deformation command VARBUF.CMD=16#0302           | bit STA.FRC must be equal to 0, AIVAR_CFG.VAL must take the scaled value from the physical channel |          |
| 9     | Send the switching command forcing 16#0300, repeat several times, leave in forcing mode | the STA.FRC bit must be reversed               |          |
| 10    | Put several variables into forcing mode                  | the STA.FRC bit of the corresponding variables must be equal to 1        |          |
| 11    | Check the values of variables PLC.STA_PERM and PLC.CNTFRC_PERM   | must PLC.STA_PERM.X11=1, PLC.CNTFRC_PERM equal to the number of forced variables |          |
| 12    | Remove all variables from the forcing mode                         | must PLC.STA_PERM.X11=0, PLC.CNTFRC_PERM=0               |          |
|       |                                                              |                                                              |          |
|       |                                                              |                                                              |          |
|       |                                                              |                                                              |          |



### 7 Sending broadcast commands for deformation

Table 8. 7 Sending broadcast commands for deformation

| Step number | Action to check                                            | Expected result                                         | Notes |
| ----------- | ------------------------------------------------------------ | ------------------------------------------------------------ | -------- |
| 1           | Put several variables into forcing mode                  | the STA.FRC bit of the corresponding variables must be equal to 1        |          |
| 2           | Check the values of variables PLC.STA_PERM and PLC.CNTFRC_PERM   | must PLC.STA_PERM.X11=1, PLC.CNTFRC_PERM equal to the number of forced variables |          |
| 3           | send a broadcast command to deforce all variables PLC.CMD=16#4302 | bit STA.FRC of all variables must be equal to 0, PLC.CNTFRC_PERM=0 |          |



### 8 Operation in simulation mode

Table 9. 8 Operation in simulation mode

| Number | Action to check                                            | Expected result                                         | Notes |
| ----- | ------------------------------------------------------------ | ------------------------------------------------------------ | -------- |
| 1     | Change STA.X15:=1 for one of the variables AIVAR_HMI           | VARBUF should load all content AIVAR_CFG<br />for AIVAR_HMI should STA.X15 = 0 <br />for AIVAR_HMI, AIVAR_CFG and VARBUF should STA.12(INBUF)=1 |          |
| 2     | Send the simulation enable command VARBUF.CMD=16#0311    | bit STA.SML must be equal to 1                            |          |
| 3     | Change the value of the physical channel AICH to which the technological variable is tied (for example, force) | the corresponding value in AIVAR_HMI.VAL, AIVAR_CFG.VAL and VARBUF.VAL should not change |          |
| 4     | Change the value of AIVAR_CFG.VAL to any value                   | the corresponding value will change in DIVAR_HMI.VAL and VARBUF.VAL, and the value from AICH will be ignored |          |
| 5     | Check the values of variables PLC.STA_PERM                     | bit about the presence of simulated objects PLC.STA_PERM.X14=1     |          |
| 6     | Send command to disable simulation VARBUF.CMD=16#0312     | bit STA.SML should be equal to 0<br />АIVAR_CFG. VAL will take the same value as AICH |          |
| 7     | Check the values of variables PLC.STA_PERM                     | bit about the presence of simulated objects PLC.STA_PERM.X14=0     |          |
|       |                                                              |                                                              |          |
|       |                                                              |                                                              |          |



### 9 Filter function

Table 10. 9 Filter function

| Number | Action to check                                            | Expected result                                         | Notes |
| ----- | ------------------------------------------------------------ | ------------------------------------------------------------ | -------- |
| 1     | Change the filter time value for test variable AIVAR_CFG.T_FLT to 10000 ms |                                                              |          |
| 2     | Change the value of the physical channel AICH to which the technological variable is tied (for example, force) | The value of АIVAR_CFG.VRAW will take the value of AICH.VAL, and the scaled value of the technological variable АIVAR_CFG.VAL should gradually (within the time set in the filtering parameter) change according to the value set in the channel |          |
| 3     | Repeat step 2 for another value of AIVAR_CFG.T_FLT             |                                                              |          |
|       |                                                              |                                                              |          |



### 11 Decommissioning the variable

Table 11. 11 Decommissioning the variable

| Number | Action to check                                            | Expected result                                         | Notes |
| ----- | ------------------------------------------------------------ | ------------------------------------------------------------ | -------- |
| 1     | Change the parameter AIVAR_CFG.PRM.LOLOENBL to 1, adjust the settings for triggering the alarm AIVAR_CFG.LOLOSP<br /> |                                                              |          |
| 2     | Change the value of the AICH channel to which the test variable is tied (for example, force) before the alarm is triggered | Bit AIVAR_CFG.STA.LOLO must be triggered,                  |          |
| 3     | Change parameter DIVAR_CFG.PRM.DSBL to 1                     | bit DIVAR_CFG.STA.ENBL will take the value 0 and alarm AIVAR_CFG.STA.LOLO will be reset <br /> AIVAR_CFG.VAL will take the value AIVAR_CFG.VRAW and the filtering and scaling algorithms will stop working |          |
| 5     | Change parameter DIVAR_CFG.PRM.DSBL to 0                     | bit DIVAR_CFG.STA.ENBL will assume the value 1, bit AIVAR_CFG.STA.LOLO will fire, the filtering and scaling algorithm will be activated, and normal variable processing will return |          |
|       |                                                              |                                                              |          |
|       |                                                              |                                                              |          |
|       |                                                              |                                                              |          |
|       |                                                              |                                                              |          |







AIVAR

AIVAR_ALCFG





## General description

The class implements the functions of processing raw analog input data and diagnostic information from the `AICH`. These features include:

- signal filtering, 
- linear scaling
- settings and processing of classic alarms 
- forcing management        

If there are to be differences in implementation, parameter bits or another CLSID should be used. 

If processing requires additional memory, it is worth using other functional blocks that are processed in a chain.

Selected classes:

- CLSID=16#1030 - classic analog input variable with INT/UINT numerical input processing
- CLSID=16#1031 - classic analog input variable with DINT numeric input processing
- CLSID=16#1032 - classic analog input variable with REAL numeric input processing



## General requirements for AIVAR functions

### Functional requirements 

#### Modes of operation

The AIVAR class must support the following modes (submodes):

- input processing/simulation
- unforced/forced

In any mode, the value from the linked channel `AICH` is written to `AIVAR.VRAW`.

**Normal** mode of operation of an instance of a class is a combination of "input processing" and "unforced mode" submodes. In this mode, the value of `AIVAR.VAL` depends on the value of channel `AIVAR.VRAW`, passing through processing functions such as filtering and scaling.

In **simulation** `STA.SML=TRUE` mode, the value of `AIVAR.VAL` depends on the external simulation algorithm and does not pass processing functions, it is changed by the upper-level CM (or an independent program). In other words, `AIVAR.VAL` is not changed by class algorithms except forcing. In the simulation mode, the state `STA.SML` of the channel tied to the variable also changes.

In **forcing** mode (`STA.FRC=TRUE`), `AIVAR.VAL` is changed only through HMI debug windows and has the highest priority. When the forcing bit is active, the `PLC_CFG.CNTFRC` counter is increased by 1.

For **network and internal** variables, which are allocated to a separate class, a mode is available when the data source is changed from the outside and is directly written to the value of `AIVAR.VAL` and does not go through processing functions. This mode is activated by parameter `AIVAR.PRM.NORAW`

#### Signal filtering

Filtering is implemented using the `A_FLTR` function. For filtering, a time filter is used - an aperiodic link of the 1st order. The filtering time is set by parameter `AIVAR.T_FLT`, which is set in ms. Also, for this filter to work, it is necessary to transfer the value of the time that has passed since the previous call of this function `dt`, and save the value from the previous processing cycle, which is stored in `AIVAR.VALPREV`.

#### **Signal Scaling**

Scaling is implemented using the linear function `SCALING`.  

For linear scaling, the raw (unscaled) value from `AIN`, input signal range (LORAW, HIRAW), output signal range (LOENG, HIENG) is used. It should be noted that the correctness of the range is checked at the beginning of the function - a NaN check and a check for the correctness of the ranges are performed.   

With square root dependence, the product of the square root of the raw value `AIVAR.VRAW` and the square root of the maximum value of the raw value `AIVAR.HIRAW` is used as raw data.

In the case of scaling by piecewise linear interpolation, an array of additional intermediate points VR can be used. These can be scaled values ​​at 20%, 40%, 60%, 80% of scale. Increasing the number of additional variables (which can be used not only for piecewise linear interpolation) increases the required memory, but affects the accuracy of interpolation. Memory (variables) for piecewise linear interpolation is allocated as needed (array OPTR).

The practice of using the frame has shown that in the case of displaying variables on the HMI in the form of a column, it is preferable to use a percentage value, rather than an absolute (engineering) value. This is due to the fact that the framework provides for the possibility of changing the value range, so the MIN and MAX scales will also change. In order not to store engineering MIN and MAX in SCADA/HMI, you can bind to a percentage value that will change as the scale range changes. Thus, in display tools that require absolute ranges (indicated by technological indicators), absolute values ​​(VAL) will be used, and where values ​​relative to the scale are needed, percentage values ​​(VALPROC) will be used. The presence of VALPROC in the HMI structure increases the number of SCADA/HMI tags, so its use should be justified.

The frame also provides for the use of the zero cut-off function, in which if when calculating the scaled value `AIVAR.VAL` a value smaller than the configured parameter `AIVAR.ZERO_CUT_VAL` is obtained, the variable `AIVAR.VAL` becomes equal to 0. This function is useful if the analog value is used to accumulate counter values ​​and the value from the flow meters is not zero, but close to zero, in which case a small error with each cycle of integration will lead to a significant difference between the counter readings.

#### Channel binding monitoring 

The value `STA.DLNK=TRUE` indicates the fact of binding to the channel.

#### Variable activity 

The variable activity parameter is defined by the expression `STA.ENBL = NOT PRM.DSBL AND DLNK`. If the variable `STA.ENBL=FALSE` is inactive, the functions do not work:

- transformation of the signal from the raw value: filtering, scaling
- simulation 
- diagnosis and alarm processing

Upper levels of the control hierarchy, specifically CM LVL2, must treat this variable as temporarily nonexistent (deprecated). For example, if the variable is responsible for the analog feedback sensor from the valve positioner, then the CM valve considers that the variable does not exist and can work according to the "no analog feedback" algorithm.   

#### Alarm processing

The alarm processing algorithm for variables of the AIVAR class provides the following functions:

-   list of states:
    -   alarm: interruption, LOLO, LO, normal state, HI, HIHI, overload
-   the presence of hysteresis (when exiting from a more critical alarm zone to a less critical one)
-   the presence of a configuration parameter (or parameters) of the time delay for triggering
-   the presence of a time delay for exiting from a more critical zone to a less critical one (this is necessary to record the occurrence of an alarm in HMI)

Below is a fragment of the state processing program for alarm, which is active only when the variable processing is active (`VARENBL`). Temporary variables (`tmpOVRLD`, `tmpBRK`, `tmpHI`, `tmpHIHI`, `tmpLO`, `tmpLOLO`) are the conditions for triggering the alarm, but do not generate them. The condition for triggering the alarm is its activity (`PRM_XXXENBL`) and a time delay. In this example, a simplified state machine is used, which does not provide a time delay for exiting the alarm zone, instead hysteresis (`AIVAR.HYST`) is used.

The hysteresis parameter `AIVAR.HYST` can be set in percentages or in units of measurement of the physical quantity - depending on the parameter `AIVAR.PRM.PARAISPROC`.

alarms of the AIVAR class are divided into two types: 

- technological warnings - LO, HI;
- technological alarm - LOLO, HIHI;

Emergency alarm is displayed as `AIVAR.STA.ALM=TRUE`, warning - `AIVAR.STA.WRN=TRUE`. When an alarm (front edge) or warning is triggered, the corresponding bit `PLC_CFG.NWALM` or `PLC_CFG.NWWRN` is set. While the alarm is active:

- the corresponding bit `PLC_CFG.ALM` or `PLC_CFG.WRN` respectively is set
- the `PLC_CFG.CNTALM` or `PLC_CFG.CNTWRN` counter is incremented by 1, respectively

> Historical image unavailable: file `media/2_9.png` is absent from the repository.

> Historical image unavailable: file `media/2_10.png` is absent from the repository.

_Fig. 2.9. Example of processing states for alarm_

#### Diagnostics of the measurement channel

The class provides for checking the reliability of the measurement channel in two ways:

- tracking the `AIVAR.STA.BRK` break alarm and `AIVAR.STA.OVRLD` short circuit alarm;

- diagnostics of the attached physical measurement channel `AICH.STA.BAD`.

With `AIVAR.PRM.QALENBL=TRUE`, the value of `AIVAR.STA.BAD` depends on the value of `AICH.STA.BAD` of the linked channel and the calculated open and short circuit alarms. 

`AIVAR.STA.BAD` is an inauthenticity alarm. When an alarm occurs (on the leading edge) `PLC_CFG.NWBAD=TRUE`. While alarm `AIVAR.STA.BAD` is active:

- the corresponding bit `PLC_CFG.ALM.BAD` is set 
- counter `PLC_CFG.CNTBAD` is incremented by 1 

Resetting the `AIVAR.PRM.QALENBL=FALSE` bit disables the alarm invalidity check function. 

`AIVAR.STA2.ASPD` signal rapid change warning and `AIVAR.STA2.AFRZ` signal hang warning can optionally be monitored. 

The `AIVAR.STA2.ASPD` signal rapid change warning will be activated if the value of the variable `AIVAR.VAL` changes more than the value specified in the parameter `AIVAR.VALPRV_ASPD` within 5 seconds.

The `AIVAR.STA2.AFRZ` signal rapid change warning will work if the value of the `AIVAR.VAL` variable does not change by the value specified in the `AIVAR.VALPRV_AFRZ` parameter within 20 seconds.



## Recommendations for use in HMI

An example of setting the functions of analog input variables on the HMI is shown in Fig.

> Historical image unavailable: file `../media/1_7_1.png` is absent from the repository.

Figure 1. An example of configuring the functions of analog input variables on the HMI.

## General requirements for the structure of variable classes

#### AIVAR_CFG
Table 12. AIVAR_CFG

| name           | type  | adr  | bit  | descr                                                        |
| -------------- | ----- | ---- | ---- | ------------------------------------------------------------ |
| STA            | UINT  | 2    |      | status bit assignment as `AIVAR_STA` can be used as a similar structure |
| STA_BRK        | BOOL  | 2    | 0    | =1 – Channel break                                            |
| STA_OVRLD      | BOOL  | 2    | 1    | =1 – short circuit or channel overload                            |
| STA_BAD        | BOOL  | 2    | 2    | =1 – The data is invalid                                       |
| STA_ALDIS      | BOOL  | 2    | 3    | =1 – alarm is decommissioned                         |
| STA_DLNK       | BOOL  | 2    | 4    | =1 – if tied to a channel                              |
| STA_ENBL       | BOOL  | 2    | 5    | =1 – variable is enabled                                          |
| STA_ALM        | BOOL  | 2    | 6    | =1 – active technological alarm and inactive BAD           |
| STA_LOLO       | BOOL  | 2    | 7    | =1 – Critically low value                                |
| STA_LO         | BOOL  | 2    | 8    | =1 – Low value                                         |
| STA_HI         | BOOL  | 2    | 9    | =1 – High value                                         |
| STA_HIHI       | BOOL  | 2    | 10   | =1 – Critically high value                                |
| STA_WRN        | BOOL  | 2    | 11   | =1 – active technological warning and inactive BAD and ALM |
| STA_INBUF      | BOOL  | 2    | 12   | =1 is a variable in the buffer                                         |
| STA_FRC        | BOOL  | 2    | 13   | =1 – Forcing mode                                        |
| STA_SML        | BOOL  | 2    | 14   | =1 – variable in simulation mode                               |
| STA_CMDLOAD    | BOOL  | 2    | 15   | =1 – the buffer loading command                            |
| VALPRCSTA2     | INT   | 3    |      | VALPROC: the highest byte contains the values from 0-100%, the lowest - bits STA2 |
| PRM            | UINT  | 4    |      | configuration parameters must be saved when the power is turned off |
| PRM_LOENBL     | BOOL  | 4    | 0    | =1 – alarm LO is activated                                      |
| PRM_HIENBL     | BOOL  | 4    | 1    | =1 – alarm HI is activated                                      |
| PRM_LOLOENBL   | BOOL  | 4    | 2    | =1 – alarm LOLO is activated                                    |
| PRM_HIHIENBL   | BOOL  | 4    | 3    | =1 – alarm HIHI is activated                                    |
| PRM_BRKENBL    | BOOL  | 4    | 4    | =1 – break alarm is activated                                  |
| PRM_OVRLENBL   | BOOL  | 4    | 5    | =1 – the overload alarm is activated                          |
| PRM_QALENBL    | BOOL  | 4    | 6    | =1 – the data quality check alarm is activated                  |
| PRM_DSBL       | BOOL  | 4    | 7    | =1 – the variable is not used                                       |
| PRM_PWLENBL    | BOOL  | 4    | 8    | =1 – piecewise linear interpolation is enabled (do not use together with TOTALON) |
| PRM_TOTALON    | BOOL  | 4    | 9    | =1 – integration enabled (do not use with PWLENBL) |
| PRM_SQRT       | BOOL  | 4    | 10   | =1 - Quadratic (square root) scaling is engaged   |
| PRM_PARAISPROC | BOOL  | 4    | 11   | =1 - setting parameters (hysteresis, insensitivity) are set in percent |
| PRM_AFRZENBL   | BOOL  | 4    | 12   | =1 - an active alarm of the insensitivity of the freeze control         |
| PRM_ASPDENBL   | BOOL  | 4    | 13   | =1 - speed control tolerance alarm is active              |
| PRM_STATICMAP  | BOOL  | 4    | 14   | =1 - static binding of channels                               |
| PRM_NORAW      | BOOL  | 4    | 15   | =1 - data source changes from outside, no scaling (for network and internal variables) |
| CHID           | UINT  | 5    |      | The logical number of the analog channel to which the variable is bound, 0 - no binding |
| LORAW          | INT   | 6    |      | Raw (unscaled) minimum value                      |
| HIRAW          | INT   | 7    |      | Raw (unscaled) maximum value                     |
| VAL            | REAL  | 8    |      | scaled value                                        |
| VALFRC         | REAL  | 10   |      | stores the forced value                                  |
| LOENG          | REAL  | 12   |      | Engineering (scaled) minimum value                   |
| HIENG          | REAL  | 14   |      | Engineering (scaled) maximum value                  |
| LOSP           | REAL  | 16   |      | Alarm setting HI                                           |
| HISP           | REAL  | 18   |      | Alarm setting LO                                           |
| LOLOSP         | REAL  | 20   |      | Alarm setting LOLO                                         |
| HIHISP         | REAL  | 22   |      | Alarm setting HIHI                                         |
| T_FLT          | UINT  | 28   |      | filtering time in milliseconds (filter - aperiodic link)   |
| T_DBAL         | UINT  |      |      | Delay time for alarm occurrence in 0.1 seconds            |
| STEP1          | UINT  | 38   |      | step number                                                  |
| T_STEP1        | UDINT | 40   |      | Continuous step time in ms                                       |

Additional parameters that are highlighted are connected as needed and are passed when calling the AIVAR_FN function.



#### Commands for the buffer (see buffer structure)
Table 13. Commands for the buffer (see buffer structure)

| attribute | type  | Description |
| ------- | ---- | ------------------------------------------------------------ |
| CMD     | UINT | Commands:<br />16#0001: record maximum range - only when forcing<br />16#0002: record minimum range - only when forcing<br />16#0003: record the middle of the range - only when forcing<br />16#0100: read the configuration<br/>16#0101: Write the configuration<br/>16#0102: record default values<br/>16#0160: InvertLOENBL<br/>16#0161: InvertHIENBL<br/>16#0162: InvertLOLOENBL<br/>16#0163: InvertHIHIENBL<br/>16#0300: switch to command<br/>16#0301: enable command<br/>16#0302: Shut Down Command<br/>16#0311: Transformation<br/>16#0312: remove simulation mode<br/> |



#### Work with the buffer

The function of working with a classic buffer should be implemented.

- It is recommended to use one buffer for all process variables.

- The fact that the buffer is occupied is checked by the equality of the class identifier `CLSID` and the identifier of the technological variable `ID`

- when capturing the buffer:

  - `VARBUF.STA = AIVAR_CFG.STA`
  - `AIVAR_CFG.CMD = VARBUF.CMD` if it is not zero (for the possibility of commands from another source)
  - reading the status bits of the physical channel of the technological variable `VARBUF.CH_STA = CHCFG.STA`.

- the configuration of the technological variable must be read into the buffer when receiving commands:

  - `STA.CMDLOAD=TRUE` status bits
  - updating the technological variable, which is already written in the buffer `VARBUF.CMD` = 16#0100; 

- the configuration of the technological variable must be written from the buffer when receiving commands:

  - `VARBUF.CMD` = 16#0101; 	

  

The function of working with parametric bidirectional buffers VARBUFIN<->VARBUFOUT should be implemented.

- Used 2 buffers: 
  - input `VARBUFIN` - used to process commands (if CLSID and ID are equal) and record information in the technological variable 
  - output `VARBUFOUT` - reading information from a technological variable is used when receiving a command to read from `VARBUFIN`
- Buffers are recommended to use one pair for all technological variables.
- The fact that the buffer is occupied is impossible, because the buffer is implemented through 2 buffer variables VARBUFIN and VARBUFOUT through which information passes for further transfer to the technological variable or the internal buffer of the HMI tool (by analogy with parameter exchange PKW in the PROFIDRIVE profile)
- the configuration of the technological variable must be read into the output buffer when:
  - equality of classes `AIVARCFG.CLSID=VARBUFIN.CLSID` , identifiers `AIVARCFG.ID=VARBUFIN.ID` and receiving a command from the input buffer `VARBUFIN.CMD=16#100 `
- the configuration of the technological variable must be written from the input buffer when:
  - equality of classes `AIVARCFG.CLSID=VARBUFIN.CLSID` , identifiers `AIVARCFG.ID=VARBUFIN.ID` and receiving a command from the input buffer `VARBUFIN.CMD=16#101 `



### Interface implementation requirements

INOUT

- `CHCFG` - the physical channel is tied to the technological variable
- `AIVARCFG` is the configuration part of the technological variable
- `AIVARHMI` - HMI part of the process variable
- provided that it is not possible to access external variables from the middle of functions, `PLC_CFG`, `VARBUF`, `VARBUFIN`, `VARBUFOUT` are passed; alternatively, other interfaces can be used for use within the `PLC_CFG` 



### Initialization of the technological variable during the first cycle of operation

Record ID, CHID, CHIDFL by default is executed as a result of execution of program section `initvars`. 

For each technological variable in `initvars`, there must be the following program fragment to record ID, CHID, CHIDFL

```
"VAR".AIVAR1.ID := 1001;   "VAR".AIVAR1.CHID := 1;    "VAR".AIVAR1.CHIDDF := 1;
```

Initialization is also performed inside the process variable processing function, as a result

- is assigned `AIVARCFG.CLSID:=16#1030;`
- process variable `AIVARCFG.PRM.DSBL := FALSE; ` is being activated 
- if the logical channel number is not specified - write the default value `AIVARCFG.CHID := AIVARCFG.CHIDDF;`
- the data quality check alarm is being activated.



### Requirements for the implementation of the user program

- Processing functions of technological variables must be called with each call of the task to which they are bound.

- At the first start (`PLC_CFG.SCN1`), the variable identifier `AIVAR_CFG.ID` and the logical channel number `AIVAR_CFG.CHID` must be initialized, 

```pascal
(*ініціалізація змінної на першому циклі обробки*)
IF "SYS".PLCCFG.S




```



###
