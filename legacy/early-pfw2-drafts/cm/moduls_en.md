

# Class MODULES v2

[English](moduls_en.md) | [Українська](moduls_uk.md)




> Historical draft. This document does not define the current PFw2 contract; see the [main documentation](../../../README.md) for current rules.


## General description

For HMI, it is important to implement the so-called PLC maps (PLC MAP), which show the state of module channels (value, variable usage, channel errors), even if these channels are not used in process variables. This makes it possible to visually observe the channels of the module, if necessary, to force the value of some input/output, to learn about the use of a variable of a specific channel, to look at the budget of free channels.

One of the implementation options for working with a group of channels is described below. Functions that are implemented:

- constant control of the status (display) of channel errors (at least one) on the modules
- selection of a channel group for display ("submodule" - a group of 16 channels)
-  displaying the state of the channels of the selected group, according to the data from the `CH_HMI` structure
-  loading into the buffer any channel from the group
-  working with the channel through the buffer (forcing, changing the value)

![image-20220117223829301](media/2.png)

Figure 1. General description


## A note about the 2 version

In the 2 version, the MODULES concept is the only one to implement the SCADA/HMI debugging. Function MODULS does not process SUBMODULE, only loads it, everything else is implemented in `CHxxFN`

## Structure of the Module class and Modules variables

In an ideal version, **MODULE** (module) represents a physical module on the PLC, which can have up to 4 groups of channels, which are represented as a Submodule.  Each submodule has a position in the module (from 1 to 4) and can contain up to 16 channels of the same type (AI, DI, AO, DO, COM or others), so the submodule is typed according to the type of channels it is responsible for. Within a module, submodules can be of different types, so the module can contain up to 64 channels of different types (up to 4s, each with 16 or less). Thus, the module-submodule structure makes it possible to present various combinations of channels, for example: 16DI+16DO+16AI+16AO, or 64DI, etc.

If in the PLC architecture, modules can physically contain more channels or more types of submodules, then in the framework they must be represented by several modules. An alternative is to modify the structures below, which goes beyond the framework. 

For ease of maintenance, the framework assumes the presence of empty modules (plugs) that contain at least one plug submodule in the first place (at the same time, other submodules are absent).       

Module type:

Table 1. Structure of the Module class and Modules variables

| name    | type                | adr  | bit  | descr                                                        |
| ------- | ------------------- | ---- | ---- | ------------------------------------------------------------ |
| STA     | INT                 | 0    |      | module status/command for HMI: <br /> xxxx_xxxx_xxxx_1111 - the last 4 bits correspond to BAD of a specific submodule; <br /> xxxx_xxxx_1111_xxxx - a specific submodule in the buffer; <br />xxxx_1111_xxxx_xxxx - a command to load a specific submodule into the buffer; <br />1111_xxxx_xxxx_xxxx - a specific submodule in the IoT buffer (only for IoT solutions); |
| TYPE    | UINT                | 1    |      | Submodule types, combination in 16 format - 1 (`16#XYZQ` X - for the first submodule): <br />0-missing, <br />1- DICH, <br />2- DOCH, <br />3- AICH, <br />4 - AOCH, <br />5 - COM, <br />6-NDICH, <br />7-NDOCH, <br />8-NAICH, <br />9–NAOCH, <br />E-another module, <br />F-plug module designation |
| CHCNTS  | UINT                | 2    |      | the number of channels for each Submodule, the combination in 16 format - 1 (`16#XYZQ` X - for the first submodule). 1 is added: that is, if the number of channels = 6, then the module type will be 5. <br />0 and 1 channels in the submodule will be shown as 0, but in the case of the 1th channel, the module will have a type, and if there are no channels, the subtype will be 0 (missing) or F (plug). |
| STA2    | INT                 | 3    |      | additional module states for HMI: <br />xxxx_xxxx_xxxx_1111 - the first 4 bits are responsible for FRC at least one channel of a specific submodule; <br />xxxx_xxxx_1111_xxxx - presence of at least one free channel (not used in VARS) on a specific submodule; |
| STRTNMB | ARRAY[0..3] of UINT | 4    |      | the starting channel number to display a specific submodule |

The total number of modules is specified in the variable PLCCFG.MODULSCNT. All modules are contained in the **MODULES** array. 

## SUBMODULE class and variable structure

