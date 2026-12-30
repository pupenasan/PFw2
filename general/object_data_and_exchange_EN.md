# Object data, configuration and external exchange in PFw2

[English](object_data_and_exchange_EN.md) | [Українська](object_data_and_exchange_UA.md)

## Purpose of demarcation

Controlling equipment PLC requires current values, states, commands, settings, statistics, and working memory algorithms. Only part of this data is always needed by the operator and external systems. For example, the drive state is always needed on the mnemonic, and the rated current is usually viewed or changed during setup.

PFw2 separates the object's internal data and its access interfaces. The compact HMI interface provides quick monitoring and control; a parameter buffer allows access to settings as needed. This reduces the amount of constant exchange, the number of external tags in properly licensed systems, and the dependence of HMI on the internal structure of the PLC program. A separate interface also allows you to limit the fields available for writing.

This document is the main thematic explanation of the principle. It harmonizes the terminology for the manual, change overview and [skill PFw2](../codex-skills/pfw2-development/SKILL.md). It does not introduce a separate general model of exchange: it is a description of the data and interfaces of the software elements within the boundaries [working concept of models](models_working_EN.md).

General principles are given separately from implementation examples. The `EQ_BUF` composition and exchange sequences below are checked against the current template export from 12 November 2026 and the generator. The actual composition of the fields and the behavior of a particular type are defined by its structures, processing code and generation from masterdata; the name of the structure does not imply this by itself.

## Data content and method of access

An example of the application of this distinction to signals is given in [description CM LVL1](../cm/lvl1_en.md): A variable structure contains values, parameters, and private storage, and `VARHMI` only passes the specified representation. The detailed composition and directions of the fields are given in the descriptions of specific types, references to which are collected in this review.

It is necessary to distinguish between two questions: what is the field needed for and through which interface is it available.

Table 1. Data content and method of access

| Category by purpose | Examples | Nature of use |
| --- | --- | --- |
| Current values and states | Current, speed, position, mode, active alarm | Updated during operation; the required part is published for HMI |
| Commands and work assignments | Start, stop, acknowledgment, speed task | Received through agreed interfaces and processed by object logic |
| Configuration parameters | Nominal current, thresholds, delays, parametric bits | Adjust behavior; are read and changed as needed |
| Identity and type | Symbolic name, `ID`, type equipment | They connect the data with a specific instance and the method of their interpretation |
| Statistics | Engine time, number of starts | Accumulates during work; has separate save and reset rules |
| Internal working memory | Previous values, time stamps, machine memory | It is necessary to implement the algorithm; does not become a setting due to placement in `CFG` |

The name "real-time data" in this context refers to real-time exchange. It does not, by itself, establish a guaranteed network latency or polling period.

## Contents of CFG

An example of the organization of this data for equipment is given in [general description CM LVL2](../cm/lvl2_en.md): common core, type-specific data, instance isolation, and parametric interface.

The historical name `CFG` is preserved in the names of internal structures, but their meaning is broader than configuration parameters. `*_CFG` can contain instance-specific status, commands, settings, statistics, and memory. Inside the PLC, this data is used to execute algorithms and interact via agreed fields.

For example, in the equipment structure, the rated current is a parameter, the current current is the operating value, the number of starts is a statistic, and the previous timestamp is the memory of the algorithm. Co-location does not make them the same category.

Access inside PLC also has limits: having a field in a structure does not give another object the right to modify the private memory of its handler. Agreed commands, parameters and interface fields are used. The memory of a specific equipment is stored in its data, in particular when one local FB serves several instances in a row.

## What the HMI transmits

The suffix `HMI` in the names of structures and interfaces indicates their main use — exchange with SCADA/HMI systems. At the same time, this interface is also used for exchange with other external clients, such as IoT gateways and integration applications. Such clients use the same agreed data and command contract; the name `HMI` does not limit its customers to operator interfaces.

Peer PLCs and external applications may also use `*_HMI`. Write `CMD` once, observe the expected `STA` reaction and retry only when the action can safely be repeated. A cleared command does not confirm execution. Another client can overwrite a pending command. PFw2 does not arbitrate writers. Use `PLC_HMI.STA` for controller state and area or equipment fields for the respective target. Place `FRC` controls where operators need them, with project-defined access.

`*_HMI` is a compact external object contract. It transmits values, states, alarms, modes and commands required by the operator and external systems. Its composition depends on the type of equipment and monitoring and control needs.

The HMI representation does not cover the entire runtime state of PLC and does not copy the entire structure of `*_CFG`. Bits can be packed into words, and internal fields can be combined into consistent characters. Thus, the internal implementation can be changed while maintaining the external contract.

In the tested example, `drive_HMI` contains `ID`, `STA`, `IOSTA1`, `CMD`, and `CULTUREID`. Therefore, a runtime immutable identifier can be part of a permanent HMI exchange. The frequency of changing the field and the need to transfer it constantly are different criteria.

The parameter may also be required in a continuous exchange, for example for display or trending. It is explicitly included in the corresponding contract. At the same time, the service view of the current value does not convert this value into a configuration.

There is a separate mechanism for LVL1: `VARHMI` is used for mapping to display and debug buffers, not as a stand-alone operator contract for each variable. Details are given in [description LVL1](../codex-skills/pfw2-development/references/lvl1-vars.md).

