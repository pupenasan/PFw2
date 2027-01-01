[PFw2](../README.md) > [Shared software entities](../general/common_program_entities_EN.md)

# Basic control objects — CM LVL2

[English](lvl2_en.md) | [Українська](lvl2_uk.md)

The document describes the common principles of constructing LVL2 objects: their data, interfaces, command and signal processing, states, alarms, parameters, simulation, and external representation. It is a general description of the level; specific types of equipment are considered as applications of these principles.

A composite CM LVL2 follows the [status aggregation and group command rules](../general/equipment_hierarchy_EN.md#aggregated-equipment-status). For example, when one valve of measuring vessel D1 is in manual mode, the vessel's aggregate `MAN` flag is 1. D1 itself may remain in automatic mode.

When several CM LVL2 objects use the same [CM LVL1 variable](lvl1_en.md), only its single owner handles it at the equipment level. Other consumers may only read exposed fields and, when needed, send permitted commands through the agreed interface.

[Purpose](#purpose) · [Scope](#scope-of-responsibility) · [Data and interfaces](#object-data-and-interfaces) · [Common components](#descriptions-of-common-software-elements) · [Checks](#checks)

## Purpose

CM LVL2 represents a complete basic control object: combines signals, implements equipment behavior, and provides consistent commands, states, and diagnostics to other objects. The consumer controls the mechanism through its interface, without reassembling its behavior from individual inputs and outputs.

**PFw2 does not establish a fixed list of LVL2 object types.** The composition of types and their subject behavior is determined by a specific application, implementation library, or industry standard. The common part of the frame is the principles of construction and interaction of such objects. drive, valves, and other types in the examples do not constitute a mandatory PFw2 directory.

The materials of the frame include [initial set of examples DRV, VLVD and VLVA](lvl2_examples_en.md), based on the types of the first version. These are educational examples of the application of common rules; their composition and state of preparation are listed separately. Separate descriptions: [DRV](drv_en.md), [VLVD](vlvd_en.md), [VLVA](vlva_en.md).

CM LVL2 may be composite and contain other CM LVL2 and CM LVL1 signals. The presence of an internal state machine does not mean its own procedural control ISA-88. Aggregation does not convert CM to EM or form a new LVL. See [equipment hierarchy](../general/equipment_hierarchy_EN.md).

## Scope of responsibility

LVL2 is the owner of the technological behavior of equipment: it accepts commands, checks the possibility of execution, forms control signals, evaluates the result and reports the status. Technological alarms and blocking are formed in the context of this equipment.

LVL1 processes signals and their quality. The LVL2 uses their agreed interface and does not use the private timers or working memory of the LVL1 for its own algorithm. Physical addresses, drivers, and platform diagnostics remain outside the scope of the respective interface.

Program handlers of objects are executed by independent calls, without nesting according to the equipment hierarchy. Their interaction is expected **in the context of the same task**. This does not mean simultaneous execution: the order of calls and the moment of data availability must be taken into account. The interaction of different tasks requires a separate contract for the coordination and delivery of commands.

### Functional parts of the object

To describe LVL2, it is appropriate to highlight the following parts of responsibility:

Table 1. Functional parts of the object

| part | Why is it needed? |
| --- | --- |
| Signal processing and interface adaptation | Use the value, quality, activity and dummy characteristics of subordinate signals according to the type of equipment |
| Commands and modes | Accept the request, check its source and conditions, create an action |
| Control and state evaluation | Form outputs and evaluate the result through feedback and other conditions |
| alarm and blocking | Detect an abnormal situation, save the cause and execute the agreed response |
| Parameterization | Grant access to settings and apply them under acceptable conditions |
| Statistics and aggregation | Accumulate the indicators of the object and transfer its contribution to the totals |
| External presentation | Publish the values, states, and diagnostics that the consumer needs |

These parts are not necessarily issued as separate FB. The main handler can use common support functions, and the simulator can be a separate software element. This allocation explains responsibility, rather than establishing new levels of equipment or nested calls to its handlers.

```mermaid
flowchart LR
    HIGH["Other objects and algorithms"] -->|"commands and setpoints"| EQ["CM LVL2 handler"]
    EQ -->|"state and result"| HIGH
    SIG["CM LVL1"] -->|"value and quality"| EQ
    EQ -->|"output commands and service requests"| SIG
    DATA["Per-instance data"] --- EQ
    HMI["HMI and other external clients"] <-->|"compact state and commands"| EQ
    BUF["Parameter interface"] <-->|"on-demand read and write"| EQ
    EQ -->|"contribution to totals"| AGGR["Overall aggregation"]
```

Figure 1. Functional parts of the object

Diagram diagram shows the directions of interaction. It does not specify the nesting of calls or the placement of objects in different tasks.

## Object data and interfaces

Table 2. Object data and interfaces

| part | Purpose | Example presentation |
| --- | --- | --- |
| Identity | Mapping the object in the program and the exchange | `ID` |
| Common core | States, commands, alarm groups and working memory of the machine | `EQCFG.C` type `MACHCORE` |
| Type-specific data | Parameters, statistics and working data of a specific type of equipment | `*_CFG` Fields outside the kernel |
| Signal interface | Named input and output roles | LVL1-variables passed to the handler |
| External interface | Compact states, commands, and required values | `*_HMI` |
| Parametric interface | Reading and changing the agreed set of parameters | Processing requests `EQ_BUF` |

The specific names and form of FC/FB are the implementation method. `CFG` can contain configuration, current state, statistics and working memory at the same time. Not all of this data is passed through the parameter buffer or stored as settings. See [data and sharing](../general/object_data_and_exchange_EN.md).

An instance's identity is different from its type. `ID` links the data of specific equipment in the program and exchange; the format of states and parameters represents the type and its interface. `ID` is not a parameter scheme code. The symbolic name and numeric identifier must remain consistent with external references. The old universal `CLSID` is not returned as a common frame requirement.

If a single FB instance serves multiple objects in sequence, their memory must be isolated between cycles in passed structures or other storage of each object. Local variables of such FB are only suitable for calculations of the current call if they are properly initialized. A separate FB per object is another way of allocating memory, not another technology contract.

### Common core and type-specific data

The common core concentrates equally understandable concepts for different equipment. In the program representation of `MACHCORE`, they are presented in the following parts:

Table 3. Common core and type-specific data

| Core component | Contents |
| --- | --- |
| `STA` | Mode, readiness, blocking, operational and aggregated service states |
| `CMD` | Requests for equipment and subordinate signals to be consumed according to command rules |
| `ALM` | Alarm groups and specified signs of their causes |
| `STEP1`, `TRANS` | State memory and transition conditions if a matrix mechanism is used |
| `T_PREV`, `T_STEP1` | The temporary memory of the algorithm and the duration of the current state |

The table explains the purpose of the parts, rather than requiring the structures to be the same size or have all type-specific bits in each implementation. An object should not use unnecessary states just because they are declared in a shared type.

The current kernel does not contain the old `MACHCORE.PRM` field and the LVL1 legacy bit parameter dependency. The parameters of a specific equipment remain in its own type data. Previous exports may still contain the removed field; this requires a separate migration of the implementation, rather than automatically returning it to the framework description.

Drive, valve or other equipment parameters, its statistics and additional memory are placed in its own data of this type. For example, nominal current is a parameter, actual current is a current value, number of starts is a statistic. They do not become part of the common core only because of the need for one type of equipment.

Time accounting must correspond to the selected algorithm. In `MachEngFN`, field `T_PREV` contains the time of the previous call, and `T_STEP1` accumulates the time in the state; this is different from the option with saving the state entry time. You cannot mix these two methods or interpret the accumulated state duration as an interval between calls. The rules of the time base are given in [TASKFN description](../runtime/plcfn_en.md).

## Descriptions of common software elements

Table 4. Descriptions of common software elements

| Element | Separate description |
| --- | --- |
| Shared core and its components | [MACHCORE, EQ_STA, EQ_CMD, EQ_ALM](machcore_en.md) |
| State machine handler | [MachEngFN](machengfn_en.md) |
| Sending commands to signals | [EQCMD_TO_VAR](eqcmd_to_var_en.md) |
| Representation and aggregation of signal states | [VAR_TO_EQSTAIO](var_to_eqstaio_en.md) |
| Equipment alarm acknowledgment | [EQALM_ACK](eqalm_ack_en.md) |
| Contribution to the overall results | [EQ_TO_PLCSTAT](../runtime/eq_to_plcstat_en.md) |
| Parametric buffer and its processing | [EQ_BUF](../general/bufer_EN.md) |
| Exchange checksum | [F_EQBUF_HASH](f_eqbuf_hash_en.md) |

These are common mechanisms of construction and interaction of objects. Type-specific auxiliary functions and handlers of drives, valves or other types of equipment are not automatically included in this list.

## Signals and configuration

For each signal, the role, direction, type, binding, quality usage rules, and behavior when absent or disabled are defined. The missing signal can be represented by a typed dummy variable. `DUMMY` characterizes the stub, and the use of the real signal is determined by the configuration of its owner. These are different states.

A type handler can have a full interface of possible signals, and a concrete object can use a part of them. For a missing signal, a dummy signal of the same type is connected. The composition of the interface is not copied from another mechanism by name similarity: the presence of a second start, confirmation or measurement must be part of the defined type.

A real idle signal continues basic processing and diagnostics on [LVL1](lvl1_en.md). LVL2 decides whether it is needed by its technological logic, alarm and statistics; the engagement configuration is stored in data LVL2. Not all signals should have a shutdown parameter: a constructively mandatory input requires an explicit decision about the permissible scheme of operation in its absence.

For a real signal, `STA.ENBL = FALSE` excludes dependent alarms and blocking while preserving independent causes. OR the disabled states of real signals into `C.STA.DSBL`. Dummy signals do not contribute. `DSBL` is a status flag. [TASKFN](../runtime/plcfn_en.md) publishes the area aggregate from `TASK_CFG.AREA[AREAID].ACC.DSBL`.

An idle output must not receive hidden process control. Its safe value and the possibility of explicit service forcing must be agreed with the LVL1 processing and the I/O adapter. Redundant signals can remain available for debugging without creating an artificial technological object.

No signal does not automatically mean a successful confirmation. For example, permission to run without `RUN` must be a property of the specified type and configuration. An unreliable value should not be imperceptibly perceived as reliable; its technological corollary stands for LVL2.

## Commands, modes and control outputs

Sources, allowed modes, conditions of acceptance, priorities and duration of action are defined for each command. The command and confirmation of its execution are different entities. A one-cycle command must be consumed before it is cleared; if it is to be delivered to another task, an agreed delivery mechanism is required.

Each control output has one owner. The technological algorithm addresses the equipment command interface. Service forcing is handled through the agreed mechanism LVL1 and is clearly displayed in the diagnostics.

For a start drive, the held start output is set by a command and reset by a stop command, blocking, loss of readiness, or other specified condition. The "working" state itself should not form a self-catch output. Local control and possible workarounds require a separate explicit rule for the type.

Control mode and work task source are different characteristics. For example, `MAN/AUTO` by itself does not indicate where the speed task is coming from. For the control type, the task sources, the control transfer conditions between them, and the forcing behavior of the corresponding output signal must be described separately.

### Acknowledgment and single-scan commands

Equipment alarm acknowledgment must reach all subordinate signals whose fault memory it must reset. A typical interaction looks like this:

```text
Targeted or broadcast acknowledgment command
    → LVL2 acknowledgment handler
    → ACK flag in the command interface
    → delivery of CMDACK to the required LVL1 signals
    → acknowledgment processing during the LVL1 call
```

Figure 2. Acknowledgment and single-scan commands

In software counterparts, these are `EQALM_ACK`, `EQCFG.C.CMD.ACK` and `EQCMD_TO_VAR`. The `ACK` command is cleared after it has been sent to all recipients. Clearing before the last signal may leave part of the faults unacknowledged. The signal has the right to save or reset the fault indication if its cause continues to operate.

acknowledgment is not a startup command and should not by itself toggle the `MAN/AUTO`. For driven and non-driven LVL2, a general acknowledgment command is also provided; its numerical coding belongs to a specific command interface. Type-specific fixed alarms not covered by the common handler are reset according to the specified rule in the same acknowledgment branch.

## Status, alarm and blocking

Separate description [state machines equipment](../general/FSM_EN.md) explains functional elements, states and transitions, actions, timing, initialization, and interaction with modes and alarms. It contains an example diagram and transition matrix.

Operational state, control mode, readiness, blocking and forcing describe different aspects of an object. They should not be replaced by a single status number or readiness should be displayed only from the absence of an alarm.

The state machine evaluates transition conditions and the result of commands. The specific set of states, the number of steps, and the way transitions are presented depend on the type. The matrix `TRANS` and `MachEngFN` is an example of a common mechanism, not the requirement of the same automaton for all LVL2.

For alarm, condition, delay, latch, control effect, and reset conditions are defined. Locking alarms should not automatically disappear just because the initial condition disappears. the acknowledgment must not hide a fault that continues to operate.

In the considered implementation, `AL1`, `AL2`, `AL3` represent, respectively, groups of technological critical alarms, warnings and service faults. When reassembling the `AL3`, the assembly is first cleaned, then the relevant signal contributions are added. The decision on blocking should take into account the current processing result, and not a random previous aggregate. The consequences of idle and dummy signals require explicit selection.

In the joint description, these groups differ in content:

Table 5. Status, alarm and blocking

| Group | What unites |
| --- | --- |
| `AL1` | Critical technological equipment alarm |
| `AL2` | Technological warnings |
| `AL3` | Service malfunctions of signals and channels that are taken into account by equipment |

A process condition such as "valve did not open within the specified time" should not be transferred to `AL3`. `ALBAD` indicates the quality of the signal, `ALBADL` can store the short-term cause, and LVL2 indicates its technological consequence. During aggregation, the actual selection of the enabled signals is checked; the mere presence of the helper function does not guarantee this selection.

The operational state machine evaluates the observed state and the result of the command. Intermediate transitions and timers of such an automaton do not transform CM into a procedural object. The joint driver should not independently indicate the technological content of transitions or write control outputs. The conditions and priorities of transitions are prepared by the type handler. Specifically, `MachEngFN` returns the previous status number; the current state is read from the kernel after the call. Another state machine handler may have a different outcome contract.

## Dependencies inside the loop

There is no single mandatory text order of sections for all types. Important dependencies between actions:

1. Capture previous group states needed to detect new events.
2. Receive signals and their quality, apply usage configuration.
3. Recognize modes and commands to their dependent logic; pass commands to subordinates for cleaning.
4. Form relevant diagnostic aggregates and blocking conditions before the final output decision.
5. Agreed to update the controls, state machine and stats according to the type contract.
6. Publish the external state and contribution to the general aggregation; clear consumed single-scan commands.

acknowledgment can be passed to LVL1 in the current cycle, and processed by its next call. The moment of displaying the result should be explained through the actual order of the calls, without promising an instant reset of all levels.

If forcing changes an analog value, it should be applied to the calculation of technology alarms that use that value. Otherwise, HMI may show a new value, and the alarm of this cycle will already be calculated according to the previous one. After collecting relevant blocking reasons, the final output decision should take them into account within the agreed reaction delay.

## External presentation and diagnostics

The external interface should allow the consumer to understand the state of the equipment, submit a valid command and determine the reason for the impossibility of the action. `*_HMI` can also be used by IoT gateways and other external clients. It conveys the desired content and is not a copy of the entire internal structure.

The values ​​of the alarm group, blocking fact, and not ready are displayed separately. For example, the blocking bit should show the actual `BLCK` and not be replaced by the current `AL1`: the object may remain blocked after the initial condition disappears.

A separate presentation of the related I/O allows you to go from a general equipment fault to a specific signal. In `EQCMD_TO_VAR` and `VAR_TO_EQSTAIO`, the order of the signal numbers must match: the number in the command must address exactly the signal whose state is shown on HMI. Changing a type interface requires both directions to be negotiated.

In the compact version of the `IOSTA`, four groups of bits are transmitted for every eight signals: value, forcing, memorized fault and dummy sign. This is a way of packaging a specific interface; the participation of the actual signal is also explained by the equipment parameters. A stub notation must not hide an unused real variable.

A separate `PRESTART` status should be shown for a drive with a pre-launch warning. In the adopted compact representation, it occupies `EQHMI.STA.6`; operating states use `STA.0..5`. The exact list of fields and bits is published in the description of the specific interface of the type.

## Statistics and general results

Equipment's own statistics may include operating time, number of starts or other specified indicators. Each of them requires units, an accumulation condition, a time source, reset and retention rules. The presence of a field in `CFG` does not automatically mean that it is stored non-volatile.

Separately, the object transfers its contribution to the totals through [EQ_TO_PLCSTAT](../runtime/eq_to_plcstat_en.md). To detect new alarm groups, previous `AL1/AL2/AL3`s are kept until they are updated, and the contribution is formed according to the agreed current state. The rules of the aggregation cycle itself are explained in [description of statistics PLC](../runtime/plc_statistics_en.md).

`CNTALM/CNTWRN/CNTBAD` counters count equipment with the corresponding group active, not individual alarm bits. If CM is composite, you cannot simply add the total of the parent and all its components without specifying the accounting unit. The composite object and each of its subordinates must enter data according to a rule that prevents double counting.

Count a shared alarm only at the source. Other affected units may expose the aggregate for logic and HMI. For a real LVL1 signal, only its owner accounts for `ALBADL`. Each object contributes in one area.

## Example of a motor starter

A start request, readiness and operating mode determine the start output. Running feedback confirms the response. A missing confirmation after the configured delay can raise an alarm. Stop requests and blocking are evaluated according to the equipment contract.

The [DRV example](drv_en.md) gives the actual signals, timers and transitions. Its [implementation notes](drv_en.md#features-and-deviations-of-implementation) explain AL3 collection, the local LRUN branch and mode changes. These details are specific to the example.

## Parameters, Exchange and Simulation

The parameters configure the behavior, for example, the use of an optional signal, the confirmation waiting time or the technological alarm threshold. For each parameter, the units, the permissible range, the initial value and the moment of application should be specified: immediately, during a stop or after another specified action.

Constant exchange conveys an operational representation of an object. The parametric buffer is used on demand; its reading and writing must have a symmetric mapping to the parameters. The presence of an ID, current value, timer or statistics on the `CFG` does not automatically include them in the set of recorded settings.

Non-volatile persistence is a separate responsibility: you need to specify what is persisted, when a change is considered accepted, and what happens after a restart. The need to save statistics also has its own rule. A detailed data and buffer exchange contract is provided in [thematic description](../general/object_data_and_exchange_EN.md).

A parametric interface means a set of available settings and their correspondence to object fields. Addressee, request, and integrity checks are not a substitute for checking valid values ​​and conditions of application of parameters.

Use a separate simulator with an interface mirroring the equipment handler where practical. Matching arguments allow one connection list to serve both calls. The controller computes commands and the simulator models the corresponding process and feedback in the equipment where the process occurs. Simulation-only calls can be removed from production builds. See [CM LVL2 simulation](../cm/lvl2_simulation_en.md).

## Documenting a CM LVL2 type

A separate description of the type should explain its use and then indicate the data and algorithm. To do this, you need to provide:

- purpose and permissible configurations of equipment;
- software interfaces and signal roles, including mandatory, optional, and dummy cases;
- internal data, parameters, statistics and owners of working memory;
- commands, modes, priorities and conditions for setting outputs;
- operational states, transitions, timing and initial behavior;
- alarm, blocking and full route acknowledgment;
- external representation and correspondence of numbers I/O;
- parameter exchange and agreed saving of settings;
- simulation with a mirror interface and its limits;
- an implementation example and a link to a separate inspection plan.

The general rules of this document do not need to be copied into each type. In the description of the type, a reference should be made and its features should be disclosed. An example assembly may contain drives, valves, scales, or containers, but its composition is not necessarily a PFw directory.

## Checks

Criteria and procedures are stored separately: [checks LVL2](../tests/lvl2_en.md). The principles and example are described here; having a plan does not mean actually running the tests.
