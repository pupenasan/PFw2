# A solution to implement PFw2 on Control Expert

[English](implementation_en.md) | [Українська](implementation_uk.md)

> **Example scope.** The parameterized `PLCFN` and global `SYS.PLCCFG` belong to the earlier implementation. Its tests do not validate [separate task and coordinator services](../../runtime/plcfn_en.md) with AREA.

## Purpose and status

This document records the result of item 2 [plan](plan_en.md): how to submit PFw2 contracts using Control Expert. The initial target is Control Expert 16.4, M580 BME P58 3040 / 04.60, one main context MAST and a local simulator. Compatibility with other CPU and versions will be checked separately.

**Status from 2026-11-25: solution for first implementation.** The base project is compiled and running in the simulator; the components below are not yet implemented. Compilation and runtime checks of each solution should be performed at the appropriate stage of the plan. This document does not change the PFw2 joint contracts.

## Data and software components

Table 1. Presentation of components in the platform library.

| PFw2 component | Accepted submission |
| --- | --- |
| `PLC_CFG`, `PLC_HMI`, their nested structures | DDT |
| `VAR_STA`, `VARHMI`, seven types LVL1 | DDT |
| `EQ_STA`, `EQ_CMD`, `EQ_ALM`, `MACHCORE`, `EQ_BUF` | DDT |
| CFG and HMI of the specific type LVL2 | Individual DDT |
| `PLCFN` | DFB with ST-section; own instance of service MAST |
| Handlers LVL1, `MachEngFN`, common handlers LVL2 | DFB with ST-sections and explicit parameters |
| Auxiliary calculations, which in another implementation are formatted as FUNCTION | DFB with output parameter `RESULT` if the result is required by the consumer |
| I/O main program and bindings | ST-task sections; the composition of the copies depends on the project |

Standard functions and blocks of Control Expert are used without unnecessary shells. For the first library, we do not introduce dependencies on the development of our own EFB. DFB with `RESULT` is called by a separate statement; it is not substituted into an expression as a function. For example, the previous step `MachEngFN` returns through the output `RESULT`, and the current one remains in `CORE.STEP1`.

We save the names of contract types and handlers if they are valid and do not conflict with the Control Expert directory. Local instances of service handlers have separate names, such as `PFW_PLCFN`, rather than changing the type name.

## Owners of data and memory

Object-specific data is passed through `IN_OUT`: CFG, HMI, core, associated signals, and buffer as needed. An engine's state, time, previous values, parameters, and statistics are stored in this engine's data. CFG doesn't just mean configuration.

Sequential processing of several objects by one instance of DFB is allowed. In this case, its internal variables are just the work calculations of the current call; all such values ​​and required outputs are assigned to read on each path. A timer or trigger inside a shared DFB cannot silently become the memory of multiple objects.

`PLCFN` has one dedicated instance in MAST, so its service memory belongs to that context. This does not mean that the library is ready for several equipment tasks. Shared handlers receive the PLC context via an explicit parameter; binding to global variables is concentrated in the integration program.

Project containers of signals, equipment, HMI and I/O are created according to the needs of the application. Installation-specific instance lists are not included in the library. Device has separate named interface types; static signal bindings do not create the former LVL0 or dynamic mapping.

## Types, ST and external representation

We preserve the semantics of `BOOL`, `UINT`, `UDINT`, `INT`, `DINT`, `WORD`, `DWORD`, `REAL` and array boundaries from contracts. In particular, `DWIVAR.V` is `DINT`, not `DWORD`; numeric ID — `UDINT`. Conversions between bit and numeric types are done explicitly. For normal logic, we use BOOL; the need for EBOOL on a specific hardware boundary is checked separately.

We draw up ST in the Control Expert syntax, in particular with the completion of `END_IF;`, `END_CASE;`, `END_FOR;`. Machine Expert syntax rules are not automatically transferred. For packed words, we use masks and shifts or proven platform operations; structure BOOL is not superimposed on WORD/DWORD due to assumptions about their size in memory.

Initial HMI/test access is symbolic via OPC UA with Data dictionary enabled. HMI is a separate compact data, not a copy of CFG. `%MW` fixed addresses and word order for another exchange protocol are processed separately. The addresses of the old Unity Pro example are not inherited.

