# PFw2 shared software entities

[English](common_program_entities_EN.md) | [Українська](common_program_entities_UA.md)

> **Deferred.** The functional model will be reviewed separately. This list does not prescribe a complete functional decomposition.

**Status: working list from 23 November 2026.**

## Purpose

The list highlights concepts from which descriptions of software elements, a general functional model, and the future ontology of PFw can be built. It generalizes the implementation in question, separating common assignments and contracts from specific types of equipment and platform tools.

The commonality of the concept does not necessarily mean the presence of the same FB or structure in each implementation. The presence of a mechanism in one application also does not make it mandatory for all applications. Below we distinguish the basic entities, extensions and implementation details. The final mandatory composition of the core still needs to be agreed.

## Basic entities

For LVL2 are common [principles of construction and interaction](../cm/lvl2_en.md), not the equipment type directory. PFw2 does not set the list of LVL2 objects; it is defined by a specific application, implementation library, or industry standard. The drive example explains the principles and does not introduce a mandatory type to the kernel.

Table 1. Basic program entities and their purpose

| The essence | Purpose | Respondents in the considered implementation |
| --- | --- | --- |
| Task context | First scan, time, pulses, diagnostics and commands | `TASK_CFG`, `TASKFN`, `TASK_HMI`, `PLS` |
| Area | Commands, alarms, states and counters | `AREA_CFG`, `AREA_HMI` |
| PLC coordinator | Commands and completed snapshots | `PLCFN`, `PLC_HMI` |
| A technological variable is a signal object | Value, quality and modes of signal processing | `DIVAR`, `DQVAR`, `AIVAR`, `AQVAR`, `WIVAR`, `WQVAR`, `DWIVAR`; common `VAR_STA` |
| Process variable handler | Reading or passing a value, filtering, scaling, forcing and quality processing according to the type | `DIFN`, `DQFN`, `AIFN`, `AQFN`, `WIFN`, `WQFN`, `DWIFN` |
| Common core of the basic control object | Common states, commands, alarm and operating state of the equipment algorithm | `MACHCORE`, `EQ_STA`, `EQ_CMD`, `EQ_ALM` |
| State machine handler equipment | A common mechanism for transitions and accounting for time spent in a state | `MachEngFN` |
| Equipment status aggregator | Collection of summaries and equipment events in the context of PLC | `EQ_TO_PLCSTAT` |
| Adaptation of I/O and system services | Provision of agreed signals and PFw services across the HAL boundary | Bindings `IO`, Diagnostics `IOSTA`, Corresponding Parts `INPUTS*`, `OUTPUTS*` and Timing |

Even in a single-task application, `TASKFN` owns the task context `TASK_CFG` and local interface `TASK_HMI`. External clients, including peer PLCs, use one `PLC_HMI` per physical controller. They do not normally access local task structures.

Call the public, parameterless project POU `PLCFN();` once at the start of the scan, then call `TASKFN`. The coordinator publishes the last completed task snapshot and delivers incoming commands. The task handler accepts those commands, updates time and diagnostics, saves the previous pass's area totals in `*_PERM` and `TASK_HMI`, and clears the working accumulators. Input processing, equipment and output processing follow. A contribution from scan `k` reaches `TASK_HMI` in `k+1` and `PLC_HMI` in `k+2`. Client polling adds its own delay.

The earlier parameterized Machine Expert block `PLCFN` combines both roles in one `PLC_CFG` with a flat `PLC_HMI`. Its code illustrates the previous implementation.

### Multitasking considerations

**Status.** Multitasking is an untested design limited to cyclic and periodic tasks.

Each task acts as a virtual PLC sharing physical resources. Give it its own `TASK_CFG`, `TASK_HMI` and `TASKFN`. `TASK_CFG.ID : UINT` is unique within the physical PLC. Zero identifies the default task and grants no coordination privileges. Other IDs range from 1 to 65535. Context service code may differ across tasks. Explicitly pass the owning task's context to every handler and helper using it, for example via `VAR_IN_OUT`. Avoid hard-coded references to `SYS.PLCCFG`. Each equipment instance, including CM LVL1, runs in exactly one task.

Each task has its own `STA.SCN1`, `PLS` and execution diagnostics. Shared values such as `NOW`, `TQ`, `TQM`, `TQMS` and `STA.SMLALL` may be copied into task contexts. Refresh `TQMS` at least once per invocation. Starting a task must not reset the common time base or retrigger another task's first scan.

Run `PLCFN` only once per scan of the slowest task with a guaranteed recurrence interval that meets HMI refresh and command latency requirements. Call it before that task's `TASKFN`. Generate or write the coordinator for the configured tasks and areas, using direct access to their named HMI structures. Local task interfaces normally remain internal. Task scheduling alone cannot guarantee delivery of short events. Handling stopped tasks or checking snapshot freshness is project-specific.

HAL covers the edge of providing platform abstractions, not all of the TASKFN or LVL1 code. See [platform abstraction model](platform_abstraction_EN.md).

## Data and interaction

Table 2. Data and interaction mechanisms

