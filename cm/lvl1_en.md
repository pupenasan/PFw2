[PFw2](../README.md) > [Equipment hierarchy](../general/equipment_hierarchy_EN.md)

# Technological variables — CM LVL1

[English](lvl1_en.md) | [Українська](lvl1_uk.md)




## Purpose

Each technological variable LVL1 has a symbolic designation — **tag** (`TAGNAME`). The variable itself is an object with a type, value, quality, and service data. A tag identifies a variable; it should not be equated with an entire object or physical channel address. Sheet entry `tag` contains the design description of the variable: its tag, purpose, relationships, and settings.

The LVL1 fallback variables are also tagged, although they have not yet been assigned a technological role. They remain in the variable registry and service view; the existence of a backup record does not in itself create technological ownership. The term "tag" in other tools, such as SCADA, may have a broader meaning; external exchange tags should not be automatically identified with individual PFw process variables.

Technology variables provide equipment algorithms with signal values ​​in a usable form. They combine the value with its quality and service attributes, and perform scaling, filtering, and forcing processing as needed. Thanks to this, the control of a pump, valve or other equipment should not depend on the channel address or the format of the register of the device.

U [Equipment models](../general/equipment_hierarchy_EN.md) these objects belong to **CM LVL1**. A specific instance has a technological role: for example, confirmation of pump operation or pressure at its outlet. The type of a variable defines the representation and the way it is processed. Together with CM LVL2, these objects belong to control modules without their own procedural control ISA-88; the former CM LVL0 is not in PFw2.

The LVL1 description covers object role, program data, signal processing, interaction with LVL2, platform and service view. It is also used in [abstraction models from the platform](../general/platform_abstraction_EN.md) and upon consideration [data and object exchange](../general/object_data_and_exchange_EN.md).

## Binding to channels

In the current version of PFw, dynamic channel mapping has been abandoned: binding of technological variables to hardware channels is set during application preparation. Changing these project bindings is not a runtime rebinding service. forcing the value of a variable also does not mean changing its binding to the channel.

Input channels do not need exclusive use: a single channel can be read by multiple LVL1 variables with their own technology roles and processing settings. In the terms of use of resources ISA-88, there is no requirement for exclusive capture of the input by one consumer. Shared reading does not create additional hardware channels. For outputs, the rule of one physical channel recorder or explicit arbitration is maintained, forming one result.

## Types of variables

The following CM LVL1 types and corresponding handlers are used for signal processing in PFw:

Table 1. Types of variables

| type | The value is `V` | Purpose | Handler |
| --- | --- | --- | --- |
| [DIVAR](divar_en.md) | `BOOL` | Discrete input signal | `DIFN` |
| [DQVAR](dqvar_en.md) | `BOOL` | Discrete output signal | `DQFN` |
| [AIVAR](aivar_en.md) | `REAL` | Analog input in engineering units | `AIFN` |
| [AQVAR](aqvar_en.md) | `REAL` | Analog output task in engineering units | `AQFN` |
| [WIVAR](wivar_en.md) | `WORD` | Input Word: A code or set of bits | `WIFN` |
| [WQVAR](wqvar_en.md) | `WORD` | Source word: command or set of bits | `WQFN` |
| [DWIVAR](dwivar_en.md) | `DINT` | Input signed 32-bit integer | `DWIFN` |

The letter `Q` is used for the outputs: the type names are `DQVAR` and `AQVAR`. The historical names `DOVAR`/`AOVAR` are not used for their current structures. A network source does not itself create a separate type of variable: the way the value is delivered and the handling of LVL1 are considered separately. The list does not exclude the possibility of other types.

## Interaction with equipment and platform

Common principles of equipment that uses these signals are given in [general description CM LVL2](lvl2_en.md): ownership of commands, engagement, alarm, acknowledgment and transfer of states.

Handlers of program objects are executed independently, without nesting according to the role hierarchy. The context of the same task is expected; the call order indicates when the consumer will see a new value or command. For inputs, the usual direction is to get data from I/O, process LVL1, use the value in LVL2. For outputs — formation of LVL2 command, LVL1 processing, transmission to I/O. The specific schedule should be agreed with the simulation and publication of the diagnosis. Interaction between tasks requires a separate exchange contract.

