# Equipment state machines

## Scope and design sequence

For EMs, Units and Process Cells, recommend an equipment operational state machine only for aggregated basic control, following composite CM LVL2 rules. This is design guidance, not a prohibition. If the equipment also performs procedural control, it can implement both functions directly. Keep equipment transitions distinct from procedural state transitions. Do not invent a subordinate CM just to host basic control or infer a mandatory state machine from the hierarchy level.

The human description is `general/FSM.md` in the PFw2 documentation repository. It describes equipment behavior, not merely a transition engine. Start with the equipment function and interface, configurations of feedback, commands and modes; then define functional elements, their states, transitions, actions and interaction.

A functional element has a clear responsibility and one active state in its own state machine at a time. One equipment object can contain cooperating operational, alarm, mode/source-selection and communication state machines. Their combined state is exposed through statuses. Mutual exclusion applies within a particular machine, not across all EQ_STA bits. Derived boolean statuses do not necessarily require separate stateful machines. Functional decomposition alone does not add hierarchy objects.

An operational CM machine is not ISA-88 procedural control. A procedure commands CM and observes its published states; do not automatically apply a procedural state catalog to CM. PFw2 has no universal equipment state list or mandatory use of a step engine.

## Type contract

- Define state codes, names and physical meaning; distinguish requested action from observed success.
- Define initialization, restart and resynchronization with actual feedback. Retaining a step number alone does not establish a valid physical state after restart.
- Define source/target states, guards, simultaneous-guard priority and cancellation behavior. Link diagram transition identifiers to guard descriptions. Present each concrete type machine as a readable directed graph with guard labels or transition identifiers linked to conditions. Use one diagram per machine. Prefer direct state-to-state edges, arrange states/edges to reduce crossings, and keep complete conditions in a guard table. A clearly explained grouping frame may carry transitions common to all contained states without adding a stored state. Use short edge IDs with a guard table, and fixed-layout SVG when automatic Mermaid layout becomes tangled. A shared choice junction may express direct state selection; it is not a stored state, and selecting the same state does not trigger entry actions. A diagram alone does not specify actions.
- Define entry, in-state and exit actions where needed, their owners and execution phase. Entry actions execute once per actual entry, not once per scan.
- Define command acceptance and arbitration by mode; output formation with readiness/blocking; observed consequences. Do not hold a run output by self-latching through STRTING/STRTD when its contract requires a held run request. The shared engine does not drive physical outputs.
- Define valid/invalid/missing/conflicting feedback, analog thresholds/hysteresis and local operation. Missing feedback is not implicit confirmation. Mode changes do not prove a physical state change.
- Define time units, start/reset conditions, boundary comparison, repeated entry, missed calls, clock rollover and restart. State duration and continuously valid alarm evidence may require separate timers.
- Define alarm cause, delay, latch, ACK and unblock independently from operational state. ACK is not successful execution or a start command.
- Define dependencies and cycle latency between machines; consistent publication of state number/status bits/HMI; explicit propagation between composite objects.

Equipment handlers run independently, without hierarchy-nested calls, normally in the same task. Cross-task exchange requires a consistency contract. Private step numbers are not a substitute for published state interfaces. Keep object state/time in per-object data even when an FB instance is reused sequentially.

## Representation and engine boundary

Direct derivation, CASE, a transition table or a reusable engine are alternatives. Not every CM needs STEP1/TRANS. The exact MachEngFN contract is in [lvl2-common-elements.md](lvl2-common-elements.md); CORE construction is in [lvl2-core.md](lvl2-core.md).

MachEngFN chooses at most one non-self target 1–7 per call, scanning in ascending target order. It returns the previous step; read the new step from CORE afterward. Step 0 has special initialization behavior. These are engine properties, not a universal state model or priority policy. Verify guard preparation/clearing and time semantics against that engine; do not assume entry/exit dispatch is built in.

The human example now uses the existing driveFB operational machine, documented in [lvl2-types/drv.md](lvl2-types/drv.md). It has initialization plus four operational states, two initial edges and eight working edges. Its guards are state-dependent; do not turn it into a universal C/R classifier or invent missing edges. Modes, prestart, blocking and alarm states are outside this operational graph. USTP explains the retained running step on lost RUN without adding an alarm node. Signal normalization and sequencing must follow the checked implementation and its separately stated limitations. A simulator models feedback from outputs, not by forcing successful engine states.

## Verification and status

Detailed scenarios belong in `tests/equipment_state_machine_uk.md`, with engine-specific checks in `tests/lvl2_common_uk.md`. Check all guards, cancellation, fast completion, modes, invalid/conflicting signals, timeout boundaries, ACK, restart, multiple objects and publication consistency. Documentation and a truth-table check are not runtime validation.

The design method follows the author's equipment functional-decomposition/state-machine teaching approach. It is methodology, not evidence of current implementation. Do not import procedural examples as mandatory CM behavior.
