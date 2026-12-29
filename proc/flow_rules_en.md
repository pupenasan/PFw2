[PFw2](../README.md) > [procedural control](README_EN.md)

# Rules for building flow procedural control

[English](flow_rules_en.md) | [Українська](flow_rules_uk.md)

> **Deferred.** Final agreement on [the scope of procedural, recipe and coordination control](README_EN.md) is pending.

These rules explain how to divide the material path into passive models, and the technological work into phases and their sequences. They summarize the rules of proven application without its technological designations. They should be applied to the appropriate class of installations rather than requiring PATH/ROUTE in every PFw routine.

## Model and control

`PATH` means a static bound part of the stream without an alternate direction; `ROUTE` — a specific composition of paths. Aggregation and state display work independently of commands. One `PATH_CFG` structure for two concepts does not mean the same active algorithm.

Active work is organized by a phase: it chooses an option, gets the necessary resources, sets the direction and calls sequencers or special logic. A typical ROUTE-sequencer transmits CM commands without the obligatory intermediate PATH-sequencer. A one-time auxiliary group, which is always controlled by one phase, can remain its immediate equipment.

Material and purity data, participation in the allocation of a resource, and the presence of command fields do not make the passive PATH a ready-made active command automaton. Residual `PATH_CTRL` described [separately](path_ctrl_legacy_en.md).

## Boundaries and composition of paths

Boundaries are drawn by branching, merging, independent accumulation, and technological responsibility. Logical CMs with states participate in the software unit; a physical pipe or gravity without its own processing does not require a separate software entity just because of its presence on the schematic.

Limit equipment can be taken into account in both adjacent PATH. CM itself is not duplicated, and double contribution to different units does not give the right to control it at the same time. The list of ingredients is given in the direction of movement of the product. Parallel mechanisms that always work together without choice can be in the same path; alternative directions are separated.

The machine that separates the material into the main product, the side stream and the waste is the border of the input and output PATH. Its contribution can be taken into account in each necessary unit. The output flows are not necessarily alternative: they can act simultaneously and have separate characteristics of material, emptying and purity.

A batch machine separates input and output because loading, processing and unloading have their own flow. A continuous action machine without separation, accumulation and independent emptying can be inside one non-alternative PATH. Separation is required if independent tangible or manageable parts arise.

A process machine can also be the boundary between two ROUTEs, if there is a separation of the responsibilities of the phases: for example, feeding to cleaning and actual cleaning with subsequent transportation. Do not combine them into one composite route just to display the entire physical route.

## Adequacy of software representation

A standalone PATH is justified by reuse, a resource conflict, or an independent important state. A unique alternative route branch can also have its own PATH if its state characterizes a direction or conflict. The number of uses is a feature for analysis, not the only criterion.

Associated aspiration, waste or service delivery streams do not require PATH/ROUTE for topology only. It is advisable to allocate a common area if mutual blocking or an independent unit is required, and the unique equipment can be controlled by a phase. After such a simplification, do not create a mirrored ROUTE instead of the removed PATH and do not leave a formal argument without a technological purpose.

For one PATH, a separate ROUTE is only required for additional content: own choice, identity, grant rules, material context, or justified future expansion. Simply copying all the states of a single path does not add an entity of its own.

Reserve locations are not connected to operational calls and HMI until a real destination occurs. Consistent object extraction requires simultaneous elimination of dependencies in aggregation programs, phase calls, and working commented blocks. The presence of a list of reserves or the absence of a direct call is not a permission to delete the fields yourself.

## Names and uses

The example arrangement for the phase is `PH_<PROCESS>_<FROM>_<TO>`. The process name describes the action, the boundaries are the technological source and receiver, not necessarily the first and last CM of the route. The selected boundary is denoted by `X`; the fixed limit is stored in the name. For a multi-stream auxiliary process, choose the process material stream that the phase serves: for example, a captured waste receiver, rather than an atmosphere for cleaned air.

For PATH, the notation for the initial and final logical equipment is used. These are application agreements, not the final universal PFw naming contract. They should not replace the description of purpose and boundaries.

A single application function can use single-valued global bindings. For a reusable type, different instances receive different data and equipment through the interface. Redundant formal arguments just for the sake of the same form of encapsulation are unnecessary.

## Providing a resource

PATH is owned by ROUTE: `OWNER_ID` is passed its non-zero ID. Update supports timestamp; upon cessation of renewals, the term expires and the grant control clears the owner. The user does not reset another owner by direct entry. The actual term handler — [PATH_ALLOC_CTRL](path_alloc_ctrl_en.md); the name PATHFN in the old wording is not its actual name.

Final `ROUTE.STA.ALLOCATED` requires for all components and valid allocation, and `PATH.OWNER_ID=ROUTE.ID`. Occupancy of the path by another route does not confirm the granting of this. `CANALLOC` availability, successful request, current ownership, equipment readiness and set direction are different conditions.