General information about submodules is contained in the MODULE structure, but for working with a specific bunch of channels, a separate buffer variable is allocated - **SUBMODULE**, which is used to display (mapping) a group of channels. The submodule displays the status of all channels in the submodule. Further, the work with the channels takes place through the classic framework interaction scheme `CH_HMI`<->`CH_BUF`

Type SUBMODULE:

Table 2. SUBMODULE class and variable structure

| name    | type                     | adr  | bit  | descr                                                        |
| ------- | ------------------------ | ---- | ---- | ------------------------------------------------------------ |
| STRTNMB | INT                      | 0    |      | the starting channel number to display a specific submodule |
| CNT     | INT                      | 1    |      | the number of channels (depends on the module), no more than 16        |
| TYPE    | INT                      | 2    |      | type of channels (0-missing, 1- DICH, 2- DOCH, 3- AICH, 4 - AOCH, 5 - COM, F-designation of the stub module) |
| CMD     | INT                      | 3    |      | command: 1..16 - number for loading the channel into the buffer      |
| CH      | ARRAY [0 to 15] of CHHMI | 4    |      | value according to CH_HMI                               |

## Functional requirements

Two functions are used to work with modules and submodules:

- PLCMAPS - fills the MODULES array with relevant information, is called when necessary, for example, when starting the PLC. It may be absent, while the corresponding variables must be filled in in another way. 
- MODULS - implements the functionality of MODULE/SUBMODULE 

### PLCMAPS

- can be a parameterless function or a section
- sets parameters `PLCCFG`
  - PLCCFG.DICNT
  - PLCCFG.DOCNT
  - PLCCFG.AICNT
  - PLCCFG.AOCNT
  - PLCCFG.MODULSCNT
- must be started when the PLC is started
- sets the parameters of each module of the `MODULES` array
  - `MODULES[i].TYPE` - 1- DICH, 2- DOCH, 3- AICH, 4 – AOCH, 5 - COM ...
  - `MODULES[i].CHCNTS` - number of channels for each Submodule, combination in 16 format
  - `MODULES[i].STRTNMB[j]` - for those submodules that exist (corresponding number `MODULES[i].TYPE<>0`) 

- some submodule should be loaded into the SUBMODULE buffer at startup 

Example TIA portal

```pascal
"SYS".PLCCFG.DICNT := 32;
"SYS".PLCCFG.DOCNT := 32;
"SYS".PLCCFG.AICNT := 10;
"SYS".PLCCFG.AOCNT := 6;
"SYS".PLCCFG.MODULSCNT := 5;
"HMI".MODULES[0].STA.%X11 := true;
//CPU DI(1..14) AI(1..2) DO(1..10) AO(1..2)
"HMI".MODULES[0].TYPE := 16#1324; //1- DICH, 2- DOCH, 3- AICH, 4 – AOCH, 5 - COM
"HMI".MODULES[0].CHCNTS := 16#d191;//кількість каналів на кожен Submodule, комбінація в 16-ковому форматі - 1 (16#XYZQ) X - для першого субмодуля 
"HMI".MODULES[0].STRTNMB[0] := 1;
"HMI".MODULES[0].STRTNMB[1] := 1;
"HMI".MODULES[0].STRTNMB[2] := 1;
"HMI".MODULES[0].STRTNMB[3] := 1;
//DI16 DI(17..32)
"HMI".MODULES[1].TYPE := 16#1000; 
"HMI".MODULES[1].CHCNTS := 16#F000;
"HMI".MODULES[1].STRTNMB[0] := 17;
//DQ16 DQ(17..32)
"HMI".MODULES[2].TYPE := 16#2000;
"HMI".MODULES[2].CHCNTS := 16#F000;
"HMI".MODULES[2].STRTNMB[0] := 17;
//AI8 AI(3..10)
"HMI".MODULES[3].TYPE := 16#3000;
"HMI".MODULES[3].CHCNTS := 16#7000;
"HMI".MODULES[3].STRTNMB[0] := 3;
//AQ4 AQ(3..6)
"HMI".MODULES[4].TYPE := 16#4000;
"HMI".MODULES[4].CHCNTS := 16#3000;
"HMI".MODULES[4].STRTNMB[0] := 3;
```



### Function MODULS

- can be a parameterless function or a section
- must follow commands to buffer `SUBMODULE` from `Modules[].STA`
  - load into buffer `SUBMODULE`: number of channels, type of channels, initial channel number
