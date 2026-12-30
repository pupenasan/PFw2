[PFw2](../README.md) > [procedural control](README_EN.md)

# From process operations to the control program

[English](control_model_en.md) | [Українська](control_model_uk.md)

> **Deferred.** Final agreement on [the scope of procedural, recipe and coordination control](README_EN.md) is pending.

The technological description begins with the desired result: feed the material to the receiver, carry out separation, collect a portion or prepare a product. To implement this work, it is necessary to coordinate equipment, process conditions and operator actions. procedural control gives such work its own life cycle and makes its progress visible.

This description combines the applicable theoretical principles of facility management with proven PFw practices. General principles relate to procedural elements; `PATH/ROUTE` and a transport example show their application to material flows. The document does not establish a universal recipe system or a definitive EM/Unit classification.

## Several related views on one installation

equipment and technological program have different decompositions. In the role model, the pump belongs to a certain node, and in the algorithm it can be used during filling, flushing and emptying. Ownership of the pump is preserved; the composition of its users depends on the work performed.

For installations with streams, another view is added: what path the material can take and what state this path is in. The technological connection of the mechanisms does not automatically establish their common procedural control.

Table 1. Views on installation and their use.

| A look | What question does it answer? | An example |
| --- | --- | --- |
| Role-based equipment model | What is in the installation and what is its purpose? | Hopper, conveyor, separator, valve with technological signals |
| Material paths | Through which connected parts can the material be transferred? | Two alternative branches to different receivers |
| Procedural work | What action are we performing and under what conditions will it end? | Separation with delivery to the selected receiver |
| Program execution | How are states, commands, and steps handled? | Phase handler, `PROC_MACH`, trigger sequencer |

One-to-one correspondence between rows in the 1 table should not be required. A single phase can use multiple paths, and the same mechanism can participate in different routes and operations. The presence of a software function does not create a new equipment role object.

## Phase and sequencer

A **Phase** is a equipment procedural element with its own goal, trigger conditions, parameters, execution state, and result. It decides when it is necessary to start, pause, hold or finish technological work.

**Sequencer** organizes a sequence of specific actions within its algorithm. For example, it starts the transport in the right order, checks for confirmation of operation and technological delays. The sequencer can be an auxiliary function and use steps and phase time. A separate name or a separate POU does not require it to create its own `PROC_CFG`, HMI, and lifecycle commands.

If a support job must independently run, pause, and serve multiple users, it makes sense to treat it as a separate phase. For example, an aspiration can have its own startup algorithm, and the main phase just requests its operation and waits for it to be ready. The limit is chosen by responsibility, not by the number of lines of code.

## Passive path model and active control

For streaming applications, **`PATH`** means a statically connected part of the path with no alternate direction. **`ROUTE`** denotes a specific route formed by ordered paths. The composition and aggregate states of these objects describe the technological possibility of material transfer.

In the approach taken, their model is **passive**: the aggregator collects actual CM states, switch positions, and availability information. It can display readiness and path status even when no phase is running. The same data structure for `PATH` and `ROUTE` does not mean the same algorithm or the need for an active command automaton for each of them.

Active work is organized by a phase. In the material flow example, it chooses a route, requests its use, sets directions and uses sequencers or its own logic to control the CM. It is not necessary to add another mandatory command level `PATH` between the phase and CM.

```mermaid
flowchart TB
    U["Operator or coordinator"] -->|"task, parameters, commands"| PH["Phase: technological work"]
    PH -->|"perform startup or shutdown"| SQ["Sequencer / special phase logic"]
    SQ -->|"CM commands"| CM["CM LVL2"]
    CM -->|"actual states"| PA["PATH aggregation"]
    PA -->|"component states"| RO["ROUTE aggregation"]
    RO -->|"readiness, establishment, operation"| PH
    PH -->|"request use of a route"| AL["Coordinate PATH access for ROUTE"]
    AL -->|"access status of route paths"| PH
    PH -->|"operating state, step, time, waiting reason"| U
```

Figure 1. Distribution of responsibility in procedural material flow management.

In fig. 1 shows functional responsibilities. An access agreement can be a set of features and fields rather than a single FB. An auxiliary sequencer can be called from a phase; this does not violate the independent cyclic processing of the objects themselves.

If one path is enough for a phase and a separate path does not have its own content, you can work without an additional mirror `ROUTE`. If you need a separate identity of the route, its selection or own access rules, the single-element `ROUTE` has a reason. Likewise, a separate `PATH` is required where there is a stand-alone state or shared use; each physical section of the stream does not have to have a program object.

## What exactly is confirmed before work

Permission to use equipment, readiness, routing and actual operation are distinct conditions. For example, the dosing module may already be [allocated](../general/equipment_hierarchy_EN.md) to tank T1 while the dosing phase has yet to start the mechanisms. The mechanisms may run while the diverter is in the wrong position. Allocation alone does not establish that the material can flow to its destination.

In the PATH and ROUTE example, the phase distinguishes path allocation to the route, routing and launch. Acknowledgments are CM states and aggregated path states, not the fact that the command was written. During work, it is necessary to control the preservation of these conditions; when one of them is lost, the phase performs the specified reaction.

