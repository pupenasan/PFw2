[PFw2](../README.md) > [Models and software elements](models_working_EN.md)

# Model of hardware configuration and interfaces (Device)

[English](device_model_EN.md) | [Українська](device_model_UA.md)




## Purpose

The water supply pump has a technological purpose, and the controller, the output module and the network frequency converter ensure the reception and transmission of its signals. Hardware design, I/O binding, and diagnostics require a separate presentation of these tools.

**The Device model describes the types and design instances of hardware devices in a configuration, their ownership, data interfaces, and relationships with process variables.** It helps explain the system composition, prepare the configuration, and find the source of the unreliable signal. The project instance represents the device in the control system; Accounting for a specific physical product is explained separately [description of Physical Asset](physical_assets_EN.md).

## Make a decision

**Device is a separate model of PFw2 hardware configuration and interfaces.** It describes device types, project instances, hardware ownership, available data, and process signal bindings. Its selection does not introduce a new LVL or changes to the current hierarchy CM LVL1/LVL2.

The main sections contain a working description, agreed principles and clearly defined boundaries of the existing example. Classification of Device as CM, analogy with former LVL0, mapping with ISA-88/ISA-95/ISA-106 and AML mappings remain thoughts and are not implementation rules.

Two mandatory fields `devtp` and the target principle of a separate named data type for each device type have been agreed. For `devs`, the basic fields of belonging and typification have been agreed; position and address fields are optional. The full interface contract and addressing are still being finalized. Separate sheet `devtpio` is not included in the new contract; the name of the PLC representation type is specified in `devtp.DEVPLCTYPE` if necessary. The existing example is not considered a full implementation of the target principle.

## Device type, instance, and interface

The device type denotes the common properties of devices of the same type and the representation of their data in the program. Examples are analog input module type, PLC type, or network frequency converter type. The manufacturer's model designation may serve as a type name when this is unambiguous within the application.

A device instance in the configuration has its own designation, place in the system, and bindings. Two modules of the same type in different positions have a common type, but separate data instances and channels. Their state and physical addresses should not be confused. The position designation may remain the same after replacing the installed product; it does not in itself identify a physical asset.

The device interface describes the available exchange data: channel values, command and status words, available diagnostics. A discrete module can represent channels by bits of a word, an analog one by separate numerical fields, a network drive by a set of command and status data. Not every device field is a technology variable.

## Hardware ownership

In the model, we distinguish several types of connections. A device can contain a module, a module can provide a channel, a network interface can connect to a network, and a process variable can receive values ​​from a channel. These are different relationships: the hardware tree itself does not describe network connections or signal bindings.

For an example with local and remote modules, the following distinction is useful:

```text
PLC/station — STN
└── device, island or local group — DEVNAME
    └── specific module — MODNAME
        └── channel or interface element
```

Diagram 1. Hardware belonging in the tabular example.

Diagram scheme explains the existing designations and does not establish the same mandatory depth for all devices. A network device can provide an interface without separate variable modules. The way these cases are represented in `devs` is still being agreed upon.

For a replacement module, the installation location relative to the parent device is important; for the built-in part — its belonging to an integral product. Place of installation, exchange address, type of product and designation of a specific instance have different meanings. Moving a module to another position should not automatically equate to changing its type.

Hardware ownership is different from technological ownership: the PLC or cabinet does not become the technological parent of the pump just because it serves it. Replacing the module or moving the channel does not in itself change the technological role of the signal.

## A separate data type for each type of device

In the device type directory, the data type name PLC can be explicitly specified in the additional field `devtp.DEVPLCTYPE`. It differs from `DEVTNAME`, which indicates the hardware type. Field agreed as optional; the method of obtaining the name in its absence is still being negotiated. The detailed contract is given in [description of devtp](../masterdata/devtp_en.md).

**For each type of device, it is supposed to create a separate named data type that represents its interface in the program.** A specific instance of the device receives its own instance of this data type.

This allows you to describe the available channels and service data and check the interface binding compliance. The same memory size does not mean the same content: the word of discrete inputs and the word of discrete outputs have different purposes.

```text
Device type → separate data type for its interface
Device instance → its own instance of that data
```

Diagram 2. Correspondence of types and instances in the Device model.

The model does not determine whether to implement a type as a struct, array, derived type, or other platform-supported means. Shared helper types can be reused; a separate named representation of type device is maintained. Type names, mapping rules and required masterdata fields are still being negotiated. This rule does not automatically add a new required field to `devtp` and does not require a separate FB for each device.