- must update `Modules[].STA`
- should work with the `SUBMODULE` buffer
  - depending on the type and number of channels, update `CH`
  - follow command `CMD` loading into buffer `CH`
- should be called at the end of the main task

Example TIA portal

```pascal
//перебір усіх модулів
FOR #i := 0 TO "SYS".PLCCFG.MODULSCNT - 1 DO
    #modtype := "DBMODULES".MODULES[#i].TYPE; //тип модуля
    #modchcnts := "DBMODULES".MODULES[#i].CHCNTS;//кількість каналів в кожному підмодулі
    #modSTA := 0; //стан
    #modSTA2:=0; //стан2
    //проходження по підмодулям
    FOR #j := 0 TO 3 DO
        #zm := 12 - 4 * #j; //зміщення для SHIFT
        //тип підмодуля
        #sbmtype := SHR(IN := #modtype, N := #zm) AND 16#000F;
        //кількість каналів у підмодулі
        #sbmchcnts:= (SHR(IN := #modchcnts, N := #zm) AND 16#000F) + 1;
        //початковий індекс каналу 
        #sbmstrtnmb := "DBMODULES".MODULES[#i].STRTNMB[#j];
        //перевірка бітових команд
        #mask := 16#0800; //маска для зміщення біту команди
        #cmdLoadsbm := ("DBMODULES".MODULES[#i].STA AND SHR(IN := #mask, N :=#j))<>0 AND #sbmtype<>0;
        //завантаження в буфер підмодуля
        IF #cmdLoadsbm THEN
            "BUF".SUBMODULE.TYPE := #sbmtype;
            "BUF".SUBMODULE.CNT := #sbmchcnts;
            "BUF".SUBMODULE.STRTNMB := #sbmstrtnmb;
        END_IF;
        //визначення помилки на модулі по біту MERR першого каналу в модулі
        CASE #sbmtype OF
            1:  (*DI*)
                #sbmbad := "CH".CHDI[#sbmstrtnmb].STA.%X6; (*MERR*)
            2:  (*DQ*)
                #sbmbad := "CH".CHDO[#sbmstrtnmb].STA.%X6; (*MERR*)
            3:  (*AI*)
                #sbmbad := "CH".CHAI[#sbmstrtnmb].STA.%X6; (*MERR*)
            4:  (*AO*)
                #sbmbad := "CH".CHAO[#sbmstrtnmb].STA.%X6; (*MERR*)
                
        //  канали типів NDI, NDO, NAI, NAO - використовуються при наявності     
        //  6:  (*NDI*)
        //      #sbmbad := "CH".NDI[#sbmstrtnmb].STA.%X6; (*MERR*)
        //  7:  (*NDQ*)
        //      #sbmbad := "CH".NDO[#sbmstrtnmb].STA.%X6; (*MERR*)
        //  8:  (*NAI*)
        //      #sbmbad := "CH".NAI[#sbmstrtnmb].STA.%X6; (*MERR*)
        //  9:  (*NAO*)
        //      #sbmbad := "CH".NAO[#sbmstrtnmb].STA.%X6; (*MERR*)
        
        END_CASE;
        #mask := 16#0008; //маска для зміщення біту помилки
        IF #sbmbad THEN
            #modSTA := #modSTA OR SHR(IN := #mask, N := #j);
        END_IF;
        //визначення того, що цей підмодуль в буфері  
        #inbuf := #sbmtype<>0 AND ("BUF".SUBMODULE.TYPE = #sbmtype) AND ("BUF".SUBMODULE.STRTNMB = #sbmstrtnmb);
        #mask := 16#0080;
        IF #inbuf THEN
            #modSTA := #modSTA OR SHR(IN := #mask, N := #j);
        END_IF;
        //визначення що є хоча б один форсований канал hasfrc і хоча б один вільний канал hasfree 11.10.21
        #hasfrc:=false;
        #hasfree:=false;
        FOR #k := 0 TO #sbmchcnts-1 DO
            CASE #sbmtype OF
                1:  (*DI*)
                    #hasfrc := #hasfrc OR "SYS".CHDI[#sbmstrtnmb + #k].STA.FRC;
                    #hasfree := #hasfree OR NOT "SYS".CHDI[#sbmstrtnmb + #k].STA.ULNK;
                2:  (*DQ*)
                    #hasfrc := #hasfrc OR "SYS".CHDO[#sbmstrtnmb + #k].STA.FRC;
                    #hasfree := #hasfree OR NOT "SYS".CHDO[#sbmstrtnmb + #k].STA.ULNK;
                3:  (*AI*)
                    #hasfrc := #hasfrc OR "SYS".CHAI[#sbmstrtnmb + #k].STA.FRC;
                    #hasfree := #hasfree OR NOT "SYS".CHAI[#sbmstrtnmb + #k].STA.ULNK;
                4:  (*AO*)
                    #hasfrc :=#hasfrc OR "SYS".CHAO[#sbmstrtnmb + #k].STA.FRC;
                    #hasfree := #hasfree OR NOT "SYS".CHAO[#sbmstrtnmb + #k].STA.ULNK;
            END_CASE;
        END_FOR;
        #mask := 16#0008;
        IF #hasfrc THEN
            #modSTA2 := #modSTA2 OR SHR(IN := #mask, N := #j);
        END_IF;
        #mask := 16#0080;
        IF #hasfree THEN
            #modSTA2 := #modSTA2 OR SHR(IN := #mask, N := #j);
        END_IF;

        //робота підмодулем в буфері
        IF #inbuf THEN
            #sbmCMD := "BUF".SUBMODULE.CMD;//команда для підмодуля
            //перевірка команди і завантаження значення каналів в буфер 
            FOR #k := 0 TO #sbmchcnts-1 DO
                #cmdLoadch := #sbmCMD = (#k + 1); //завантажити канал
                CASE #sbmtype OF
                    1:  (*DI*)
                        "CH".CHDI[#sbmstrtnmb + #k].STA.%X15 := #cmdLoadch;
                        "BUF".SUBMODULE.CH[#k] := "CH".CHDI[#sbmstrtnmb + #k];
                    2:  (*DQ*)
                        "CH".CHDO[#sbmstrtnmb + #k].STA.%X15 := #cmdLoadch;
                        "BUF".SUBMODULE.CH[#k] := "CH".CHDO[#sbmstrtnmb + #k];
                    3:  (*AI*)
                        "CH".CHAI[#sbmstrtnmb + #k].STA.%X15 := #cmdLoadch;
                        "BUF".SUBMODULE.CH[#k] := "CH".CHAI[#sbmstrtnmb + #k];
                    4:  (*AO*)
                        "CH".CHAO[#sbmstrtnmb + #k].STA.%X15 := #cmdLoadch;
                        "BUF".SUBMODULE.CH[#k] := "CH".CHAO[#sbmstrtnmb + #k];
                END_CASE;
            END_FOR;
            "BUF".SUBMODULE.CMD := 0;
        END_IF;
    END_FOR;
    
    //запис стану в модуль
    "DBMODULES".MODULES[#i].STA := #modSTA;
    "DBMODULES".MODULES[#i].STA2:= #modSTA2;
    
END_FOR;

FOR #i := 0 TO 15 DO
    "BUF".SUBMODULE.CH[#i].STA.%X9:="BUF".SUBMODULE.CNT-1<#i;
END_FOR;



```

