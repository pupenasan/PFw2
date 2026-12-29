[PFw2](../README.md) > [Models and software elements](models_working_EN.md)

# Model of hardware configuration and interfaces (Device)

[English](device_model_EN.md) | [Українська](device_model_UA.md)

Status: working description of the separate Device model in PFw2. The main text presents the agreed principles and masterdata contracts; conceptual notes are collected at the end. The presence of a device or interface in the description does not imply a complete and verified software implementation.

## Purpose of the model

Developing a control system requires information about the controllers, input/output modules and network devices in use, the data they provide, and how that data is linked to technological signals. This representation supports hardware configuration, signal binding, channel-capacity checks, commissioning and application maintenance.

**Device is a separate model of hardware configuration and interfaces in PFw2.** It describes device types and project instances, their hardware relationships, available data and technological-variable bindings. For example, for a water supply pump, the model makes it possible to locate the digital output module carrying its start command or the interface of a networked variable-frequency drive carrying the corresponding command and status data.

The conceptual sources are AutomationML (Automation Markup Language) and AR APC (Application Recommendation Automation Project Configuration). They provide ideas for representing engineering objects, interfaces and relationships; specifications and the recommendation package are available in the [official AutomationML collection](https://www.automationml.org/about-automationml/specifications/). Class mappings and exchange formats remain separate topics for development.

## Objects and relationships

### Device type, instance and interface

A device type defines the common properties of devices of the same kind and the representation of their data in the program. Examples include an analog input module type, a controller type or a networked variable-frequency drive type. The manufacturer's model designation may serve as the type name when it is unambiguous within the application.

A device instance in the configuration has its own designation, type, place in the system and bindings. Two modules of the same type in different positions have separate data and channels. The position designation may remain unchanged after the installed product is replaced; identification of the specific physical instance is described in the [Physical Asset model](physical_assets_EN.md).

A device's data interface describes the available channel values, commands, states and diagnostic data. An interface element may be a digital input bit, a numeric analog channel value or a named value exchanged over a network. For example, `0`, `AI0`, `ECUR` and `CMD` may designate different elements of their respective interfaces. An element need not have a numeric channel number, and not every device service field is a technological variable.

A data interface should be distinguished from a network interface or physical connection port. The former defines the meaning of the available data, while connection information explains how that data is accessed.

### Hardware relationships

The configuration distinguishes membership in a station, device or group, and the particular module or interface. A device may contain modules, and a module may provide channels. Network connections and signal bindings are other kinds of relationships; a hardware composition tree does not replace them.

```text
Controller or station
└── device, island or local group
    └── module or exchange representation
        └── channel or interface element
```

Diagram 1. Hardware relationships and access to interface elements.

Diagram 1 distinguishes the objects without prescribing the same physical depth for every device. In masterdata, `STN` designates the station, `DEVNAME` the device or group, and `MODNAME` the particular module or interface. For a network device, `DEVNAME` may designate the device itself and `MODNAME` its exchange representation. There is no need to add a separate replaceable module to every such device.

Installation position, communication address, product type and instance designation have different meanings. Moving a module to another position does not by itself change its type. Address and position formats depend on the device and configuration concerned.

### Software representation of the interface

**A separate named data type is intended for each device type to represent its interface in the program.** Each project instance of the device receives its own instance of this data. The data layout must match the device's available channels and service information: equal memory size does not imply equal meaning.

The representation may use a structure, array, derived type or another facility supported by the chosen platform. Shared helper types may be reused while retaining a separate named representation for each device type. This principle does not require a separate function block for every device.

The program data type name may be specified explicitly in the optional `devtp.DEVPLCTYPE` field. It differs from `DEVTNAME`, which designates the hardware type. No rule has yet been established for deriving the name when the field is absent. Entering the name in masterdata does not create the data type or confirm that it matches the device. This is a target principle: the data types in the existing example are not all considered to have been brought into line with it. See the [devtp contract](../masterdata/devtp_en.md) for details.

## Interaction with other models

The Equipment model describes the technological purpose and behavior of equipment. Device describes the hardware side of its signals. Hardware relationships do not define technological membership: one input module may serve several mechanisms, while one mechanism may use data from several devices.

### Technological-variable binding

For hardware input/output (I/O), a technological-variable binding identifies a particular module or interface and an available element of its data. In masterdata, this is the `MODNAME` and `CHNAME` pair. `MODNAME` is selected from the device inventory, while `CHNAME` contains the textual designation of a channel or interface element according to the device type.

For example, pump running feedback may be bound to a digital module bit or to a status-data element of a networked drive. After the appropriate mapping and conversion, the LVL1 variable handler provides the agreed interface used by LVL2 equipment. Replacing the hardware source does not by itself change the technological role of the running feedback.

Several distinct input variables may reference the same hardware point. Each remains a separate variable, but a repeated binding does not create another physical channel. An internal variable may have no hardware binding.

Station, device and, where applicable, cabinet information is obtained from the description of the particular module or interface. The channel-status source is specified according to the implementation; a channel designation alone does not define the address of a diagnostic bit. Detailed rules for bindings, the `CHTYPE` classifier and the `CHSTA` status source are given in the [tag contract](../masterdata/tag_en.md).

### Platform capabilities and physical assets

Device describes the specific configuration and available data. The [platform abstraction model](platform_abstraction_EN.md) defines common interfaces for using controller and runtime capabilities. This boundary is denoted HAL (Hardware Abstraction Layer). Physical communication, drivers and diagnostic normalization are described for the relevant implementation.

[Physical Asset](physical_assets_EN.md) represents a specific physical product and is a model external to PFw2. Masterdata and other implementation descriptions may contain asset references. After replacement with a compatible module, the configuration position and bindings may remain unchanged while the reference to the installed asset changes. Storing such a reference does not require passing it into every controller data structure.

### Channel quality and remote data

A peer PLC can be a Device providing a data interface. Use its exposed HMI data for controller-to-controller exchange. For example, PLC2 can read a temperature value and quality from PLC1 via Modbus TCP and bind its own LVL1 variable to that value. Consider both remote quality and the local link when forming `CHBAD`.

Set `CHBAD` according to the validity of the individual channel. A station outage affects all channels depending on the lost connection. A module failure affects its unreliable channels. A single-channel fault should affect that channel alone. Leave valid channels unaffected by unrelated device diagnostics.

The HAL adapter maps diagnostics to `CHBAD`. For example, an `IOSTA` word can hold one status bit per channel. If only module status is available, supply it to the affected channels. Neither the name nor the word layout is mandatory. Hardware determines their format and acquisition. PFw2 requires no universal `DEVICE_CFG`, `DEVICE_HMI` or `DEVICEFN` for this purpose. Define `PLCERR` sources in the project. Bad quality by itself does not replace the signal value. Equipment determines its response.

## Using the model

During application preparation, the model is used to describe hardware, data interfaces and technological-variable bindings. The signal inventory and technological roles may be developed before final addresses are available. For hardware I/O, the binding fields must be ready before generating the code that uses them. The [hardware configuration workflow](../lifecycle/hardware_configuration_en.md) explains where this work fits into application development.

### Channel capacity and use

A device type has a channel capacity; used hardware points and the remaining balance are tracked for each specific instance. The current budget covers digital inputs and outputs (`DI`, `DQ`) and analog inputs and outputs (`AI`, `AQ`). Capacity depends on the device type and configuration; for configurable channels, the project developer chooses how capacity is accounted for.

Occupied channels are counted by distinct hardware points of the relevant class. Several input variables on one point occupy one channel. A channel is free for program binding when it is available and no variable is bound to it. A bound reserve-variable record also occupies a point for this count. This does not indicate whether an electrical connection is present or absent.

Zero capacity means that there are no channels of the relevant class; a blank capacity means that the count is unspecified. No remaining balance is calculated when capacity is unknown. For known capacity, an occupied-point count exceeding capacity is a consistency error; the negative calculated balance is retained to expose it.

Budgeting does not require filling the technological-variable inventory with records for every free channel. A count check also does not confirm the existence of every specified channel: valid designations are checked against the device interface. Detailed rules and calculated fields are given in the [devs description](../masterdata/devs_en.md#budget-and-free-channels), with example formulas in a [separate document](../masterdata/channel_budget_sheets_en.md).

### Commissioning and service views

The hardware representation helps trace a technological signal to its source: identify the device, module and channel, and check the binding and available diagnostics. Commissioning checks cover data direction, value representation and the source of the quality indication according to the particular device interface.

A human-machine interface (HMI) may provide a hardware service tree and links to signals, diagnostics and documentation. Equipment-based technological navigation remains the primary view for the operator. This service view is a use of the model; the specific screens and diagnostic mechanisms are defined by the application.

## Representation in masterdata

Masterdata stores project definitions of device types, their instances and variable bindings. The main contracts are listed in Table 1. Detailed field inventories and entry rules are maintained in the respective table descriptions.

Table 1. Representation of the Device model in masterdata.

| Table | Subject and agreed information |
| --- | --- |
| [`devtp`](../masterdata/devtp_en.md) | Device types: mandatory `DEVTNAME`, `DEVTDESCR`; optional `DEVPLCTYPE` and capacities `DICNT`, `DQCNT`, `AICNT`, `AQCNT` |
| [`devs`](../masterdata/devs_en.md) | Particular modules or interfaces: mandatory `STN`, `DEVNAME`, `MODNAME`, `MODTYPE`; position, addressing and calculated balances `DIFREE`, `DQFREE`, `AIFREE`, `AQFREE` are optional |
| [`tag`](../masterdata/tag_en.md) | Project variable definitions: `MODNAME` and textual `CHNAME` specify the hardware binding, with membership context obtained from `devs`; hardware fields apply where I/O is present |

The new contract has no separate `devtpio` sheet: the program data type name is specified in `devtp.DEVPLCTYPE` where needed, and the interface layout is described with the data type. The origin and limits of the previous representation are explained in the [devtp description](../masterdata/devtp_en.md#the-corresponding-data-type). This decision does not by itself change existing project sources.

### Multitasking considerations

**Deferred until platform review.** Task assignment for I/O channels and configuration checks remain open. Multitasking is an untested design for cyclic and periodic tasks.

How should master data specify which task services the channels so that the actual PLC configuration can be checked against the design?

Consider a group of channels within a module first. Depending on the platform, assignment may also apply to a whole module or an individual channel. The task servicing a channel may differ from the task processing its associated CM LVL1 variable. This difference alone does not indicate a configuration error.

The assignment level, data representation and verification criteria remain open. `devs.TASKID` has not been adopted.

## Conceptual notes

**Note. This section requires another detailed review and further work.** These considerations preserve the discussion context; they are neither additional implementation rules nor a list of unresolved tasks in the working model.

- **Analogy with the former LVL0.** In the signal path, the hardware interface precedes LVL1, which is used by LVL2. This explains the analogy between part of Device's responsibilities and the former LVL0. A data path is not automatically a technological containment tree; the accepted decision introduces no additional LVL and does not change the current CM LVL1/LVL2 hierarchy.
- **Mappings to standards.** Mappings to AutomationML/AR APC classes and ISA-88, ISA-95 and ISA-106 concepts may be developed for a specific study or integration. They are outside the current working contract of the Device model. Identical names do not establish identical objects; the author's analysis of ISA-106 differences is listed in the [source collection](references_EN.md#isa-106-decomposition-of-equipment-and-procedural-control).
