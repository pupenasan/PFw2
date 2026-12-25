# Common PFw2 Program Entities

Working inventory dated 2026-11-23. Use it when documenting program elements, the general functional model, or ontology concepts. Common semantics do not require identical source names, structures, FC/FB forms, or deployment on every platform. Observing a mechanism in one application does not establish universal mandatory membership. The mandatory core remains to be agreed.

## Base inventory

Table 1. Common concepts and example program entities

| Concept | Example realization |
| --- | --- |
| Execution context and common PLC services | `PLC_CFG`, `PLCFN`, `PLC_STA`, `PLC_ALM1`, `PLS` |
| Signal object, its value, quality and processing modes | `DIVAR`, `DQVAR`, `AIVAR`, `AQVAR`, `WIVAR`, `WQVAR`, `DWIVAR`, `VAR_STA` |
| Signal handler | `DIFN`, `DQFN`, `AIFN`, `AQFN`, `WIFN`, `WQFN`, `DWIFN` |
| Common basic-control object core | `MACHCORE`, `EQ_STA`, `EQ_CMD`, `EQ_ALM` |
| Equipment state-machine handler | `MachEngFN` |
| Equipment-state aggregator | `EQ_TO_PLCSTAT` |
| I/O and system-service adaptation at HAL | I/O mapping, quality normalization, and platform-service provision |

The current PLC service combines execution-context and PLC-wide responsibilities. Separate task contexts may share a data structure with different servicing code; do not require the same FB for every task. Task-context composition is unresolved. HAL is a boundary of provided abstractions, not all PLCFN or LVL1 functionality.

## Data and interaction inventory

- Object identity: symbolic name and `ID : UDINT`, derived as `HASH(ObjectName)` under the naming contract. Check collisions; renaming changes identity. See [object-data-and-exchange.md](object-data-and-exchange.md).
- Internal object representation: state, configuration, statistics and private runtime memory must be distinguished even inside one `*_CFG` structure.
- External representation: `PLC_HMI`, equipment `*_HMI`, `VARHMI`.
- Parameter request/response: `EQ_BUF`, request handlers and integrity verification such as `F_EQBUF_HASH`.
- Equipment-to-signal interface: `EQCMD_TO_VAR`, `VAR_TO_EQSTAIO`.
- Service signal view: `VARHMI`, `DYNVARREC`, `DYNVARREQUEST` and indexed signal views.

Keep information semantics in program-element descriptions. This inventory does not introduce a mandatory separate information model. Buffer sizes, bit packing, hash algorithms and storage layouts are implementation details.

## Application-dependent extensions

- Procedural element and state machine: `PROC_CFG`, `PROC_HMI`, `STAPRC`, `CMDPRC`, `PROC_MACH`.
- Sequence step and transition: step/time memory, `PROC_TRANS_A`, `SEQ_TRANS_A`.
- Resource ownership and availability: owner identity and allocation operations; generalization from PATH/ROUTE remains a candidate mechanism.
- Object simulator: `*Sml` handlers; no completed universal simulation contract is implied.
- Configuration persistence: a common need, not a portable PFw service established merely by `RETAIN/PERSISTENT`.

Do not promote legacy procedural `CLSID` fields into a universal PFw2 identity rule.

## Classification rules

Distinguish concept/function, program type, instance, instance container, and interface/interaction mechanism. `VARS` is an instance container, not a signal type or the entire signal-processing function; `EQCFG` is equipment data storage. Role-bearing signals are CM LVL1; reserve instances may lack a technological role. Nested/composite basic-control objects remain CM LVL2, without own procedural control; aggregation does not create an EM or another LVL.

Concrete equipment types (for example VLVD or a particular valve/drive FB), project phases/routes, field-device profiles, hardware module types, Modbus servers and runtime library checks are not automatically common-core entities. PATH/ROUTE are not mandatory across applications; extract resource, ownership, availability and coordination semantics separately.

For each documented entity, explain purpose, responsibility, data, interfaces, ownership and named relations before implementation examples. Do not equate functions, FBs, data structures and equipment-role objects. This is an inventory for later modeling, not an established OWL class/axiom schema.

Related self-contained references: [conceptual foundation](conceptual-foundation.md), [equipment hierarchy](equipment-hierarchy.md), [platform abstraction](platform-abstraction.md), [object data and exchange](object-data-and-exchange.md).