| The essence | Purpose | Respondents |
| --- | --- | --- |
| Identity of the software object | Mapping of the object between the program, parameter exchange and external systems | Symbolic name and `ID : UDINT`, derived as `HASH(ObjectName)` by naming convention; collisions are checked, renaming changes ID |
| Internal representation of the object | Algorithm data: state, settings, statistics, and working memory, which should be distinguished by purpose | `TASK_CFG`, `*_CFG`, variable structures |
| External representation of the object | Data and commands available to consumers through a consistent interface | `PLC_HMI`, `*_HMI`, `VARHMI` |
| Parametric query and response | Addressed reading and writing of parameters with query and integrity control | `EQ_BUF`, its handlers, `F_EQBUF_HASH` |
| Equipment interface to subordinate signals | Transmitting commands to signals, obtaining their states and forming equipment diagnostics | `EQCMD_TO_VAR`, `VAR_TO_EQSTAIO` |
| Service viewing of signals | Selection of signals for monitoring and debugging | `VARHMI`, `DYNVARREC`, `DYNVARREQUEST`, arrays `VPLCx.HMI` |

Informational descriptions remain part of the descriptions of the corresponding software elements. The table does not introduce a separate mandatory frame information model. Buffer size, bit packing, hashing algorithm, and data placement are the implementation details of the contracts. More details: [object data and exchange](object_data_and_exchange_EN.md).

## Shared extensions depending on the application

Table 3. Extension depending on the application

| Entity or mechanism | Respondents | Limits of generalization |
| --- | --- | --- |
| A procedural element and its state machine | `PROC_CFG`, `PROC_HMI`, `STAPRC`, `CMDPRC`, `PROC_MACH` | For applications with procedural control; specific fields of an inherited implementation are not automatically kernel rules |
| Step and sequence transition | `STEP*`, `T_STEP*`, `PROC_TRANS_A`, `SEQ_TRANS_A` | General mechanism; specific sequences are design |
| Ownership of the resource and its availability | `OWNER_ID`, `PATH_CAN_ALLOCATE`, `PATH_ALLOCATE`, `PATH_ALLOC_CTRL` | A candidate for a joint mechanism; the current implementation is related to `PATH/ROUTE` |
| Object simulator | `*Sml` functions, `EQ_SML` call organization | Recommended mirror interface to the main handler; [construction rules](../cm/lvl2_simulation_en.md); the universal simulation contract is not yet complete |
| Save settings | Object parameters and platform savers | Common need; the presence of `RETAIN/PERSISTENT` does not indicate a portable PFw service |

For example, the existing assignment of `CLSID` in the procedure handler is a feature of the legacy implementation. It is not a reason to enter the universal CLSID for PFw2.

## Types, Instances, and Containers

For descriptions and the future ontology, it is necessary to distinguish between:

- **framework concept or function** — for example, processing a discrete input signal;
- **program type** — for example, `DIVAR` or the type of the corresponding handler;
- **instance** — a specific variable with its data and project purpose;
- **instance container** — for example, `VARS` or `EQCFG`;
- **interface and mechanism of interaction** — a way of using data, commands and results.

`VARS` is a scope of instance variables, not a signal type, and not all of the signal handling functionality. `EQCFG` is the equipment data area. The name `CFG` by itself does not mean that all fields are configuration to save.

The Equipment role model includes CM LVL2 and CM LVL1 — signals with a technological role. Reserved variables can have program instances without a technological role. Stacked and nested CM remain CM LVL2; aggregation does not form EM or new LVL. More details: [equipment hierarchy](equipment_hierarchy_EN.md).

## Which is not automatically included in the common core

- Specific types of drives, valves and process machines: `VLVD`, `driveFB`, `vlvdpFB` and other examples mean specific varieties of control implementation.
- Specific phases, sequences, routes and project instances of equipment.
- Field device profiles, including CiA402 and ATV specific representations.
- Hardware module types, including `TM3*`, I/O addresses, and platform diagnostic formats.
- Modbus servers, system API, programming environment library checks, names PLC1/PLC2.

`PATH/ROUTE` are not yet declared mandatory joint entities. It is necessary to separate from them the general concepts of resource, ownership, availability and coordination.

## Use of the list in further descriptions

For each entity, you should indicate the purpose, responsibility, data, interfaces, owners, and relationships, and then show an example of a software implementation. Don't equate a framework function, FB, a data structure, and a role object just because of the close names.

A common functional model will connect these entities through explicitly named relationships: implements, uses, provides data, accepts a command, aggregates, or stores. Its detailing and display in OWL still need to be worked out; this list does not establish ready-made classes and axioms OWL.

Related materials: [models and software elements](models_working_EN.md), [TASKFN and PLCFN](../runtime/plcfn_en.md), [equipment aggregation](../runtime/eq_to_plcstat_en.md), [LVL1](../cm/lvl1_en.md).

## Procedural elements

[procedural control](../proc/README_EN.md) explains the role of elements, and [description of equipment procedures](../proc/procedure_en.md) — data, life cycle, steps, commands, modes and time. [Features of implementation](../proc/implementation_en.md) separate existing behavior from historical declarations and inconsistent extensions.