ID instances are transferred by the integration program according to the agreed naming/hashing convention. ID collision checking and buffer checksum are different mechanisms. Numerical transformations REAL and 32 checksum bit arithmetic is checked at the parameter exchange stage; a successful compilation does not prove compatibility with the client.

## Time and system services

For the first adapter, we choose a separate FAST task with a period of 5 ms and a single owner of the internal counter `PFW_CLOCK_MS : UDINT`. This is an implementation-specific decision, not a PFw2 requirement. In FAST, the counter is incremented by the period of the task with an explicitly processed transition through the maximum of UDINT. In MAST, `PLCFN` reads it once and forms `PLC_CFG.TQMS` for the current pass. Technological handlers use this picture.

The first call to MAST does not reset the other task's counter. Owners of initialization and recovery after STOP/RUN, cold and warm start are checked during development of PLCFN. We calculate the difference in timestamps modularly without the implicit assumption of arithmetic overflow behavior.

Such a counter measures the nominally worked periods of FAST. Missed calls and congestion can give an error about the actual time. In step 3, you need to measure it against an independent benchmark, check the available task period and the behavior of the simulator and CPU. We do not declare accuracy until this check. If the criteria are not met, the time adapter is changed while keeping the contract TQMS.

The calendar time is received by the platform adapter, the originator is `RRTC_DT`; it converts the result into a NOW contract representation. We check the time zone, UTC/local representation, and correction behavior RTC separately. Calendar time is not the source of equipment movement intervals. Features of M580 are explained in [Schneider material on RTC](https://www.se.com/mk/en/faqs/FA230499/).

The initial source of MAST diagnostics is `%SW30` and `%SW31`, with explicit conversion to context fields. This is the last completed cycle and the maximum with the system life cycle; do not refer to them as measurements of the current pass that has not yet been completed. The semantics is described in [Schneider FAQ](https://www.se.com/se/sv/faqs/FA245507/). The mark SCN1 is formed by PLCFN for its consumers for the entire aisle; exact mapping with startup and restart is the subject of the 3 stage tests.

## The order of execution in MAST

1. `PLCFN`: time snapshot, system services, accepting common commands, publishing previous completed aggregation and clearing drives for new pass.
2. Initial initialization of objects when SCN1 is active.
3. Snapshot of inputs and quality from Device interfaces; processing incoming LVL1.
4. Software commands and hardware tasks.
5. LVL2 processing: acknowledgment and commands to signals, current diagnostics, states, technological solutions and commands to outputs; the contribution of each object to the aggregation after calculating its current groups.
6. Processing of output LVL1 and transmission of commands to the output Device-interface.

The PLC totals at the start of the pass represent the previous completed pass. the acknowledgment given by LVL2 to the already processed input LVL1 is consumed by it on the next pass; this needs to be checked and reflected in the tests. The HMI command is not cleared before it is delivered to all its recipients. A separate parameter exchange is included in the cycle according to the contract of a specific handler.

Sectioning does not change these dependencies. If an interface requires consumption in the same pass, the corresponding order or mechanism must be explicitly changed; assumption of simultaneity is not allowed.

## Library format and import

The primary platform artifacts are individual native XML exports of DDT (`.xdd`), DFB (`.xdb`), and sections ST (`.xst`). Built in DFB ST is its source code; we do not support a second independently edited copy of the algorithm. Form XML is taken from native export and checked by import through MCP.

A composite `lib.xst` will be formed from the component sources for initial deployment. Creating an aggregate file is not a substitute for verifying its import. Order of dependencies: nested DDT → object structures → auxiliary DFB → PLCFN/LVL1/common core LVL2 → three example mechanisms → project instances and sections.

The consolidated library does not include hardware configuration, passwords, license settings, and working installation data. STU is a working project/example, not a single library source file. We do not change the settings of the test project through a full archival round trip: on the stand, this already caused the loss of protected settings in the derivative copy. Data dictionary saved by the author in native STU.

## Checks during implementation

At the 3 stage, check the import of nested DDT and the first DFB, time adapter, initialization and diagnostics. At stages 4–5 — the external memory of objects, two objects with a common handler, the result through the output of DFB and the order of signals. At stage 6 — conversion, buffer integrity and limited test write through OPC UA. At stage 8 — import into a clean project and reproducibility of the kit.

Detailed procedures are stored in [Control Expert tests](tests/README_EN.md). This list represents the direction of checks, not a protocol of successful component tests.
