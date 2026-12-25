# PFw2: Architecture and Implementation Rules Guide

[English](PFw2_guide_EN.md) | [Українська](PFw2_guide_UA.md)




> Document status: working draft. The text is intended for people and AI-agents who develop or support PFw2 projects. Individual rules may be specified after verification on real projects.

## Introduction

In industrial automation, a significant part of the engineer's work is still not related to the actual control algorithms, but to the routine organization of data: creating variables, binding inputs/outputs, repeating the same code fragments, matching PLC and SCADA/HMI, debugging typical modes and diagnostics. On small projects, this sometimes seems acceptable, but on systems with hundreds or thousands of signals, this routine quickly becomes a source of error.

PACFramework arose as an attempt to formalize typical solutions for application software PLC/PAC and SCADA/HMI. Its first version showed that a common object model, common structures, buffering, forcing, simulation, and standardized alarm approaches really simplify development, debugging, and maintenance. But the practice of use also showed another side: some of the mechanisms became too complex, some were tied to historical solutions, and some levels of abstraction turned out to be more expensive to maintain than useful.

PFw2 is a logical extension of PACFramework, but does not aim to be backwards compatible with PFw1. His main idea is to keep those solutions that really help in real projects, and simplify or remove those parts that created redundancy. At the center of PFw2 is equipment as a complete control object. Channels and variables are important, but they should not dictate the architecture of the system.

This document treats PFw2 as a concept and set of rules. Specific libraries, functions, or generators may vary from platform to platform, but the architectural principles must remain clear and reproducible.

## Purpose of PFw2

He explains the general organization of tasks and the sequence of challenges [program structure](general/program_structure_EN.md). The execution context and PLC services are described in [runtime](runtime/README_EN.md), and equipment control modules — in [cm](cm/README_EN.md). These sections of the documentation do not represent new levels of equipment.

PFw2 does not establish a fixed list of LVL2 object types. Their composition and subject behavior is defined by a specific application, implementation library, or industry standard. The framework represents the common principles of construction and interaction, and drives, valves and other types are examples of their implementation. See [general principles CM LVL2](cm/lvl2_en.md).

PFw2 is designed to build PLC/PAC application software and related SCADA/HMI or IoT systems. First of all, it is useful in projects where there are many objects of the same type, a large number of signals, the need for automatic code generation, convenient debugging, standardized diagnostics and further system support.

The main tasks of PFw2:

- formalize the equipment object model;
- separate project data from generated code;
- make PLC, SCADA/HMI and IoT models derived from the same masterdata;
- reduce the amount of manual code copying;
- maintain the ability to debug individual signals and equipment;
- make the rules clear enough that both humans and AI agents can work with them.

PFw2 is not just a library. Library elements are one way of implementation, but the main value is the rules: what is the source of truth, what data belongs to which level, who has the right to control the signal, how states are formed, how parameters are transferred, how to distinguish runtime data from configuration data.

## Difference from the first version of PACFramework

In PFw1, the lower part of the model was built as three levels of Control Module:

```mermaid
flowchart LR
    IO[Physical I/O] --> L0[LVL0 Channel]
    L0 --> L1[LVL1 Variable]
    L1 --> L2[LVL2 Equipment]
```

Figure 1. Previous PACFramework with LVL0 layer

LVL0 was responsible for controller channels, channel diagnostics, dynamic binding, PLC Map, free channel search and forcing part. This approach was useful in situations where a physical channel had to be abstracted as a separate object. But it also significantly complicated the structure, increased the amount of service data, and created another layer that had to be supported in the PLC, SCADA/HMI, and generators.

PFw2 LVL0 is missing:

```mermaid
flowchart LR
    IO[Physical I/O] --> L1[LVL1 Variable]
    L1 --> L2[LVL2 Equipment]
```

Figure 2. Interaction of I/O, LVL1 and LVL2 in PFw2

This does not mean that diagnostics or forcing have become unimportant. They are simply redistributed. Basic signal processing is performed at the LVL1 level, and LVL2 makes decisions about signal use, technological logic, adaptation to missing sensors, and alarm generation.

PFw2 removes or significantly simplifies the following historical mechanisms:

- individual objects of LVL0 channels;
- PLC Map in the old sense;
- Dynamic Mapping as a standard work mechanism;
- channel budget as part of the runtime model;
- `CLSID` as the universal class identifier;
- independent HMI-model for each LVL1-variable.

