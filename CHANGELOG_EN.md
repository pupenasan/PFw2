# What has changed in PFw2 compared to PACFramework v1

[English](CHANGELOG_EN.md) | [Українська](CHANGELOG_UA.md)

Review status: 24 November 2026.

This document explains the main changes to the framework's structure and usage. It is intended for engineers and developers familiar with the first version of the PACFramework and for readers who want to understand the direction of PFw2 development.

This is a comparison of two versions, not a log of individual commits and not a step-by-step migration guide. The description of the current state relies on the proven implementation of PFw2 in the export from 12 November 2026. Features of a specific implementation and possible future extensions are marked separately: they should not be considered mandatory features of every PFw2 project.

## 1. The main idea has been preserved

PFw2 continues the object-oriented approach of the PACFramework: the program controls equipment through agreed states, modes, and commands. The actuator or valve remains a complete object with its own logic, diagnostics and simulation, not just a set of inputs and outputs.

Also preserved:

- separation of signal processing, equipment control and technological algorithms;
- typical reusable software components;
- general service object PLC;
- compact presentation of data for SCADA/HMI;
- exchange of configuration data through buffers;
- generation of part of the project from masterdata.

The main change in PFw2 is the redistribution of responsibility between tiers. The lower part of the frame is simplified, and equipment LVL2 becomes the main place of concentration of technological content.

## 2. The structure of the lower levels has become simpler

In PACFramework v1, there was a separate layer of channel objects between the physical I/O and the technology variable:

```text
Physical I/O
    ↓
LVL0: channels CHDI, CHDO, CHAI, CHAO and others
    ↓
LVL1: technological variables
    ↓
LVL2: equipment
```

Figure 1. 2. The structure of the lower levels has become simpler

There is no separate object LVL0 in PFw2:

```text
Physical I/O and its diagnostics
    ↓
LVL1: signal processing
    ↓
LVL2: equipment
```

Figure 2. 2. The structure of the lower levels has become simpler

In the old version, the channel object had its own state, supported forcing and binding of a technological variable. The PLC card and mechanisms for working with channels were built on this.

In the current PFw2, the variable function derives its value directly from the I/O scope and a separate `CHBAD` bad-quality flag. For example, the `AIFN` handles an analog value, while the `DIFN` handles a discrete value. Bindings are formed by a generator.

Practical consequence: fewer intermediate objects and service connections. At the same time, the old mechanisms of the PLC card, channel acquisition and dynamic channel reassignment are not automatically ported. Diagnostics of physical I/O remains required, but is no longer issued as the former LVL0.

## 3. The variable processes the signal, the equipment determines its technological content

In v1, a technology variable could perform a fairly wide set of functions. For example, the analog variable combined scaling, filtering, forcing, simulation and processing of technological alarm thresholds.

In PFw2, the responsibility of the LVL1 is narrowed down to signal processing: value, filtering, scaling, quality, and service modes. Technological alarms are formed at the equipment level and above.

For example, LVL1 reports that the sensor value is invalid. equipment decides whether this sensor is needed in the current configuration, whether it is allowed to continue working and which alarm or blocking to generate.

`ALBAD` and `ALBADL` service marks remain in state LVL1. Therefore, simplifying the LVL1 does not mean giving up signal quality control.

## 4. equipment has a common core and its own typed data

In v1, common state, alarm and parameter structures and drive and valve classes were used for typical actuators.

In the tested implementation of PFw2 there are separate types of equipment: drive, conveyors, hoppers, scales and others. Each type has a corresponding FB and structures `*_CFG` and `*_HMI`. The common part of states, commands, alarms and operation of the automaton is presented in `MACHCORE`; transitions are handled by the common function `MachEngFN`.

In the v1 library implementations, the typical drive and valve handlers were shipped with generic mechanisms. **PFw2 separates the framework and the library of specific types LVL2: the ready-made list of such types is not included in the mandatory structure of the framework.** PFw2 sets common principles of construction and interaction of objects. Specific types are developed for the application or reused from an optional library after testing for appropriateness of the task.

The types from the tested implementation and the described patterns are examples of the application of these principles, not the PFw2 library out-of-the-box. The common rules are explained in [general description CM LVL2](cm/lvl2_en.md).

