# Machine Expert library: sources, text and whole import

[English](library_en.md) | [Українська](library_uk.md)

## Purpose and status

Initial version `0.1.0` is extracted from the current PFw2 implementation, preserving declarations, fields, comments and algorithms. It contains **23 DUTs, 23 POUs and the `SYS` GVL**: common services, LVL1 signals, LVL2 core, interaction, aggregation and parameter-buffer checking, without source-plant equipment or hardware configuration.

**Status: code and whole PLCopen XML produced and statically checked. IDE import, compilation and execution of the extracted set remain unverified.** This is not the demonstration-plant project or a claim of complete compliance with subsequently agreed contracts.

## Reading and import artifacts

- [All structures, declarations and algorithms in one ST file](src/library.st).
- [Individual DUT, POU and global-data index](src/README_EN.md), with readable `.st` and native `.xml` for each object.
- [Whole-library import](import/pfw2-machine-expert.xml).
- [Machine-readable inventory](library.json): version, objects and external system dependencies.

Each POU reading view contains its full declaration, body and FUNCTION, FUNCTION_BLOCK or PROGRAM terminator. Ukrainian comments are preserved in UTF-8. ST views support reading/comparison; they do not replace native import metadata.

Editable sources are component XML under `src/dut/`, `src/pou/` and `src/gvl/`. Generate `.st` views, source indexes and whole import from them. Do not maintain independent manual edits in derived files.

## Contents and boundaries

POUs include seven LVL1 handlers; `PLCFN` and `TQMS`; `SCALEIN`, `SCALEOUT`, `A_FLTR`, `ANALOG_ALARM`, `ANVAR_FORCE_FROM_HMI`, `VARSTA_TO_HMI`; `MachEngFN`, `EQCMD_TO_VAR`, `VAR_TO_EQSTAIO`, `EQALM_ACK`, `EQ_TO_PLCSTAT`; `F_EQBUF_HASH`, `F_HASH_ADD_DWORD` and required `SetBitDWord`. See the [index](src/README_EN.md) for all DUTs.

`SYS` retains all six original declarations: `PLCCFG`, `PLCFN`, `VAR_STA_ZERO`, `EQ_STA_ZERO`, `EQ_CMD_ZERO`, `SMLON`. This preserves shared context without removing old data or renaming the interface. Declaration does not establish that every component reads a field. Active direct global references in this set use `SYS.PLCCFG`.

Exclude `VARHMI_TO_PRM` and `VARPRM_TO_HMI`: source-export bodies are unfinished placeholders, not implemented parameter services. Preserve `VAR_PRM` and `VAR_BUF` as declaration dependencies. No structure fields were removed. Concrete LVL2 types, procedural/route extensions, hardware Device types and project GVLs are outside this version.

## External dependencies

The target runtime must provide `BLINK`, `RTC`, `RTS_IEC_RESULT`, `SYSTIMEDATE`, `CmpIecTask.Task_Info2` and calls `SysTimeRtcGet`, `SysTimeRtcConvertUtcToDate`, `IecTaskGetCurrent`, `IecTaskGetInfo3`. Standard IEC conversions and bit operations remain as supplied. Library versions require IDE verification; source PLCopen XML is not a complete library installation bundle.

`TOGGLE` in an `EQCMD_TO_VAR` comment names a command, not an external function call; it is not a library dependency.

## Build and file checks

Python 3.10 or later is required; no additional Python packages. From the repository root:

```powershell
python platforms/machine-expert/tools/build_library.py
python platforms/machine-expert/tools/build_library.py --check
python -m unittest discover -s platforms/machine-expert/tests -p test_library.py -v
```

Building does not access the source project, IDE or PLC. `--check` makes no changes and verifies that import and text views match component sources. Initial extraction uses `tools/extract_library.py --source` with an author-provided export; overwriting an existing package is blocked. `--verify-only` compares objects with supplied source without changing them.

## Import sequence

1. Create a separate Machine Expert test project or open a prepared copy of the simulator project. Check IDE, compiler, runtime and external libraries.
2. Import the [whole PLCopen XML](import/pfw2-machine-expert.xml) into the appropriate application. It contains no devices or physical I/O bindings.
3. Check 23 DUTs, 23 POUs and `SYS`. If names or `SYS` already exist, compare contents; automatic renaming breaks direct references. Do not replace existing application data blindly.
4. Perform a full build and record diagnostics. Record rejected POU forms or XML extensions explicitly; static validation does not establish support by a particular IDE version.
5. For a minimal service check, call `SYS.PLCFN` at the start of the main task with `SYS.PLCCFG` and an application `PLC_HMI` instance. This example is not plant-control logic.

```st
PROGRAM PFW_ServiceExample
VAR
    ServiceHMI : PLC_HMI;
END_VAR

SYS.PLCFN(PLC := SYS.PLCCFG, PLCHMI := ServiceHMI);
END_PROGRAM
```

Extracted `TQMS` increments `SYS.PLCCFG.TQMS` by 5 per call. Reproducing that mechanism requires a separate 5 ms cyclic task calling `TQMS`; do not place it arbitrarily in the main cycle. Accuracy and wraparound behavior still require verification. The package does not create tasks automatically.

## Inherited limitations and results

No behavioral corrections were made during extraction. PLCFN saturates `TQ` instead of wrapping; calendar offset is an internal variable; `TQMS` accumulates nominal auxiliary-task periods; globals bind the set to one shared context. Component documentation may specify later contracts; this version has not already been adapted to them.

The [static verification record](tests/extraction_validation_en.md) records 47 matched source objects and 10 local tests. Further IDE/runtime checks/results belong under [tests](tests/README_EN.md). The complete example still requires a simulator project, completed masterdata and automated-route tooling.