### MODULES_IOT

Commands from the IoT clipboard

- `16#00xx` - commands for channels 
- `16#01xx` - commands for MODULE/SUBMODULE
- `16#0111..0114` - download to buffer

## Use for network channels

The same principle is used for network channels. But logical mapping can be very different from physical mapping. 

## Recommendations for use in HMI

Each submodule should display:

- the presence of at least one forced channel in the `F` group (white letter on a blue background)
- the presence of at least one `B` channel error (white letter on a pink background)
- availability of free (unbound channels) `N` (white letter on an olive background) 

Colors and markings are optional and are not part of the PACFramework. 

![image-20220525095816757](media/1.png)

Figure 2. Recommendations for use in HMI


## Testing

to-do

### List of tests

- all functions are tested after implementation of PLCFN, CH and their implementation in instances

Table 3. List of tests

| Number | Name                                                      | Notes                          |
| ----- | ---------------------------------------------------------- | --------------------------------- |
| 1     | initializing Modules                                      | is done on the first scan         |
| 2     | Test of loading the necessary submodule into the SUBMODULE buffer  | is done after implementing the functions |
| 3     | Loading the required channel into the CH_BUF buffer             | is done after implementing the functions |
| 4     | Transfer of information about forced channels to variable MODULE | is done after implementing the functions |
| 5     | Transmission of information about channels and modules with errors      | is done after implementing the functions |
| 6     | Transmission of information about free channels and tied channels | is done after implementing the functions |
|       |                                                            |                                   |
|       |                                                            |                                   |
|       |                                                            |                                   |
|       |                                                            |                                   |