The name `CFG` does not mean that the entire structure is a configuration to save: it can also contain the current state, statistics and working memory of the algorithm. These categories need to be distinguished when sharing and transferring settings.

## 5. Object identification has changed

PACFramework v1 used `CLSID` to denote a class and `ID` to identify an object in the corresponding set.

In the tested structures, equipment PFw2 `CLSID` is absent; it is not used as a universal class identifier. Residual historical procedure declarations in the template do not change this rule. The type is defined by typed structures, processing function and description in masterdata. Numeric `ID` has type `UDINT` and is generated by the generator as a hash of the object's symbolic name.

Practical consequence: the ID no longer needs to be manually assigned using the old numbering scheme. However, renaming an object changes its hashed ID, so it should be consistent with HMI, saved settings, and other external references. The hash itself does not replace verification of the uniqueness of identifiers.

## 6. HMI and parameter exchange contracts have been clarified

A common explanation of terms and principles is given in the document ["Object data, configuration and external exchange"](general/object_data_and_exchange_EN.md).

### Compact real-time data

Separation of internal data and HMI representation already existed in v1. PFw2 develops this approach: the internal structure of equipment and its external contract have different compositions.

For example, `drive_CFG` contains a common core, parameters and statistics. `drive_HMI` transfers compact fields `ID`, `STA`, `IOSTA1`, `CMD` and `CULTUREID`. The internal structure of equipment is not completely copied to the outside.

### Exchange parameters on request

In v1, the main described way of working with the buffer involved selecting an object and maintaining its connection to the buffer. Through it, it was possible to read the settings, change them and write them back. The first version report also described an alternative exchange of individual requests with a local copy of the data at the client.

In the current PFw2, the `EQ_BUF` buffer has explicit addressing and request control fields:

Table 1. Exchange parameters on request

| field | Purpose |
| --- | --- |
| `ID` | Equipment identifier |
| `CMD` | Exchange command |
| `REQID`, `RESPID` | Request and response identifiers |
| `PRM`, `R_PRM` | Transmission of bit and numeric parameters |
| `HASH` | Checking the integrity of the transmitted set |

During recording, the addressee, the difference between the request and response identifiers, and whether the hash matches the data are checked. This makes the write operation more explicitly defined.

The presence of these fields in itself does not prove full support for simultaneous recording from several clients. The negotiation of access to the shared buffer requires a separate check.

## 7. Service access to variables has changed

Instead of the former system of individual channel objects and variable representations, the current implementation uses a unified `VARHMI`. Variables are mapped to `VPLCx.HMI` arrays, and a dynamic buffer allows you to select a small group of signals to observe and debug.

An important feature of the actual code: through this service interface, you can also pass forcing commands to the LVL1 function. Therefore, the statement "forcing is available exclusively via equipment LVL2" does not describe the current implementation completely.

During the design of the HMI, it is necessary to distinguish between operator control of the equipment and service debugging of its signals.

## 8. Masterdata and generation develop the first version approach

Generation from project masterdata and PFwTools were already in PACFramework v1. Their appearance is not a distinctive feature of PFw2.

In the tested implementation of the new version, this approach forms a working chain:

```text
Masterdata
    ↓
Generator
    ↓
Data structures, I/O bindings and equipment calls
    ↓
Import into the PLC programming environment
```

Figure 3. Preparing project data and generating components.

Masterdata link equipment, its type, signals and physical devices. The generator forms the corresponding structures, hashed ID and program calls; a typed dummy variable can be substituted for the missing signal.

The specific generator, table format, and import format are means of implementation. They do not limit PFw2 to a single programming environment or controller family.

## 9. Dividing services between the task and the PLC

Even in a single-task application, `TASKFN` owns the task context `TASK_CFG` and local interface `TASK_HMI`. External clients, including peer PLCs, use one `PLC_HMI` per physical controller. They do not normally access local task structures.

