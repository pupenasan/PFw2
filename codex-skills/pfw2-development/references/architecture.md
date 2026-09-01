# PFw2 Architecture

PFw2 has no `LVL0` / `CMLVL0`. The model is:

```text
I/O -> LVL1 Variable -> LVL2 Equipment
```

The architectural center is the equipment object (`LVL2`), not a channel and not an individual variable.

## Sources of Truth

`masterdata` is the source of truth for I/O mapping, base object structures, equipment configuration, navigation, documentation, and IoT/HMI models. PLC code should not duplicate data that already belongs in `masterdata`.

Generated ST/XML artifacts are outputs. If generated code and `masterdata` disagree, inspect the generator and the source data first.

## Model Separation

PFw2 separates:

- `Data Model`: internal PLC runtime/configuration structures.
- `Communication Model`: transport buffers and integrity checks.
- `HMI Model`: compact, stable, platform-independent exchange contract.

HMI is not a copy of internal PLC structures. Before adding a field to an HMI structure, check whether an operator or external system actually needs it.

## Identity and Type Model

`CLSID` is not used in PFw2. Class/type identity comes from object type, structures, configuration, and bit parameters.

`ID` is generated automatically as `HASH(ObjectName)`, has type `UDINT`, is derived from the symbolic equipment name, and is not manually assigned.

In `eqtype`, `EQTNAME` is the human-readable type name and links to `eq.EQTNAME` and documentation. `EQTID` is the programmatic type identifier used to derive `EQTIDFB`, `EQTID_CFG`, `EQTID_HMI`, and local FB instances in `EQ_PLCx`.

## PLC-Level Object

`PLCFN` is the PLC-level service function block. It handles first scan, `CMDACK`, packed snapshots such as `STA_PERM` / `ALM1_PERM`, time pulses/flashers, time counters, task diagnostics, copying compact PLC state to `PLC_HMI`, and resetting aggregated status/counters for the next cycle.

`PLC_CFG` is internal PLC runtime/configuration state. `PLC_HMI` is the compact external HMI/communication contract.

A project can use one PLC-level object per physical PLC runtime. Task-level decomposition is a separate design decision and should not be invented unless the project uses it.
