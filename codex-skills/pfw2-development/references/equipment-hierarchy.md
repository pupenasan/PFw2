# Equipment Hierarchy

## Scope and status

The Equipment model covers process purpose, composition and belonging, control functions, behavior, data and interfaces of equipment objects. This reference focuses on its role hierarchy, from Enterprise down to signals with assigned technological roles; the model is broader than the hierarchy alone. Work Center is the highest level within PFw's scope; levels above it provide context. Object-specific descriptions explain commands, modes, states and algorithms.

The human-readable description is `general/equipment_hierarchy_UA.md` in the PFw2 documentation repository. This reference is self-contained. These are conceptual rules, not proof of implemented program objects or authorization to change an implementation.

## Proposed hierarchy for discussion

The working description shows Enterprise → Site → Area → Work Center, with several allowed lower branches. A Work Center may directly contain Work Units, Equipment Modules (EM), and Control Modules (CM). A Work Unit may contain EM and direct CM; EM may contain subordinate CM. CM LVL1 signals serving their own functions may also belong directly to Work Center, Unit or EM. CM LVL2 may contain nested CM LVL2 and CM LVL1 role-bearing signals. Intermediate-object criteria and shared-use rules remain proposals; EM/Unit software representation still needs agreement. Do not treat any one path as mandatory or as standard LVL numbering.

The companion hierarchy figure uses plain connecting lines for belonging relationships, with parents placed above subordinate objects. These connections do not represent execution order or command/data flow. The compact multiplicity illustration retains the alternative containment branches and shows two distinct example children of each illustrated type plus a broken continuation. It expands selected branches to demonstrate direct Work Center-to-EM, Work Center-to-CM, Work Unit-to-EM, Work Unit-to-CM, EM-to-CM, nested CM LVL2, and direct CM LVL2-to-CM LVL1 relationships. Repeated object labels are English-only. The count is illustrative, not a required minimum or maximum; the illustrated paths are examples, not a mandatory sequence. Nested CM retain LVL2. Distinct child examples have one illustrated parent each; multiple allowed placement options do not mean the same child instance has several owners. The same SVG is used in both language versions. All EM share a horizontal rank, independent of the parent type; primary CM LVL2 are aligned below them, with subordinate CM on an additional nesting row still marked LVL2. All VARS shown in this example occupy the bottom rank and have CM LVL2 parents; the figure is not an exhaustive list of permitted relationships. Own CM LVL1 signals may also belong directly to EM, Unit or Work Center. Direct Work Center/Work Unit links bypass unused intermediate rows without changing the contained object type.

EM are included in the conceptual Equipment model as distinct from composite CM, with responsibility for performing processing actions such as dosing or heating. Their presence in the figure does not establish a new LVL number or prove an implemented generic EM handler. Both Work Centers and Work Units may contain EM and direct CM; adding an EM is not required for every branch. Keep the absence of an agreed universal software contract distinct from exclusion of EM from the model.

## Work center types

IEC 62264-1:2013, clause 5.3.5, defines four work center types: process cell (технологічна комірка) for batch production; production unit (виробничий вузол) for continuous production; production line (виробнича лінія) for discrete or repetitive production; and storage zone (зона зберігання) for material storage and movement. Use the generic Work Center term when its specific type is not significant. The standard permits application-specific extensions preserving the hierarchy: within an Area (цех), containing Work Units (робочі вузли). Do not present the four types as a closed catalog or confuse Production Unit with the generic Work Unit.

## Names in the Equipment overview

Use "technological variables" (технологічні змінні) or VARS in ordinary Equipment descriptions. Reserve CM LVL1 for explaining their ISA-88 CM classification. In that narrative, unqualified "Control Module", "модуль керування" or "CM" means CM LVL2. This shorthand does not change the classification: both CM LVL1 and CM LVL2 remain ISA-88 CM without their own procedural control.

Explain VARS through their purpose: measurements, state confirmations and control commands used by equipment objects. A variable combines a signal value with quality/state information; physical, network or simulated transport does not change its technological role. Keep detailed type layouts, ENBL/forcing behavior, reserve-variable service views and algorithms in the companion LVL1 description rather than repeating them in the hierarchy overview. The hierarchy's valve illustration shows a CM LVL2 and its open/closed limit signals and solenoid opening command. The original labels name physical sensors and an actuator; VARS represent their signals, not the hardware itself. Do not repeat CM LVL1 at every leaf. EM may contain CM LVL2 and their own CM LVL1. Direct LVL1 access is allowed for an object's own functions, while subordinate CM LVL2 responsibilities remain encapsulated.

## CM invariant

