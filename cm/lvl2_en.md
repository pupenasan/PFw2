[PFw2](../README.md) > [Shared software entities](../general/common_program_entities_EN.md)

# Basic control objects — CM LVL2

[English](lvl2_en.md) | [Українська](lvl2_uk.md)




The document describes the common principles of constructing LVL2 objects: their data, interfaces, command and signal processing, states, alarms, parameters, simulation, and external representation. It is a general description of the level; specific types of equipment are considered as applications of these principles.

## Descriptions of common software elements

Table 1. Descriptions of common software elements

| Element | Separate description |
| --- | --- |
| The common core and its components | [MACHCORE, EQ_STA, EQ_CMD, EQ_ALM](machcore_en.md) |
| The driver of the state machine | [MachEngFN](machengfn_en.md) |
| Sending commands to signals | [EQCMD_TO_VAR](eqcmd_to_var_en.md) |
| Representation and aggregation of signal states | [VAR_TO_EQSTAIO](var_to_eqstaio_en.md) |
| acknowledgment equipment | [EQALM_ACK](eqalm_ack_en.md) |
| Contribution to the overall results | [EQ_TO_PLCSTAT](../runtime/eq_to_plcstat_en.md) |
| Parametric buffer and its processing | [EQ_BUF](../general/bufer_EN.md) |
| Exchange checksum | [F_EQBUF_HASH](f_eqbuf_hash_en.md) |

These are common mechanisms of construction and interaction of objects. Type-specific auxiliary functions and handlers of drives, valves or other types of equipment are not automatically included in this list.

## Purpose

CM LVL2 represents a complete basic control object: combines signals, implements equipment behavior, and provides consistent commands, states, and diagnostics to other objects. The consumer controls the mechanism through its interface, without reassembling its behavior from individual inputs and outputs.

**PFw2 does not establish a fixed list of LVL2 object types.** The composition of types and their subject behavior is determined by a specific application, implementation library, or industry standard. The common part of the frame is the principles of construction and interaction of such objects. drive, valves, and other types in the examples do not constitute a mandatory PFw2 directory.

The materials of the frame include [initial set of examples DRV, VLVD and VLVA](lvl2_examples_en.md), based on the types of the first version. These are educational examples of the application of common rules; their composition and state of preparation are listed separately. Separate descriptions: [DRV](drv_en.md), [VLVD](vlvd_en.md), [VLVA](vlva_en.md).

CM LVL2 may be composite and contain other CM LVL2 and CM LVL1 signals. The presence of an internal state machine does not mean its own procedural control ISA-88. Aggregation does not convert CM to EM or form a new LVL. See [equipment hierarchy](../general/equipment_hierarchy_EN.md).

## Limits of liability

LVL2 is the owner of the technological behavior of equipment: it accepts commands, checks the possibility of execution, forms control signals, evaluates the result and reports the status. Technological alarms and blocking are formed in the context of this equipment.

LVL1 processes signals and their quality. The LVL2 uses their agreed interface and does not use the private timers or working memory of the LVL1 for its own algorithm. Physical addresses, drivers, and platform diagnostics remain outside the scope of the respective interface.

Program handlers of objects are executed by independent calls, without nesting according to the equipment hierarchy. Their interaction is expected **in the context of the same task**. This does not mean simultaneous execution: the order of calls and the moment of data availability must be taken into account. The interaction of different tasks requires a separate contract for the coordination and delivery of commands.

### Functional parts of the object

To describe LVL2, it is appropriate to highlight the following parts of responsibility:

Table 2. Functional parts of the object

| part | Why is it needed? |
| --- | --- |
| Signal processing and interface adaptation | Use the value, quality, activity and dummy characteristics of subordinate signals according to the type of equipment |
| Commands and modes | Accept the request, check its source and conditions, create an action |
| Management and assessment of the condition | Form outputs and evaluate the result through feedback and other conditions |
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

Table 3. Object data and interfaces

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

Table 4. Common core and type-specific data

| Part of the nucleus | Contents |
| --- | --- |
| `STA` | Mode, readiness, blocking, operational and aggregated service states |
| `CMD` | Requests for equipment and subordinate signals to be consumed according to team rules |
| `ALM` | Alarm groups and specified signs of their causes |
| `STEP1`, `TRANS` | State memory and transition conditions if a matrix mechanism is used |
| `T_PREV`, `T_STEP1` | The temporary memory of the algorithm and the duration of the current state |

Table table explains the purpose of the parts, rather than requiring the structures to be the same size or have all type-specific bits in each implementation. An object should not use unnecessary states just because they are declared in a shared type.

The current kernel does not contain the old `MACHCORE.PRM` field and the LVL1 legacy bit parameter dependency. The parameters of a specific equipment remain in its own type data. Previous exports may still contain the removed field; this requires a separate migration of the implementation, rather than automatically returning it to the framework description.

