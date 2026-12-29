[PFw2](../../README.md) · [Step 4](../../lifecycle/04_project_data_en.md)

# Demonstration plant masterdata

[English](README_EN.md) | [Українська](README.md)

> **Deferred.** The final master data format is pending. This example illustrates data preparation.

The initial dataset represents tanks T1/T2, dosing vessels D1/D2, their mechanisms and the shared selector valve. It applies the [masterdata contract](../../masterdata/README_EN.md) to the [working equipment decomposition](../../lifecycle/02_equipment_model_en.md).

The shared working document is [“Приклад майстерданих” in Google Sheets](https://docs.google.com/spreadsheets/d/1fZHMFGRi8OCMXQcwpQgeUOq84O2mZyQGyKAb2d3qy8s/edit). `data.json` records the initial data and formulas for reproduction. Later changes to the shared document require a coordinated snapshot update; independent versions should not be maintained as two current sources of truth.

**Status: working example for checking structure and formulas.** Entries for types, signals and hardware bindings do not establish a completed PLC project, implemented types or verified runtime behavior.

## Rule sufficiency review

The rules are sufficient to populate the six agreed worksheets. A complete deployment description still needs clarification. Table 1 distinguishes agreed rules from decisions specific to this example.

Table 1. Review of the rules before preparing the dataset.

| Subject | Status and decision for the example |
| --- | --- |
| Mandatory fields of six tables | Described in `masterdata/`; applied without restoring excluded fields |
| Derived values | Formulas obtain types, descriptions and hardware context from their respective registries; invalid references must remain visible |
| Variables and channels | Static bindings and unique tags; shared inputs are allowed and counted once |
| Channel budget | Capacity comes from the type; unknown capacity differs from zero; a negative balance indicates an error |
| Hierarchy and shared use | Universal columns have not been agreed; working relationships are on the auxiliary project worksheet `зв’язки` |
| Equipment designations | In this example, `EQID` preserves the technological designation from the decomposition and equals `EQNAME`; it is not a numeric program ID |
| Type interfaces | Working signal interfaces come from the plant description and old educational signal list; these are not ready-made library types |
| Tank measurements | LT1/TT1 are linked to T1/T2 as project interface data; this does not define direct procedural access to LVL1 or a completed Unit handler |
| Hardware inventory | Based on the old educational setup: two 16 DI + 16 DQ modules and two 4 AI + 2 AQ modules; this is a configuration prototype requiring verification for the target project |
| Channel names | Project convention: `DI0`…`DI15`, `DQ0`…`DQ15`, `AI0`…`AI3`, `AQ0`…`AQ1` for the corresponding types; not universal PFw numbering |
| Device PLC types | `DEVPLCTYPE` is blank until the corresponding types are described and implemented; names are not presented as existing implementations |
| Channel diagnostics | Optional `CHSTA` is omitted; the implementation's diagnostic interface must be defined before deployment |
| Type and instance documentation | Optional `DOC` columns are available; exact links are filled after the corresponding descriptions are prepared |
| Procedural worksheets | `phtype`, `ph`, `phio` are deferred; earlier proposed fields are not approved and these worksheets are not created now |

## Sources and differences

The hierarchy and eight working types come from [step 2](../../lifecycle/02_equipment_model_en.md). The old educational example provides the hardware inventory and initial bindings. Signal coverage was checked against the [new plant description](../../lifecycle/example_en.md) and the [simulator interface (Ukrainian)](../simulation/README.md).

The old XLSX did not contain the two open-position feedback tags for the T1/T2 drain valves, although these signals exist in the new description and simulator. They were added; former spare DI2 and DI3 on the first discrete module are proposed for the prototype. This is an explicit project decision, not verified physical wiring.

The working MIXDRV type includes RUN, CSTRT and CSPD from the old educational list. The current simulator supports mixer operation but has no separate analog speed-setpoint channel. Consequently, its current interface does not cover the two CSPD outputs. Temperature uses the new example's 0–100 °C range instead of the old 0–150 °C range, as recorded in `SCALE`. The raw range 0–10000 is chosen for the educational adapter based on the simulator interface and must be checked separately for physical modules.

Unused-channel records from the old list were not transferred to `tag`. Available capacity is represented by module capacities and the balances in `devs`. The dataset contains 20 DI, 11 DQ, 4 AI and 4 AQ: 39 variables, without artificial reserve records or duplicate tags added merely to demonstrate counting.

## Formulas and checks

This example calculates `TAGNAME` as `EQNAME_ITEMNAME`. Changing the inputs changes the name; automatic naming of every tag is not a universal requirement. Derived fields have notes and a different text color to distinguish them from manual input.

`COUNTUNIQUEIFS` counts unique `CHNAME` values for a fixed station, module and class. Yellow highlighting indicates a shared binding. Conflicting `CHTYPE`, duplicate tag names and invalid type-interface references are errors. For repeated output bindings, verify that only one owner controls the output.

In this spreadsheet's balance formulas, the `COUNTUNIQUEIFS` ranges are passed through `INDIRECT`; this variant was verified after creating native Google Sheets tables. Blank capacity is checked before subtraction, and lookup errors are not replaced by zero balances. Adding types, equipment or modules also requires updating the initial edition's corresponding dropdown lists.

The auxiliary `перевірки` worksheet contains record checks and a separate synthetic shared-channel example. Its test rows are not part of `tag` and do not occupy plant channels. Spreadsheet checks are not PLC runtime tests. Formulas cover rows 2–200; expanding beyond that range requires coordinated range updates. New records must inherit the appropriate column formulas and validation rules.