Call the public, parameterless project POU `PLCFN();` once at the start of the scan, then call `TASKFN`. The coordinator publishes the last completed task snapshot and delivers incoming commands. The task handler accepts those commands, updates time and diagnostics, saves the previous pass's area totals in `*_PERM` and `TASK_HMI`, and clears the working accumulators. Input processing, equipment and output processing follow. A contribution from scan `k` reaches `TASK_HMI` in `k+1` and `PLC_HMI` in `k+2`. Client polling adds its own delay.

The earlier parameterized Machine Expert block `PLCFN` combines both roles in one `PLC_CFG` with a flat `PLC_HMI`. Its code illustrates the previous implementation.

In the earlier implementation, `PLC_CFG` contains internal data and `PLC_HMI` contains compact external state. `PLCFN` captures the accumulated results, passes them to HMI and clears the corresponding storage for the next cycle. equipment refills them as the program runs.

The semantics of the counters is important: `CNTALM`, `CNTWRN` and `CNTBAD` count equipment with the corresponding group `AL1`, `AL2` or `AL3` active. They are not the number of individual active alarm bits.

The current code combines execution context services with controller-wide aggregation. It should not be considered a ready-made multitasking model without adaptation.

## 10. Upper levels and features of implementation

procedural control, equipment modules, and the resource acquisition mechanism were part of the v1 concept.

In the proven implementation of PFw2, these ideas are developed through objects `PATH` and `ROUTE`, path acquisition functions, technological phases `PHFN` and sequences `SEQ`. A phase can work with generalized ready and busy states of a route, rather than repeating its entire internal structure.

This is a confirmed part of a specific implementation. The presence of `PATH` and `ROUTE` does not mean that every PFw2 project must use this particular routing model.

## 11. Agreed architecture

### One task

Use separate task and controller interfaces even with one task. Collect alarms and statistics in each operator area. `AREA[0]` is the default. Each object belongs to one area. This design has not yet been tested.

### Multitasking considerations

**Status.** Multitasking is an untested design limited to cyclic and periodic tasks.

Each task acts as a virtual PLC sharing physical resources. Give it its own `TASK_CFG`, `TASK_HMI` and `TASKFN`. `TASK_CFG.ID : UINT` is unique within the physical PLC. Zero identifies the default task and grants no coordination privileges. Other IDs range from 1 to 65535. Context service code may differ across tasks. Explicitly pass the owning task's context to every handler and helper using it, for example via `VAR_IN_OUT`. Avoid hard-coded references to `SYS.PLCCFG`. Each equipment instance, including CM LVL1, runs in exactly one task.

Each task has its own `STA.SCN1`, `PLS` and execution diagnostics. Shared values such as `NOW`, `TQ`, `TQM`, `TQMS` and `STA.SMLALL` may be copied into task contexts. Refresh `TQMS` at least once per invocation. Starting a task must not reset the common time base or retrigger another task's first scan.

Run `PLCFN` only once per scan of the slowest task with a guaranteed recurrence interval that meets HMI refresh and command latency requirements. Call it before that task's `TASKFN`. Generate or write the coordinator for the configured tasks and areas, using direct access to their named HMI structures. Local task interfaces normally remain internal. Task scheduling alone cannot guarantee delivery of short events. Handling stopped tasks or checking snapshot freshness is project-specific.

## 12. Things to consider when migrating from v1

Transferring the project requires reviewing the relationships between the levels, not just renaming the structures:

1. Replace dependencies on LVL0 objects with appropriate mapping of I/O and signal quality.
2. Check technological alarms LVL1 and transfer their responsibility to the appropriate equipment.
3. Reconcile equipment types, symbolic names and new identification with masterdata and HMI.
4. Adapt the parameter exchange to the actual buffer contract.
5. Check operator and service commands, simulation, blocking and aggregation of PLC.
6. Separately check technological sequences and work with upper level resources.

The list shows the main inspection areas; it does not replace an installation-specific migration and testing plan.

## Related materials

- [README](README.md) — structure of the repository and basic materials.
- [PFw2 manual](guide/README_EN.md) — a more detailed description of the framework rules.
- [Technical description of differences](PFw2_changes_from_PACFramework_EN.md) — rules for code development and generation; regulatory wording should be distinguished from the implementation state described here.
- [PLCFN](runtime/plcfn_en.md) — the behavior of the PLC object and possible extensions.