Drive, valve or other equipment parameters, its statistics and additional memory are placed in its own data of this type. For example, nominal current is a parameter, actual current is a current value, number of starts is a statistic. They do not become part of the common core only because of the need for one type of equipment.

Time accounting must correspond to the selected algorithm. In `MachEngFN`, field `T_PREV` contains the time of the previous call, and `T_STEP1` accumulates the time in the state; this is different from the option with saving the state entry time. You cannot mix these two methods or interpret the accumulated state duration as an interval between calls. The rules of the time base are given in [description PLCFN](../runtime/plcfn_en.md).

## Signals and configuration

For each signal, the role, direction, type, binding, quality usage rules, and behavior when absent or disabled are defined. The missing signal can be represented by a typed dummy variable. `DUMMY` characterizes the stub, and the use of the real signal is determined by the configuration of its owner. These are different states.

A type handler can have a full interface of possible signals, and a concrete object can use a part of them. For a missing signal, a plug of the same type is connected. The composition of the interface is not copied from another mechanism by name similarity: the presence of a second start, confirmation or measurement must be part of the defined type.

A real idle signal continues basic processing and diagnostics on [LVL1](lvl1_en.md). LVL2 decides whether it is needed by its technological logic, alarm and statistics; the engagement configuration is stored in data LVL2. Not all signals should have a shutdown parameter: a constructively mandatory input requires an explicit decision about the permissible scheme of operation in its absence.

Disabling the participation of the real variable (`STA.ENBL = FALSE`) excludes its contribution to the dependent technological alarm and blocking of this equipment. This is variable engagement control, not a separate alarm disable mechanism. After bypassing the signals, `C.STA.DSBL` shows the presence of at least one such variable; dummy signals by themselves do not set DSBL. The sign is not an alarm and is aggregated into the general `PLC.STA.DSBL` for [contract PLCFN](../runtime/plcfn_en.md).

An idle output must not receive hidden process control. Its safe value and the possibility of explicit service forcing must be agreed with the LVL1 processing and the I/O adapter. Redundant signals can remain available for debugging without creating an artificial technological object.

No signal does not automatically mean a successful confirmation. For example, permission to run without `RUN` must be a property of the specified type and configuration. An unreliable value should not be imperceptibly perceived as reliable; its technological corollary stands for LVL2.

## Commands, modes and control outputs

Sources, allowed modes, conditions of acceptance, priorities and duration of action are defined for each command. The command and confirmation of its execution are different entities. A one-cycle command must be consumed before it is cleared; if it is to be delivered to another task, an agreed delivery mechanism is required.

Each control output has one owner. The technological algorithm addresses the equipment command interface. Service forcing is handled through the agreed mechanism LVL1 and is clearly displayed in the diagnostics.

For a start drive, the held start output is set by a command and reset by a stop command, blocking, loss of readiness, or other specified condition. The "working" state itself should not form a self-catch output. Local control and possible workarounds require a separate explicit rule for the type.

Control mode and work task source are different characteristics. For example, `MAN/AUTO` by itself does not indicate where the speed task is coming from. For the control type, the task sources, the control transfer conditions between them, and the forcing behavior of the corresponding output signal must be described separately.

### acknowledgment and one-loop commands

acknowledgment equipment must reach all subordinate signals whose fault memory it must reset. A typical interaction looks like this:

```text
Targeted or broadcast acknowledgment command
    → LVL2 acknowledgment handler
    → ACK flag in the command interface
    → delivery of CMDACK to the required LVL1 signals
    → acknowledgment processing during the LVL1 call
```

Figure 2. acknowledgment and one-loop commands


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
| `AL1` | Critical technological alarm equipment |
| `AL2` | Technological warnings |
| `AL3` | Service malfunctions of signals and channels that are taken into account by equipment |

A process condition such as "valve did not open within the specified time" should not be transferred to `AL3`. `ALBAD` indicates the quality of the signal, `ALBADL` can store the short-term cause, and LVL2 indicates its technological consequence. During aggregation, the actual selection of the involved signals is checked; the mere presence of the helper function does not guarantee this selection.

The operating automaton evaluates the observed state and the result of the command. Intermediate transitions and timers of such an automaton do not transform CM into a procedural object. The joint driver should not independently indicate the technological content of transitions or write control outputs. The conditions and priorities of transitions are prepared by the type handler. Specifically, `MachEngFN` returns the previous status number; the current state is read from the kernel after the call. Another mover may have a different outcome contract.

## Dependencies inside the loop

There is no single mandatory text order of sections for all types. Important dependencies between actions:

1. Capture previous group states needed to detect new events.
2. Receive signals and their quality, apply usage configuration.
3. Recognize modes and commands to their dependent logic; pass commands to subordinates for cleaning.
4. Form relevant diagnostic aggregates and blocking conditions before the final decision on exits.
5. Agreed to update the controls, state machine and stats according to the type contract.
6. Publish the external state and contribution to the general aggregation; clear consumed single-loop commands.

acknowledgment can be passed to LVL1 in the current cycle, and processed by its next call. The moment of displaying the result should be explained through the actual order of the calls, without promising an instant reset of all levels.

If forcing changes an analog value, it should be applied to the calculation of technology alarms that use that value. Otherwise, HMI may show a new value, and the alarm of this cycle will already be calculated according to the previous one. After collecting relevant blocking reasons, the final decision on exits should take them into account within the agreed reaction delay.

## External presentation and diagnostics

The external interface should allow the consumer to understand the state of the equipment, submit a valid command and determine the reason for the impossibility of the action. `*_HMI` can also be used by IoT gateways and other external clients. It conveys the desired content and is not a copy of the entire internal structure.

The values ​​of the alarm group, blocking fact, and not ready are displayed separately. For example, the blocking bit should show the actual `BLCK` and not be replaced by the current `AL1`: the object may remain blocked after the initial condition disappears.

A separate presentation of the related I/O allows you to go from a general equipment fault to a specific signal. In `EQCMD_TO_VAR` and `VAR_TO_EQSTAIO`, the order of the signal numbers must match: the number in the command must address exactly the signal whose state is shown on HMI. Changing a type interface requires both directions to be negotiated.

In the compact version of the `IOSTA`, four groups of bits are transmitted for every eight signals: value, forcing, memorized fault and dummy sign. This is a way of packaging a specific interface; the involvement of the real signal is also explained by the equipment parameters. A stub notation must not hide an unused real variable.

A separate `PRESTART` status should be shown for a drive with a pre-launch warning. In the adopted compact representation, it occupies `EQHMI.STA.6`; operating states use `STA.0..5`. The exact list of fields and bits is published in the description of the specific interface of the type.

## Statistics and general results

Equipment's own statistics may include operating time, number of starts or other specified indicators. Each of them requires units, an accumulation condition, a time source, reset and retention rules. The presence of a field in `CFG` does not automatically mean that it is stored non-volatile.

Separately, the object transfers its contribution to the totals through [EQ_TO_PLCSTAT](../runtime/eq_to_plcstat_en.md). To detect new alarm groups, previous `AL1/AL2/AL3`s are kept until they are updated, and the contribution is formed according to the agreed current state. The rules of the aggregation cycle itself are explained in [description of statistics PLC](../runtime/plc_statistics_en.md).

`CNTALM/CNTWRN/CNTBAD` counters count equipment with the corresponding group active, not individual alarm bits. If CM is composite, you cannot simply add the total of the parent and all its components without specifying the accounting unit. The composite object and each of its subordinates must enter data according to a rule that prevents double counting.

## Example: starter motor

This is an example of the application of the principles, not a universal type of equipment PFw2. The considered `driveFB` has the following signal roles:

Table 6. Example: starter motor

| Signal | type | The role in the example |
| --- | --- | --- |
| `RDY` | `DIVAR` | Readiness of control circles |
| `QYS` | `DIVAR` | State of the local power disconnector |
| `RMT` | `DIVAR` | Management permission from the system |
| `LRUN` | `DIVAR` | Local job request |
| `RUN` | `DIVAR` | Confirmation of work |
| `CSTRT` | `DQVAR` | Held launch command |

`drive_CFG` contains the `C` kernel, parameters and statistics; `drive_HMI` is a compact external state. The `MachEngFN` handles transitions between initialization, stopped, running, starting, and stopping. `PRESTART_CTRL` implements the pre-start delay, `EQ_ALM_MOTOR` — control of the result of drive operation. Acceptance of commands depends on the mode, and the `EQ_TO_PLCSTAT` transmits the contribution to the totals.

Specific signals, timers, state numbering, or bypass conditions should not be transferred to other types. For a drive where the output is only a permission and the actual startup is local, the `RUN` assertion may have different semantics.

### Features of the tested example

In the tested export from 12 November 2026 blocking in `driveFB` is checked before reassembling `AL3`. There is also a separate installation branch `CSTRT` after local `LRUN`, and the mode value for command selection is calculated before the mode change command is processed. These features must be taken into account when analyzing delays and priorities. They do not set general PFw2 rules.

The document does not mean that the example has already been given to all the above principles. No changes were made to its code.

## Parameters, Exchange and Simulation

The parameters configure the behavior, for example, the use of an optional signal, the confirmation waiting time or the technological alarm threshold. For each parameter, the units, the permissible range, the initial value and the moment of application should be specified: immediately, during a stop or after another specified action.