PFw retains the ISA-88 Control Module (CM) interpretation for both **CM LVL2** and **CM LVL1**. CM LVL1 denotes technological variables/signals with assigned roles. CM LVL2 denotes basic-control equipment, including composite CM containing other CM LVL2 and CM LVL1. These CM do not have their own ISA-88 procedural control. State machines, timers and internal transitions alone do not constitute procedural control.

The old **CM LVL0** channel layer was removed; CM LVL1 and CM LVL2 remain. Nesting depth does not assign a new LVL. Aggregation alone does not make a composite CM an Equipment Module (EM); do not introduce a generic aggregation tier above LVL2. Keep EM/procedural-control semantics separate and verify a concrete object's control responsibility before classifying it.

## Service boxes and control cabinets

When the modeled object is a separate box or cabinet, represent its service functions as a CM LVL2 with owned LVL1 signals, state and interface. Such functions may include power monitoring, service buttons and audible/visual signaling; CM LVL2 is not restricted to process mechanisms. Distinguish framework/equipment signaling requests from the cabinet's actuator-output control. Passing a siren command and duration to the cabinet handler is a verified example, not a universal pattern or lamp configuration. Do not equate a cabinet object with the physical PLC, PLCCFG or PLCFN. Keep Device hardware configuration separate from the Equipment representation. The exact Equipment/HMI role of PLC itself remains under discussion; a separate PLCHMI equipment template does not alone settle it.

## Semantics and boundaries

For deciding and justifying object boundaries, applying decomposition criteria and recording type/instance results, read [equipment-decomposition.md](equipment-decomposition.md).

Program entities are processed independently, without handler-call nesting along the equipment hierarchy. Their interaction expects execution in the **same task context**. Independent processing does not mean simultaneous execution: account for the task's configured processing order when exchanging commands and states. This rule concerns object processing, not helper-function calls within a handler. Cross-task interaction requires a separately defined data-exchange and consistency contract; do not assume same-task semantics hold across tasks.

The project implementation determines how to synchronize access across tasks. When the consumer reads a command and then clears the input field, protect against losing a new command written by another task between those operations. Use buffering when needed.

Run the handler of each equipment instance, including CM LVL1, in exactly one task. Other tasks may read exposed fields and send permitted commands through the object's interface without running its handler again.

- Role hierarchy expresses technological purpose and belonging. Physical-device identity, program type and project role are related but distinct.
- A role-bearing signal keeps its role when its physical, network or simulated source changes. Type `DIVAR` alone does not assign a role; current enablement (`STA.ENBL`) does not determine belonging.
- Equipment at any level, including EM, Unit and Work Center/Process Cell, may directly consume its own CM LVL1 through agreed external interfaces. A Unit temperature does not require a wrapper CM LVL2 merely to forward its value. Keep a subordinate mechanism's signal handling in that CM and use its interface. Each CM LVL1 variable with a technological role has exactly one equipment owner. Only the owner handles the variable at the equipment level. Other consumers may only read exposed fields and, when needed, send permitted commands through the agreed interface. Protect private LVL1 runtime. See [lvl1-vars.md](lvl1-vars.md) for access rules and pending ENBL/forcing/diagnostic/aggregation adaptations.
- Reserve variables without a technological role stay in the PLC variable registry and service views, using the same instances without a synthetic equipment parent. Their diagnostic contribution needs a separate rule.
- Parent-child belonging does not imply FB call nesting, scheduling or unrestricted writes. Define command/state/parameter owners and explicit interfaces; shared use does not create multiple output owners.
- Procedures use equipment to perform actions; this does not turn equipment into a procedural object.
- EMs, Units and Process Cells may support any CM LVL2 functions plus role-specific functions. Choose functions per type. For aggregated basic control within the same equipment, follow [equipment state machine guidance](equipment-state-machines.md).
- Decide mode and state propagation at design time. Upward, downward, bidirectional and no propagation are all valid. Observing a subordinate mode does not imply adopting it.
- PLCs, tasks and I/O addresses belong to implementation/platform concerns, not technological parentage. Do not restore LVL0 channel objects.
- Distinguish production Area from the operator responsibility zone AREA. Follow [runtime-contract.md](runtime-contract.md) for inheritance and default area 0.
- HMI navigation should preserve equipment context and allow tracing group indications to their cause; service views can be separate. Hierarchy alone does not implement aggregation. Preserve the meaning of CNTALM/CNTWRN/CNTBAD as equipment counts by active alarm group, not counts of alarm bits, and prevent duplicate totals when extending aggregation.

