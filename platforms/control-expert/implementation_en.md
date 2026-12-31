# A solution to implement PFw2 on Control Expert

[English](implementation_en.md) | [Українська](implementation_uk.md)

> **Example scope.** The parameterized `PLCFN` and global `SYS.PLCCFG` belong to the earlier implementation. Its tests do not validate [separate task and coordinator services](../../runtime/plcfn_en.md) with AREA.

## Purpose and status

The [implementation plan](plan_en.md) targets Control Expert 16.4, M580 BME P58 3040 / 04.60, one MAST application task and the local simulator.

The following design is the target. [Earlier artifacts](artifacts_en.md) use a different interface. The new design has not yet been built or run on the bench.

## Data and software components

Table 1. Presentation of components in the platform library.

| PFw2 component | Control Expert representation |
| --- | --- |
| `TASK_CFG`, `TASK_HMI`, `PLC_HMI`, `AREA_CFG`, `AREA_HMI` | DDT |
| `VAR_STA`, `VARHMI`, seven types LVL1 | DDT |
| `EQ_STA`, `EQ_CMD`, `EQ_ALM`, `MACHCORE`, `EQ_BUF` | DDT |
| CFG and HMI of the specific type LVL2 | Individual DDT |
| `PLCFN` | Global parameterless coordinator. A dedicated MAST ST section is proposed for the first import. |
| `TASKFN` | One DFB instance per task with explicit local structures |
| Handlers LVL1, `MachEngFN`, common handlers LVL2 | DFB with ST-sections and explicit parameters |
| Auxiliary calculations, which in another implementation are formatted as FUNCTION | DFB with output parameter `RESULT` if the result is required by the consumer |
| I/O main program and bindings | ST-task sections; the composition of the copies depends on the project |

Standard functions and blocks of Control Expert are used without unnecessary shells. For the first library, we do not introduce dependencies on the development of our own EFB. DFB with `RESULT` is called by a separate statement; it is not substituted into an expression as a function. For example, the previous step `MachEngFN` returns through the output `RESULT`, and the current one remains in `CORE.STEP1`.

Retain contract names where Control Expert permits them. The `TASKFN` DFB instance can be named `PFW_TASKFN`. The coordinator section needs no DFB instance.

## Owners of data and memory

Object-specific data is passed through `IN_OUT`: CFG, HMI, core, associated signals, and buffer as needed. An engine's state, time, previous values, parameters, and statistics are stored in this engine's data. CFG doesn't just mean configuration.

Sequential processing of several objects by one instance of DFB is allowed. In this case, its internal variables are just the work calculations of the current call; all such values ​​and required outputs are assigned to read on each path. A timer or trigger inside a shared DFB cannot silently become the memory of multiple objects.

Start with `TASK_CFG.ID = 0`. Use `AREA_CFG` in `TASK_CFG.AREA[0]` and equally bounded arrays of `AREA_HMI` in separate `TASK_HMI` and `PLC_HMI` instances. External clients exchange data with `PLC_HMI`. Area 0 is the default area. Keep alarm counts per area without duplicating them at task level.

Project containers of signals, equipment, HMI and I/O are created according to the needs of the application. Installation-specific instance lists are not included in the library. Device has separate named interface types; static signal bindings do not create the former LVL0 or dynamic mapping.

## Types, ST and external representation

We preserve the semantics of `BOOL`, `UINT`, `UDINT`, `INT`, `DINT`, `WORD`, `DWORD`, `REAL` and array boundaries from contracts. In particular, `DWIVAR.V` is `DINT`, not `DWORD`; numeric ID — `UDINT`. Conversions between bit and numeric types are done explicitly. For normal logic, we use BOOL; the need for EBOOL on a specific hardware boundary is checked separately.

We draw up ST in the Control Expert syntax, in particular with the completion of `END_IF;`, `END_CASE;`, `END_FOR;`. Machine Expert syntax rules are not automatically transferred. For packed words, we use masks and shifts or proven platform operations; structure BOOL is not superimposed on WORD/DWORD due to assumptions about their size in memory.

Initial HMI/test access is symbolic via OPC UA with Data dictionary enabled. HMI is a separate compact data, not a copy of CFG. `%MW` fixed addresses and word order for another exchange protocol are processed separately. The addresses of the old Unity Pro example are not inherited.