Constant exchange conveys an operational representation of an object. The parametric buffer is used on demand; its reading and writing must have a symmetric mapping to the parameters. The presence of an ID, current value, timer or statistics on the `CFG` does not automatically include them in the set of recorded settings.

Non-volatile persistence is a separate responsibility: you need to specify what is persisted, when a change is considered accepted, and what happens after a restart. The need to save statistics also has its own rule. A detailed data and buffer exchange contract is provided in [thematic description](../general/object_data_and_exchange_EN.md).

A parametric interface means a set of available settings and their correspondence to object fields. Addressee, request, and integrity checks are not a substitute for checking valid values ​​and conditions of application of parameters.

The simulator must reproduce the observed behavior through agreed signals, commands, and timing. It should not simply copy the desired state of the automaton as proof of success. The presence of `*Sml` functions is an implementation pattern; a completed universal simulation contract is not established by this document.

### Simulator with a mirror interface

It is recommended to implement the simulation of equipment as a separate software element with a **mirror interface** to the main handler. Mirroring means identical parameter names, types, and directions: identifier, object data, external representation, and LVL1-signal set. The implementation form may differ: for example, the main handler is FB and the simulator is a function. The result of the function and the private working memory are not mirrored.

Both handlers receive the same instances of data and signals. This allows you to keep the connections consistent when changing the interface type. The method of preparation of project data and generation of calls is considered separately from the contract of the object. A specific set of signals is not copied from other equipment by analogy.

The main handler continues to perform control, readiness checks, alarms, and state machines. The simulator reproduces the reaction of the equipment to the control outputs through the input signals. These are two interacting elements, not interchangeable control algorithms.

For the boot drive, the main handler generates `CSTRT` and the emulator generates `RUN` according to `CSTRT` and model conditions. The model adds a start delay, a stop delay, or an acknowledgment denial as needed. The main automaton itself evaluates the received feedback. The simulator should not force `STRTD`, clear alarm or confirm commands instead of the main algorithm.

Construction rules:

- Calculate the reaction from control signals, parameters and time; do not depend on the private steps or transition matrix of the underlying automaton if an external interface is sufficient.
- Even with access to `EQCFG` and `EQHMI`, only modify the agreed model data. A mirror interface does not imply the right to change all the fields passed.
- The working memory of the simulation is stored separately for each object. Do not use the main handler's private memory or LVL1 as arbitrary emulator storage. Reading the agreed time of the output signal is allowed as an explicitly described dependency.
- Label the simulated signals via `STA.SML`. These are usually inputs and feedbacks; output designation is valid if its channel itself is simulated. It needs to be explained how the mode prevents physical I/O from overwriting the model and sending commands to real outputs.
- Define the order of calls and the moment of availability of results. The scheme "simulator → processing inputs → LVL2 → processing outputs" can use the command of the previous loop; this should be considered in the temporal behavior. forcing and simulation must have explicit priority according to contract LVL1.
- For a dynamic model, use the time actually elapsed between its calls. The cycle time of a task is valid only when calling every cycle of the same task; with a conditional or rare call, you need your own timekeeping. Integration by single-cycle pulses is allowed taking into account their discreteness and possible omission; a meander is not a single-cycle pulse.
- Define simulation entry and exit, initial values, dummy signal behavior, and model boundaries. A simplified simulator does not prove the physical validity of the model or passing tests on real equipment.

In the considered pair `driveFB` / `driveSml`, mirroring of parameters is already implemented: `ID`, `EQCFG`, `EQHMI`, `RMT`, `LRUN`, `QYS`, `CSTRT`, `RUN`, `RDY` are transmitted. The emulator sets readiness and mode and generates `RUN.V := CSTRT.V` without delay. It also sets `SML` to `CSTRT`. This is an example of a simple model; neither instantaneous response nor marking of all signals is established as a universal requirement.

## Description of the specific type LVL2

A separate description of the type should explain its use and then indicate the data and algorithm. To do this, you need to provide:

- purpose and permissible configurations of equipment;
- software interfaces and signal roles, including mandatory, optional, and dummy cases;
- internal data, parameters, statistics and owners of working memory;
- commands, modes, priorities and conditions for formation of exits;
- operational states, transitions, timing and initial behavior;
- alarm, blocking and full route acknowledgment;
- external representation and correspondence of numbers I/O;
- parameter exchange and agreed saving of settings;
- simulation with a mirror interface and its limits;
- an implementation example and a link to a separate inspection plan.

The general rules of this document do not need to be copied into each type. In the description of the type, a reference should be made and its features should be disclosed. An example assembly may contain drives, valves, scales, or containers, but its composition is not necessarily a PFw directory.

## Checks

Criteria and procedures are stored separately: [checks LVL2](../tests/lvl2_en.md). The principles and example are described here; having a plan does not mean actually running the tests.