Instead, other principles are strengthened:

- equipment LVL2 becomes an architectural center;
- masterdata is the source of truth;
- The HMI model becomes compact and does not copy the internal structures of the PLC;
- configuration parameters are passed through the buffer as needed;
- LVL1 remains an honest diagnostic layer, but does not contain technological algorithms.

## Sources of truth and generation

In PFw2, masterdata is the primary source of agreed project data. Based on them, agree:

- list of equipment;
- types of equipment;
- binding of signals to equipment;
- I/O mapping;
- structures PLC;
- compact HMI structures;
- configuration buffers;
- documentation;
- IoT models and diagnostic representations.

Automatic generation is a separate tool and is not a mandatory part of the framework. The app can support native sources manually. If a generator is used, its output can be ST code, PLCopen XML, or another format of the chosen platform. For discrepancies between the masterdata and the generated artifact, the original data and the generator are first checked; manually patching the generated file is a temporary step for debugging or hypothesis testing. Actual behavior is determined by actual implementation artifacts, not just project records.

Such a rule is important not only for code quality. It ensures reproducibility of the project. If PLC, SCADA/HMI and the documentation come from the same set of masterdata, the system becomes much easier to test, migrate and maintain.

## Presentation of data and interfaces

We distinguish three representations for these software elements. The given names Data Model, HMI Model, and Communication Model explain the internal data, external contract, and transmission mechanism; they do not introduce additional top-level framework models. The working composition of the related models Equipment, procedural control, Device and abstraction from the platform is described in [a separate document](general/models_working_EN.md).

```mermaid
flowchart TB
    MD[masterdata] --> DM[Data Model]
    MD --> HM[HMI Model]
    MD --> CM[Communication Model]
    DM --> PLC[PLC runtime]
    HM --> SCADA[SCADA / HMI / IoT]
    CM --> BUF[Buffers and integrity checks]
```

Figure 3. Coordination of project data with internal and external representations

**Data Model** are the internal structures of PLC that are required to implement logic, save states, statistics, runtime memory and configuration.

A separate explanation of the principles is given in the document ["Object data, configuration and external exchange"](general/object_data_and_exchange_EN.md). The name `*_CFG` covers the internals of the object, not just the settings; `*_HMI` is a selected external representation and does not capture the entire runtime state. These are views of data and interfaces, not the introduction of a separate generic exchange model.

**HMI Model** is a compact external contract. It should not duplicate the internal structure of PLC. In HMI, only what is needed by the operator, debugger or external system should be output.

The `HMI` suffix indicates the primary application for the SCADA/HMI, but this same interface is also used by other external clients, including IoT gateways and integration applications, according to the agreed data and command contract.

The **Communication Model** is a way of transporting data between the PLC and the outside world. In PFw2, such a mechanism is buffers, which contain identifiers, parameters, a checksum, and integrity markers.

This separation allows you to change the internal implementation of PLC without breaking the external contract, as well as not pulling service fields that are only needed by the application into SCADA/HMI.

## Identification of objects

In PFw2, `CLSID` is not used as a universal class identifier. Residual historical procedural declarations in the template do not specify a general rule for equipment. The type of object is defined by a set of the following characteristics:

- equipment type in masterdata;
- structure `*_CFG`;
- structure `*_HMI`;
- functional block or processing function;
- parametric bits and configuration fields.

For equipment and `ID` variables of type `UDINT`, it is generated automatically as a hash from the corresponding symbolic name:

```text
ID = HASH(ObjectName)
```

`ID` is not assigned manually. If the object is renamed, its `ID` will change. This should be taken into account when saving historical data, migrating or linking external systems.

The uniqueness of ID hashes in the exchange set needs to be verified. ID does not encode the parameter type or scheme; index LVL1 in the mapping array is a separate address.

The relationship between `EQTNAME` and `EQTID` plays an important role in masterdata. `EQTNAME` is a human-readable type name and links equipment to documentation. `EQTID` is the program identifier from which the names of function blocks, configuration structures, HMI structures, and local instances in calling programs are derived.

## PLC-level object

At the PLC level, the `PLCFN` service object is used in PFw2. It is not a technological mechanism, but it provides general control functions, without which it is difficult to organize the coordinated operation of equipment.

