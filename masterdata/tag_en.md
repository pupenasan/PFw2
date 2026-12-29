[masterdata PFw](README_EN.md)

# tag — design descriptions of technological variables

[English](tag_en.md) | [Українська](tag_uk.md)

> **Deferred.** Final agreement on [the scope of master data and generation](README_EN.md) is pending.

One row of the table describes a specific process variable LVL1. Its symbolic designation — tag — is stored in `TAGNAME`. The object itself combines type, value, quality and service data; the masterdata record represents its project description, purpose, relationships, and settings. Read more — [description LVL1](../cm/lvl1_en.md).

The sheet represents variables and their bindings to channels; channel budget accounting belongs to `devs`. For inputs, several different variables can refer to the same channel; its hardware binding is then repeated over several lines. Each line remains a description of a separate variable, not a new physical channel. An internal variable may not have a hardware binding. This contract does not introduce a separate mandatory table of channels.

## How to read the list of fields

One sheet contains three groups of information. This is a logical grouping for reading and checking; it does not require three separate tables or reordering the columns in the existing example.

Table 1. Groups of fields and agreed filling rules.

| Group | fields | The rule |
| --- | --- | --- |
| Variable LVL1 | `TAGNAME`, `TAGDESCR` | Mandatory for each entry; the name is unique |
| Hardware channel | `MODNAME`, `CHNAME`; classifier `CHTYPE` | Binding for hardware I/O is ready before code generation; `CHTYPE` has an open list of values |
| Hardware context | `STN`, `DEVNAME`, `BOX` | Automatically with `devs`; `BOX` subject to availability only |
| Communication with equipment | `EQNAME`, `ITEMNAME` | Required to connect to the interface signal; can be empty for a reserve without a role |
| Information to view | `EQID`, `EQDESCR`, `EQTNAME`, `WCNAME`, `ITEMDESCR` | Automatically with `eq` and `eqio`; `WCNAME` if available |

A value that is obtained automatically can be a required result, even though it is not entered manually. At the same time, the absence of optional `BOX` or `WCNAME` does not create a requirement to fill them in the source. `TAGNAME` can be obtained automatically or specified explicitly according to the rules below.

## Agreed mandatory fields

Table 2. Agreed mandatory fields `tag`.

| field | Contents | requirement |
| --- | --- | --- |
| `TAGNAME` | Symbolic notation of a variable | Unique in the variable namespace; responds [naming rules](../general/naming_EN.md) |
| `TAGDESCR` | A human-readable description of the variable | Explains its purpose; for reserve means the reserve nature of the record |

These are general mandatory fields. Hardware fields are required if I/O is available, equipment interface fields are required if there is such a connection. Detailed typification, quality control and other still open fields are worked out separately.

## Formation of the tag name

`TAGNAME` is a required value, but the contract does not require exclusively manual or exclusively automatic completion. The **`EQNAME_ITEMNAME`** form is recommended for the equipment signal. For example, for `EQNAME = M101` and `ITEMNAME = RUN` we get `M101_RUN`. The result must be unique in the variable namespace and match [naming rules](../general/naming_EN.md).

Automatic filling can be implemented by operation `TAGNAME = EQNAME + "_" + ITEMNAME`. This is an example of how to get a value, not a mandatory framework algorithm or formula for all rows. Reserved and internal variables, as well as symbols from schemes, may require a different form. The agreed name can be specified explicitly if the automatic operation does not reproduce it; uniqueness and naming checks are preserved.

Regardless of the method of obtaining `TAGNAME`, the relationship of the variable to the equipment and its interface signal is specified by fields `EQNAME` and `ITEMNAME`, when this relationship is applicable. The name does not replace these fields. Renaming affecting derived numeric `ID` requires a consistent update of dependencies.

## Channel designation CHNAME

In the new format, the field `CHNAME` replaces the historical `CHNMB`. It contains a **text designation of a channel or device interface element**, not necessarily a number. Acceptable designations are `0`, `AI0`, `ECUR`, `CMD`, according to the device type interface.

