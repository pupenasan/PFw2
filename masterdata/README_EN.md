[PFw2](../README.md)

# Representation of masterdata PFw

[English](README_EN.md) | [Українська](README.md)

> **Deferred.** The final data schema, validation and generation rules are pending. Agreed field meanings still apply. Sample tables illustrate one representation.

masterdata represent project information about equipment, signals, hardware devices and procedural elements, their types and relationships. They accumulate during the analysis, decomposition and definition of interfaces and serve as a consistent basis for the implementation and maintenance of the application.

When several developers work on the system, it is desirable to maintain masterdata in a common source, for example Google Sheets, as a single up-to-date representation of project data and development status. Local exports are snapshots of this source. The rules of cooperation, the distinction between decision statuses and the connection of the data editor with the deployed version of the system are explained in [description of the life cycle](../lifecycle/README_EN.md#working-together-throughout-the-life-cycle). This recommendation does not establish new mandatory table fields.

This section defines the composition of spreadsheets, record content, and field requirements. Automatic generation is a separate data application tool and is not a mandatory part of the framework. Google Sheets or XLSX can present these tables; the method of calculating the value does not replace its content in the contract.

**Status: the contract is being developed incrementally.** The base fields and documented rules for `eqtype`, `eq`, `eqio`, `devtp`, `devs` and `tag` have been agreed; the inventory may be extended. Fields of the procedural tables `phtype`, `ph` and `phio` are deferred. Universal representation of hierarchy and shared use has not yet been established. A listed table does not establish that all its records or software implementations are ready. Hardware tables represent hardware; procedural tables apply to applications using the corresponding control.

## List of tables-sheets

In this contract, **tag is the symbolic representation of the process variable LVL1** represented by field `TAGNAME`. The variable itself is an object, and the sheet entry `tag` contains its design description: tag, destination, relationships, and settings. The registry also covers LVL1 fallback variables: they have tags even without an assigned technology role. The variable designation should be distinguished from the hardware address and signal designation of the standard interface in `eqio`; in external means SCADA the term can be used more broadly. Purpose and data of objects are described in [general document LVL1](../cm/lvl1_en.md).

We process the fields of the general contract on the basis of the existing project example: we save the names of the columns, check their content and separately set the mandatory. The presence of a field in an example does not automatically make it mandatory. Changes to the general contract, in particular the names or semantics of agreed fields, require separate approval. Project extensions are allowed according to the rules below.

Table 1. The current composition of masterdata tables.

| Table | Purpose | Field status |
| --- | --- | --- |
| [`eqtype`](eqtype_en.md) | Types of equipment | Three mandatory fields have been agreed upon |
| [`eq`](eq_en.md) | Specific objects equipment | Four mandatory fields have been agreed; additional ones are listed separately |
| [`eqio`](eqio_en.md) | Interfaces of types equipment | Four mandatory fields; `EQTNAME` is obtained automatically |
| [`tag`](tag_en.md) | Specific technological variables and their bindings | Fields, hardware and equipment-interface bindings agreed; `SCALE` and `CHSTA` are optional |
| [`devtp`](devtp_en.md) | Types of hardware devices and modules | Mandatory `DEVTNAME`, `DEVTDESCR`; additional `DEVPLCTYPE`, `DICNT`, `DQCNT`, `AICNT`, `AQCNT` |
| [`devs`](devs_en.md) | Specific hardware devices and modules | Four mandatory fields; position and addressing are additional |
| `phtype` | Equipment phase types | Fields deferred |
| `ph` | Equipment phase instances | Fields deferred |
| `phio` | Equipment phase type interfaces | Fields deferred |

This list does not prohibit additional project sheets. Representation of ownership of equipment, sharing, parameters, paths, routes and recipes requires further approval; separate mandatory tables for them have not yet been established here.

## Names of equipment type fields in eqio

In `eqio`, we use `EQTID` to refer to `eqtype.EQTID` and `EQTNAME` to refer to `eqtype.EQTNAME`. The names `DEVTNAME` and `DEVTDESCR` of the original example for these fields are not transferred to the new format: the interface belongs to the equipment type, not to the hardware device. A complete description of mandatory and additional fields, signal designations and an example — in [eqio documents](eqio_en.md).

`EQTNAME` in `eqio` (formerly `DEVTDESCR`) is a derived field for reference. It should be automatically obtained from `eqtype.EQTNAME` by the value of `EQTID`, and not manually populated or overridden. The source of the type name remains `eqtype`; a specific search method or formula is not a framework requirement.

Designation of interface signals must be agreed with [tag naming rules](../general/naming_EN.md), in particular with the content of control and feedback suffixes. The signal name does not replace its explicit binding to the equipment interface.

## Checking values according to directories

Table 2. Valid sources of typing field values.

| field | Valid values |
| --- | --- |
| `eqio.EQTID` | Only available values are `eqtype.EQTID` |
| `eq.EQTNAME` | Only available values are `eqtype.EQTNAME` |
| `eqio.IOTYPE` | Only available types of process variables PFw; the current described list is `DIVAR`, `DQVAR`, `AIVAR`, `AQVAR`, `WIVAR`, `WQVAR`, `DWIVAR` |

A list of variable types and their contracts is given in [description CM LVL1](../cm/lvl1_en.md). A new notation in a cell does not create a new type: the type must be entered and described in PFw before it can be used. Application equipment types are registered in `eqtype`; ready-made fixed catalog of types LVL2 is not installed by the framework. Values ​​that are not in the corresponding list do not correspond to the contract; it is advisable to limit the choice in the table editor to this list.

## Expanding the composition of the fields

Accounting for the budget and the number of free channels is processed in [`devs`](devs_en.md#budget-and-free-channels). Sheet `tag` describes the variables and their bindings; it is not necessary to cover all available channels with it. Creating reserve tags for the entire budget is not offered as an option. An available channel without binding any variable with `tag` is considered free. Type capacity is described by additional `devtp.DICNT`, `DQCNT`, `AICNT`, `AQCNT`. The capacity calculation for configured channels is still chosen by the project developer, in particular, a manual setting is possible. The balance is represented by additional calculations `devs.DIFREE`, `DQFREE`, `AIFREE`, `AQFREE`; the specific implementation of the formulas has not yet been established.

**masterdata is not limited to the given list of fields.** Additional design columns can be added for design, debugging, operation, integration and documentation needs. The agreed mandatory set means a minimum, and not a closed scheme of all possible information.

Tables `tag`, `devs`, and `eq` can have an additional field for work notes during development and debugging: for example, what needs to be checked, what has already been checked, or what note remains open. The project developer chooses the name of the field, the format and the value of the marks. This is information about the progress of work, not the current state of the object during the execution of the program; they do not change the mandatory set of fields.

For an additional field, the meaning, applicability, format and, if necessary, the units or source of the value should be explained. Distinguish between manual and automatically received data. A design extension must not change the content of an existing field, break ties, or subtly become a general PFw requirement. The need for a specific tool in the column does not in itself make it mandatory for the frame.

## Applications and limits

masterdata may contain fields that provide a reference to [physical assets (Physical Asset)](../general/physical_assets_EN.md). The asset model is external to PFw2; the presentation of links and the source of information means the project. This does not introduce required columns, asset tables, or the requirement to pass these references to PLC. The technological role, the position in the hardware configuration and the specific physical instance remain different concepts.

The purpose of hardware objects, the difference between a type and an instance, and the purpose of a separate data type for each device type is explained [Device model](../general/device_model_EN.md). Separate sheet `devtpio` is excluded from the new contract. The name of the device representation type PLC is indicated in the additional field `devtp.DEVPLCTYPE` if necessary; its interface is described together with the corresponding data type.

The sequence of obtaining and checking data is described in [life cycle section](../lifecycle/04_project_data_en.md). Explains role belonging [equipment model](../general/equipment_hierarchy_EN.md), naming rules — [naming recommendations](../general/naming_EN.md). The masterdata contract does not replace descriptions of the interfaces and behavior of the objects themselves.

Distinguish project definitions and settings from current states, commands, steps, statistics, and working memory. The presence of a field in the internal structure of `CFG` does not automatically make it a masterdata field.


An example of counting unique hardware points and warning about shared bindings is given in [descriptions of Google Sheets budget formulas](channel_budget_sheets_en.md).

The agreed rules are applied in the [initial demonstration plant masterdata](../examples/masterdata/README_EN.md). Its description includes a rule sufficiency review, sources, project-specific decisions and explicit readiness limits.