`PLCFN` tasks include:

- processing of the first scan;
- formation of time pulses and meanders;
- keeping the total working time PLC;
- processing of broadcast commands;
- forming a compact state PLC for HMI;
- aggregation of equipment states;
- resetting aggregate counters and flags before the next cycle.

In current practice, PFw2 treats `PLC_CFG` as an internal runtime/config state of PLC and `PLC_HMI` as a compact external contract. This is an important distinction: not everything in the `PLC_CFG` should come out.

In a specific project, there can be one PLC-level object per PLC physical runtime. The task model (`TASK`) is not a required part of the current PFw2 core and should not be automatically entered if the project does not use it.

## LVL1: Process Variables

A detailed description of the joint contract and navigation to the seven types is provided in [documentation CM LVL1](cm/lvl1_en.md). Separate descriptions cover destination, data, interfaces, algorithms, and service exchange; they are not limited to a role model. Implementation features are considered separately.

LVL1 in PFw2 is the technology variables level. But unlike PFw1, LVL1 is no longer an independent HMI object. Its role is to process the signal and provide the LVL2 equipment with a normalized interface.

LVL1 can perform:

- scaling;
- filtering;
- inversion;
- control of channel quality or value;
- publication of a compact diagnostic status;
- forcing through an agreed interface.

LVL1 must not contain:

- technological alarm;
- prescription settings;
- equipment logic;
- specific process algorithms;
- project extensions that belong to a specific LVL2-object.

Variable handling functions such as `AIFN`, `DIFN`, `DQFN`, `AQFN`, `WIFN`, `WQFN`, `DWIFN` share the interface `VARHMI`. This interface is not a complete HMI variable model. Its purpose is to provide a compact representation for IoT gateway and debugging.

```mermaid
flowchart LR
    IO[Input/Output] --> FN[LVL1 processing function]
    FN --> VAR[LVL1 variable structure]
    FN --> VHMI[VARHMI debug record]
    VAR --> EQ[LVL2 equipment]
```

Figure 4. LVL1 processing and service signal display

Each PLC can have an array like `VPLCx.HMI[0..2000] OF VARHMI`. The index in this array is generated during the formation of the PLC function call code and must be unique within PLC. This index does not replace `ID` equipment.

## ENBL, DUMMY and variable involvement

In PFw2, it is important not to confuse two different concepts: a dummy variable and an idle real variable.

`STA.DUMMY = TRUE` means that this is not a real variable and not a real channel, but a template stub. Such a stub is used when the interface of the functional block provides a signal, but the specific object does not have it. For example, a valve may have an interface for two terminations, but a particular implementation has only one. In this case, a plug variable of the same type is connected instead of the missing signal.

`STA.ENBL` has a different meaning. It means that the owner of LVL2 uses a real variable in its technological logic. The fact of engagement should be stored in the LVL2 configuration or settings, not in the LVL1 itself as a standalone solution.

LVL1 should handle even an idle real variable. This is necessary for debugging: a technician can look at a redundant or temporarily inactive signal and still expect to see its value, scaling, quality and channel status. LVL2 already decides whether to consider such a variable in technological logic, alarm, blocking and statistics.

In compact `IOSTA`, transmission of `DUMMY` has priority if there is enough space for only one state. The full content for SCADA/HMI can be recovered as a combination of `DUMMY` and the engagement parameter in LVL2.

## LVL2: equipment

The LVL2 is at the heart of the PFw2 architecture. It is here that individual LVL1 variables are aggregated into a complete control object: drive, valve, damper, scales, capacity, regulation circuit or other technological object.

LVL2 is responsible for:

- equipment control logic;
- state machine;
- technological alarm;
- adaptation to dummy variables;
- processing modes;
- forming a compact HMI state;
- work with parameters;
- simulation or call of a separate simulator;
- aggregation of states of dependent variables.

PFw2 does not require a fixed global class list LVL2. In different projects, the list of types of equipment may differ significantly. It is not necessary to standardize the names of all possible types, but the rules of interaction: how LVL2 works with LVL1, how it forms HMI, how it accepts commands, how it works with the buffer, how it fixes an alarm.

In some implementations, one local instance of FB of a particular type is called sequentially for all objects of that type. Therefore, the local variables of the function block cannot be used as a memory for specific equipment between cycles. All state belonging to an object must be stored in `EQCFG.C`, `EQCFG.RT`, or another per-object structure.