Granting multiple paths in the current engine is done sequentially. Atomicity, fair arbitration, rollback of partial allocation, and protection against mutual expectation do not follow from a simple set of challenges. They should be flagged if they are needed by the application.

In the working rules of the example, the operation of the entire route is conceived as "all or nothing": first checking all components, then providing; the priority of concurrent requests depends on the cycle order. This is a partially agreed policy of the top algorithm. The individual PATH_ALLOCATE and the pre-aggregated CANALLOC alone do not prove its performance for all combinations of rotations. Therefore, this requirement should not be rejected, nor should transactionality be an already proven property of every handler.

For phases with ROUTE selection, SELECTED is derived from local ROUTE_NMB and does not imply redundancy in IDLE. ACTIVE means the match of choice and NOT IDLE including PAUSED/HELD and end states; SELECTED saved after completion. According to the consensus model, each such ROUTE belongs to one instance of the phase, and the commonality is checked through PATH. Future collective access to one PATH is left to a separate extension.

Waiting for an initial allocation in STARTING is not the same as losing a confirmed resource. The rules require excessive wait control, but the current TMAX in PROC_MACH counts RUNNING, not the arbitrary step STARTING. Timeout control must be implemented and tested separately, rather than being declared automatically by this field.

## Sequencers and direction

The transport is started from the receiver to the source, and stopped from the source to the receiver with the required emptying. The order refers to the material process, not the formal belonging of the mechanism to PATH. The steps are checked by the actual states of specific CM; the final STRTD/STPD should not create a cross-wait for steps not yet completed.

The flip gate sets the phase in STARTING after providing the necessary resources. After confirming the directions, ESTABLISHED is generated. By the rules of the example, the start, stop, and repeat sequencers do not change direction; after the loss of ESTABLISHED, the phase moves to HOLDING and repositioning is performed externally to RESTART. After completion, the gate can remain in the last position. This rule does not cancel the need for a separate analysis of the safe state of a specific installation.

The proven separation sequencer also has direction commands in the STARTING. This is a recorded deviation from the described division of responsibility, not a new general rule.

The hopper or silo is not the command mechanism of the adjacent transport sequencer: the input phase controls the feed, the output phase controls the selection; level, weight and emptying are conditions. Outlet Valve/Feeder - Separate CM. Shaking and other special actions are performed by the technological phase, except when continuous feeding is reasonably included in the typical sequence of the route.

A machine with a normal START/STOP can be part of a sequencer as a transport mechanism. If it has a separate technological algorithm, it is managed by a specialized phase. The flow separation machine is started by the main process flow; a recirculating or outgoing branch does not automatically receive the same right if it does not represent an independent mode of its operation.

## Shared equipment and recycling

A shared reversible or multi-directional mechanism does not have a permanent command owner just by entering PATH. The right to drive depends on active work, allocation and confirmed direction. Before STOP, you should check that the mechanism serves this particular job; do not stop it for another user or another direction.

For each such resource, the method of allocation, the sign of the owner, the direction, the start/stop permissions and the release procedure are defined separately. In the gravity recirculation and photoseparation examples, the additional branch can operate without its own PATH-allocation if a compatible direction is confirmed and access to the mechanisms is agreed. This is a specific exception, not a general permission to run without providing resources.

The rights can be asymmetric: the direct phase stops the transport according to its own algorithm, and the recirculation, if necessary, restarts it in the confirmed direction. Before its own STOP, the recirculation phase checks the active direct flow; if present, does not issue STOP and wait for STPD. Therefore, the universal rule "the last user stops" is not applicable without analyzing the process.

## Ready, pass and HMI

RDY describes external preparedness, not the sum of missing crashes or the consequence of algorithm commands. There are separate signs for alarm, blocking and mode. The aggregator must not issue commands to make its RDY true.

OPND/CLSD describe the product path and need not be true for the same path at the same time. OPND=TRUE, CLSD=FALSE are accepted without an overlapping body. For the corresponding manual, adjusting and three-position latches, the passage criterion in the example is NOT CLSD; partial opening already gives way. Compliance with the desired route is checked separately. The names READY/OPEN in the text model correspond to the actual fields RDY/OPND; do not enter non-existent fields by verbal name.

ROUTE is usually shown as an alternative option in the phase faceplate. The presence of `PATHHMI` does not require a separate operator object. Show selected and active options, actual status, reason for waiting, and resource conflict.

## Checks

Component and integration scenarios are given in [in terms of procedural components](../tests/procedural_components_en.md) and [in terms of procedural control](../tests/procedural_control_en.md). The description of the rules and the presence of an example do not mean that the tests have been successfully completed.