`CHNAME` is used in conjunction with `MODNAME` to specify the required element of a particular module or interface. Numerical notation also preserves the meaning of the notation: it should not be unconditionally converted to a number or extracted from the symbolic name. If necessary, the platform tool interprets the notation according to the defined interface.

The permissible values ​​of `CHNAME` and the method of their verification are set by the project developer according to the device interface. The framework does not establish a universal numbering rule. The known number of channels does not mean a list of their names: checking the budget alone does not confirm the existence of the specified channel.

For variables with hardware I/O, `MODNAME` and `CHNAME` must be filled before proceeding to code generation. In the early stages, the binding may not yet be defined, and the physical channel may not exist for internal variables. The original example may retain the old name `CHNMB`; this does not change the name of the new contract. Field `CHTYPE` is stored as an open classifier; the detailed content of its extensions is still being worked out.

Table 3. Agreed hardware variable binding fields.

| field | Filling rule |
| --- | --- |
| `MODNAME` | Selection from `devs.MODNAME`; specifies a specific module or interface |
| `CHNAME` | Text designation of the available channel or interface element of this module |
| `STN` | Automatically from `devs.STN` to `MODNAME` |
| `DEVNAME` | Automatically from `devs.DEVNAME` to `MODNAME` |
| `BOX` | Additional field; automatically from `devs.BOX` if it is populated there |
| `CHSTA` | Additional calculation field: the name of the state variable of the module or interface channels |

Derived hardware ownership information is not entered or redefined manually. `BOX` is not required either here or in `devs`. The exact mechanism for obtaining values ​​is not established by the contract.

## Channel status source CHSTA

`CHSTA` contains the name of the channel state variable of the module or interface. The state itself and the current quality of the signal are execution data, not the value of this masterdata field. The field is additional and calculated, it cannot be filled in manually.

For example, the name can be obtained as `MODNAME + "_STA"`. This is an implementation example, not a universal requirement for names. The corresponding state variable must be provided by the implementation interface; the formula itself does not create it.

The source of diagnostics and the method of selecting the status of a specific channel depend on the device interface. The `CHSTA` itself does not specify the bit number or full address of the fault flag. For example, an implementation may use the selected feature for input `CHBAD` of the variable handling function LVL1. The contract does not establish a universal rule for obtaining this feature from text `CHNAME`.

## Channel classification CHTYPE

Field `CHTYPE` is stored in `tag`. Four typical designations are expected: **`DI`, `DQ`, `AI`, `AQ`** — discrete inputs, discrete outputs, analog inputs, and analog outputs, respectively.

This is not a closed list of valid values. Other designations may be recommended for application needs, and the list may be supplemented with an explanation of the meaning of the added type. The verbal or network exchange designations in the original example do not transform the four typical categories into an exhaustive schema.

`CHTYPE` is not replaced by the previously proposed separate field `IOTYPE` in `tag`. The detailed content of the extensions and how they map to the LVL1 variable types are still being worked out. Having or not being associated with equipment does not remove the channel from the budget I/O: the fallback variable can also have a hardware binding and channel classification.

## Communication with equipment and its interface

Communication is set through `EQNAME` and `ITEMNAME`. First, a specific equipment is selected, then the interface signal of its type. Tagging does not replace this explicit communication.

For an equipment signal, `EQNAME` identifies the sole owner of the CM LVL1 variable and `ITEMNAME` defines its role in the owner's interface. Specify additional consumers in project code. Do not duplicate the `tag` row or add fields for these consumers. If automatic generation of these links becomes necessary, their representation in master data can be agreed separately.

The sole owner specified by `tag.EQNAME` supplies the variable’s `AREAID`, including `0`. Other consumers do not affect assignment. The AREA model is untested.

### Multitasking considerations

**Note.** Multitasking is an untested design limited to cyclic and periodic tasks.

