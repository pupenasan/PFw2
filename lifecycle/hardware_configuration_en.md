[Center for software development using PFw2](README_EN.md)

# PLC layout and hardware bindings

[English](hardware_configuration_en.md) | [Українська](hardware_configuration_uk.md)

> **Deferred.** Final agreement on [the scope of the lifecycle method](README_EN.md) is pending.

This work links technological signals to controllers, devices, modules and channels. It has its own results, but it does not occupy a rigidly defined place between other steps: for a ready installation, we receive part of the data already at the entrance, for a new project we form it gradually.

**Status: a separate step with a flexible place in the work sequence.** The document records its connection with other stages; the detailed layout of the demonstration installation is worked out separately.

## When the I/O list and the PLC map appear

A preliminary list of inputs and outputs can be input material [problem analysis](01_requirements_en.md) or the result of working out schemes, [decomposition](02_equipment_model_en.md) and [interfaces](03_interfaces_and_behavior_en.md). It is specified after the selection of specific devices and drive. The presence of a signal in the previous list does not mean that the physical channel and address are already known for it.

The layout of the PLC and its I/O card can also be obtained from another developer, formed in parallel or prepared later. Hardware selection may require a return to the interfaces and signal list. When expanding or upgrading, the map is updated along with changes in connections.

Here, **PLC map** means the design information of the composition of the equipment and the correspondence of signals to channels and addresses. Its presence does not restore the old program layer of CM LVL0 channels or the service engine PLC Map.

## Iteration entry options

- There is a ready-made PLC card: we compare and present the existing configuration.
- There are fragment signals: we select or specify the necessary devices, modules and bindings.
- The equipment or the method of exchange changes: we review the relevant part of the Device model and dependent signal records.

A separate result can be the configuration of one station or group of channels. The rest of the logic can be developed in parallel; the readiness of the physical exchange is checked for actually completed bindings.

## Inputs and outputs

At the entrance, we use the available list of signals, requirements for their interfaces, electrical diagrams, device documentation and known hardware limitations. We mark the missing information and specify it as appropriate solutions are ready.

Table 1. PLC layout results and their use.

| The result | What is needed next? |
| --- | --- |
| Clarified list of I/O | Correspondence of technological signals to real equipment and required interfaces |
| Composition of controllers, stations, devices and modules | Application hardware configuration and masterdata hardware information |
| Map of channels, addresses and network data | Signal bindings and exchange implementation |
| Information about the quality and diagnostics of sources | Pass values and validity to processing LVL1 |
| Clearly unfinished bindings and constraints | Readiness limits for simulation, bench testing or work with physical I/O |

U [masterdata](../masterdata/README_EN.md) these results complement hardware types and process variable instances and bindings. The fields and rules of a particular representation are defined by the relevant contract; the technological belonging of equipment does not change from the hardware binding.

## Communication with the deployment

equipment, types, and technology tags can be described before hardware solutions are finalized. The logic can be worked out with matched simulated signal sources. However, the implementation and verification of a specific physical exchange requires the completion of appropriate bindings.

If hardware data is received after the first [compilation of masterdata](04_project_data_en.md), we complete the set and re-check the changed part before its manual or automated deployment. For [commissioning](06_verification_and_commissioning_en.md) current connections and test results of actual I/O are required. The early absence of this data should not be hidden by fictitious addresses.
