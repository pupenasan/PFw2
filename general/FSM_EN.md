# Machines state equipment

[English](FSM_EN.md) | [Українська](FSM.md)




A state machine is needed to unambiguously describe the behavior of equipment over time: what the current state means, what conditions change it, what actions are performed, and how a failed command is detected. The start command does not yet confirm the operation of the drive: between the acceptance of the command and the confirmation of rotation there is a transition state and time control.

This document describes the construction of equipment PFw2 machines. Object data and interfaces are described in [CM LVL2](../cm/lvl2_en.md), working memory — in [MACHCORE](../cm/machcore_en.md), the specific driver of transitions — y [MachEngFN](../cm/machengfn_en.md). There is no single mandatory set of states for all types of equipment.

For EMs, Units and Process Cells, the recommendation is to define an equipment operational state machine only for **aggregated basic control**. It coordinates several mechanisms using the same rules as a composite CM LVL2. When the same equipment entity also performs procedural control, it can implement both functions. There is no need to introduce a separate CM LVL2 solely to host the state machine.

For example, a Unit uses two pumps for circulation. On a circulation request, the basic control state machine selects an available pump, waits for running feedback and switches pumps under the conditions specified in the design. The equipment phase requests circulation when needed and monitors its actual status. The phase may remain in the same state throughout a pump changeover. Its state machine follows the separate [procedural control rules](../proc/control_model_en.md).

## Functional elements and general condition

After [decomposition equipment](equipment_decomposition_EN.md) for each type mean interface and functional elements. A functional element has clear responsibilities and interacts with other elements through agreed data. His automaton is in one of the states defined for him at each moment of time.

One object can have several interconnected automata: operating function, separate alarm, control source selection, communication. Such a functional decomposition within a type does not itself create new objects of the hierarchy.

Table 1. Examples of equipment state components

| Composite | What reflects | An example |
| --- | --- | --- |
| Operational status | Performance of a physical function | Stopped, started, running, stopped |
| Control mode and source | Rules for accepting teams | Manual or automatic; local or remote control |
| Alarm status | The life cycle of a specific fault | There is no reason, the reason is active, the alarm is fixed |
| Communication status | Ability to receive up-to-date data | The data is current or the connection is lost |

The totality of these states forms the general state of equipment. Therefore, the status word can contain the signs "stopped", "manual mode" and "blocked" at the same time. Mutual exclusivity is established for the states of one automaton, not for all bits of `EQ_STA`. Each bit represents a separate state or an explicitly described combination of states. Not every Boolean feature needs its own automaton with memory: some features are calculated directly.

Operating automaton CM LVL2 does not mean its own procedural control ISA-88. The procedure sets the sequence of technological actions, sends commands to the equipment and waits for its states. The machine CM serves the physical function of this equipment. Procedure state lists should not be automatically transferred to CM; see [procedural control](../proc/README_EN.md).

## Definition of a particular type of machine

First, the physical function, inputs and outputs, feedback configurations, commands and modes are described. Then states and transitions are defined. The diagram shows the connections, but does not replace the explanation of conditions and actions. An automaton of a specific type must be presented as a graph with signed transition conditions. Preference should be given to straight ribs between states. One diagram is used for one automaton; first arrange the arrangement of states and edges, and long conditions are replaced by short notations from the table. Common transitions can be attached to an explicitly labeled group of states by explaining its meaning without introducing a new state. If Mermaid's autolayout confuses the edges, use SVG with fixed placement. If the conditions are listed in the table, their identifiers are used on the edges. A common selection diamond can be applied to directly compute the state; it is a graph node, not an additional state with memory. Returning to the same state does not mean a new entry.

Table 2. The composition of the description of the machine

| part | Required content |
| --- | --- |
| stand up | Code, name, technological content; what is confirmed and what is expected |
| Initial state | Behavior after first launch, reinitialization, and resume execution |
| Transitions | Initial and subsequent states, condition, priority if the conditions are true at the same time |
| actions | Actions upon entry, during stay and upon exit, if required; their performers |
| time | Countdown start, units, boundary condition, reset and timeout consequence |
| Interaction | The influence of modes, blocking, signal quality, configuration and other machines |
| Representation | Correspondence of internal state to public signs and display HMI |

It is convenient to give transitions identifiers, such as `T12`, and use them in the diagram and condition table. The status code is part of the type description; it does not imply a universal order or priority of PFw2 states.

The state should describe the content needed by the consumer. "Operating" may mean a confirmed operational signal, a speed above a threshold, or some other agreed upon condition. A missing sensor does not provide automatic confirmation. Analog assertions require units, thresholds, hysteresis and, if necessary, a time delay. Conflicting confirmations, such as two end positions at the same time, require a separate reaction and diagnosis.

## Commands, Transitions, and Actions

Command, control output, and asserted state are different data. The short command `START` can change a held job request; the control algorithm forms an output taking into account availability and blocking; the operating machine evaluates the request and the actual response.

For a type, it is explicitly described which commands are accepted in each mode, what happens to a rejected command, and which command takes priority in the event of a conflict. The same means the impact of blocking on control. The choice should not depend only on the random order of assignments.

The shared transition driver does not control physical outputs. Actions are performed by the type handler. For types where output is held by a job request, it should not be self-caught via `STRTING` or `STRTD`: otherwise the observed result supports its own cause. If the type involves actions in the states, they are described explicitly along with the effects of request cancellation, blocking, and loss of readiness.

One-time login actions require a token of actual transition. Staying in a state for multiple cycles should not repeat that action. Handling login and logout actions is not an automatic capability of any engine.

## An example of the operating automaton drive

