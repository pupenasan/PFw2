[masterdata PFw](README_EN.md)

# devs — configuration devices and modules

[English](devs_en.md) | [Українська](devs_uk.md)

> **Deferred.** Final agreement on [the scope of master data and generation](README_EN.md) is pending.

Table table represents the specific devices, modules and interfaces in the hardware configuration of the control system. One line associates the designation of the module or interface with its type and belonging to the station and device. The purpose of this presentation is to explain [Device model](../general/device_model_EN.md).

## Mandatory fields

Table 1. Mandatory fields `devs`.

| field | Contents | The rule |
| --- | --- | --- |
| `STN` | Designation PLC/station to which the record belongs | Indicates the property in the system configuration |
| `DEVNAME` | Designation of a device, island or local group of modules | Combines related entries of modules or interfaces |
| `MODNAME` | Designation of a specific module or interface | Must uniquely identify it in the binding space |
| `MODTYPE` | Type of module or device | Only the existing value `devtp.DEVTNAME` from [type guide](devtp_en.md) |

For example, you can set `STN = PLC1`, `DEVNAME = PLC1_R2`, `MODNAME = PLC1_R2_1AI8`, `MODTYPE = TM3AI8` for the analog input module. For a network device, `DEVNAME` can represent the device itself, and `MODNAME` can represent its exchange representation. Detailed rules for identifiers and placement are still being worked out; the same physical depth for all records is not assumed.

## Additional fields

Table 2. Additional fields `devs` maintained as needed.

| field | Purpose |
| --- | --- |
| `MODPOS` | For the convenience of binding the position of the module in the device, island or other hardware group; is not universally binding |
| `DEVCAD` | Designation in the electrical documentation; format details are still being worked out |
| `BOX` | Storage cabinet; filled in when the project requires such ownership |
| `ADR` | Device or interface address when it is to be stored in masterdata |
| `ADR2` | Additional address when required for a specific device or interface |
| `ADRSW` | Additional designation of addressing in the software configuration; the exact content depends on the application |
| `DIFREE` | Estimated balance of discrete input channels |
| `DQFREE` | Estimated balance of discrete output channels |
| `AIFREE` | Estimated balance of analog input channels |
| `AQFREE` | Estimated balance of analog output channels |

Address fields are not limited to one universal format. Their meaning must be explained for the respective interface: for example, IP-address or designation in the exchange configuration. Do not require an address field that does not apply to the device, and do not automatically interpret `ADR2` as the address of a specific predefined port.

`MODPOS` helps map the entry to the module position, but does not replace its name with `MODNAME`. The format and start of numbering are set by the corresponding hardware configuration.

## Budget and free channels

It is suggested to keep track of the channel budget in `devs`, in particular the number of available and free channels of a specific device or module. This does not require creating `tag` entries for all available channels. Filling `tag` with the entire reserve is not offered as a budget accounting option.

To display the balance, additional calculation fields `DIFREE`, `DQFREE`, `AIFREE`, `AQFREE` were agreed, respectively, for `DI`, `DQ`, `AI`, `AQ`. They are calculated according to the following rules, and not filled in manually. Manually specifying the capacity of the configured module does not mean manually specifying the balance.

[An example of Google Sheets formulas](channel_budget_sheets_en.md) shows unique channel counts and rebind warnings. This is an example for adaptation, and not already implemented formulas of a specific project.

Capacity should be based on device type and configuration. Variable bindings provide information about the hardware points used; several variables on one input should not increase the number of occupied channels. A listing of all `tag` lines is not a complete capacity source.

**A free channel is an available device channel that has no `tag` variables bound to it.** This is free for software binding, not an indication of no electrical connection or technological use.

Zero capacity means no channels of the corresponding class. An empty capacity means that no quantity is specified; in this case, the number of free channels of this class is not calculated and is not replaced by zero.

For a known capacity, the remainder is equal to the capacity minus the number of occupied unique hardware points of the corresponding class. If there are more occupied points than capacity, this is a masterdata consistency error. The negative remainder is kept for clarity and is not replaced by zero; it shows the overflow, not the physical number of free channels. The error indication method is selected in the implementation of the table.

The budget checker does not check the existence of each specified channel. Permissible `CHNAME` and the method of their verification is set by the project developer [channel designation rules](tag_en.md#channel-designation-chname); capacity does not specify a universal range of numbers.

Repeated bindings of the same hardware point must contain the same `CHTYPE`. Different values ​​are a consistency error that must be eliminated for a reliable count by class; one point is not counted in several classes because of such a conflict.

Any bound variable takes a hardware point for this count, even if `EQNAME` is empty or the entry is named fallback. Several variables on one input occupy one channel. The signal value and the current `ENBL` do not change the result. Therefore, an old backup entry with a binding means a channel that is occupied by a binding, although technologically it may remain a backup.

The type capacity source is agreed additional fields `devtp.DICNT`, `DQCNT`, `AICNT`, `AQCNT`, available through `MODTYPE`. The budget currently covers `DI`, `DQ`, `AI`, `AQ`; network interfaces will be considered separately. For configured channels, the method of capacity accounting is chosen by the project developer; manual setting of the actual capacity is allowed. The universal formula and override rule for type fields are not set. The specific implementation of the formulas in the table has not yet been established. This section does not establish new required fields or out-of-the-box implementation of counters.

An additional feature of local or network access at the device or interface level in `devs` is considered as a possible simplification. Such a feature would characterize the specific placement and connection, not the hardware type in the `devtp`. The name of the field, the exact meaning and the relationship with the classification of channels have not yet been agreed upon.

The criteria of "networkability" are defined by the developer for a specific project and described in its rules. The framework does not establish a universal classification for this feature: in particular, belonging to the remote island I/O does not in itself determine its meaning.

## Fields not included in the new contract

`N`, `DECLAR`, and the field named `PRCINOT` in the original example (referred to during reconciliation as `PRCINOUT`) are removed from `devs`, including additional fields. They are not required for this contract. This solution does not automatically modify fields of the same name in other tables or existing applications.

## Extensions and limits

An optional by field can be added for notes during development and debugging [the general rule of working marks](README_EN.md#expanding-the-composition-of-the-fields). The project developer chooses the name and format; checkmark is not the current diagnostic status of the device.

The given composition does not limit masterdata only to these columns: you can add project fields for [general rules of expansion](README_EN.md#expanding-the-composition-of-the-fields). New information must not change the content of agreed fields.

An entry describes a configuration position or interface. Reference to a specific physical product may be optional; there is no mandatory asset field here. Binding of technological variables is described in [`tag`](tag_en.md); separate sheet `devtpio` is not included in the new contract.