In the technological logic, **LVL1 is used only through LVL2**. Other objects work with LVL2 interfaces. Variable maintenance and I/O maintenance are separate mechanisms. It is the LVL2 that decides whether a signal failure affects readiness, alarm or blocking equipment.

LVL2 interacts with negotiated fields: value, parameters and status commands. Handler memory — for example `T_PREV`, `T_STEP1`, `STEP1` — belongs to LVL1. It is not possible to store technological timers or other state of LVL2 in it.

Channel addresses, network exchange format, byte swapping, and device profile conversion are set by the appropriate adapter. The presence of `CHBAD` means passing quality to the handler, rather than automatically detecting all device failures.

## Shared data and its purpose

`V` contains the processed value. The `STA : VAR_STA` structure combines external features and service memory; the name of the structure does not mean that all its fields are allowed to be changed arbitrarily by external code. Their purpose is given in the table.

Table 2. Shared data and its purpose

| Field `STA` | Content and Use |
| --- | --- |
| `V` | Compact Boolean value representation; the rule depends on the type |
| `ENBL` | The LVL2 owner uses the signal in the process logic |
| `DUMMY` | A template variable instead of a real signal |
| `FRC` | A sign of forcing; the specific handler must support its application |
| `SML` | A sign of meaning formed by simulation; the order of installation depends on the handler |
| `SET` | Service request or value setting result; direction and reset are type dependent |
| `ALBAD` | Current invalidity/malfunction indication generated by LVL1 |
| `ALBADL` | Memorized sign of malfunction |
| `CMDACK` | Request acknowledgment of the remembered feature; consumed by the handler |
| `VPREV` | Internal memory of previous discrete value; not an arbitrary command field |
| `DISAL` | `ANALOG_ALARM` is read as a prohibition of taking into account the analog signal and is published in the 2 bit of the service state; no explicit record of this field was found in the tested code |

Deprecated LVL1 bit set: discrete and word types do not contain a separate `PRM`. Technological parameters and involvement belong to the responsible object LVL2. The presence of an inversion or other transformation should be indicated by the actual algorithm and its interface, not by an inherited field with no processing.

The scale, filter, and internal memory fields are described for the respective types. The entire structure of a variable is not a set of parameters to save: values, commands, state, and processing memory are different from the configuration. Storage and access rules must be set separately.

## Busy, reserve and template variable

`ENBL = FALSE` means that LVL2 does not use real signal. This should not stop its basic processing: debugging requires honest values, quality, and service mapping. The influence of the signal on the technological results is decided by LVL2.

Disabling here means **outputting the LVL1 variable from the equipment technological logic**, not disabling a separate alarm. equipment should not form technological alarms and blocking dependent on this variable based on its value or quality; independent alarm causes remain valid. Such disconnection does not make the signal authentic and does not turn it into a dummy. equipment collects an indication of the presence of a real idle signal in `EQCFG.C.STA.DSBL`; the generic PLC is also named `DSBL`, not `ALDIS`.

`DUMMY = TRUE` means there is no real signal for which a template variable of the required type is connected. A real but inactive signal should not be marked as a dummy. A backup variable may have I/O and diagnostics, but not yet have a technology role; she does not need the artificial object equipment. The participation of reserves in general diagnosis requires a separate rule.

For outputs not used by their owner, the technology logic should not control the physical output. The handler must provide an agreed safe value or explicit service forcing. In the tested example, `AQFN` and `WQFN` have a branch for `NOT ENBL`, but `DQFN` does not. This is a limitation of the example, not a change to the general rule.

## Quality and technological alarm

In proven handlers `STA.ALBAD := CHBAD`. These functions alone do not add out-of-band analog output diagnostics. If it is needed, it should be formed by an agreed quality mechanism; this behavior should not be attributed to the scale itself.

`ALBAD` is a sign of quality. Technological alarms, thresholds, their activation delays and blocking belong to LVL2 and higher objects. For LVL1, the old model of the independent technological signaling object is not restored.

In the example, `ALBADL` is set to `ENBL AND ALBAD` after reaching `TQ >= 10`. Reset according to `NOT ENBL` or `CMDACK` occurs only in the next branch `ELSIF`: if the acknowledgment installation is active, it does not reset the memory. At the end of processing, `CMDACK` is reset. The specific time threshold is a feature of this example, not a universal PFw contract.

