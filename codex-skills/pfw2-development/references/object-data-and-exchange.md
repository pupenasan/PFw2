# Object Data and Exchange Interfaces

## Semantic Boundary

Separate a field's purpose from the interface through which it is accessed:

- Runtime values/state, commands/setpoints, configuration parameters, identity/type, statistics, and private algorithm memory are different categories.
- `*_CFG` is historical naming for internal per-object data. It may contain all of these categories; it is not a synonym for persistent configuration.
- `*_HMI` is a compact external contract, not all runtime data and not a copy of `*_CFG`. It may include identity or selected parameters when the external consumer needs them.
- The `HMI` suffix reflects its primary use for SCADA/HMI, but the same agreed data/command interface is also used by other external clients, such as IoT gateways and integration applications. Do not restrict its consumers to operator interfaces.
- Parameter buffers provide on-demand access to selected configuration fields. Diagnostic/display buffers have separate contracts.
- Internal access still respects ownership and agreed interfaces. Physical membership in a structure does not authorize modifying private processing memory.

These are interface/data distinctions, not a proposal for a new top-level information or exchange model. The human-readable thematic explanation is [object data and exchange](https://github.com/pupenasan/PFw2/blob/main/general/object_data_and_exchange_UA.md).

## Identity and Type

`ID : UDINT` is generated as `HASH(ObjectName)` from the symbolic equipment/variable name, not manually assigned. Renaming changes identity and requires coordinating saved settings and external references. Hashing does not guarantee uniqueness; check each physical PLC across tasks and areas in two separate namespaces, one for all CM LVL1 types and one for CM LVL2 and higher equipment. Reject zero and duplicate IDs within each namespace without automatic renumbering. Task and area ID zero remain valid defaults. A generated LVL1 display index is separate from object identity.

PFw2 does not use `CLSID` as its universal class identifier. Type is described by masterdata and the matching structures/handler; `EQTNAME` is the human-readable type link, while `EQTID` derives program identifiers. Parameter bits select behavior variants. Residual legacy procedural declarations containing `CLSID` do not establish a PFw2 equipment rule.

An `ID` does not encode the parameter schema. Interpret parameter slots using the object's type contract and masterdata. Do not restore PFw1 buffer occupancy through `ID + CLSID`.

## Exchange and Storage

The parameter buffer is transport, not client-owned session storage. Clients keep local validated copies and submit explicit writes. No session ownership does not imply concurrent-writer arbitration.

In the verified `EQ_BUF` example, `EQBUF` is a handler parameter. Read publication ends with `RESPID := REQID`; clients validate expected `ID`, matching `REQID/RESPID`, and hash. Comparing with the last accepted marker detects a different version; inequality alone does not establish chronological freshness after restart/wrap. Write acceptance requires the write command, matching `ID`, differing `REQID/RESPID`, and matching hash. See [buffer-and-persistent.md](buffer-and-persistent.md) for code patterns.

Array sizes, hash algorithm, and exact fields are implementation details. Integrity validation does not replace parameter range/application checks in the handler. Do not describe the parameter buffer as a continuously refreshed mirror of all `CFG` data.

Persistent-configuration counts follow the actual `PRM[]` / `R_PRM[]` mapping. Statistics may have separate retention requirements; identity, current values, timers and private runtime memory are not automatically persistent configuration. Inspect actual artifacts before claiming exchange or retention is implemented.

## Consistency When Editing

Keep the human explanation, guide, change overview, and relevant skill references consistent in semantics, scope and implementation status. The thematic document is the main explanatory entry point; actual project artifacts remain authoritative for behavior. Do not infer behavior from structure names or documentation alone.