An example is ready [driveFB](../cm/drv_en.md), the matrix of which is checked with the implementation. The graph describes only the operational state. Automatic modes, alarm and other functional elements are not included in it.

Designation: `C = bCSTRT`, evaluation of processed start output; `R = bRUN`, Job Confirmation Assessment. Both evaluations are prepared by the handler before the driver is called. The new record CSTRT.V and the already processed CSTRT.STA.V belong to different phases of the cycle.

Table 3. States of the driveFB operating machine

| Code | Condition |
| --- | --- |
| 0 | Initialization |
| 1 | Stopped |
| 2 | Works |
| 3 | It stops |
| 4 | Starts up |

![Operating automaton of the finished driveFB](../cm/media/lvl2/driveFB-states_EN.svg)

Figure 1. Machine of the operating state of the finished drive driveFB

Table 4. Transitions of the driveFB operating automaton

| Rib | transition | condition |
| --- | --- | --- |
| T01 | 0 → 1 | NOT R |
| T02 | 0 → 2 | R |
| T12 | 1 → 2 | C AND R |
| T14 | 1 → 4 | C AND NOT R |
| T21 | 2 → 1 | NOT C AND NOT R |
| T23 | 2 → 3 | NOT C AND R |
| T31 | 3 → 1 | NOT C AND NOT R |
| T32 | 3 → 2 | C AND R |
| T41 | 4 → 1 | NOT C AND NOT R |
| T42 | 4 → 2 | C AND R |

In the absence of a true output transition, the current state is preserved. The graph has two initial and eight working arrows. Not every C/R combination forces a new state regardless of the previous state. For example, in state 2, after C and NOT, R the machine remains in 2; a separate alarm handler records USTP. This explains the absence of edge 2 → 4, but does not add an alarm to the operation graph.

The rules for quality normalization, dummy exceptions, prelaunch, output generation, and current code limitations are described in [document DRV](../cm/drv_en.md). They do not mean a new universal machine of all CM.

## Modes, alarm and interaction of machines

Changing the mode may change the source of the request and the valid commands, but does not itself prove a change in the physical state. A locally started drive can work without a remote request. For this type, the example needs to be expanded: to specify the evaluation of local work and the control of non-conformity, rather than unconditionally declaring it a failed stop.

The alarm machine uses operational status, signals and time. For example, "failed to start" occurs after the allowable confirmation timeout has expired. The alarm latch may experience an exit from the startup state. The conditions of cause, fixation, acknowledgment and unlocking are described separately; see [EQALM_ACK](../cm/eqalm_ack_en.md). acknowledgment does not confirm physical success and should not actually run equipment.

The interaction of automata is described in a directed manner: what result of one element is read by another and in which cycle it is available. If an alarm blocks an output and a change in the output changes the operational state, the order of computation and the delay per cycle must be explicit. Propagation of modes and states between stacked CMs also needs rules; it does not automatically arise from belonging to a hierarchy.

Program handlers of objects are executed independently, without nesting calls according to the equipment hierarchy; the context of the same task is expected. For another task, a separate negotiated exchange contract is required. The private step number of one object should not override its public state interface.

## Time, initialization and recovery

For the waiting time, the units, the start time, and the boundary condition (`>=` or `>`) are defined. The new state hold starts at the actual login, not at each call. Reentry, call skipping, task stop, timebase overflow, and controller restart are described separately.

The first call should not declare "stopped" just because of zero memory initialization. Observed state, initial request, signal availability, and control recovery policy must be coordinated. Saving the status number by itself does not guarantee compliance with the actual hardware after a restart.

The time of the operational state and the time of activity of the alarm cause may differ. For example, staying in the state continues when the connection is lost, and the reliable watch for a timeout is interrupted. The same timer should not be used for different conditions without a reasonable contract.

## Presentation in the PFw2 program

The behavior can be implemented by computing the state based on the current conditions, `CASE`, a transition table, or a shared driver. Not every CM needs `STEP1` and `TRANS`. The memory of state and time belongs to a specific object, in particular, when one instance of the handler sequentially serves several objects.

For [MachEngFN](../cm/machengfn_en.md) a specific contract is valid: the current state is in `STEP1`, the conditions are in `TRANS`, and the state time is in `T_STEP1`. At most one transition to states 1–7 is performed per call; if several targets are allowed, the first one in order of increasing number is chosen. Transition to the same state is skipped. The return value is the previous state number, and the new one is read from the kernel after the call. State 0 has special initialization behavior; a full description is given in the engine document.

Table table of transitions of the type must agree with the order of selection of the driver or provide already mutually exclusive conditions. Constraints 1–7 and numerical priority belong to this mechanism, not to the general equipment model. Clearing conditions and login actions cannot be assumed by default.

Public signs of states and HMI data are generated from the agreed calculation phase so that the consumer does not receive a new state number with old bits. The simulator forms a reaction through feedback signals, rather than forcibly establishing a successful state of the main automaton.

## Verification and methodical basis

Scenarios and verification criteria are stored separately: [checks of state machines equipment](../tests/equipment_state_machine_en.md). Checks of the engine do not replace checks of the technological content of the machine.

The presentation uses the author's approach of PKIS: first the interface and functional elements, then their states, modes, alarm and interaction. The methodology of the master's work also considers the definition of automata equipment or procedures and the connection of the diagram with the conditions of transitions. This is a methodological basis for designing, and not a proof of the implementation of a certain type of PFw2; equipment and procedures are delimited here. Sources for reading: [PKIS, practical class 7](https://github.com/pupenasan/pkis/blob/master/pract/7.md), [method of master's work](https://github.com/pupenasan/magdyplom/blob/master/6_vymog_do_zmist.md). The correspondence of specific local and published editions is not claimed by this description.