```mermaid
flowchart TB
    EQPLC[EQ_PLCx] --> FB1[One local FB instance per type]
    FB1 --> EQA[Equipment A CFG/HMI]
    FB1 --> EQB[Equipment B CFG/HMI]
    FB1 --> EQC[Equipment C CFG/HMI]
    EQA --> MEMA[Per-object state in EQCFG]
    EQB --> MEMB[Per-object state in EQCFG]
    EQC --> MEMC[Per-object state in EQCFG]
```

Figure 5. Sequential processing of multiple objects by one local FB

Local variables of the type `bRDY`, `bRUN`, `cmdStart`, `cmdStop` should be perceived as calculated values of the current call, and not as equipment memory.

## LVL2 interface and plugs

A LVL2 function block can have a maximum set of possible LVL1 variables. This makes the interface stable and allows the same unit to support different hardware variants. If there is no specific signal, a dummy variable of the corresponding type is connected.

This mechanism is not only a way not to change the interface. It also informs the equipment that there is no real signal. For example, if the end position sensor is missing, the algorithm can switch to another control logic. If the signal exists, but is temporarily decommissioned via the LVL2 parameter, this is a different situation: the channel is real, but the equipment temporarily does not use it in its logic.

When creating a new or temporary LVL2 block, you cannot transfer signals from another type only by analogy. First you need to check the actual interface in the masterdata or native implementation artifact, for example PLCopen XML if the chosen platform uses it. If there is no `RUN2`, `CSTRT2` or other signal in the type, it is not necessary to invent it in the code.

## Commands and owner of exits

In IO names, the prefix `C` means command/control signal: `CSTRT`, `COPN`, `CCLS`, `CENBL`, `CPOS`, etc. By default, such a signal has one owner - the equipment functional block.

External logic should not write directly to the `C*` output unless it is a described design exception. It must affect equipment through the command interface, parameters or agreed fields `EQCFG.C.CMD`. This rule is needed to avoid a second owner of the output when one POU turns a signal on and another in the same cycle turns it off.

For drive objects, the `CSTRT` physical startup output is the equipment command held. It does not need to be self-picked up due to the states of the automaton `STRTING` or `STRTD`. The state machine must evaluate the consequence of the command through feedback: `RUN`, `STA`, another signal of operation or readiness. The output itself is set by an explicit start command, sequence, or operating condition and is reset by an explicit stop, blocking, loss of readiness, or other specified condition.

Local signals of type `LRUN` should not be mixed directly into the PLC output command. They can be used for diagnostics, indication, a separate bypass rule or coordinated local mode logic.

## HMI-structures LVL2

HMI in PFw2 is a compact contract, not a copy of the internal `EQCFG`. For each LVL2-object, the HMI must provide the operator and external systems with enough information for monitoring, control and diagnostics, but not transfer all the service memory of the PLC.

A typical approach is that `EQHMI.STA` is used as a compact word or double word of states. Part of the bits describes the subject states of equipment, part - service characteristics, part - alarm.

In the current rules, the following agreements are important for many LVL2 objects:

- `EQHMI.STA.13` shows the actual blocking of `EQCFG.C.STA.BLCK`;
- `EQHMI.STA.12` shows the presence of forced subordinate channels or variables;
- `EQHMI.STA.15` indicates the presence of disabled/inactive real variables;
- `EQHMI.STA.18` is usually used for channel service error ie `AL3`.

For drive or starting mechanisms, the state of the pre-start delay should be consistently reported in `EQHMI.STA.6` as `PRESTART`. At the same time, the bits of `0..5` remain for the main operating states of a specific machine, and `STA.7` should not be used for prestart, because it may be needed for special modes, for example, reverse.

It is also desirable to unify the sequence of IO in HMI diagnostics. If different types of equipment show subordinate variables in the same logic, it is easier for the operator and debugger to read the state without constant retraining.

## Buffer exchange

Buffer exchange in PFw2 is designed to transfer configuration data as needed. The buffer is not owned by the client and does not contain session state. It is a transport that is temporarily filled with the data of a specific object.

A typical buffer structure should contain:

```iecst
TYPE EQ_BUF :
STRUCT
    ID     : UDINT;
    REQID  : UDINT;
    CMD    : UINT;
    PRM    : ARRAY [0..1] OF DWORD;
    R_PRM  : ARRAY [0..31] OF REAL;
    HASH   : UDINT;
    RESPID : UDINT;
END_STRUCT
END_TYPE
```

When reading, PLC fills the buffer, calculates the hash of useful data, and only then updates `RESPID`:

```iecst
IF REQBUF_READ THEN
    EQBUF.ID := ID;
    EQBUF.REQID := EQBUF.REQID + 1;
    IF EQBUF.REQID >= 16#7FFF_FFFF THEN
        EQBUF.REQID := 1;
    END_IF
    EQBUF.CMD := 0;
    EQBUF.PRM[0] := EQCFG.PRM;
    EQBUF.R_PRM[0] := EQCFG.ECUR_NOM;
    EQBUF.R_PRM[1] := EQCFG.ECUR_HISP;
    EQBUF.R_PRM[2] := EQCFG.ECUR_HIHISP;
    EQBUF.HASH := F_EQBUF_HASH(EQBUF);
    EQBUF.RESPID := EQBUF.REQID;
END_IF
```

The external system accepts the buffer after checking the expected `ID`, the equality of `REQID = RESPID` and the hash. To detect an update, the token is compared with the last received one; its distinctiveness does not in itself prove chronological novelty after a restart or counter rotation. The hash algorithm must match PLC; in the tested example, it also covers `CMD` and uses the REAL-parameter transformation with the 1000 scale. Details are given in [buffer description](general/bufer_EN.md).

Writing from the buffer must be symmetric to reading. If `READ` returns `R_PRM[0]`, `R_PRM[1]`, `R_PRM[2]`, then `WRITE` must accept the same indices back into the corresponding fields of `EQCFG`.

When counting persistent memory, all `*_CFG` fields cannot be counted as configuration fields. Only those parameters that are actually transmitted or planned to be transmitted through `PRM[]` and `R_PRM[]` are counted. Runtime-states, statistics, `ID`, current values, timers and internal memory do not belong to the persistent-configuration only because they physically lie in the `EQCFG` structure.

## alarm and blocking

In PFw2, technological alarms belong to LVL2 and above. The LVL1 can generate channel quality or fault indications, such as the `ALBAD`, but should not make technological decisions such as "the current is too high for this conveyor" or "the valve did not open within the specified time". Such solutions depend on the equipment and its logic.

A typical arrangement for aggregates:

- `AL1` - critical technological alarm;
- `AL2` - warning;
- `AL3` - service or channel errors;
- `BLCK` - actual blocking equipment.

`AL3` is a channel/service unreliability aggregate and can be reset each cycle before being re-generated from the current states of the slave variables. Separate technological alarms that must block equipment must be latched bits: they are set when a condition occurs and are reset only when explicitly unblocked or acknowledged.

For LVL1 service errors, a latched flag such as `ALBADL` can be used if it is necessary not to lose a short-term channel error that occurred during blocking or between reception cycles SCADA. LVL2 decides what exactly to do with this feature: to take into account in `AL3`, blocking, statistics or only in diagnostics.

All LVL2 units must support local and broadcast unlocking. A local command can be sent through `EQHMI.CMD = 16#2007`, broadcast - through `SYS.PLCCFG.CMDHMI = 16#7007`. Broadband unlocking should not start or stop equipment and should not change the `MAN/AUTO` mode.

## Command codes

For LVL2 commands, it is advisable to keep a single command card. The current arrangement uses the range `16#2000` for CM/LVL2. Examples:

Table 1. Command codes

| Code | Purpose |
| --- | --- |
| `16#2001` | to open |
| `16#2002` | to close |
| `16#2003` | to switch |
| `16#2004` | confirm alarm |
| `16#2005` | reset the alarm |
| `16#2006` | to block |
| `16#2007` | unlock |
| `16#2011` | run |
| `16#2012` | to stop |
| `16#2013` | turn on reverse |
| `16#2021` | more |
| `16#2022` | less |
| `16#2031` | enable manual mode |
| `16#2032` | enable automatic mode |
| `16#2033` | switch manual/automatic |
| `16#2034` | enable local mode |
| `16#2035` | disable local mode |
| `16#2036` | decommission |
| `16#2037` | put into operation |
| `16#2041` | reset the alarm counter |
| `16#2042` | reset the trigger/movement counter |