## forcing, simulation and service viewing

Operator forcing is organized through the equipment LVL2 interface. LVL1 provides signal processing; it is not a separate independent HMI object with its own technological behavior. The simulation equipment generates the required signals and sets the characteristics so that the normal reading of the I/O does not erase the simulated value. Support for this mechanism should be checked for each handler.

The `VARHMI` is a compact display and service command interface that can be passed through sample buffers. In the example it has `V : REAL`, `STA : WORD`, `VPRC : UINT`. The presence of `VARHMI` does not transform LVL1 into an independent HMI object. Fields that a specific function does not update cannot be considered its result.

In the verified mapping of `VARSTA_TO_HMI`, bits `STA.0..4` contain respectively `V`, `FRC`, `DISAL`, `ENBL`, `ALBAD`; the `5..15` bits are reset. `DUMMY`, `SML`, `ALBADL` are not transmitted through this function. In the command direction, supported handlers read bits `10` - set value, `11` - MIN/0, `12` - MAX/1, `13` - force, `14` - remove forcing; the set of commands depends on the type. After the state is posted, the command bits are cleared. For simultaneous `13` and `14`, the removal of forcing is processed last.

The service publication index must be unique within PLC. It differs from the `ID` argument; in the verified generator, `ID` is generated as a hash of the symbolic name. Declaring an argument does not mean that a particular function uses it in the algorithm.

## Example of use

For the pump, you can use `DIVAR` as the operation confirmation and `DQVAR` as the start command. The input handler receives the value and quality from the adapter, the LVL2 evaluates the assertion and generates a command, and the output handler passes it to the adapter. The command-assert mismatch evaluates the LVL2 pump object, not the individual variables.

If the same pump is replaced by a network device, the role of signals can be preserved. The adapter provides normalized data of the appropriate type, and the equipment continues to operate through negotiated signals. Network device status codes and bitmasks may require `WIVAR`/`WQVAR`; their technological content reveals LVL2.

## The basis of the description and implementation features

This document describes the objects and mechanisms of PFw. The technical basis is verified with the current implementation of Machine Expert: from it, proven structures, interfaces and algorithms are taken. Platform data types, syntax, and the way calls are organized can be adapted in other implementations while preserving the content of the interfaces. The limitations of specific code are listed separately from the expected behavior of the framework.

Outdated, unused fields and temporary memory have been removed from the given composition of structures without affecting the result. Previous exports of implementations may still contain them; abbreviated description does not mean automatic change of such projects. When migrating structures, their composition, placement in memory, and dependent interfaces should be coordinated.

The presence of a declaration does not equal a realized opportunity. Known handler restrictions are listed next to the relevant algorithms so as not to carry them overtly into the overall contract. Detailed information about verified artifacts is stored in the local maintenance context.

Handlers are declared as functions with the result `BOOL`, but not all explicitly assign a value to it. The result of a function should not be used as a universal confirmation of successful processing without checking the specific code.

## Verification

The contract inspection plan and specifics of the example are given in [separate test document LVL1](../tests/lvl1_en.md). The presence of a plan does not mean the execution of tests in PLC.


## Common elements of implementation examples

