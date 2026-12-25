[PFw2](../README.md) > [Models and software elements](models_working_EN.md)

# Physical assets and their relationship with PFw2

[English](physical_assets_EN.md) | [Українська](physical_assets_UA.md)




## Purpose and limits

The control application uses specific I/O pumps, motors, sensors, controllers and modules. Their accounting, replacement, maintenance, and documentation retrieval require a physical instance identity that differs from its technological role and place in the hardware configuration.

**Physical Asset — a physical asset — represents a concrete physical object with its own identity and properties. The physical asset model is external to the PFw2 framework.** This document explains its relationship to applications on the framework; it does not introduce a new level of equipment or a mandatory PFw2 software object.

**PFw2 provides that masterdata may contain fields that provide references to physical assets.** Such references may also use other implementation-related entities: engineering descriptions, documentation, integration configurations, and support records. The applicability and presentation of links is project specific. Asset accounting is not a prerequisite for using the framework.

Status: Agreed on external model boundary and ability to reference assets. This document does not establish a single scheme of the register of assets, mandatory columns, protocol of exchange or implementation of such communication.

## Conceptual framework ISA-95 / IEC 62264

IEC 62264-2:2013, §5.3.1 distinguishes between the role of equipment and a specific physical instance. §5.3.2 describes a physical asset that may also consist of other assets. §5.3.8 describes Equipment Asset Mapping — the relationship between equipment and a physical asset with their matching period.

This distinction is also explained in the public [specifications OPC UA for the general object model ISA-95, section 8](https://reference.opcfoundation.org/specs/OPC-10030/8). It is a reflection of models ISA-95 in OPC UA; its types and mechanisms do not thereby become requirements for PFw2.

For PFw2, we apply the conceptual distinction between role, configuration, and physical instance. This document does not claim to implement the full Physical Asset model ISA-95 or its OPC UA mapping.

## Equipment, Device and Physical Asset

[Equipment](equipment_hierarchy_EN.md) describes the technological role: for example, the water supply pump, its behavior and belonging to the installation. This role can persist after the physical pump is replaced.

[Device model](device_model_EN.md) describes the hardware configuration and control interfaces: for example, the discrete input module in a specific position, its channels and signal bindings. It builds on the ideas of AutomationML and AR APC. The designation of the module in the configuration can remain the same after installing another physical instance of the module.

A Physical Asset describes exactly that installed instance of a pump or module. The same manufacturer model does not make two instances the same asset. The serial number can be one of its properties; the specific identification scheme is chosen by the asset accounting system.

References to role, configuration position, and physical instance have different meanings. The presence of an entry in `eq` or `devs` does not by itself mean that it is already a physical asset register entry. Nor do a channel, tag, network address, or auxiliary internal memory source become separate physical assets merely by being present in a configuration.

## Links from masterdata and other descriptions

masterdata can store a reference to an asset along with a project record or represent matches as a separate set of relationships. The source of information about the asset can be an external register, a maintenance system or another source accepted in the project. The framework does not impose a separate `assets` table or a specific service.

For the practical use of communication, it is advisable to explain:

- what object or record refers to the asset and what this relationship means;
- in which source the asset identifier is recognized and how to obtain its description;
- who maintains compliance and how it is updated after installation, replacement or removal;
- whether only the current compliance is required or also a history with validity periods.

These are guidelines for the integration contract, not a new mandatory set of fields. The names of the columns, the format of the identifiers, the number of connections and the method of saving the history are agreed in the project. Universal one-to-one correspondence between Equipment, Device and assets is not established.

A physical asset ID should not be automatically equated to a PFw `ID` derived name, device type designation, channel address, or AML object ID. They may be related by apparent correspondence, but each has its own semantics.

## An example of module replacement

In the configuration there is a `DI_MODULE_01` module, the channel of which provides a signal to confirm the operation of the pump. The module is associated with physical asset A. After replacing with a compatible module, the configuration position, channel binding and signal technology role can be preserved and the reference to the installed asset changes from A to B.

If the project maintains a history, the previous connection is terminated and a new one is created for the new installation. If the replacement changes the interface or characteristics, the Device configuration is also checked separately. Accounting for physical substitution and checking interface compatibility solve different problems.

## Use in implementation

An asset reference may be required to navigate from HMI to a device data sheet, map a diagnostic to an installed product, or link a design document to a maintenance record. Specific functions are defined by the application.

The presence of a link in masterdata does not require transferring it to PLC, each `CFG` structure, HMI-interface or technological algorithm. Data is included in the corresponding interface when it is needed by its consumer. The framework does not undertake the maintenance of passports, repairs, cost or the full life cycle of assets.

Related materials: [masterdata](../masterdata/README_EN.md), [object data and exchange](object_data_and_exchange_EN.md), [Device model](device_model_EN.md).
