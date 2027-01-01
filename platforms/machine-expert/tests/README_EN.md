# Machine Expert implementation tests

[English](README_EN.md) | [Українська](README.md)

> **Example scope.** The parameterized `PLCFN` and global `SYS.PLCCFG` belong to the earlier implementation. Its tests do not validate [separate task and coordinator services](../../../runtime/plcfn_en.md) with AREA.

## Purpose and status

This directory holds platform procedures, executable checks and actual records for the [Machine Expert package](../README_EN.md). **Source-equivalence verification and 10 offline tests have passed; IDE/runtime and both example routes remain unverified.** Source-implementation operating experience does not replace those records.

- [Extraction 0.1.0 record](extraction_validation_en.md) and [JSON results](extraction_validation.json).
- [Executable checks](test_library.py): `python -m unittest discover -s platforms/machine-expert/tests -p test_library.py -v` from repository root.

## Verification scope

Table 1. Initial platform verification plan

| Check | Criterion | Status |
| --- | --- | --- |
| Initial-project restoration | Coordinated device/runtime, libraries and tasks; autonomous model execution | Planned |
| Whole-library import | Full declared contents, specified dependencies, clean-project compilation | XML produced and statically checked; IDE import/compilation planned |
| Global context and time | Correct initialization, TQMS owner, contract timing and aggregation | Planned |
| Masterdata adaptation | Types/channels exist, roles/scaling match, no unresolved bindings | Planned |
| Manual route | Shared example reproduced from prepared data | Planned |
| Automated route | Same data produces an application with agreed behavior | Planned |
| Regeneration and upgrade | Manual additions preserved; prior revision recoverable | Planned |
| CODESYS | Separately selected target, import, compilation and behavioral verification | Unverified; outside confirmed package compatibility |

For each execution, add a concrete procedure and record source/import/data/tool revisions, IDE/runtime versions, conditions, expected/actual values and deviations. Creating files does not change Planned to PASS.

Shared criteria: [TASKFN](../../../tests/taskfn_en.md), [PLCFN](../../../tests/plcfn_en.md), [LVL1](../../../tests/lvl1_en.md), [LVL2 helpers](../../../tests/lvl2_common_en.md), [aggregation](../../../tests/eq_to_plcstat_en.md), [plant model](../../../tests/simulation/plant_en.md). Do not duplicate shared detailed scenarios here.

[Historical TS_PLCFN example](plcfn_previous_example_en.md) is retained for the earlier parameterized block; it does not validate TFN, PFN or RTI scenarios.
