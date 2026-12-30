# PFw runtime and common services

[English](README_EN.md) | [Українська](README.md)

This section describes the program execution context, common PLC services and aggregation mechanisms. They serve framework objects but are not CM in the equipment role hierarchy.

- [TASKFN and PLCFN](plcfn_en.md) — task services, area snapshots, controller coordination and HMI exchange.
- [Previous PLCFN block in Machine Expert](plcfn_example_en.md) — parameterized block, data types and code before separation of responsibilities.
- [EQ_TO_PLCSTAT](eq_to_plcstat_en.md) — one equipment contribution to its area.
- [PLC statistics and state](plc_statistics_en.md) — counter, group-flag and snapshot semantics.

The [program structure](../general/program_structure_EN.md) explains where these services fit among signal processing, procedures and equipment. The [platform abstraction model](../general/platform_abstraction_EN.md) explains the platform-dependence boundary.

Keeping documents in `runtime/` does not mandate a library, task or program-module name. Contract semantics do not depend on the documentation directory structure.

Detailed verification plans and procedures remain in [tests](../tests/README_EN.md).