This map shouldn't prevent equipment types from having their own internal commands, but it's better to keep the general actions unified.

## State automata

PFw2 makes extensive use of state-oriented control. For LVL2, this is especially important, because equipment has not only signal values, but also logical states: stopped, starting, running, stopping, open, closed, moving, in intermediate position, blocked, etc.

A good practice is to separate the driver of the state machine from the control logic of the equipment. The automaton must observe the conditions of transitions and determine the state, and not arbitrarily tell itself where to go. This approach makes the code more transparent and allows you to better see ambiguous situations.

For valves and dampers with limit switches, the states "open", "closed", "opening", "closing", "intermediate/indeterminate position" are typical. If the equipment did not reach the end stop within the specified time, it is necessary to generate a corresponding alarm of lack of reaction or failure to reach the position. If equipment is between terminators when powered on, this may be a normal initial undefined state, not necessarily a crash.

For positional mechanisms with position feedback, the state can be determined not only by limit switches, but also by approaching the given position within the limits of insensitivity. If 100 % is set, the mechanism should go to the opening limiter; if 0 % - to the end of the closing; intermediate values ​​can be controlled by analog position.

## drive and inverter

For a drive with a frequency converter, it is worth highlighting a typical internal logic that can be reused in various LVL2 objects. At the same time, the universal profile management function, for example based on CiA402, should not be tied to PFw2-structures. It can accept a status word and Boolean commands, and return a command word and simple Boolean status symbols.

The LVL2 block, which has an inverter, already wraps this universal function in its object logic: readiness, local mode, blocking, set speed, HMI, parameters, alarm and simulation.

For IF mechanisms, the `MAN/AUTO` mode should not automatically determine the speed reference source. The work order is created in `EQCFG.CSPD`. If the control program wants to set the speed, it writes `EQCFG.CSPD` and outputs `MOVETO`. If `MOVETO = FALSE`, the value can be picked up from `EQHMI.CSPD`. Local buttons `LCUP` and `LCDN`, if present, change the work task itself with a specified step.

## Simulation

Emulation in PFw2 is not only needed for demonstration. It allows debugging PLC and HMI without physical equipment, checking state machines, commands, blocking and alarm.

It is desirable to move the simulator to a separate function or mirror block. It should look at commands, outputs, feedback, position and time, not at the internal state of the main automaton, if there is enough external information to simulate.

For example, for a valve with two limit switches, the simulator can look at `COPN`, `CCLS`, the current limit switches, and the travel time. For the position damper, it can increase or decrease the `POS` depending on the command and the time of the full movement, and the end caps can be formed from the position.

For simple motion simulations, it is worth using single-cycle pulses, for example `SYS.PLCCFG.PLS.P500MS`, and counting the step as a fraction of a full stroke in 0.5 s:

```iecst
dPos := 100.0 * 0.5 / T_MOVSP;
IF SYS.PLCCFG.PLS.P500MS THEN
    IF COPN.V THEN
        POS.V := POS.V + dPos;
    ELSIF CCLS.V THEN
        POS.V := POS.V - dPos;
    END_IF
END_IF
```

It is not necessary to use meanders of the `M1S` type as an integration step, because they can be active for many cycles in a row. You should also not tie the simulation to the internal state of the machine equipment: changing the control program can then break the simulator, although the physical model should remain the same.

The symbol `STA.SML` indicates a simulated signal. Usually, it should be set on simulated feedback/input variables (`SOPN`, `SCLS`, `RUN`, `RDY`, `POS`), and not on command outputs, unless the output channel itself is simulated separately.

## Persistent parameters

The equipment configuration parameters must be saved so that they can be restored after a new PLC program is loaded. One of the practical approaches is to allocate persistent arrays `DWORD` and `REAL`, in which the parameters that actually belong to the configuration are selectively written.

The key rule: persistent memory is calculated not by all fields of `EQCFG`, but by the buffer contract. If the parameter is passed through `EQBUF.PRM[n]`, it occupies a DWORD-like slot. If via `EQBUF.R_PRM[n]`, it occupies the REAL slot. If a field exists in a structure but is not buffered and is runtime state or statistics, it does not need to be automatically transferred to persistent.