### 1 Initializing Modules

- before starting the check, the PLC must be in STOP
- after starting, the PLC should:
  - MODULES will be filled with appropriate values
  - the SUBMODULE buffer must be filled by one of the submodules (usually the 1st module, where there are inputs/outputs)

### 2 Test of loading the required submodule into buffer SUBMODULE

Table 4. 2 Test of loading the required submodule into buffer SUBMODULE

| step | action to check                                            | result                                                    |
| ---- | ------------------------------------------------------------ | ------------------------------------------------------------ |
| 1    | change the load command status bit of an existing module of an existing submodule | the load status bit in the buffer should change, buffer SUBMODULE should load the corresponding submodule, namely: <br />STRTNMB<br/>CNT<br/>TYPE |
| 2    | repeat item 1. for another module and/or submodule           | the load status bit in the buffer should change, buffer SUBMODULE should load the corresponding submodule, namely: <br />STRTNMB<br/>CNT<br/>TYPE |
| 3    |                                                              |                                                              |

### 3 Loading the required channel into buffer CH_BUF

Table 5. 3 Loading the required channel into buffer CH_BUF

| step | action to check                                            | result                                                    |
| ---- | ------------------------------------------------------------ | ------------------------------------------------------------ |
| 1    | in the variable BUF_SUBMODULE.CMD write the number of the channel that must be loaded into the buffer, for example 1 | CHBUF should load the entire contents of CH_CFG<br /> for CH_HMI, CH_CFG, CH_BUF and BUF.SUBMODULE.CH[0]. STA should STA.12(INBUF)=1 |
| 2    | change the variable value (for example, for DICH - input RAW)  | the corresponding value will change in CH_HMI, CH_CFG, CH_BUF and BUF.SUBMODULE.CH[0].STA |
| 3    | repeat item 1 and item 2 for another channel                       | the entire contents of CH_CFG of another variable should be loaded into CHBUF |

### 4 Transfer of information about forced channels to variable MODULE

Table 6. 4 Transfer of information about forced channels to variable MODULE

| step | action to check                                         | result                                                    |
| ---- | --------------------------------------------------------- | ------------------------------------------------------------ |
| 1    | load an arbitrary channel into the CH_BUF channel buffer        | the entire contents of CH_CFG should be loaded into CHBUF              |
| 2    | send the command forcing CHBUF.CMD=16#0301           | bit FRC of the selected channel must be equal to 1, <br />, the corresponding bit 0-3, depending on the submodule of the variable MODULE.STA2, depending on which submodule the channel belongs to, must be equal to 1 |
| 3    | load another channel into the CH_BUF channel buffer            | the entire contents of CH_CFG should be loaded into CHBUF              |
| 4    | send the command forcing CHBUF.CMD=16#0301           | bit FRC of the selected channel must be equal to 1, <br />, the corresponding bit 0-3, depending on the submodule of the variable MODULE.STA2, depending on which submodule the channel belongs to, must be equal to 1 |
| 5    | deform all objects with the "SYS" command. PLCCFG.CMD=16#4302 | bits FRC must be equal to 0<br /> the corresponding bit (0-3 bits depending on the submodule) of the variable MODULE.STA2, depending on which submodule the channel belongs to, must be equal to 0 |
|      |                                                           |                                                              |
|      |                                                           |                                                              |
|      |                                                           |                                                              |
|      |                                                           |                                                              |

### 5 Transmission of information about channels and modules with errors

Table 7. 5 Transmission of information about channels and modules with errors

| step | action to check                                         | result                                                    |
| ---- | --------------------------------------------------------- | ------------------------------------------------------------ |
| 1    | for an arbitrary channel, convert the variable СH_CFG.STA.BAD to 1 | the corresponding bit (0-3 bits depending on the submodule) of the variable MODULE.STA, depending on which submodule the channel belongs to, must be equal to 1 |
| 2    | for the selected channel, convert the variable СH_CFG.STA.BAD to 0  | the corresponding bit (0-3 bits depending on the submodule) of the variable MODULE.STA, depending on which submodule the channel belongs to, must be equal to 0 |
| 3    | repeat for another channel                               | the result is the same                                             |
|      |                                                           |                                                              |

