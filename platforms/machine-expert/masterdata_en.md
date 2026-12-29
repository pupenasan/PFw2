# Preparing masterdata for Machine Expert

[English](masterdata_en.md) | [Українська](masterdata_uk.md)

> **Deferred.** The general master data contract is pending. Platform-specific choices apply to the example.

## Why adaptation is needed

The shared [masterdata example](../../examples/masterdata/README_EN.md) describes equipment, signals and relationships. Deployment maps these decisions to Machine Expert DUTs, POUs, containers and Device interfaces. Read this document **before manual or automated deployment instructions**.

**Status: preparation procedure and known open issues. No completed platform masterdata edition exists yet.** Creating this description does not change source `data.json` or the shared document. Do not call data generation-ready before platform types and bindings are available.

## What remains shared

The [example description](../../lifecycle/example_en.md) defines the purpose of T1/T2, D1/D2 and the selector valve, signal roles, units and agreed interfaces. Platform adaptation must not silently change the process task. Field/relationship rules remain in the [masterdata contract](../../masterdata/README_EN.md).

Record the source revision and changes. The shared table remains the defined data source; a local export is a snapshot. If platform data is maintained separately, identify its source, responsibility and relationship to the shared revision. This document does not introduce new mandatory columns or a universal platform-override schema.

## Preparation sequence

1. Select the initial [simulator](example_en.md) project configuration. Map its interface to process signals by role, not merely name similarity.
2. Map every project equipment type to actual CFG/HMI types, handler and signal interface. A working type name in the shared example does not establish that a corresponding POU exists in the library.
3. Map Device interfaces to implemented named DUTs. Fill `DEVPLCTYPE` only with a genuinely prepared type name; define simulator interfaces without fabricated physical modules or addresses.
4. Check static `tag` to `devs`/`devtp` bindings: signal class/direction, channel name, range, scaling, quality and one output owner. Initial hardware-prototype bindings are not verified Machine Expert addresses.
5. Check names, numeric IDs and collisions against [naming rules](../../general/naming_EN.md). Do not replace formulas with manually entered derived values; mapping to PLC symbols must be reproducible.
6. Record required declarations, initialization, calls and external interfaces within applicable contracts. Generator rules must not silently finalize open general schema fields.
7. Check record references, duplicates, pin types, missing channels, scaling and writer conflicts. Both routes use the same prepared revision.

## Open example issues

The [shared data description](../../examples/masterdata/README_EN.md) already records unimplemented Device types, an incomplete `CHSTA` diagnostic interface and two mixer `CSPD` signals not covered by the current simulator. Resolve these explicitly before claiming full example reproduction; do not silently drop signals or assign nonexistent channels.

[The Machine Expert example](example_en.md) explains model I/O bindings and ranges. Masterdata describes equipment signals; simulator arrays are not a new universal PFw2 schema.

## Preparation result

Produce coordinated platform data, corresponding type/pin inventory, checked bindings and explicit limitations. Then proceed to [deployment](deployment_en.md). Data checks and actual platform-deployment results belong in [tests](tests/README_EN.md); a successful table check does not establish program execution.
