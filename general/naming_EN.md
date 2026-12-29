# Naming rules and guidelines in PFw2

[English](naming_EN.md) | [Українська](naming_UA.md)

The names help to associate the equipment, its signals, the PLC program and the operator interfaces. An understandable name allows you to find the desired signal without knowing its physical address, and persistent names preserve connections between parts of the project during generation and maintenance.

The document continues the PACFramework v1 guidelines for naming framework components and elements. It preserves the applicable rules and takes into account current PFw2 implementation types, interfaces, and practices. The technical basis is verified with the export from 12 November 2026 and the generator. General recommendations are separated from the specifics of the implementation example; the convention names below illustrate the rules and do not specify a mandatory list of tags.

## 1. How to choose a name

First, choose a clear equipment or automation tool identifier, preferably consistent with the automation scheme or P&ID. Then add the designation of a specific signal if one instrument has several signals. The physical link to the module and channel should be kept separately from the technological name.

For software identifiers, use Latin letters, numbers and underscores, taking into account the limitations of the target environment; it is advisable to start a new name with a letter. Provide explanations and operator names in Ukrainian. Keep case and abbreviation consistent within the project: do not arbitrarily replace `CSTRT` with `CStart` or `SOPN` with `SOpen`.

Names must be unambiguous in the space of their use. Repetition of names in different containers does not automatically mean different identities: you need to consider which name actually goes to the `ID` calculation and the external exchange. Hashing does not guarantee the absence of collisions.

Check generated `ID` values within each physical PLC, across all tasks and areas. CM LVL2 and higher equipment share one namespace. All CM LVL1 types share a second namespace. The same value may occur in different namespaces or on different controllers. When combining data, include the PLC identity and distinguish namespaces where needed.

`ID = 0` is reserved in both namespaces. Reject a zero hash or a collision in the same namespace during generation. Report the PLC, namespace, ID and affected names. Never renumber automatically. A rename changes the hash. Zero remains valid for `TASK_CFG.ID` and `AREAID`.

## 2. Names of technological variables LVL1

The recommended form is kept:

```text
UNIT_INSTRUMENT_SIGNAL
```

- `UNIT` — installation, location, unit of equipment or other group required for unique identification.
- `INSTRUMENT` is the identifier of the automation tool according to P&ID or the accepted project scheme.
- `SIGNAL` — clarification of the specific signal of this tool.

The frame does not indicate the marking rules on P&ID. It is recommended to use the identifiers adopted in the schemes. The hierarchical designation from the scheme can be distributed between `UNIT` and `INSTRUMENT`; instead of the numerical number of the contour, another agreed designation is possible.

Examples:

```text
T101_TT1      — temperature from TT1 in tank T101
T101_TT1_PV   — the same signal with an explicit value designation
T101_LS1      — level switch
T101_LSH      — alternative designation of the high-level switch
T101_TV1_CPOS — valve TV1 position setpoint
T101_TV1_POS  — valve TV1 position feedback
```

`SIGNAL` can be omitted if the facility has one communication signal with PLC and the name remains unique.

### Number of name parts

Three parts is a recommendation for readability, not a required format for all tags. In the current implementation, the following form is also used:

```text
EQUIPMENT_SIGNAL
```

For example, the conditional `M101_CSTRT` and `M101_RUN` indicate the command to start and confirm the operation of one drive. If the equipment identifier is composite, `U101_M1_CSTRT` and `U101_M1_RUN` are possible.

So, the practical basis of the name is **equipment identifier or automation tool and signal designation**. The identifier itself can contain several parts. Do not infer an object's role, Equipment level, or physical address from the number of underscores alone. The connection of the signal to the equipment must be specified explicitly; the name itself does not replace this connection.

### Formation of TAGNAME in masterdata

For equipment signals, the form `EQNAME_ITEMNAME` is recommended: the name of the specific equipment and the signal designation of its interface. A correct unique value of `TAGNAME` is required, not a specific way of filling it. The combination of `EQNAME`, underline and `ITEMNAME` can be used as an example of automatic formation.