## ID, object type and the scope of CLSID

In PFw2, instance identity and instance type have different purposes.

`ID` has type `UDINT` and is generated from the symbolic name:

```text
ID = HASH(ObjectName)
```

The generator uses the equipment name for equipment, and the variable name for the variable. Manual assignment according to the old numbering scheme is not used. Renaming changes `ID`, so external links and saved settings need to be reconciled. Hashing does not guarantee the absence of collisions: the uniqueness of the identifiers in the exchange set must be checked. The index LVL1 in the mapping array is a separate addressing method and does not replace `ID`.

`CLSID` is not used as a universal PFw2 class identifier. The equipment type is specified by the description in masterdata and the corresponding structures and handler. `EQTNAME` associates equipment with a human-readable type name; `EQTID` is used to generate program names FB and structures. Parametric bits configure behavior options. `ID` does not encode the type or format of buffer parameters.

In the old PACFramework, the `ID + CLSID` pair was also used to recognize an object occupying a shared buffer. This mechanism is not automatically ported to PFw2. `CLSID` Residual declarations in historical template procedural types are not a general equipment PFw2 identification rule.

Check generated `ID` values within each physical PLC, across all tasks and areas. CM LVL2 and higher equipment share one namespace. All CM LVL1 types share a second namespace. The same value may occur in different namespaces or on different controllers. When combining data, include the PLC identity and distinguish namespaces where needed.

`ID = 0` is reserved in both namespaces. Reject a zero hash or a collision in the same namespace during generation. Report the PLC, namespace, ID and affected names. Never renumber automatically. A rename changes the hash. Zero remains valid for `TASK_CFG.ID` and `AREAID`.

## Parameter access through a buffer

A parametric buffer is a data transport. The client reads the parameters of the selected equipment, checks the response and saves it locally for viewing and editing. To apply changes, the client forms a separate record request. It is not necessary to hold the buffer while the configuration window is open.

The tested implementation uses type `EQ_BUF` and `EQBUF` is the name of the handler parameter. It contains:

Table 2. Access parameters via buffer

| field | Purpose |
| --- | --- |
| `ID : UDINT` | The identifier of the equipment whose data is transferred |
| `REQID : UDINT` | The request or version marker of the published data |
| `CMD : UINT` | Buffer command |
| `PRM[0..1] : DWORD` | Integer and bit parameter slots |
| `R_PRM[0..31] : REAL` | Valid parameter slots |
| `HASH : UDINT` | Checksum according to the buffer algorithm |
| `RESPID : UDINT` | Processing completion marker; is written after the data |

The array sizes and checksum algorithm are the details of this implementation example. The value of each slot represents a contract of a specific type of equipment. `ID` alone is not enough for the external system to know how to interpret `R_PRM[n]`: the type information from masterdata and a description of its parameters are required.

During a read, the handler writes `ID`, updates `REQID`, populates agreed parameters, calculates `HASH`, and finally writes `RESPID := REQID`. The client accepts the snapshot after checking the expected `ID`, equality `REQID = RESPID` and the checksum. To detect an update, compares the token with the last one received. Marker inequality means a different version; it does not by itself prove chronological novelty after restarting or rotating the counter.

During a write, the verified handler accepts data only if the command matches, `ID` matches, `REQID <> RESPID` does not match, and the checksum is correct. After passing the parameters, it clears the command and confirms the processing via `RESPID`. Fields and record indexes must correspond to read. For example, if the nominal current is transmitted through the `R_PRM[0]`, it must be received back from this same slot.

The checksum verifies the consistency of the transport data; the valid ranges and conditions of application of the parameters require checks in the corresponding handler. Lack of session ownership does not automatically resolve conflicts between multiple clients simultaneously writing to a shared buffer.

The parameter buffer is not a constantly updated copy of the entire `CFG`. Live mapping and service buffers have their own contracts. Details of parameter exchange are given in [buffer description](bufer_EN.md) and [reference skill](../codex-skills/pfw2-development/references/buffer-and-persistent.md).

## Configuration and save after restart

Placing in `*_CFG` does not automatically save the field in persistent memory. To restore the configuration, the settings that must survive the restart or loading of the program are selected.

In the pattern with persistent arrays `DWORD` and `REAL`, the amount of parameters is calculated according to the agreed mapping in `PRM[]` and `R_PRM[]`. The presence of a field only in the internal structure is not proof of its participation in this exchange or preservation.

Statistics may need to be saved separately, but this does not make it a configuration. IDs, current values, timers, and machine memory are also not included in the set of saved settings automatically. Their recovery rules are described separately.

## Example of use

During drive operation, the operator sees the status and available commands through `*_HMI`. Current current and internal timestamps are handled in equipment data; only the required values ​​are transferred to the outside.

When the adjuster opens the parameters, the client requests them through the buffer. The nominal current and thresholds are copied to the local form after checking the identity and integrity of the response. Editing the form does not yet change how the drive works. A separate write command passes the prepared parameters to the handler, which checks the request and applies them according to its algorithm.

In the documentation of this type, the composition of the HMI interface, the values ​​of the parametric buffer slots, the conditions for applying changes, and the set of saved settings are separately indicated. All these descriptions should interpret the fields in the same way regardless of where they are physically located.