This approach saves memory and does not mix different types of data. For example, nominal current, hysteresis, or analog alarm limit can be REAL parameters, and the set of enabled/disabled attributes of subordinate variables can be bits in `PRM`.

## Implementation example: Machine Expert

PFw2 can be implemented on various PLC/PAC platforms. EcoStruxure Machine Expert / Logic Builder is one proven example implementation, and the rules below describe its syntax and artifact handling. They are not requirements for the PFw2 architecture and should not be automatically ported to other platforms.

To access the bits of `WORD`, `DWORD` and similar variables, you can use direct dot bit access if supported by the environment:

```iecst
useLOLO := PRM.0;
useLO   := PRM.1;
useHI   := PRM.2;
useHIHI := PRM.3;
```

For static parametric bits, such an entry is often more readable than masks of the form `(PRM AND 16#0004) <> 0`.

After the final constructions `END_IF`, `END_CASE`, `END_FOR`, `END_WHILE` it is not necessary to put a separate semicolon as an independent instruction. In this environment, such a semicolon can be interpreted as an empty instruction. Semicolons are left after normal ST statements inside constructs.

## Migration from old PFw

Old PFw documents and early PFw2 drafts remain valuable, but must be read in historical context. They explain why LVL0, channel map, old HMI variable structures, `MODULES`, `TASK` and other mechanisms appeared. But these documents should not automatically override the current PFw2 rules.

During the migration of old scripts or projects, you must separately define:

- which old decision remains relevant conceptually;
- which decision is transferred to another level;
- which solution is removed as excessive;
- what data should now come from masterdata;
- which old HMI fields are no longer needed;
- which parameters should be stored via the new buffer contract.

For example, the old LVL0 is not carried over as a separate level, but the need to diagnose the quality of the signal does not disappear anywhere. It is implemented through LVL1 and aggregated in LVL2. The old technology alarms AIVAR are not transferred to LVL1, but the very idea of ​​limits, hysteresis and activation time remains and is implemented on LVL2 or in the auxiliary functions of LVL2.

## Recommended LVL2-type development sequence

For a new type of equipment, it is advisable to proceed as follows:

1. Describe the type in masterdata: type name, program `EQTID`, list IO, mandatory and optional signals.
2. Define `*_CFG` and `*_HMI`: what is the runtime state, what is the configuration, what is really needed HMI.
3. Define parametric bits: which LVL1 variables are used, which modes or logic options are selected.
4. Describe the state machine: basic states, transitions, commands, readiness conditions.
5. Implement IO-analysis and the command part without a second owner of the outputs.
6. Add technological alarm and blocking with latch logic where necessary.
7. Add `VAR_TO_EQSTAIO` and compact `EQHMI.STA` in the typical sequence.
8. Add a simulator that relies on commands, feedback and time, rather than on the internal state of the main machine.
9. Add buffering for parameters and check the symmetry of `READ`/`WRITE`.
10. Check which parameters actually fall into persistent memory.

This sequence is not a rigid algorithm, but it helps not to mix architectural layers and not to lose important rules.

## Open questions

PFw2 is still being formed, so some of the decisions remain subject to clarification. Among them:

- final structure of PLC-level documentation;
- whether and when to introduce a full-fledged TASK model;
- how to detail typical `HMI.STA` cards for different equipment groups;
- how to formally describe typical LVL2-patterns for drives, valves, dampers, weights, containers;
- how to better synchronize human manual, Codex skill and generator rules;
- which old PFw1 mechanisms should be kept as optional extensions, and which should be left as legacy.

This document should be read as the first compiled version of the manual. Current short rules for AI agents are stored in `codex-skills/pfw2-development`, and detailed design facts should be checked in the masterdata, generator and native artifacts of a specific implementation.


## procedural control

procedural control coordinates technological actions through commands and equipment states. Hardware elements are processed cyclically and independently, and their life cycle is separated from the technological logic steps. Procedure mode does not override CM mode, and using equipment by a procedure does not automatically change its classification.

[A separate section](proc/README_EN.md) explains rules, data, interfaces, states, commands, modes, and time. [Features of implementation](proc/implementation_en.md) separate proven mechanisms from legacy code discrepancies. Recipe engine, batch model and universal ownership of EM need further coordination; the available hardware stages do not confirm the readiness of these extensions.