The composition of the data must correspond to the specified device interface. There is no need to invent channels or diagnostic fields that the device does not provide, or include the entire technological state of the equipment here.

## Communication with signals and equipment

A technology variable has a role, type LVL1, and an association with a data source or receiver. The Device model describes the hardware side of this communication, Equipment — the purpose of the signal in the technology.

For example, confirmation of drive operation can come from a bit of a discrete module or from a status word of a network device. At the I/O interface, mapping, format conversion and quality acquisition are performed, after which LVL2 uses the agreed interface of LVL1. Changing the source does not change the proof-of-work role.

Table 1. Type value in related models.

| Subject | Example of content |
| --- | --- |
| Type of equipment | The behavior of the drive mixer, its commands and states |
| Device type | I/O or frequency converter module interface |
| Type of technological variable | Signal representation as `DIVAR`, `DQVAR`, `AIVAR`, etc |
| Data type of the device interface | Software representation of available hardware data |

The interface of one device can serve several technological objects, and one object can use the signals of several devices. Correspondence to each other is not allowed.

## Conceptual sources

The ideas of AutomationML and AR APC — Automation Project Configuration were used to develop the hardware configuration and interfaces. The public specifications and guidance package are available at [the official AutomationML collection](https://www.automationml.org/about-automationml/specifications/). These are conceptual sources; ready interchangeability of the AML is not claimed by this description. A comparison of concepts is collected separately in the reflection section.

## Use for debugging and HMI

The hardware representation helps to go from the technological signal to its source: find the device, module and channel, see the binding and available diagnostics. During development, it is advisable to check channel ownership, transmission direction, value representation, and quality attribute source. Diagnostic values ​​are taken from the agreed interface of a specific device.

The service view can show a hardware tree and links to signals and documentation. For the operator, the main technological navigation of Equipment remains; a service review of the equipment is required to find the cause of the malfunction. A physical product passport reference can be added via an external asset as needed by the application.

This description refers to the concept and use. The list of fields, driver algorithm, check procedures and confirmation of performed runtime tests are not set by it.

## Representation in masterdata

Descriptions of Device-model objects should be clear regardless of the table editor. masterdata store the necessary project information about these objects.

Table 2. Device model tables and their status.

| Table | Subject | Status |
| --- | --- | --- |
| [`devtp`](../masterdata/devtp_en.md) | Types of hardware devices | Agreed by `DEVTNAME`, `DEVTDESCR` |
| [`devs`](../masterdata/devs_en.md) | Specific devices, modules and their affiliation | Mandatory `STN`, `DEVNAME`, `MODNAME`, `MODTYPE`; position and addressing are optional |
| `tag` | Technological variables and bindings to device data | Binding fields are still being negotiated |

In the original example, sheet `devtpio` preferably maps the device type to the view type via `IOTNAME`; this is a historical representation that is not part of the new contract. In the new contract, an additional `devtp.DEVPLCTYPE` is provided for the PLC-type name, and the composition and interface are described together with the data type. Some of the example devices use a common `WORD` base, others use separate structures. `WORD` reuse should not be submitted as an already executed rule of a separate named type for each device. The transition requires separate changes and verification of bindings; this document does not fulfill them.

## Limits of the job description

[Model of physical assets](physical_assets_EN.md) is external to PFw2. masterdata and other implementation descriptions may contain references to assets. This preserves the distinction between configuration item and physical product and does not introduce required fields into current Device contracts.

Device model differs from [abstraction models from the platform](platform_abstraction_EN.md): it describes the composition and interfaces of the devices, and HAL is the boundary through which the PFw code receives the necessary signals and services PLC. The Device description does not create a universal diagnostic protocol or a ready-made driver for each device. Bit values, quality normalization, and software maintenance require their own contracts.

Individual channel level CM LVL0 is not restored. Channels describe hardware anchor points; process signals remain CM LVL1. The technology logic uses LVL1 through LVL2.

## Reflections and questions for further discussion

**Status: exploratory considerations, not accepted PFw2 rules.** Further mappings, alternative names, and possible integration directions are reserved for discussion. They do not change the decision about a separate Device model and do not establish new classes, levels, fields or runtime mechanisms.

### Device, CM and analogy with LVL0

ISA-88 allows consideration of the control entity of the device within CM; CM covers interfaces to physical equipment and may contain other CM. From this, it is possible to investigate the classification of specific Device-entities, but the decision "each Device is a separate CM" is not accepted. Likewise, the opposite general prohibition to treat Device as CM is not accepted.

In the data path, the hardware interface precedes the technology variable LVL1, which is used by LVL2. This gives reason to compare the Device part of responsibility with the former LVL0. However, the data path is not the same as the technology ownership tree, and the analogy itself does not return LVL0 as the program layer. The need for own cyclic maintenance, states, commands and universal diagnostics of the Device requires a separate discussion.

### Communication with AutomationML ideas and AR APC

AutomationML provides a means of formalized representation of engineering objects, their properties, composition and relationships for exchange between tools. Role classes, interface classes, system unit templates, and instance hierarchies are used for such representation. The source of these concepts is the AutomationML specifications, primarily Architecture and General Requirements and Communication, available in [the official list of specifications](https://www.automationml.org/about-automationml/specifications/).

**AR APC — Application Recommendation Automation Project Configuration** — applies these tools to automation project configuration data and its exchange between ECAD and PLC tools. The official name refers to **automation project configuration**; `Device` is the name of a separate class, not of the entire model. AR APC covers hardware data, hardware-oriented tags, and networks. A description and recommendation package is given in the AR – Automation Project Configuration section of the same [official list](https://www.automationml.org/about-automationml/specifications/).

Therefore, by expanding the description to the full configuration of networks, tags and inter-instrumental exchange, the name **"Control system hardware configuration model"** is possible. This is a suggestion for the name PFw2, not the literal name AR APC. The name "Automation Project Configuration Model" corresponds to Automation Project Configuration, but in PFw2 it would need an explicit limitation of the subject, so as not to confuse it with the configuration of Equipment, procedures and recipes.

#### Correspondence of concepts

Table 3. Landmarks AR APC for developing the Device-model PFw2.

| The concept of AR APC | Content in recommendations | Using PFw2 as a reference |
| --- | --- | --- |
| `AutomationProject` | Project configuration context | Configuration boundaries and shared identity context |
| `Device` | A container of hardware elements, such as a station or field device | Grouping of equipment; not necessarily a separate physical product |
| `DeviceItem` | Hardware element: CPU, rack, module or submodule; allows nesting | Equipment composition, installation position and built-in parts |
| `Channel` | I/O module channel interface | Hardware anchor point with data type, direction, number, and width |
| `Tag`, `TagTable` | Hardware-oriented variables and their grouping in the context of CPU | Communication of the software designation of the signal with the hardware source or receiver |
| `Subnet`, `CommunicationInterface`, `Node`, `CommunicationPort`, `IoSystem` | Network configuration and relationship of communication objects | Further description of networks separately from the tree of the equipment composition |

Table 3 explains the conceptual mapping. It does not set ready mapping of PFw2 fields to AML classes. In particular, the word device in PFw2 is now used more broadly than the class `Device` in AR APC: the specific module is closer to `DeviceItem`. Do not mechanically equate all entries `devs` to `Device` or all types `devtp` to role classes AML.

#### Ideas for the development of PFw2

A useful basis is the separation of typical descriptions and specific instances, a clear presentation of interfaces and connections, as well as the separation of hardware composition from network topology and technological belonging. For example, the relationship of a channel to a tag must be stored explicitly: the same name or calculated address does not in itself replace such a relationship.

For repeated exchange between ECAD, masterdata and PLC, it is necessary to agree on the identification of objects and owners of information. Instance Designation, Product Part Number, Module Position, I/O Address, and Exchange ID have different roles. The rules of their comparison and preservation after renaming still require a separate contract. In particular, the internal PFw `ID` derived from the name should not be automatically identified with the object ID AML.

Tabular representation is a way of working with such information. The presence of device, channel and tag tables does not yet prove support for AML import, reverse export or change reconciliation. Object mapping, update rules, retention of developer-added information, and conflict handling must be defined and tested separately.

**AutomationML and AR APC are conceptual sources for the development of this model. This description does not claim compliance with the PFw2 recommendation AR APC or the availability of an off-the-shelf AML adapter.** The hardware configuration ideas also do not restore the historical level CM LVL0.

### Correlation with equipment ISA-88/ISA-106 and external assets

#### Technological detailing and hardware implementation

For detailing technological equipment below Unit, the main reference point of PFw2 is ISA-88. Models and practices ISA-106 are used after a separate mapping of concepts: its lower levels are not considered identical to CM/EM ISA-88. In particular, the difference between EM and CM, nested CM and their relationships with procedures explains [Equipment model](equipment_hierarchy_EN.md). Splitting CM into LVL2 and LVL1 is a way of detailing PFw2, not separate levels ISA-88.

IEC 62264-1:2013, §5.3.5–5.3.8 describes the Work Unit and its branch variants as a lower typical planning boundary. §5.3.6 explicitly states that lower Unit components, including equipment, sensors, and actuators, are outside the scope of IEC 62264. Therefore, ISA-95 is not used here as the source of the CM/EM decomposition. At the same time, this does not prohibit presenting information about a specific physical product in the external asset model.

Names also require delimitation: **Device in PFw2/AR APC does not automatically equate to device physical model ISA-106**. In the ISA-106 model, device can represent a technological object, such as a pump; our Device description focuses on hardware configuration and control interfaces. An overview of physical, requirement and implementation models ISA-TR106 is given in [materials ISA on the automation of procedures](https://www.isa.org/intech-home/2016/september-october/features/automating-procedures-in-the-continuous-process). Exact matching of objects requires a mapping of their roles, not just the same word device.

Differences between physical model ISA-106 and models ISA-88/ISA-95 are discussed in [author's article on ISA-106](references_EN.md#isa-106-decomposition-of-equipment-and-procedural-control). The author draws attention to the boundary between the physical Device and external software logic, which is different from the approach of CM ISA-88, and recommends to agree on concepts beforehand. This is the author's analytical position. The above 2016 material explains the early ISA-TR106 and does not replace such a comparison with the later revision standard.

#### ISA-95 as integration context and physical assets

**For the Device model, correspondence to one class ISA-95 is not established.** It describes the engineering configuration of equipment, and ISA-95 distinguishes role equipment and physical assets. Comparisons are made according to the content of a separate object and the needs of integration.

According to IEC 62264-2:2013, §5.2, the Equipment role model represents equipment in the context of its role. In §5.3, Physical Asset represents a physical instance; §5.3.8 describes the relationship of the role with the asset and the period of their correspondence. This distinction is also explained in [OPC UA - model mappings ISA-95, section 8](https://reference.opcfoundation.org/specs/OPC-10030/8).

Table 4. Comparison of Device-model items with concepts ISA-95.

| The subject of the PFw2 description | Correlation with ISA-95 | Comparison limit |
| --- | --- | --- |
| The technological role of equipment, which is served by the equipment | Role-playing Equipment is a conceptual reference | Does not automatically map each CM PFw2 to a separate object or level ISA-95 |
| A physical PLC, module, sensor, or transducer is installed | Can be represented as a Physical Asset in an external system | The configuration record must explicitly refer to the corresponding physical instance if such integration is required |
| The position of the module, its design designation and bindings | Part of the hardware configuration; may be associated with objects ISA-95 | An item does not become a role-playing Equipment just because it persists after a module is replaced |
| Device type and its software interface | It is possible to use type characteristics when describing asset classes | `devtp` does not automatically equate to Physical Asset Class or Equipment Class; a separate contract is required |
| Channel, tag, address, network interface | Engineering data that can specify integration relationships | Not automatically entered as a separate Equipment or Physical Asset |

#### Is there PLC or equipment module ISA-95

In the usual technical description, the PLC and the module are hardware equipment. But the word **Equipment** in role model ISA-95 has a special meaning. The mere fact of having a physical device or a persistent label does not define its role in this model.

If the integration project identifies a control role as a separate role Equipment, it must be explicitly described in the selected model and associated with the physical asset. This is a separate decision about the scope and detail of the integration. PFw2 does not require PLC, each module or channel to be added to the Equipment technology hierarchy.

For example, the module in the position `DI_MODULE_01` provides a signal channel for confirming the operation of the pump. The technological role of the pump is Equipment PFw2, the channel position and binding is Device, and the specific installed module is Physical Asset. These relationships do not mean that the physical module is itself a pump or that the module position is a separate production unit ISA-95.

#### Data owners and device replacement

The Device model is responsible for representing the configuration and interface. The external asset register is responsible for the identity of a specific product and other information accepted in it. masterdata may contain reference fields between them; [replacement rule and example](physical_assets_EN.md) listed separately.

After replacing with a compatible module, the position, interface type, and bindings may be preserved, but the physical asset match may change. If the interface of the new device is different, the data type and structure, channels, directions, units and signal quality are checked. Substitution accounting does not replace this check.

### Open contract issues

Next, it is necessary to clarify the details of the implementation of the corresponding data types, channel addressing, the presentation of devices without technological I/O and the difference between a physical device and an auxiliary software source. The service record of the internal memory in the original example does not in itself prove that such memory belongs to the physical device.