ID instances are transferred by the integration program according to the agreed naming/hashing convention. ID collision checking and buffer checksum are different mechanisms. Numerical transformations REAL and 32 checksum bit arithmetic is checked at the parameter exchange stage; a successful compilation does not prove compatibility with the client.

## Time and system services

The platform portion of `TASKFN` updates `TASK_CFG.TQMS` in milliseconds on every MAST call. One candidate from the old example is the UDINT `PFW_CLOCK_MS` with one FAST writer, nominal 5 ms increments and explicit rollover. The 5 ms period applies only to this option.

The first call to MAST does not reset the other task's counter. Owners of initialization and recovery after STOP/RUN, cold and warm start are checked during development of TASKFN. We calculate the difference in timestamps modularly without the implicit assumption of arithmetic overflow behavior.

Such a counter measures the nominally worked periods of FAST. Missed calls and congestion can give an error about the actual time. In step 3, you need to measure it against an independent benchmark, check the available task period and the behavior of the simulator and CPU. We do not declare accuracy until this check. If the criteria are not met, the time adapter is changed while keeping the contract TQMS.

The calendar time is received by the platform adapter, the originator is `RRTC_DT`; it converts the result into a NOW contract representation. We check the time zone, UTC/local representation, and correction behavior RTC separately. Calendar time is not the source of equipment movement intervals. Features of M580 are explained in [Schneider material on RTC](https://www.se.com/mk/en/faqs/FA230499/).

The initial source of MAST diagnostics is `%SW30` and `%SW31`, with explicit conversion to context fields. This is the last completed cycle and the maximum with the system life cycle; do not refer to them as measurements of the current pass that has not yet been completed. The semantics is described in [Schneider FAQ](https://www.se.com/se/sv/faqs/FA245507/). The mark SCN1 is formed by TASKFN for its consumers for the entire aisle; exact mapping with startup and restart is the subject of the 3 stage tests.

## The order of execution in MAST

1. `PLCFN` transfers completed status and counts from `TASK_HMI` to `PLC_HMI` and commands in reverse. Copy fields by direction to preserve pending commands.
2. `TASKFN` accepts commands, updates timing and diagnostics, publishes the preceding scan into `TASK_HMI` and clears local accumulators.
3. Initialize objects on SCN1.
4. Snapshot of inputs and quality from Device interfaces; processing incoming LVL1.
5. Prepare program commands and equipment setpoints.
6. LVL2 processing: acknowledgment and commands to signals, current diagnostics, states, technological solutions and commands to outputs; the contribution of each object to the aggregation after calculating its current groups.
7. Processing of output LVL1 and transmission of commands to the output Device-interface.

Equipment contributions made in scan k reach `TASK_HMI` in k+1 and `PLC_HMI` in k+2. A command present at coordinator entry reaches `TASKFN` in that scan. An acknowledgment from LVL2 to an already processed LVL1 input reaches that input on the following scan.

Sectioning does not change these dependencies. If an interface requires consumption in the same pass, the corresponding order or mechanism must be explicitly changed; assumption of simultaneity is not allowed.
### Multitasking considerations

**Untested.** Each task has its own `TASK_CFG`, `TASK_HMI` and `TASKFN` instance. Run the coordinator once per scan in the slow cyclic or periodic task before its `TASKFN`. Aggregate snapshots per area. See the [contract](../../runtime/plcfn_en.md).

## Library format and import

The primary platform artifacts are individual native XML exports of DDT (`.xdd`), DFB (`.xdb`), and sections ST (`.xst`). Built in DFB ST is its source code; we do not support a second independently edited copy of the algorithm. Form XML is taken from native export and checked by import through MCP.

Build the planned `lib.xst` from verified components. Import nested DDTs, object structures, helper DFBs, `TASKFN`, LVL1, the LVL2 core and mechanism types in dependency order. Then create project instances and sections including the `PLCFN` coordinator. Test the combined import separately.

The consolidated library does not include hardware configuration, passwords, license settings, and working installation data. STU is a working project/example, not a single library source file. We do not change the settings of the test project through a full archival round trip: on the stand, this already caused the loss of protected settings in the derivative copy. Data dictionary saved by the author in native STU.

## Checks during implementation

See the [plan](plan_en.md) and [CE01–CE05](tests/acceptance_en.md) for the sequence and acceptance criteria.

Detailed procedures are stored in [Control Expert tests](tests/README_EN.md). This list represents the direction of checks, not a protocol of successful component tests.
