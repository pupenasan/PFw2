# PFw2 Architecture

PFw2 has no `LVL0` / `CMLVL0`. The model is:

```text
I/O <-> LVL1 Variable <-> Equipment consumers (CM LVL2 / EM / Unit / Work Center)
```

Figure 1. Signal processing and equipment interaction layers

The architectural center is the equipment object (`LVL2`), not a channel and not an individual variable.

Both LVL2 and LVL1 belong to the ISA-88 CM concept: **CM LVL2** basic-control equipment and **CM LVL1** technological variables. These CM have no own ISA-88 procedural control. Composite CM can contain other CM at LVL2; nesting/aggregation alone creates neither an EM nor another LVL. The removed historical layer is **CM LVL0**. See [equipment-hierarchy.md](equipment-hierarchy.md).

Equipment objects at any level may use CM LVL1 directly for their own functions, through agreed external interfaces. Preserve subordinate CM LVL2 responsibility: higher consumers use the mechanism's interface rather than duplicating its signal handling. Shared value/quality reads are allowed; define output-command, forcing and configuration owners and protect private LVL1 runtime. Show direct higher-level consumption in HAL diagrams as permitted access, not unrestricted writing. See [lvl1-vars.md](lvl1-vars.md) for this rule and the limits of existing ENBL, forcing, diagnostics and aggregation implementations.

## Sources of Truth

`masterdata` is the authoritative source of agreed project definitions: equipment, signals, device bindings and related configuration. Keep PLC, HMI and documentation consistent with those definitions; a worksheet entry does not prove deployed runtime behavior. See [masterdata.md](masterdata.md) for agreed fields and open schema decisions.

Generation is optional. Where a project uses a generator, generated ST/XML artifacts are outputs; inspect the source data and generator before permanently editing those outputs. Other projects may maintain native source directly. Inspect the selected project's current native artifacts to establish actual behavior and distinguish them from intended definitions.

## Model Separation

For field semantics, identity and exchange boundaries, read [object-data-and-exchange.md](object-data-and-exchange.md). These views describe data and interfaces; they do not introduce an additional top-level model beyond the working model concept.

Separate the following data/interface representations:

- `Data Model`: internal PLC runtime/configuration structures.
- `Communication Model`: transport buffers and integrity checks.
- `HMI Model`: compact, stable, platform-independent exchange contract.

HMI is not a copy of internal PLC structures. Before adding a field to an HMI structure, check whether an operator or external system actually needs it.

The `HMI` suffix reflects the primary SCADA/HMI use, while the same agreed data/command interface also serves other external clients, including IoT gateways and integration applications.

`*_CFG` may hold runtime state, commands, configuration, statistics and private algorithm memory. `*_HMI` is a selected external contract and may include identity or selected parameters; it is not synonymous with all runtime data.

## Identity and Type Model

`CLSID` is not used as a universal PFw2 class identifier. Class/type identity comes from object type, structures, configuration, and bit parameters. Residual legacy procedural declarations do not establish an equipment identity rule.

`ID` is generated automatically as `HASH(ObjectName)`, has type `UDINT`, is derived from the symbolic equipment name, and is not manually assigned.

Variable IDs likewise derive from their symbolic variable names. Renaming changes identity; hashing does not guarantee collision-free IDs. Display indexes are separate from identity, and ID does not encode type or a parameter schema. Check nonzero IDs within each physical PLC across tasks and areas. CM LVL2 and higher equipment share one namespace. All LVL1 types share a separate namespace. Report collisions without automatic renumbering.

In `eqtype`, `EQTNAME` is the human-readable type name and links to `eq.EQTNAME` and documentation. `EQTID` is the programmatic type identifier used to derive `EQTIDFB`, `EQTID_CFG`, `EQTID_HMI`, and local FB instances in `EQ_PLCx`.

## PLC Services and Task Context

Maintain the broadcast command catalog. Every agreed controller or area command code must be entered in section 6.1 of the documentation repository's `runtime/plcfn_uk.md`, with its purpose and processing responsibilities (PLCFN routes codes, TASKFN accepts them for one scan, recipients perform the actions). Update the catalog and corresponding skill guidance whenever a code is agreed or its semantics change. Record implementation and verification status separately; agreement alone is not proof of implementation or executed tests. Chat history, code examples and individual equipment descriptions do not replace the central catalog entry. When the documentation repository is unavailable, report the required catalog update rather than claiming it was completed.

PLC broadcast range 16#7000: HMICmdList documents 16#7001 (clear all forcing) only in a comment in the inspected export. Recipient handling is unconfirmed. In the previous implementation, PLC-wide 16#7007 resets BELLALM/BELLBAD in PLCFN and unblocks supporting equipment. For group scope see [equipment hierarchy](equipment-hierarchy.md). Do not infer group implementation from PLC-wide handling. The current contract removes 0001 and 7007 without compatibility support; use 7010..7017 with independent silencing/acknowledgment/unblocking bits 0/1/2. Keep 7001 as the separate forcing-removal command. See [runtime contract](runtime-contract.md).

See [alarm and siren handling](alarms-and-blocking.md) for the simplified acknowledgement behavior and the option to control the siren independently.

The human-readable companion `runtime/plc_statistics_uk.md` explains every PLC statistics counter and named/packed status bit, their lifecycle, time indicators and HMI use. It distinguishes active-equipment counts from individual alarm/event counts, per-cycle snapshots from retention, and event flags from latched sound requests. Keep these meanings aligned with the aggregation implementation; unused or unassigned bits do not acquire legacy semantics.

For task services, AREA, command delivery and HMI use [runtime-contract.md](runtime-contract.md). The previous combined PLCFN is an implementation example.

PFw2 models each task as a virtual PLC with its own scan and execution context. Virtual PLCs share the physical controller's resources. For example, each task can read the same system clock independently and store the reading in its own `TQMS`.

The HMI reads states and issues commands through the equipment object's interface without needing to know the handler's task or supply a `TASKID`. Task diagnostics are a separate concern.

External clients requiring command outcome confirmation must observe the expected target-state reaction rather than treating incoming CMD clearing as execution acknowledgement. Broadcast outcome checks must cover the required targets. If no reaction occurs within an appropriate timeout, retry only when allowed by command semantics and execution conditions, with bounded retries. Prefer explicit desired-state commands for retries; toggles can undo a first execution and are not safely retried without duplicate recognition. State observation and retries do not provide exactly-once execution; that requires a separate request/result protocol.

The project implementation determines how to synchronize access across tasks. When the consumer reads a command and then clears the input field, protect against losing a new command written by another task between those operations. Use buffering when needed.