Examples in descriptions [DIVAR](divar_en.md#an-example-of-implementation), [DQVAR](dqvar_en.md#an-example-of-implementation), [AIVAR](aivar_en.md#an-example-of-implementation), [AQVAR](aqvar_en.md#an-example-of-implementation), [WIVAR](wivar_en.md#an-example-of-implementation), [WQVAR](wqvar_en.md#an-example-of-implementation) and [DWIVAR](dwivar_en.md#an-example-of-implementation) contain structures and complete handlers. Their common dependencies are collected below so that they are not duplicated in each document.

The texts are written in the ST syntax applicable in Machine Expert. Direct access to word bits and declaration of function outputs must be adapted for another platform. `SYS.PLCCFG.STA.SCN1`, `SYS.PLCCFG.TQMS`, and `SYS.PLCCFG.TQ` are the first scan signature, millisecond time base, and runtime in seconds from the task maintenance context, respectively. It provides them [PLCFN](../runtime/plcfn_en.md); physical addresses I/O are not included in the examples.

Removed fields are not returned to structures; `DWIFN` has its associated empty time calculation removed. In the examples, only the local calculation variables needed by the function body are declared. Other well-known features of the original algorithm have been preserved: in particular, the timing of `AIFN`/`A_FLTR`, the absence of the ENBL-gate in `DQFN`, and the unsupported modes of `WIFN`. These are described in the type documents and do not represent a general PFw contract. These examples are not marked as a compiled or tested library on PLC.

The return of `BOOL` in the given basis is not a universal diagnostic result: some functions clearly do not record it. The value, quality and result of processing should be taken from the specified outputs and variable structure.

### Shared types

```st
TYPE VAR_STA :
STRUCT
    V : BOOL;
    FRC : BOOL;
    DISAL : BOOL;
    ENBL : BOOL;
    DUMMY : BOOL;
    ALBAD : BOOL;
    ALBADL : BOOL;
    CMDACK : BOOL;
    VPREV : BOOL;
    SML : BOOL;
    SET : BOOL;
END_STRUCT
END_TYPE
```

```st
TYPE VARHMI :
STRUCT
    V : REAL;
    STA : WORD;
    VPRC : UINT;
END_STRUCT
END_TYPE
```

### Service state packaging

```st
FUNCTION VARSTA_TO_HMI : WORD
VAR_INPUT
    STA : VAR_STA;
END_VAR

VARSTA_TO_HMI.0 := STA.V;
VARSTA_TO_HMI.1 := STA.FRC;
VARSTA_TO_HMI.2 := STA.DISAL;
VARSTA_TO_HMI.3 := STA.ENBL;
VARSTA_TO_HMI.4 := STA.ALBAD;
VARSTA_TO_HMI.5 := FALSE;
VARSTA_TO_HMI.6 := FALSE;
VARSTA_TO_HMI.7 := FALSE;
VARSTA_TO_HMI.8 := FALSE;
VARSTA_TO_HMI.9 := FALSE;
VARSTA_TO_HMI.10:= FALSE;
VARSTA_TO_HMI.11:= FALSE;
VARSTA_TO_HMI.12:= FALSE;
VARSTA_TO_HMI.13:= FALSE;
VARSTA_TO_HMI.14:= FALSE;
VARSTA_TO_HMI.15:= FALSE;
END_FUNCTION
```

### Input zoom

```st
FUNCTION SCALEIN : REAL
VAR_INPUT
    RAWIN : REAL;
    RAWMIN : REAL;
    RAWMAX : REAL;
    SCALEMIN : REAL;
    SCALEMAX : REAL;
END_VAR

SCALEIN := (RAWIN - RAWMIN) * (SCALEMAX - SCALEMIN)/(RAWMAX - RAWMIN) + SCALEMIN;
END_FUNCTION
```

### Output scaling

```st
FUNCTION SCALEOUT : INT
VAR_INPUT
    SCALEIN : REAL;
    RAWMIN : INT;
    RAWMAX : INT;
    SCALEMIN : REAL;
    SCALEMAX : REAL;
END_VAR
VAR
    RAWMINr : REAL;
    RAWMAXr : REAL;
END_VAR

IF ABS(SCALEMAX - SCALEMIN) < 0.0001 THEN
    SCALEOUT := RAWMIN;
ELSE
    RAWMINr := INT_TO_REAL(RAWMIN);
    RAWMAXr := INT_TO_REAL(RAWMAX);
    SCALEOUT := REAL_TO_INT(
        (SCALEIN - SCALEMIN) * (RAWMAXr - RAWMINr) / (SCALEMAX - SCALEMIN) + RAWMINr
    );
END_IF
END_FUNCTION
```

### Analog filter

This is a reproduction of the proven base formula; unit consistency and temporal memory updates need to be checked as explained in [description AIVAR](aivar_en.md).

```st
FUNCTION A_FLTR : REAL
VAR_INPUT
    IN : REAL;
    dT1 : UDINT;
    T_FLT : REAL;
    VALPRV : REAL;
END_VAR
VAR
    dTr : REAL;
END_VAR

IF T_FLT <= 0.0 THEN
    A_FLTR := IN;
ELSE
    dTr := UDINT_TO_REAL(dT1);
    A_FLTR := VALPRV + dTr / (T_FLT * 0.001 + dTr) * (IN - VALPRV);
END_IF
END_FUNCTION
```
