[masterdata PFw](README_EN.md)

# eqio — signaling interfaces of equipment types

[English](eqio_en.md) | [Українська](eqio_uk.md)

> **Deferred.** Final agreement on [the scope of master data and generation](README_EN.md) is pending.

equipment of the same type has the same signal roles: for example, start command, operation confirmation and readiness. Table `eqio` defines these roles, the types of the corresponding process variables and their contents. One line describes one interface signal of one type of equipment.

Table table describes a type interface, not a list of specific tags or physical channels. Specific variables belong to `tag`; their bindings to instances of equipment and its interface are elaborated in the description of this table. The entry in `eqio` itself does not create a type handler.

## Mandatory fields

Table 1. Mandatory fields `eqio`.

| field | Contents | Filling rule |
| --- | --- | --- |
| `EQTID` | Character identifier of type equipment | Only available value is `eqtype.EQTID` |
| `IOPROP` | Signal designation in the type interface | According to its technological role and signal naming rules |
| `IOTYPE` | Type of process variable PFw for this signal | Only variable type PFw with the described contract is available |
| `IODESCR` | A human-readable description of the purpose of the signal | Explains the meaning of the signal for this type of equipment |

`EQTID` refers to [directory of types of equipment](eqtype_en.md). An arbitrary identifier without a corresponding entry in `eqtype` is not allowed.

For `IOTYPE`, the current described list is: `DIVAR`, `DQVAR`, `AIVAR`, `AQVAR`, `WIVAR`, `WQVAR`, `DWIVAR`. Contracts and type assignments are given in [description CM LVL1](../cm/lvl1_en.md). New text in a cell does not create a new type; before using an additional type, it must be entered and described in PFw. The signal designation itself does not indicate the data type.

## Automatically obtained type name

`EQTNAME` is an additional derived field for readability. It is automatically named from `eqtype.EQTNAME` to `EQTID`. It is not manually filled in or redefined. The source of the name remains `eqtype`; the specific table editor, search formula or other method of obtaining is not established by the contract.

In the original example, these two fields were named `DEVTNAME` and `DEVTDESCR`. In the new format, they have the names `EQTID` and `EQTNAME`: we are talking about the equipment type, not the hardware device (device). The former `DEVTDESCR` here corresponded to the type name, not to the separate description of `eqtype.EQTDESCR`.

## Signal designations and tag names

For `IOPROP` apply [tag naming rules](../general/naming_EN.md), in particular the rules of signal suffixes:

- output control signals are marked with the initial `C`: `CSTRT`, `COPN`, `CPOS`, `CMD`;
- input signals and feedback are designated without the initial `C`: `RUN`, `RDY`, `POS`, `STA`;
- the local command from the physical remote is input PLC, for example `LRUN`;
- numerical refinements such as `RUN2` must be explained in the interface description.

In the form of the name `EQNAME_IOPROP`, the object `M101` with the signal `CSTRT` receives the tag `M101_CSTRT`. This is an example of the application of the recommendation, not a requirement for the same number of parts for all names. Explicit communication of the tag with equipment and its interface signal is stored separately; it is not replaced by name resolution.

`IODESCR` explains the role of a signal in a specific type. For discrete signs, you also need to explain the meaning of the values, and for commands, the method of action, such as a held level or pulse. Additional explanations can be placed in `IOCOMMENT`; the final format of this field is still being finalized.

## Additional fields of the original example

Table 2. `eqio` additional fields and their processing status.

| field | Content and status |
| --- | --- |
| `EQTNAME` | The derived name of the type to view; automatic receipt agreed |
| `IOSCALE` | Scaling information; applicability and format are still being negotiated |
| `IOCOMMENT` | Additional explanations of the signal; the format is still being refined |
| `DECLAR` | Auxiliary derivative text of the declaration; is not included in the required output data |
| `HMIPROP`, `HMITYPE` | Additional fields of presentation HMI; the exact semantics and applicability are still being negotiated |
| `CFGPROP`, `CFGTYPE` | Additional fields of presentation CFG; the exact semantics and applicability are still being negotiated |

## Example presentation

Table 3. Conditional signal of the drive type interface.

| `EQTID` | `IOPROP` | `IOTYPE` | `IODESCR` | `EQTNAME` |
| --- | --- | --- | --- | --- |
| `MIXDRV` | `CSTRT` | `DQVAR` | Stirrer start command | Stirrer drive |

The example assumes the presence of `MIXDRV` with the name "Agitator Drive" in `eqtype`. The last column is taken from this guide. The example does not set the out-of-the-box type in the PFw library.

## Limits of agreement

The agreed minimum is `EQTID`, `IOPROP`, `IOTYPE`, `IODESCR`; `EQTNAME` is an additional automatically received field. The detailed formats of the additional fields, the way to represent the optional type signals and the binding rules for specific tags are specified below. The presence of a signal in the type interface does not mean the presence of a physical channel in each instance of equipment.
