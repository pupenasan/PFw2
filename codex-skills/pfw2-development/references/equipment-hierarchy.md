# Equipment Hierarchy

## Scope and status

Equipment denotes the whole equipment role hierarchy, from Enterprise down to signals with assigned technological roles. Work Center is the highest level within PFw's scope; levels above it provide context.

The human-readable description is `general/equipment_hierarchy_UA.md` in the PFw2 documentation repository. This reference is self-contained. These are conceptual rules, not proof of implemented program objects or authorization to change an implementation.

## Proposed hierarchy for discussion

The working description proposes Enterprise → Site → Area → Work Center → Work Unit → CM LVL2 (possibly nested) → CM LVL1 role-bearing signals. Intermediate levels above CM and shared-use rules remain proposals. Do not treat this chain as mandatory or as standard LVL numbering.

## CM invariant

PFw retains the ISA-88 Control Module (CM) interpretation for both **CM LVL2** and **CM LVL1**. CM LVL1 denotes technological variables/signals with assigned roles. CM LVL2 denotes basic-control equipment, including composite CM containing other CM LVL2 and CM LVL1. These CM do not have their own ISA-88 procedural control. State machines, timers and internal transitions alone do not constitute procedural control.

The old **CM LVL0** channel layer was removed; CM LVL1 and CM LVL2 remain. Nesting depth does not assign a new LVL. Aggregation alone does not make a composite CM an Equipment Module (EM); do not introduce a generic aggregation tier above LVL2. Keep EM/procedural-control semantics separate and verify a concrete object's control responsibility before classifying it.

## Semantics and boundaries

For deciding and justifying object boundaries, applying decomposition criteria and recording type/instance results, read [equipment-decomposition.md](equipment-decomposition.md).

Program entities are processed independently, without handler-call nesting along the equipment hierarchy. Their interaction expects execution in the **same task context**. Independent processing does not mean simultaneous execution: account for the task's configured processing order when exchanging commands and states. This rule concerns object processing, not helper-function calls within a handler. Cross-task interaction requires a separately defined data-exchange and consistency contract; do not assume same-task semantics hold across tasks.

- Role hierarchy expresses technological purpose and belonging. Physical-device identity, program type and project role are related but distinct.
- A role-bearing signal keeps its role when its physical, network or simulated source changes. Type `DIVAR` alone does not assign a role; current enablement (`STA.ENBL`) does not determine belonging.
- Role belonging may omit an intermediate equipment object. This does not bypass the program interface rule: only LVL2 uses LVL1 variables in technological logic; higher objects use LVL2 interfaces. Diagnostic/debug and I/O service access are separate mechanisms.
- Reserve variables without a technological role stay in the PLC variable registry and service views, using the same instances without a synthetic equipment parent. Their diagnostic contribution needs a separate rule.
- Parent-child belonging does not imply FB call nesting, scheduling or unrestricted writes. Define command/state/parameter owners and explicit interfaces; shared use does not create multiple output owners.
- Procedures use equipment to perform actions; this does not turn equipment into a procedural object.
- PLCs, tasks and I/O addresses belong to implementation/platform concerns, not technological parentage. Do not restore LVL0 channel objects.
- A production Area in the proposed hierarchy is not automatically the optional AREA aggregation object. Its mapping and implementation require separate decisions.
- HMI navigation should preserve equipment context and allow tracing group indications to their cause; service views can be separate. Hierarchy alone does not implement aggregation. Preserve the meaning of CNTALM/CNTWRN/CNTBAD as equipment counts by active alarm group, not counts of alarm bits, and prevent duplicate totals when extending aggregation.

For LVL2 implementation rules use [lvl2-equipment.md](lvl2-equipment.md); for PLC aggregation and AREA proposals use [alarms-and-blocking.md](alarms-and-blocking.md) and the consuming project's current implementation evidence.

## Procedural interaction

For equipment versus recipe procedural elements, state/step semantics, cyclic coordination and current implementation limits, read [procedural-control.md](procedural-control.md). Use of a CM by a procedure does not reclassify it as EM. A universal EM/Unit procedural ownership contract remains open.
