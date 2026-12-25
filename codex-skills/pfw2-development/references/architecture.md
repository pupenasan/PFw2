# PFw2 Architecture

PFw2 has no `LVL0` / `CMLVL0`. The model is:

```text
I/O -> LVL1 Variable -> LVL2 Equipment
```

Figure 1. Signal processing and equipment interaction layers

The architectural center is the equipment object (`LVL2`), not a channel and not an individual variable.

Both LVL2 and LVL1 belong to the ISA-88 CM concept: **CM LVL2** basic-control equipment and **CM LVL1** technological variables. These CM have no own ISA-88 procedural control. Composite CM can contain other CM at LVL2; nesting/aggregation alone creates neither an EM nor another LVL. The removed historical layer is **CM LVL0**. See [equipment-hierarchy.md](equipment-hierarchy.md).

Only LVL2 uses LVL1 variables in technological logic; higher objects use LVL2 interfaces. Diagnostic/debug access and I/O servicing are separate mechanisms. In HAL diagrams, show LVL2 inside the PFw objects group and connect LVL1 to LVL2, not to arbitrary PFw consumers.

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

Variable IDs likewise derive from their symbolic variable names. Renaming changes identity; hashing does not guarantee collision-free IDs. Display indexes are separate from identity, and ID does not encode type or a parameter schema.

In `eqtype`, `EQTNAME` is the human-readable type name and links to `eq.EQTNAME` and documentation. `EQTID` is the programmatic type identifier used to derive `EQTIDFB`, `EQTID_CFG`, `EQTID_HMI`, and local FB instances in `EQ_PLCx`.

## PLC Services and Task Context

Maintain the PLCFN command catalog: every agreed PLCFN command code must be entered in section 6.1 of the documentation repository's `runtime/plcfn_uk.md`, with its purpose and processing responsibilities (PLCFN versus broadcast consumers). Update the catalog and corresponding skill guidance whenever a code is agreed or its semantics change. Record implementation and verification status separately; agreement alone is not proof of implementation or executed tests. Chat history, code examples and individual equipment descriptions do not replace the central catalog entry. When the documentation repository is unavailable, report the required catalog update rather than claiming it was completed.

The human-readable companion `runtime/plc_statistics_uk.md` explains every PLC statistics counter and named/packed status bit, their lifecycle, time indicators and HMI use. It distinguishes active-equipment counts from individual alarm/event counts, per-cycle snapshots from retention, and event flags from latched sound requests. Keep these meanings aligned with the aggregation implementation; unused or unassigned bits do not acquire legacy semantics.

The documentation repository's `runtime/plcfn_uk.md` is the consolidated human-readable PLCFN description, including interfaces, structure declarations and a Machine Expert implementation example. Detailed test plans, procedures and the test-program example are maintained separately in `tests/plcfn_uk.md`; the component document links to them. Keep specifications and test procedures in their respective documents rather than creating competing copies. This skill remains self-contained for agents; its architectural summaries must agree with those documents. Example code is not evidence of compilation or executed runtime tests.

The service description primarily addresses the main task. The conceptual model permits other tasks to use separate instances of the same context data structure with different servicing code. Do not infer that the same PLCFN FB or PLC-wide responsibilities must be replicated in every task; current multi-task isolation still requires adaptation.

Conceptually, `PLCFN + PLC_CFG` primarily services a task and its execution context. The current implementation combines this responsibility with the PLC-wide role described below. For period-independent timing intent, its limits and the distinction from multi-task readiness, read [platform-abstraction.md](platform-abstraction.md).

Present its primary platform-abstraction purpose before its combined framework services: it exposes first-cycle indication, calendar time, a millisecond time base, operating-time counters, periodic levels/pulses and task diagnostics through common data. These services participate in HAL even when produced in software or by a separate helper task. Aggregation, HMI exchange, broadcast commands and sound-signalling coordination are additional framework responsibilities; their presence in the same block does not make them HAL abstractions.

`PLCFN` is the PLC-level service function block. It handles first scan, broadcast-command intake, packed snapshots such as `STA_PERM` / `ALM1_PERM`, time pulses/flashers, time counters, task diagnostics, copying compact PLC state to `PLC_HMI`, and resetting aggregated status/counters for the next cycle. The current documented interface has no separate command-acknowledgement bit; packed state bit 15 is reserved and explicitly cleared in the example. Moving and clearing an incoming command is not proof that every consumer executed it. A shared millisecond clock may be maintained by a separate service task.

`PLC_CFG` is internal PLC runtime/configuration state. `PLC_HMI` is the compact external HMI/communication contract.

External clients requiring command outcome confirmation must observe the expected target-state reaction rather than treating incoming CMD clearing as execution acknowledgement. Broadcast outcome checks must cover the required targets. If no reaction occurs within an appropriate timeout, retry only when allowed by command semantics and execution conditions, with bounded retries. Prefer explicit desired-state commands for retries; toggles can undo a first execution and are not safely retried without duplicate recognition. State observation and retries do not provide exactly-once execution; that requires a separate request/result protocol.

Explain clearing first by its operational purpose: after copying incoming CMD into CMDHMI, clearing the input prevents the same stored command from being accepted again on every scan. With no new write, the next service call copies zero into CMDHMI, so equipment handlers do not re-execute the previous command on subsequent passes. This lifecycle is distinct from confirming the resulting target state.

The PLC aggregation service is distributed: `EQ_TO_PLCSTAT` contributes one equipment object's active alarm groups, forcing/manual/blocking state and new-group edges to the accumulators; `PLCFN` publishes the completed result and clears the accumulators for another pass. The current helper reads `MACHCORE` and previous AL1/AL2/AL3 values and writes the global `SYS.PLCCFG`. It is called once per equipment pass after current states are calculated, with previous groups captured before recalculation. Do not imply that PLCFN itself traverses the equipment or calls the helper for each object. In the documentation repository, its purpose, interface and example code are documented in `runtime/eq_to_plcstat_uk.md`, and its integration tests in `tests/eq_to_plcstat_uk.md`; `runtime/plcfn_uk.md` contains a brief explanation of the relationship and links to that component document.

A project can use one PLC-level object per physical PLC runtime. Task-level decomposition is a separate design decision and should not be invented unless the project uses it.
