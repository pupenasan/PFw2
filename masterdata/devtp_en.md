[masterdata PFw](README_EN.md)

# devtp — hardware device types

[English](devtp_en.md) | [Українська](devtp_uk.md)

> **Deferred.** Final agreement on [the scope of master data and generation](README_EN.md) is pending.

Table table presents a directory of device types: PLC, I/O modules and other control system hardware devices. One line describes one type to which specific devices belong. Its place in the system explains [Device model](../general/device_model_EN.md).

## Mandatory fields

Table 1. Agreed mandatory fields `devtp`.

| field | Contents | requirement |
| --- | --- | --- |
| `DEVTNAME` | Designation of the type of hardware device or module | Unique in the device type directory |
| `DEVTDESCR` | A human-readable description of the type | Explains the purpose and main distinguishing characteristics of the device |

Here the prefix `DEV` refers to the device itself. These fields do not replace `EQTID` and `EQTNAME` types of technological equipment.

## The corresponding data type

For each type from `devtp`, a separate named data type representing the interface of this device in the program is assumed. Specific devices of the same type have their own instances of such data. This is the target principle of the model, not an assertion of already prepared types for all rows of the existing example.

A directory entry itself does not create a data type. Its composition needs description and implementation. An additional field `DEVPLCTYPE` has been agreed to explicitly indicate the name of the software type. It represents the data type name of the device representation in PLC and distinguishes it from the hardware type designation of `DEVTNAME`. The field is optional; the rule for obtaining the name of the data type in its absence has not yet been established. This rule also does not establish a separate FB for each device.

The value of `DEVPLCTYPE` must correspond to the described data type of the selected PLC implementation. Writing a name does not create this type and does not prove that it matches the device interface. Separate sheet `devtpio` is excluded from the new contract. The composition and interface are described together with the data type; the principle of a separate named type for each type of device is preserved. This solution does not remove the sheet from existing project sources.

## Additional fields

Table 2. `devtp` additional fields and their approval status.

| field | Content or status |
| --- | --- |
| `DEVPLCTYPE` | Agreed additional field: the name of the data type of the device representation in PLC |
| `DICNT` | Agreed additional field: number of discrete input channels of type |
| `DQCNT` | Agreed additional field: number of discrete output channels of type |
| `AICNT` | Agreed additional field: number of analog input channels of type |
| `AQCNT` | Agreed additional field: number of analog output channels of type |
| `N` | Numerical designation in the example; necessity and semantics are still agreed upon |
| `DOC` | Type documentation; the link format is still being refined |
| `BRAND` | Device manufacturer |
| `MODI` | The name is saved from the example; the exact content needs to be clarified |
| `MODELREF` | The name is saved from the example; the exact content and format need clarification |

Additional fields are not included in the agreed mandatory set. The decision on `N` in `eq` does not automatically apply to `devtp`; deletion of existing columns is not performed only on the basis of their optionality.

## Channel capacity

For budget accounting, four additional fields `DICNT`, `DQCNT`, `AICNT`, `AQCNT` were agreed. They describe the capacity of a type, not the number of free channels of a particular instance. Record `devs` receives this information via `MODTYPE`; used and free channels are accounted for a specific module or interface.

In each capacity field, `0` means that there are no channels of the corresponding class, and an empty field means that the number is not specified. An empty value is not equal to zero: with an unknown capacity, the number of free channels of this class is not calculated.

Other classes of channels are not currently included in this budget. Accounting for network interfaces is considered separately. For channels, the capacity of which depends on the setting of the modes, the accounting method is currently chosen by the project developer; the actual capacity can be set manually. There is no universal formula, mandatory override fields in `devs`, or a requirement to create a separate type for each configuration.