During code generation, CM LVL1 inherits its [owner's task](eq_en.md) through `tag.EQNAME`. Additional consumers do not affect task selection. Do not add a separate `TASKID` field to `tag`.

### Signal ownership

Table 4. Variable communication fields with equipment and automatically received information.

| field | Contents | Filling rule |
| --- | --- | --- |
| `EQNAME` | equipment to which the signal belongs | Selected from `eq.EQNAME`; required for the equipment interface signal |
| `ITEMNAME` | The role of the signal in the equipment interface | Choose from `eqio.IOPROP` for the selected equipment type; required with `EQNAME` |
| `EQID` | Technological designation equipment | Automatically from `eq.EQID` to `EQNAME` |
| `EQDESCR` | Description of equipment | Automatically from `eq.EQDESCR` to `EQNAME` |
| `EQTNAME` | The name of the equipment type | Automatically from `eq.EQTNAME` to `EQNAME` |
| `WCNAME` | Belonging to the work center | Automatically from `eq.WCNAME` if it is filled |
| `ITEMDESCR` | Typical interface signal description | Automatically from `eqio.IODESCR` by equipment type and `ITEMNAME` |

To select valid `ITEMNAME`, the object type is found through `eq.EQTNAME` in `eqtype`, and its `EQTID` is used to select the corresponding records `eqio`. The role of the signal must exist exactly in the interface of the selected type, and not just somewhere in the general list.

Derived fields are not populated or redefined manually. Sources of information remain `eq`, `eqtype` and `eqio`; the specific formula or means of search is not established by the contract. `WCNAME` here is a convenient representation of an existing property; this does not change its obligation in the `eq` table itself.

For a reserve variable without a technological role, `EQNAME`, `ITEMNAME` and their derived fields can be empty. Artificial equipment for its binding is not created.

In the original example, equipment was searched for `EQID`, and `EQNAME` was obtained automatically. In the new contract, the direction is agreed differently: the equipment selection key is `EQNAME`, and `EQID` is the derived bill. Transferring to existing tables requires a corresponding update of the formulas; this arrangement is not a report of an accomplished transfer.

## Shared channels and link verification

In the current version, bindings to channels are set when preparing the application; dynamic channel mapping during program execution is not provided. Input channels are not resources for exclusive use by one consumer: one input can be tied to several variables. This rule does not grant multiple variables the right to write independently to the same output.

1. **Inputs:** multiple LVL1 variables can read one channel. Each has a unique `TAGNAME`, its own processing settings and, if necessary, its own communication with equipment. For example, one input can give two variables with different filtering; it's not two channels.
2. **Outputs.** Each physical output has one writer. Only the owner of a CM LVL1 output controls it and supplies its process setpoint `V`. Other consumers, including those in other tasks, may read exposed fields and send permitted commands but cannot set `V` themselves.
3. **Budget:** the number of channels means the set of unique hardware points, not the number of variables. Relinking the login does not increase the budget.
4. **Checks:** The common link must be explicitly shown and control the consistency of the common channel characteristics in all related lines. Proprietary filtering, inversion, or scaling of variables may differ as per their contracts; conflicting characteristics of one physical channel should not be hidden by repeated lines.

To describe several technology roles, you can use separate variables with different `TAGNAME` and own bindings to equipment that read the same hardware channel. In the budget, such an item is taken into account once. Rebinding can be highlighted as a shared channel warning; it is not a mistake in itself. [An example of Google Sheets formulas](channel_budget_sheets_en.md) shows unique counting and conditional formatting. This does not mean duplicating `TAGNAME` or removing the single output recorder rule.

## Channel accounting and tag list limits

The `tag` list should not cover all available channels. For a free channel, it is not necessary to create a variable LVL1 just for the sake of completeness of the budget; filling the entire budget with reserve records is not offered as an option of this contract.

The budget and the number of free channels are suggested to be kept in [`devs`](devs_en.md#budget-and-free-channels). Available capacity values ​​should be based on device type and configuration. A free channel means an available point without any variable binding from `tag`, not even a spare one. Type capacity is described by additional `devtp.DICNT`, `DQCNT`, `AICNT`, `AQCNT`; the accounting of the configured channels is left to the project developer, in particular, it is possible to manually set the capacity. The balance is represented by additional calculations `devs.DIFREE`, `DQFREE`, `AIFREE`, `AQFREE`; the specific implementation of the formulas has not yet been established.

Channels actually tied to variables are distinguished by hardware point `STN` + `MODNAME` + `CHNAME` in the specified interface, variables by `TAGNAME`. Multiple variables on one input do not increase the number of occupied hardware points. `CHTYPE` classifies a channel rather than creating a new channel just because of a different classifier value.

For one hardware point, the values ​​of `CHTYPE` in all its bindings must match. Different values ​​- masterdata consistency error: such a point does not become multiple channels and should not be considered simultaneously in different budget classes. The conflict must be resolved to obtain a reliable distribution of busy channels by class.

Before the formation of the code, the correctness of the necessary bindings and the consistency of the common characteristics are checked. The number of `tag` lines does not indicate either the capacity of the device or the number of free channels. The absence of a variable for an available free channel is not an incompleteness of `tag`.

## SCALE scaling and inversion

`SCALE` is an accepted optional signal conversion setup field. It is used both for scaling analog values ​​and for inversion of discrete signals. The setting is variable-specific: variables that read the same channel can have different transformations according to their contracts.

This contract does not introduce a separate inversion field. Agreed rules of values:

- empty field — use the default settings of the corresponding type and implementation;
- one pair of parentheses, such as `(0..100)`, specifies the engineering range, leaving the raw range as the default;
- two pairs of parentheses — explicitly set both ranges in the order `(raw min..raw max)(engineering min..engineering max)`, for example `(0..10000)(0..100)`;
- `-1` for `DI` and `DQ` is a discrete signal inversion.

Support for these rules in a specific masterdata application is checked separately. The very approval of the format does not mean its full implementation in the existing generator.

## Design marks and excluded fields

An optional by field can be added for notes during development and debugging [the general rule of working marks](README_EN.md#expanding-the-composition-of-the-fields). Its name and format are chosen by the project developer; tick is not the current signal quality or status.

`DEBUDESCR`, `UNIT`, `CMID`, `LNK`, `TAGCOMMENT` from the original example are not included in the general contract `tag`, including the additional fields. If necessary, the project can maintain working marks, comments and other information according to the general rules of the extension, without the requirement to save these column names. The historical `CHNMB` is replaced by the agreed `CHNAME` as described above.

The service field of the original example `PRCINOUT` is not included in the new contract `tag`, including the additional fields.

`OWNR` is also excluded from contract `tag`, including additional fields.

Field `N` is also excluded from contract `tag`, including additional fields. Numerical software `ID` is a derivative of `TAGNAME`; a separate column of output data is not required for it. For reconciliation and collision checking, the hash can be calculated in the validation tools or report. The place of calculation is not determined by the contract: for example, the application preparation tool can pass the finished `ID` to the handler. Renaming a variable can change its numeric identifier and requires reconciliation of dependencies. Migration of an existing application requires a separate verification of ID consumers; this solution by itself does not delete the column of the original project.

Check generated `ID` values within each physical PLC, across all tasks and areas. CM LVL2 and higher equipment share one namespace. All CM LVL1 types share a second namespace. The same value may occur in different namespaces or on different controllers. When combining data, include the PLC identity and distinguish namespaces where needed.

[The ID contract](../general/object_data_and_exchange_EN.md) reserves `ID = 0` for equipment and process variables. Reject a zero hash or a collision in the same namespace during generation. Report the PLC, namespace, ID and affected names. Never renumber automatically. A rename changes the hash. Zero remains valid for `TASK_CFG.ID` and `AREAID`.

In the current example, `CHTYPE` also contains the attribute of the network source, and the generator derives the type LVL1 from it. This is an example description, not a complete contract of all possible field extensions. Project fields can be supplemented by [general rules of expansion](README_EN.md#expanding-the-composition-of-the-fields).
