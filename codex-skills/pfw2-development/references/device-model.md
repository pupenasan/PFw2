# Device model

## Accepted decision and scope

Device is a separate PFw2 model of hardware configuration and interfaces. Human title: «Модель апаратної конфігурації та інтерфейсів (Device)», document `general/device_model_UA.md`. It describes device types, project instances, containment, data interfaces and signal bindings. Its introduction creates no additional LVL and does not change the current CM LVL1/LVL2 hierarchy.

Physical Asset is an external model; see [physical-assets.md](physical-assets.md). Masterdata and other implementation-related entities may reference assets without adding mandatory asset fields or a runtime asset-management service. Distinguish a configuration position from the physical product occupying it; their association may change after replacement.

AutomationML/AR APC are conceptual sources for configuration/interface descriptions. Official collection: https://www.automationml.org/about-automationml/specifications/. This does not establish a compatible AML adapter or an agreed class/field mapping.

## Agreed and open decisions

Channel-budget/free-channel accounting is being defined in devs, not by requiring tag records for every available channel. Do not propose full reserve-tag coverage as an optional budgeting method. Capacity depends on type/configuration; shared input bindings must not inflate occupied-point counts. A free channel is available and has no variable binding in tag; reserves with bindings also occupy a point, regardless of EQNAME or ENBL, and multiple input variables count once. Optional devtp.DICNT/DQCNT/AICNT/AQCNT are agreed capacities for DI/DQ/AI/AQ, selected through devs.MODTYPE. Network budgeting is deferred. A capacity of 0 means no channels of that class; a blank capacity means unspecified, not zero. Do not compute a free-channel count for a class whose capacity is unspecified or substitute zero for that result. For configurable channels, the project developer currently chooses capacity accounting; manual entry of actual capacity is allowed. No universal formula, mandatory devs override fields, override precedence or separate type per configuration is prescribed. For known capacity, the remaining balance is capacity minus distinct occupied hardware points of that class. Occupancy exceeding capacity is a masterdata consistency error; retain the negative balance rather than clamping it to zero. A negative balance expresses over-allocation, not a physical free-channel count. Error display is implementation-specific. Optional calculated devs.DIFREE, DQFREE, AIFREE and AQFREE are agreed remaining-balance fields for DI, DQ, AI and AQ respectively. Compute them under these rules rather than entering balances manually, including when configured capacity is entered manually. Spreadsheet formula implementation remains unspecified. A local/network access attribute at devs instance/interface level is a proposal; its name and semantics are not agreed. Human discussion location: masterdata/devs_uk.md.

The developer defines and documents local/network classification criteria per project. Do not infer this attribute from remote-I/O placement alone or impose a universal PFw classification.

devtp.DEVPLCTYPE is agreed as an additional optional field for the PLC data type name of the device representation, distinct from hardware DEVTNAME. A missing-value naming convention is not yet agreed; do not infer one. The data type must be described and implemented separately. The separate devtpio worksheet is excluded from the new contract; describe data layout/interfaces with the data type and use optional devtp.DEVPLCTYPE for its name. This is not authorization to delete original project data.

The model is being developed. `devtp` has two agreed mandatory fields: DEVTNAME (unique device-type designation) and DEVTDESCR (human-readable description). Its human contract is `masterdata/devtp_uk.md`. Additional source columns N, DOC, BRAND, MODI, MODELREF are not mandatory; exact semantics for N/MODI/MODELREF remain open. Do not apply eq.N removal to devtp.N automatically.

For every device type, a separate named data type representing its program data interface is intended. Each installed instance has its own data instance. Structure, array, derived type or another platform-supported representation is not fixed. Shared helper types may be reused; preserve a distinct named representation per device type. Do not invent channels, data fields or a mandatory FB. Exact type naming, mapping and related masterdata fields remain open; no new mandatory devtp column is established by this principle.

This is a target rule, not proof that every type already exists. The legacy devtpio.IOTNAME mapping in the selected example maps several device types to the same base WORD and others to structures; that worksheet is not part of the new contract. That WORD reuse does not already satisfy the separate-named-type rule. Adaptation and binding checks are separate work, not authorization to modify an implementation.

## Representation and boundaries

- devtp: device types; devs: installed devices/modules and belonging; tag: technological variables with bindings. devs has mandatory STN, DEVNAME, MODNAME, MODTYPE, with MODTYPE referencing devtp.DEVTNAME. MODPOS and address fields are additional; N, DECLAR and PRCINOT/PRCINOUT are excluded from the new devs contract. See masterdata.md and the human masterdata/devs_uk.md. The devtpio worksheet has been excluded from the new contract; tag bindings are described in masterdata/tag_uk.md.
- Example STN → DEVNAME → MODNAME → channel describes station, device/island/group, module, channel. It is not mandatory uniform depth or equipment-role parentage.
- Legacy devtpio was primarily a type-to-I/O-representation mapping, not a completed per-channel contract, and is excluded from the new inventory. Do not infer reliable channel semantics from placeholder values in the example.
- Distinguish device data types from PFw LVL1 types and equipment types. Multiple equipment objects can share hardware; one equipment object can use several devices. Source changes do not by themselves change a signal's technological role.
- Do not restore CM LVL0: physical channels are binding points, while role-bearing technological variables remain CM LVL1. Technological logic uses LVL1 through LVL2.
- Runtime diagnostics, command/status bit meanings, quality normalization and drivers need their own contracts; a shared WORD does not standardize them.
- Virtual/internal-memory records do not prove that they are physical devices. Their treatment, devices without technological I/O, addressing and interface layout remain open.

## Discussion only

The human document's «Роздуми та питання для подальшого обговорення» section retains CM classification, historical LVL0 analogies, ISA-88/ISA-95/ISA-106 comparisons, alternative terminology and AML/ISA mappings. These are research notes, not implementation rules. Neither universal Device-as-CM classification nor universal exclusion from CM has been adopted. No LVL0 restoration, mandatory FB, runtime lifecycle or universal diagnostics follows from those notes.

ISA-88 CM can include physical-equipment interfaces and nested CM; this motivates discussion, not automatic classification of every device record. A data path through device interface, LVL1 and LVL2 is not automatically a containment hierarchy. Earlier exploratory ISA interpretations do not override the accepted separate-model decision.

Author's ISA-106 analysis is catalogued in `general/references_UA.md`, DOI https://doi.org/10.15673/atbp.v16i4.3017. Distinguish author interpretation, normative requirements and current PFw behavior. Use only explicitly agreed contracts from the working sections; do not promote research mappings to framework rules.