For LVL2 implementation rules use [lvl2-equipment.md](lvl2-equipment.md); for PLC aggregation and AREA rules use [alarms-and-blocking.md](alarms-and-blocking.md) and the consuming project's current implementation evidence.

## Cross-object state writes

In PFw2, one equipment object may directly change another object's state bits, including a higher-level object changing a subordinate object's state. There is no general requirement that only the object's own handler may write its state. Such writes may be part of normal equipment interaction. Correct use should account for the bit's meaning, call order and when the object's handler recomputes or overwrites the state. Responsibility for a state does not imply exclusive write permission for one handler. Private algorithm-memory rules must not be applied automatically to every field in a state structure. Do not restrict this permission to service handlers, simulators or higher-to-lower interaction only. A command-only interface for every state change is not a universal PFw2 requirement. Preserve the separate rules for private algorithm memory and coordinated physical-output commands.

## Aggregated equipment status

For composite CM LVL2, EM, Unit and Process Cell, aggregate STA bits 0–7 in this order: ALM (alarm), WRN (warning), BAD (bad quality), FRC (forcing), MAN (manual mode), BLCK (blocked), DSBL (out of service), SML (simulation). Each is the logical OR of the corresponding condition across subordinate equipment at every depth. These are informational flags. Do not infer the parent's own mode or a required control reaction. Preserve separate CM and PLC bit maps. This design contract does not establish runtime support.

Record an alarm at its source. Use the aggregated `STA.ALM`, `STA.WRN` and `STA.BAD` flags of higher-level equipment exclusively for control logic and HMI display. Do not use these flags to register subordinate alarms again or to compile PLC statistics. A higher-level object that generates its own process alarm accounts for it in its own alarm group. See [alarm accounting](alarms-and-blocking.md) for the CM LVL1 example.

Aggregate a shared equipment alarm in every unit it affects, regardless of current allocation. For example, if an `AL1` alarm on pump P1 affects Unit1 and Unit2, both units have `STA.ALM = TRUE`. P1 contributes one to `TASK_CFG.AREA[AREAID].ACC.CNTALM` in the pump’s own area. Neither unit adds the pump alarm to its own alarm groups.

Group commands on composite CM LVL2, EM, Unit and Process Cell apply only to designated subordinate equipment. Define recipients, propagation depth and execution conditions per command. Use PLC broadcast meanings within the group: 16#7001 clears forcing and 16#7014 unblocks. Do not broadcast to the whole PLC or reset PLC-wide sound requests for a group action. Group delivery is unverified. Full-depth aggregation does not imply full-depth command propagation or procedural capability.

When a composite CM LVL2, EM, Unit or Process Cell receives `16#2004` (acknowledge), `16#2007` (unblock) or `16#2005` (separate reset, if implemented), propagate the action to subordinate equipment under the group command rules. The project specifies recipients, propagation depth and execution conditions for each action.

## Own equipment status

For EMs, Units and Process Cells, PRCACT is the logical OR of NOT IDLE across the entity's own procedural elements only. Include transitions, PAUSED, HELD, COMPLETE, STOPPED and ABORTED. Clear when all are IDLE or there are none. Do not substitute WRK or the inverse of NOTWRK. ALLOCATED indicates an active exclusive-use allocation independently of PRCACT. Both are own status flags, separate from the eight descendant summaries. No bit positions are prescribed for these two flags.

Possible type-specific additions for EMs, Units and Process Cells include EMPTY (no material present), FULL (equipment full), ISCLEAN (equipment clean), NEEDTOCLEAN (cleaning needed) and CLEANING (cleaning in progress). These are suggestions only. No common bit positions or mandatory set are prescribed. Define set and clear conditions for each selected flag in the type design.

## Equipment allocation

Default to a single owner established by design at any hierarchy level. No Allocation, runtime holder record or allocation watchdog is needed for this relationship. Multiple phases of the same owner do not create a common resource. Only classify a resource as exclusive-use or shared-use if multiple potential users can acquire or request its services, regardless of current demand. Top-level equipment in a PFw2 application (e.g. process cell PREP) does not require allocation for its own operation. Evaluate each common resource separately. Require Allocation and a current holder (OWNER) only for exclusive-use resources such as the dosing module shared by T1 and T2. The holder is another equipment entity or a control recipe. A procedural element may issue commands on behalf of the holder but cannot hold the allocation itself. For shared-use resources, define compatible concurrent actions and command authority without requiring Allocation or OWNER. Grant and release mechanisms, arbitration and authorization checks are implementation choices. Do not infer an implemented service.

Equipment logic is responsible for equipment Allocation. Keep allocation checks, holder ID comparisons and holder monitoring out of procedural elements and their engine. Preserve direct command, parameter and state links between recipe and equipment procedural elements.

