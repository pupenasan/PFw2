# Classes LVL0 v2

[English](lvl0_en.md) | [Українська](lvl0_uk.md)




> Historical draft. This document does not define the current PFw2 contract; see the [main documentation](../../../README.md) for current rules.


**(CLSID=16#000x – 16#07FF)**

## General description 
The lowest level of control modules (**channels**) provides abstraction from device specifics (PLC, distributed peripherals, etc.). That is, the implementation of this level depends both on the selected platform and the method of implementation, at the same time, the interface with the upper level occurs through the variables `CHxx`, which are the same for any platform. CM elements of the "channel" type represent arrays of all existing data received from the I/O channels of the controller and other devices on the network, regardless of their location, including local chassis, remote I/O, drive management devices, etc. Channels can be virtual, that is, internal to the PLC, which makes it possible to save the internal structure of the program in various cases.   

The channel level is implemented through the following entities:

- arrays of variables `CHxx` that ensure the preservation of real-time data for all channels; 
- `CHxxFN` functions, where `xx` are letters characteristic of a specific type of channel, which ensure work with the channel;
- variable buffers `CH_BUF` (one or an array for several clients)
- variables `SUBMODULE` (one or an array for multiple clients), to interact with HMI to display channel status, see [MODULES](moduls_en.md) 
- variables `CH_HMI` in the middle of `SUBMODULE` (after 16) 
- also provides a variable `CHTLGR` for asynchronous exchange of `CHxxFN` with other entities in the program. 

Table 1. General description

| Channel type                     | Array name     | Array element type | CLSID    | Note                                                     |
| ------------------------------ | ---------------- | ------------------- | -------- | ------------------------------------------------------------ |
| Boolean input             | CHDI             | UINT                | 16#001x  | status word only                                        |
| Boolean output            | CHDO             | UINT                | 16#002x  | status word only                                        |
| Numeric input INT/UINT   | CHAI             | CH_A                | 16#0030  | Classes set the type of input data: <br />16#0030 - INT/UINT (default) <br />16#0031 - DINT<br />16#0032 - REAL<br /> |
| Numeric input REAL       | CHAIR            | CH_AR               | 16#0032  |                                                              |
| Numeric input DINT/UDINT | CHAID            | CH_AD               | 16#0031  |                                                              |
| Numeric output data           | CHAO/CHAOR/CHAOD | CH_A/CH_AR/CH_AD    | 16#004x  | Classes set the type of output data: <br />16#0040 - INT/UINT (default) <br />16#0041 - DINT<br />16#0042 - REAL<br /> |
| Boolean internal data          | CHDM             | BOOL                | 16#00Ax  | virtual channels, no status word is required                |
| Numerical internal data         | CHAМ/CHAMR/CHAMD | INT/REAL/DINT       | 16#00Bx  | virtual channels, no status word is required                |
| Communication channels           | CHCOM            | UINT                | 16\#005x | only status word for diagnostics                        |

Each element of the array is identified by a unique number, and binding to the physical channel occurs rigidly at the software level. CMs of the "channel" type bind their values to the physical value of a specific channel

## A note about the 2 version

In the 2 version, the concept of channels has been revised taking into account the reduction of memory allocation and the provision of greater interoperability, due to the introduction of virtual channels, and the extension of the concept to all "raw" process data. At the same time, compatibility with SCADA/HMI is ensured, which allows you to leave their previous developments unchanged.   

- structures that previously had the names `CHxx_CFG` and in version 2 `CHxx` currently contain only fields `STA` and, if necessary, `VAL`; all other information is entered into function `CHxxFN` when called, and information is passed to other elements using object `CHTLGR` 
- network channels provided in the 1 version are not used, such as CHNDI (CLSID=16#006x), CHNDO (CLSID=16#007x), CHNAI (CLSID=16#008x), СHNAO (CLSID=16#009x), since all external channels are considered to be of the same rank, instead the addressing changes when connected
- buffer loading commands CHBUF is synchronized with VARBUF in both directions 
- impersonation makes no sense and is therefore not supported
- changed the link check mechanism PING-PONG to control TTL, namely, three bits are allocated to save the exchange activity with CM LVL1 (`TTL0`-`TTL2`), which exposes them all to 1(7), and the channel decrements them by one every second, a value of zero means no binding       

Channel level is optional for implementation. In `LVL1`, values ​​can be inserted directly as an argument.    

## Recommendations for use in HMI

Mnemonic diagrams showing the status of channels in the frame are called **PLC map**. On the PLC card, the functions of displaying the bound channel, the sign of reliability, and forcing commands are available. In case of a hardware error, the channel is highlighted accordingly. 

For the HMI, it is important to implement the PLC cards, that is, the channel status of the modules (value, variable usage, channel errors), even if they are not in use. In addition, it is often necessary to force the value of some output, or to quickly find out which variable uses a given channel. In the PFV2, this is achieved by selecting the desired submodule to control, and selecting the desired channel to control. 

![image-20220117223829301](media/2.png)

Figure 1. Recommendations for use in HMI


_Fig. 2.5. Example of displaying PLC cards_

## `CHxxFN` functional requirements

All types of `CHxxFN` perform the following functions:

-   provide diagnostic information to the higher levels of the CM, at least a sign of reliability, and if possible, the reason for the failure/malfunction of the channel; exception - virtual channels; 

-   assume the mode of forcing values:

    -   forced change of the value of the input channel, regardless of the value of the input;

    -   forced change of the value of the output channel, regardless of the value transferred to it by the variable;

-   show the fact of binding to the channel of the technological variable and the number of the variable;

The last digit specifies the class. The recommendation for the use of class numbers is given in the description of the specific class     

### Requirements for the implementation of the interface and the user program

todo

`PLCFN` is worth implementing 

.



## Class structure CHDI/CHDO/CHAI/CHAO

The class structure is used for all channel variables. Channels with CLSID=16#00x0 are for channels without specific diagnostics, all others depend on the module type and may have their own diagnostic bits. 

### Status word 

For all types of channels except virtual, the status word has the same set of bits

Table 2. Status word

| bitname   | bitnmb | descr                                                        |
| --------- | ------ | ------------------------------------------------------------ |
| VRAW      | 0      | for discrete signal: <br />- for `CHDI` value from discrete input; <br />- for `CHDO` value for discrete output; <br />- in `FRC=1` mode can change from outside for `CHDO`; <br /> |
| FRC       | 1      | = 1 is the forced value                                     |
| BAD       | 2      | = 1 – there is some channel error (`BRK`, `SHRT` or other)       |
| MERR      | 3      | = 1 – there is an error on the entire module (diagnostic information)   |
| SHRT      | 4      | = 1 – short circuit or overload error                          |
| ULNK      | 5      | = 1 – if the channel is used in the technological variable (linked) DIVAR/AIVAR/DOVAR/AOVAR |
| b6        | 6      |                                                              |
| b7        | 7      |                                                              |
| b8        | 8      |                                                              |
| ISCHN     | 9      | =1 - for hardware channels that meep                      |
| CMDLVL1LD | 10     | =1 - load the associated variable LVL1 into the buffer                |
| CMDLOAD   | 11     | =1 - download to buffer (command from LVL1)                  |
| b12       | 12     | reserve                                                       |
| TTL0      | 13     | 0th activity bit LVL1 (values of all bits from 0 to 7)     |
| TTL1      | 14     | 1th activity bit LVL1                                      |
| TTL2      | 15     | 2th activity bit LVL1                                      |

### Structure CH_A

Table 3. Structure CH_A

| name | type | descr           |
| ---- | ---- | --------------- |
| STA  | UINT | set of status bits |
| VAL  | INT  | meaning        |

### Structure CH_AR

Table 4. Structure CH_AR

| name | type | descr           |
| ---- | ---- | --------------- |
| STA  | UINT | set of status bits |
| VAL  | REAL | meaning        |

### Structure CH_AD

Table 5. Structure CH_AD

| name | type | descr           |
| ---- | ---- | --------------- |
| STA  | UINT | set of status bits |
| VAL  | DINT | meaning        |

### Structure and variable CH_BUF

`adr` is specified as an offset in the structure in 16-bit words

Table 6. Structure and variable CH_BUF

| name | type | adr | bit | descr |
| ------- | ---- | ---- | ---- | ---- |
| ID | UINT | 0 |  | The unique identifier is the number of the variable. The number of available channels is the last number. The numbering is logical, the numbering logic is selected during project development. ID = 0 is reserved for false operations. Real channels are numbered from 1. |
| CLSID | UINT | 1 |  | - `CHDI` (CLSID=16#001x) – Boolean input channels, <br />- `CHDO` (CLSID=16#002x) – Boolean output channels; <br />- `CHAI` (CLSID=16#003x) – digital input channels; <br />- `CHAO` (CLSID=16#004x) – digital output channels. |
| STA | UINT | 2 |  | set of status bits |
| VRAW | BOOL | 2 | 0 | for discrete signal: <br />- for `CHDI` value from discrete input; <br />- for `CHDO` value for discrete output; <br />- in `FRC=1` mode can change from outside for `CHDO`; <br />- for CHAI: `ABS(VAL)>0`; <br />- for CHAO: `ABS(VAL)>0` |
| VALB | BOOL | 2 | 1    | deprecated, remains for compatibility |
| BAD | BOOL | 2 | 2 | = 1 – there is some channel error (`BRK`, `SHRT` or other) |
| b3 | BOOL |2|3|reserve|
| b4 | BOOL | 2 | 4 | reserve |
| ULNK | BOOL | 2 | 5 | = 1 – if the channel is used in the technological variable (linked) DIVAR/AIVAR/DOVAR/AOVAR |
| MERR | BOOL | 2 | 6 | = 1 – there is an error on the entire module (diagnostic information) |
| BRK | BOOL | 2 | 7 | = 1 – channel break error |
| SHRT | BOOL | 2 | 8 | = 1 – short circuit or overload error |
| NBD | BOOL | 2 | 9 | = 1 – physically the channel does not exist; for example, to display in the module buffer MODULS for HMI; if it is convenient to use non-existent channels for multiplicity of addressing |
| HIVAL | BOOL | 2 | 10 | =1 - the value of the oldest word in the buffer is displayed (for DINT) |
| INIOTBUF | BOOL | 2 | 11 | = 1 – variable `CH` is loaded into IoT buffer `CH_BUF` |
| INBUF | BOOL | 2 | 12 | = 1 – variable `CH` is loaded into buffer `CH_BUF` |
| FRC | BOOL | 2 | 13 | = 1 is the forced value |
| SML | BOOL | 2 | 14 | deprecated, remains for compatibility |
| CMDLOAD | BOOL | 2 | 15 | = 1 – request to read into the buffer (only with HMI) |
| CMD | UINT | 3 |  | command: <br />- 16#0001 - record 1/MAX; <br />- 16#0002 - record 0/MIN; <br />- 16#0003 - for discrete variables: TOGGLE switching 0<->1; <br />- 16#0003 - for analog variables: MIDLE display half of the range MIN/MAX; <br />- 16#0100 - read the configuration into the buffer; <br />- 16#0300 - switch forcing; <br />- 16#0301 - enable forcing; <br />- 16#0302 - disable forcing; <br /> |
| VAL | INT | 4 |  | values: <br />- for `CHAI` value from analog input for `AIVAR`; <br />- for `CHAO` value for analog output from `AOVAR`; <br />- for `CHDI` = value for `STA.VAL`; <br />- for `CHDO` = value for `STA.VAL`<br /> For numerical values of forcing only works in the INT range, for compatibility with the 1 version |
| VARID | UINT | 5 |  | ID of the bound technological variable, 0 - if not bound |

### Structure CH_HMI

Only used in `SUBMODULE`

Table 7. Structure CH_HMI

| name | type | adr  | bit  | descr                                                        |
| ---- | ---- | ---- | ---- | ------------------------------------------------------------ |
| STA  | INT  | 0    |      | `STA`+`CMD` (bit `X15` – `CMDLOAD` - download to buffer)    |
| VAL  | INT  | 1    |      | the value `CH_CFG.VAL` is reduced to the format INT for any other possible formats |



## General requirements for CH functions

### Functional requirements 

todo

### Interface implementation requirements

todo

### Requirements for the implementation of the user program

todo

- ​     

### TTL control algorithm

Dedicated three bits to keep exchange active with CM LVL1 (`TTL0`-`TTL2`) which sets them all to 1(7) and the channel decrements them by one every second, zero means no binding       

## Testing CHx_FN 

This item describes the procedure for checking the functions characteristic of all `CHDIFN`, `CHAIFN`, `CHDOFN`, `CHAOFN` in manual and/or automated mode. 

to do