Reserved and internal variables or symbols from schemas may have another acceptable form. If necessary, the name is set explicitly in masterdata; clear connections with equipment and interface are preserved. Detailed rules are given in [contracts tag](../masterdata/tag_en.md#formation-of-the-tag-name). Distinguish this source name setting from manually editing the generated ST/XML.

### Several signals of the same type

Numerical refinement allows you to distinguish several signals of the same purpose: `RDY2`, `RUN2`, `CSTRT2`, `POS1`, `POS2`. This practice is currently implemented. The value of the number must be explained in the description and interface of the type: the suffix `RUN2` by itself does not explain the operation of which mechanism it confirms.

## 3. Signal suffixes

The suffix describes the purpose of the signal, not its address or method of transmission. The values ​​through the physical I/O and through the network device can have the same technology designation.

For output control signals, use a suffix starting with `C`: `CSTRT`, `COPN`, `CCLS`, `CSPD`, `CPOS`, `CMD`. For input signals, use the designation without the initial `C`. This rule applies to the **suffix**, not the entire name: the equipment ID can start with `C` for login as well.

The local command from the physical remote is the input to the PLC. Therefore, `LRUN`, `LCUP`, `LCDN` are applicable for it, and `CSTRT`, `CUP`, `CDN` are applicable for the original engine command.

### Discrete input signals

Table 1. Discrete input signals

| Suffix | Purpose |
| --- | --- |
| `ALM` | Device crash |
| `WRN` | Device warning |
| `RDY` | Ready device or control circuit |
| `PWR` | Availability of power supply to the control circuit; recommendation inherited from v1 |
| `RUN` | Confirmation of device operation |
| `WRK` | Alternative project designation of work |
| `RMT` | Indication of remote mode or local/remote switch position |
| `LSTP` | The local stop button is pressed |
| `LRUN` | Local launch or job request |
| `QYS` | Power or service disconnector status |
| `SCLS` | The position is closed |
| `SOPN` | The position is open |
| `SPDC` | A discrete speed control signal, for example pulses from an inductive sensor |
| `LCUP` | The local team is more |
| `LCDN` | The local team is less |

For `RMT`, `QYS`, `LSTP` and similar signs, the meaning of the values `TRUE` and `FALSE` should be explained. The name is not a substitute for polarity matching and handling of normally closed contacts.

### Measured values and feedback

Table 2. Measured values and feedback

| Suffix | Purpose |
| --- | --- |
| `PV` | A floating value |
| `POS` | Fluid position |
| `SPD` | Actual speed or frequency |
| `ECUR` | Motor current |
| `WT` | weight |
| `FT` | Consumption or flow, if such designation is adopted in the project |

The suffix does not indicate a data type. For example, the weight may come over the network as a value of `DWIVAR`; `WT` does not oblige you to use `AIVAR`. Units, format, and scaling must be described separately.

### Discrete output control signals

Table 3. Discrete output control signals

| Suffix | Purpose |
| --- | --- |
| `CSTRT` | Start or hold work permit |
| `CSTP` | stop |
| `COPN` | Open or open/close with single signal control |
| `CCLS` | close |
| `CFRW` | Moving forward |
| `CBWR` | Movement back |
| `CRVRS` | Reverse or reverse/stop |
| `CRMT` | Enable/disable remote control |
| `CBLK` | Remote blocking |
| `CCLR` | Reset alarm |
| `CUP` | More; for the corresponding mechanism, `COPN` is possible |
| `CDN` | Less; for the corresponding mechanism, `CCLS` is possible |
| `CRST` | Device error reset if provided by its interface |

For each type, you need to specify how the command works: impulse, held level or other agreed mechanism. `CSTRT` is not a confirmation of actual performance; for this, appropriate feedback is used.

A control signal usually has one owner — the corresponding object LVL2. Other process logic passes the request through its command interface. The presence of `C` in the title does not grant the right to arbitrarily record physical output; processing I/O and explicitly provided service modes have their own rules.

### Analog tasks and word signals

Table 4. Analog tasks and word signals

| Suffix | Purpose |
| --- | --- |
| `CSPD` | Set speed or frequency |
| `CPOS` | The given position of the executive mechanism |
| `STA` | Status word from the device |
| `CMD` | Command word for the device |

Current word types include `WIVAR` and `WQVAR`. For example, conditionals `M101_STA : WIVAR` and `M101_CMD : WQVAR` represent the status and command of a network drive. The composition of bits indicates the interface of the device; suffixes do not specify a universal protocol for all drives.

### Project additions

The list of suffixes is open. In the tested implementation, in addition to the above, `CSTCL`, `CENBL`, `ON24`, `ON220`, `LSL`, `LSM` were used, in particular. These are examples of design notation, not a mandatory PFw2 kernel dictionary. The content of the new notation must be agreed upon and explained in the signal description and interface of the corresponding type.

## 4. Backup points and stubs

For the backup point, you can use the inherited templates `REZDI1`, `REZAI1`, `REZDO1`, `REZAO1`. Parts `DO` and `AO` here are historical designations in the names, not names of current structures.

The current example implementation uses a different convention: the pool name reflects the hardware binding — shield, PLC, module, and channel. Generalized example: `CAB1_PLC1_R2_DQ16_8`. This allows you to find a backup channel before assigning it a technological role. This format is a project and is not installed as a single PFw2 format. The recommendation for the initial `C` in the control suffix applies to signals with a technological purpose; the reserve hardware name does not contain such a suffix.

After assigning a reserve to a real signal, the name, description, connection to equipment, and dependent interfaces must be updated by agreement. If the name is involved in the formation of `ID`, such renaming changes the identity.

Reserve should not be confused with `DUMMY`. The backup point has a real channel or is intended for a future signal. The `DUMMY` is a template stub without a real channel that can be substituted for a missing interface signal. In the implementation example, the names of the type `TMPL.*DUMMY` are used; their content is described in [to the general description of LVL1](../cm/lvl1_en.md).

## 5. Types, Structures, and Fields

Current discrete and analog output types are named **`DQVAR` and `AQVAR`**. The historical `DOVAR` and `AOVAR` are not the names of their current structures. The name of the technology tag does not need to be changed automatically just by changing to a different type name. The complete list of considered types is given in [description LVL1](../cm/lvl1_en.md).

Field names and bitwise attributes must be unique within the same representation level. For end-to-end representation, do not create conflicts between the field name and the expanded bit name, for example two `VAL` in the same area.

Time attributes are recommended to start with `T_`: `T_PREV`, `T_STEP1`, `T_MOV_MS`. A handler's private temporary memory does not become an external interface just by virtue of a clear name.

Structures use the following notations:

Table 5. 5. Types, Structures, and Fields

| Designation | Content and limits of interpretation |
| --- | --- |
| `STA` | A condition or group of symptoms; access rights depend on specific fields |
| `CMD` | A team or team structure |
| `ALM` | alarm and their aggregates |
| `PRM` | Parameters, including bit parameters |
| `R_PRM` | Parameters of type `REAL` in the corresponding buffer |
| `RT` | The object's working memory |
| `C` | The common part of equipment in the corresponding structure template |
| `*_CFG` | Internal instance data: Can contain settings, state, commands, statistics, and memory |
| `*_HMI` | Agreed representation for external exchange, including SCADA/HMI and other clients |

`CFG` does not mean that all fields are settings for non-volatile storage. `HMI` does not limit the range of consumers to operator interfaces only. Details are given in [data description and exchange](object_data_and_exchange_EN.md).

The program identifier of the equipment type should be distinguished from its instance name and the human-readable type name. Names of FB and structures can be formed from the type identifier, for example `DriveFB`, `Drive_CFG`, `Drive_HMI`. The specific forms of FB names and imitators depend on the implementation pattern adopted; ending `FB` is not a universal requirement for all available handlers.

## 6. Persistence of names and renaming

In the current generation, `ID` is formed as `HASH(ObjectName)` from the symbolic name equipment or variable. Therefore, renaming changes the input to the ID calculation and needs to be checked for consequences. A hash does not encode the type of an object and does not guarantee uniqueness; service mapping index LVL1 is a separate concept.

When renaming, you need to match software links, signal connections to equipment, external exchange, saved settings and historical data if they use this name or `ID`. Make changes to the project data source and generation rules, and then reproduce the dependent artifacts. Manually renaming only the generated ST/XML does not provide a permanent change.

The format and rules for keeping project data is a separate contract. To understand these recommendations, it is enough to distinguish the equipment name, the signal name, the type identifier and their relationships.

## 7. Differences from recommendations v1

The connection of names with schemes, the form `UNIT_INSTRUMENT_SIGNAL`, the ability to omit the designation of a single signal, the control suffixes from `C`, the time prefix `T_` and the main dictionary of abbreviations have been preserved.

The variable number of parts of the name and the clear connection of the signal with equipment have been clarified; added word signals, numerical clarifications, and expanded vocabulary. Reserve points are separated from stubs and the project format of reserve hardware names is separated from general recommendations. Fixed names `DQVAR`/`AQVAR`, wider content of `CFG` and the effect of renaming to `ID`.

For agents, the relevant rules are provided in [reference name](../codex-skills/pfw2-development/references/naming.md). The specifics of a specific project should be checked with its current data, generator and native artifacts, and not deduced only from examples of names.