### 6 Transfer of information about free channels and bound channels

- immediately after launch, all channels will be unbound - CHBUF.STA.ULNK is equal to 0

- a change is used to run the test, for example for `TST_HASFREE`

- the channel number is specified via test variables `TST_CHDI_ID1..TST_CHDI_ID16`

- after calling the functions of the channel handler, the test function is called, in which the value of the `CH_CFG.PNG` group is changed, similar to the ping-pong test

  ```pascal
  IF TST_HASFREE THEN
  `CHDI[TST_CHDI_ID1].STA.PNG := true;`
  `CHDI[TST_CHDI_ID1].VARID := TST_CHDI_ID;`
  `CHDI[TST_CHDI_ID2].STA.PNG := true;`
  `CHDI[TST_CHDI_ID2].VARID := TST_CHDI_ID;`
  `CHDI[TST_CHDI_ID3].STA.PNG := true;`
  `CHDI[TST_CHDI_ID3].VARID := TST_CHDI_ID;`
  `CHDI[TST_CHDI_ID4].STA.PNG := true;`
  `CHDI[TST_CHDI_ID4].VARID := TST_CHDI_ID;`
  `CHDI[TST_CHDI_ID5].STA.PNG := true;`
  `CHDI[TST_CHDI_ID5].VARID := TST_CHDI_ID;`
  `CHDI[TST_CHDI_ID6].STA.PNG := true;`
  `CHDI[TST_CHDI_ID6].VARID := TST_CHDI_ID;`
  `CHDI[TST_CHDI_ID7].STA.PNG := true;`
  `CHDI[TST_CHDI_ID7].VARID := TST_CHDI_ID;`
  `CHDI[TST_CHDI_ID8].STA.PNG := true;`
  `CHDI[TST_CHDI_ID8].VARID := TST_CHDI_ID;`
  `CHDI[TST_CHDI_ID9].STA.PNG := true;`
  `CHDI[TST_CHDI_ID9].VARID := TST_CHDI_ID;`
  `CHDI[TST_CHDI_ID10].STA.PNG := true;`
  `CHDI[TST_CHDI_ID10].VARID := TST_CHDI_ID;`
  `CHDI[TST_CHDI_ID11].STA.PNG := true;`
  `CHDI[TST_CHDI_ID11].VARID := TST_CHDI_ID;`
  `CHDI[TST_CHDI_ID12].STA.PNG := true;`
  `CHDI[TST_CHDI_ID12].VARID := TST_CHDI_ID;`
  `CHDI[TST_CHDI_ID13].STA.PNG := true;`
  `CHDI[TST_CHDI_ID13].VARID := TST_CHDI_ID;`
  `CHDI[TST_CHDI_ID14].STA.PNG := true;`
  `CHDI[TST_CHDI_ID14].VARID := TST_CHDI_ID;`
  `CHDI[TST_CHDI_ID15].STA.PNG := true;`
  `CHDI[TST_CHDI_ID15].VARID := TST_CHDI_ID;`
  `CHDI[TST_CHDI_ID16].STA.PNG := true;`
  `CHDI[TST_CHDI_ID16].VARID := TST_CHDI_ID;`
  END_IF;
  ```

  

Table 8. 6 Transfer of information about free channels and bound channels

| step | action to check                                            | result                                                    |
| ---- | ------------------------------------------------------------ | ------------------------------------------------------------ |
| 1    | do nothing                                             | the corresponding bit (4-7 bits depending on the submodule) of the variable MODULE.STA2, depending on which submodule the channel belongs to, must be equal to 1 |
| 2    | set the value `TST_CHDI_ID1..TST_CHDI_ID16` within the existing channels, set `TST_HASFREE=TRUE` | for the specified variables: `CH_CFG.VARID` must be equal to the specified value, `CH_CFG.ULNK=TRUE` <br /> the corresponding bit (4-7 bits depending on the submodule) of the variable MODULE.STA2, depending on which submodule the channels belong to, must be equal to 0 |
| 3    | change for one of the channels, for example 16 `CHDI[TST_CHDI_ID16].STA.PNG := false;` | the channel must reset `CH_CFG.VARID` and `CH_CFG.ULNK`<br /> the corresponding bit (4-7 bits depending on the submodule) of the variable MODULE.STA2, depending on which submodule the channel belongs to, must be equal to 1 |