After a program writes a procedural command and before the recipient reads it, equipment Allocation logic checks sender authority and zeros the unauthorized command in the recipient's input data. Preserve operator commands. Plan to package Allocation and its field handling as an optional equipment extension with grouped structure fields. This packaging is future work. No specific FB, data type or task layout is prescribed.

Accept all operator commands to equipment procedural elements, including START, regardless of allocation. Do not require a holder ID match for operator procedural commands. Preserve procedural transition conditions and the separate rules for allocation management commands.

Keep the agreed common STA bits even without allocation. For EMs, Units and Process Cells without allocation, retain STA.ALLOCATED as FALSE and evaluate PRCACT independently. Only exclusive-use common resources need allocation-specific storage for OWNER_ID, BATCH_ID, ALLOCTM, REQ_OWNER_ID, REQ_BATCH_ID, REQ_ALLOCTM and private T_ALLOC. Do not require dummy fields or evaluate the allocation formula against absent fields.

Use OWNER_ID and BATCH_ID (both UDINT) on the exclusive-use resource. Zero means absent in each independent namespace. Interpret (OWNER_ID, BATCH_ID) as (0,0) free, (equipment,0) equipment holder without batch context, (0,batch) control recipe execution uniquely identified by that batch in the application, or (equipment,batch) a single equipment holder working on that batch. Compute STA.ALLOCATED := (OWNER_ID <> 0) OR (BATCH_ID <> 0). Clear both allocation fields on release. Keep material contents and batch history separate. This is the holder record, not a request payload specification.

Deliver the allocation request structure to the handler as one consistent snapshot: CMD (UINT, ALLOCATE or RELEASE), REQ_OWNER_ID (UDINT), REQ_BATCH_ID (UDINT) and REQ_ALLOCTM (UDINT, seconds). All fields must belong to the same request, including explicit zero values for absent IDs. Receipt alone does not change OWNER_ID or BATCH_ID. A proxy may assemble a complete request if HMI transport cannot deliver consistent snapshots. The contract does not prescribe a transport, handshake or additional synchronization fields.

While an exclusive-use allocation is active, monitor the holder even on the same PLC. The holder starts REQ_ALLOCTM at zero and increments it every second. Equipment field ALLOCTM (UDINT, seconds) stores the last accepted value and may be exposed to HMI. Only T_ALLOC (UDINT, milliseconds) is private per-instance memory for this check. On new allocation set ALLOCTM := REQ_ALLOCTM and T_ALLOC := TQMS. Subsequently update both only on a changed counter from the current holder. Repeated values must not restart the timeout. Tracking total occupancy is optional. The equipment holder timeout defaults to 5 seconds. Use the literal 5000 in handler code for the millisecond time base. Do not introduce an ALLOC_TIMEOUT setting for equipment. PATH allocation has its own timing rules.

ALLOCATE must identify a holder. The pair (0, 0) means free and cannot establish an allocation. For a free resource accept the request and copy both requested IDs. For an allocated resource accept a repeat only if both requested IDs match the current pair exactly, including zeros. Otherwise reject and preserve both current IDs. A repeat preserves the allocation. This rule concerns ALLOCATE only.

Accept RELEASE when REQ_OWNER_ID = OWNER_ID, REQ_BATCH_ID = BATCH_ID and STA.PRCACT = FALSE simultaneously. Compare both IDs exactly, including zeros. Any owned procedural element outside IDLE, including COMPLETE, prevents release. On acceptance clear OWNER_ID and BATCH_ID so STA.ALLOCATED becomes FALSE. On rejection preserve both IDs.

Latch OWNERLOST on holder timeout as an additional equipment alarm. Use the existing equipment alarm acknowledgment path for additional causes and reassert if the cause persists. Do not add STA.OWNERLOST or a separate command. Communication recovery, RELEASE and FORCERELEASE do not acknowledge the alarm.

On loss of the allocation holder, the application programmer specifies each active phase's target state. Recommend ABORTING without mandating it. The service command FORCERELEASE (16#3003) bypasses holder ID matching only. Accept it only with STA.PRCACT = FALSE and clear both allocation IDs. Otherwise reject it and preserve both IDs. ABORTING and ABORTED both keep PRCACT true. Distinguish the phase response to holder loss from the service command.

## Procedural interaction

For equipment versus recipe procedural elements, state/step semantics, cyclic coordination and current implementation limits, read [procedural-control.md](procedural-control.md). Use of a CM by a procedure does not reclassify it as EM. A universal EM/Unit procedural ownership contract remains open.
