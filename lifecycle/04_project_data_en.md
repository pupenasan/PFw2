[Center for software development using PFw2](README_EN.md)

# 4. Compilation and verification of masterdata

[English](04_project_data_en.md) | [Українська](04_project_data_uk.md)

> **Deferred.** Final agreement on [the scope of the lifecycle method](README_EN.md) is pending.

masterdata are accumulated together with project solutions. During the analysis, the initial lists and characteristics appear; decomposition adds types, instances, and ownership; definition of interfaces — signals, parameters and connections. Here we summarize and validate this result as a basis for manual or automated deployment.

**Status: working description.** The masterdata contract, mandatory fields and maintenance rules are still being negotiated.

The agreed composition of the tables and gradually indicated requirements for the fields are given in [a separate masterdata section](../masterdata/README_EN.md). This document explains the sequence of working with the data, rather than duplicating its schema. The [initial demonstration plant dataset](../examples/masterdata/README_EN.md) applies these rules to specific types, equipment, signals and modules; its description also records the rule sufficiency review and unresolved decisions.

## Iteration entry options

- Information about one fragment has appeared: we are compiling records of its types, equipment and known connections.
- A test deployment is required: we check the adequacy of the selected set for its specific volume.
- New signals, hardware bindings or contract changes have arrived: we supplement the data and recheck the dependent records.

A tested kit may cover part of the installation. Its boundaries and unfinished data are clearly indicated; a complete set is not a condition of every iteration.

## Which should already be prepared

Table 1. The origin of accumulated masterdata.

| Result source | Accumulated data |
| --- | --- |
| [Problem analysis](01_requirements_en.md) | equipment and signals, known ranges, units and characteristics |
| [Decomposition](02_equipment_model_en.md) | Information on equipment and its ownership, types and instances, separate records of shared use; known signals |
| [Interfaces and behavior](03_interfaces_and_behavior_en.md) | Type contracts and their representation in data: interface signals, instance signal binding, parameters and settings |
| [PLC layout and hardware bindings](hardware_configuration_en.md) | Updated list of I/O devices, modules, channel map, addressing and network bindings as they become available |

For example, this kit covers T1/T2, D1/D2, their equipment and common valve. Agreed records are supplemented as decisions are clarified; their presence does not mean that the entire set is complete.

Hardware solutions may arrive after the first build. Then we supplement the masterdata and repeat the check of the changed part. The readiness of the technological description or simulated application does not mean the readiness of all physical connections.

## What we check before deployment

Before proceeding to code formation, check the correctness of the hardware bindings of the variables that require them. There is no requirement to cover all available channels in `tag`; creating records for the entire reserve as a method of accounting for the budget is not proposed. Accounting of the budget and free channels is worked out in [contracts devs](../masterdata/devs_en.md#budget-and-free-channels).

One input can serve several different variables, therefore, for the calculation of occupied hardware points, repeated bindings are taken into account once. The joint binding is shown and the consistency of the characteristics is checked. For each output, verify that only its owner supplies the process setpoint. Free is an available channel without any variable binding with `tag`; a backup record with a link also takes a point. Formulas and source of capacity are still being negotiated.

We check consistency [names](../general/naming_EN.md), matching instances to types, attaching signals to interfaces, units and ranges, settings, and required hardware bindings. Common equipment should not be duplicated due to use by several consumers. We maintain technological ownership separately from physical connections.

Settings are distinguished by the current state, statistics and working memory [description of object data](../general/object_data_and_exchange_EN.md). Open issues affecting deployment remain clearly marked.

## The result

We receive a coordinated set of masterdata of a known edition for [implementation](05_implementation_en.md). When deployed manually, it serves as the basis for creating instances, connecting signals, and configuring exchanges. For the automated one, input data for agreed generation tools, with separate control of their results. The behavior of the required types is implemented or obtained from an additional library; the mere presence of a type entry in masterdata does not create its program handler.

Both routes are based on the same project solutions. Automatic generation remains a deployment tool, not a required part of PFw.

Use the [preparation plant](example_en.md) to trace physical tags to the [simulation interface](../examples/simulation/README_EN.md). Verify the array indices, directions and scaling when preparing the signal list.