In the current example, part of the names of these features are `CANALLOC`, `ALLOCATED`, `RMTREADY`, `ESTABLISHED`, `STRTD`, `OPND`. Exact logical formulas belong to the description of the corresponding resource and stage. In particular, "the route is established" and "all equipment is working" should not be equated.

## Sharing

Equipment logic handles [equipment allocation](../general/equipment_hierarchy_EN.md#equipment-allocation). Procedures use commands, permissions and states without checking allocation. For example, a dosing phase uses the same start permission whether the dosing module has a fixed owner or is allocated to one of two tanks. Figure 1 concerns paths assigned to a route. It does not assign the phase responsibility for checking access to the dosing module.

The equipment's allocation logic clears unauthorized program commands before the procedural element reads them. For example, if an unauthorized programmatic `START` and an operator command arrive together, only the programmatic `START` is cleared.

If equipment has a single owner established by design, that owner's phases use it without allocation. Having several phases does not by itself make the equipment a common resource.

Common resources allow either exclusive use with allocation or shared use without allocation. In both cases, specify who may start the equipment, change its direction and stop it.

For example, when the dosing module is allocated to tank T1, the operator can issue `START` to the dosing phase. [Equipment allocation](../general/equipment_hierarchy_EN.md#equipment-allocation) does not restrict acceptance of any operator command. Starting the phase from `IDLE` still requires its transition conditions to be met.

On [loss of the allocation holder](../general/equipment_hierarchy_EN.md#loss-of-the-allocation-holder-and-forced-release), the programmer specifies the transition for each active phase. The recommended target is `ABORTING`. The service command `FORCERELEASE` does not initiate this transition.

The aggregated roster is not a list of command owners. One limit mechanism can enter the states of two adjacent paths; this is required to evaluate both parts of the flow and by itself does not give two phases the right to switch it at the same time.

The need for aspiration or other auxiliary process is also not limited to the `STOP` command from the last phase tested. It is necessary to describe the duration of the need, the readiness of the service, the behavior in the event of a refusal and the conditions for its termination. A particular instance may have unequal users, including the main thread and the recirculation thread. The universal rule "the last user stops" without an analysis of such a process is not applicable.

## Example: Separation with selected receiver

Let's consider a generalized example based on a proven technological phase. The material flows from the accumulator to the separator; the product is directed to one of two receivers. The work requires transport, correct positions of switching mechanisms, aspiration and removal of waste. Specific installation designations are not required here.

The operator selects the receiver before starting. The phase checks the availability and availability of the corresponding route. In the `STARTING`, it waits for it to be provided, sets direction, provides support processes, and starts mechanisms in an agreed sequence. The sequencer asserts each desired state and exposure, and the phase moves to work after the prerequisites are met.

In `RUNNING`, the main task is to support technological work and control the route. A lack of material or a full receiver can cause `PAUSING`: Feed stops, but part of the transport or recirculation remains in operation as needed. `PAUSED` therefore does not mean that all mechanisms are stopped.

After the conditions are restored, the application logic checks for resubmission and organizes its restoration. The common state machine handler itself does not remember an arbitrary interrupted step. The recovery sequence belongs to the phase and must take into account the condition of the material and equipment.

Standard termination via `COMPLETING` may include stop feed, finalize balance, empty, and stop sequentially. In case of malfunction, the phase can perform another algorithm in `HOLDING` or `STOPPING`. If the transport is needed for other work at the same time, the right to stop it is checked separately.

This example shows why phase state, current step, and route states are needed simultaneously. The inscription "pause" without explaining the waiting for the material or the receiver does not give the operator enough information. Aggregated "route works" also does not explain what technological task is being performed.

## How to prepare a description of a new procedural element

1. Formulate work and its result without names of fields or functions.
2. List equipment, sources and receivers of material, supporting processes and shared resources. Separate use from ownership.
3. Define the desired states, starting conditions, parameters with units, technological deviations and termination conditions.
4. Describe the sequence of states: actions, expected confirmations, time, next step. For each wait, provide an explanation to the operator and a reaction if it is impossible to continue.
5. Separately describe pause, retention, continuation, standard completion, STOP and ABORT. Specify which equipment continues to work and who has the right to stop it.
6. Compare this description with CM interfaces, `PROC_MACH` capabilities and required sequencers. Register known code deviations separately.
7. Prepare HMI and inspection criteria, then place test procedures in `tests/`.

During such work, it may be necessary to change the decomposition of equipment or phases. This is justified by technological responsibility and interfaces; the future masterdata format should not impose these limits.

## Limits of description

Common principles and equipment phases already have a basis in implementation. Selection of the complete recipe hierarchy, universal user and resource addressing, recipe execution result, and batch communication require separate contracts. The presence of a type or field is not proof of the completion of such a mechanism.

[Description of components](procedure_en.md) explains data and processing; [implementation features](implementation_en.md) — discrepancies found. [Inspection plan](../tests/procedural_control_en.md) separates the verification of the technology contract from the reproduction of the specific behavior of the code.
