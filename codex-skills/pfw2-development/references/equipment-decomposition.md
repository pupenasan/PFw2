# Equipment Decomposition

Use this reference to justify equipment boundaries before designing detailed type contracts. The human explanation is `general/equipment_decomposition_UA.md` in the documentation repository. Apply the role semantics in [equipment-hierarchy.md](equipment-hierarchy.md); these recommendations do not finalize intermediate levels, EM/Unit implementations or a masterdata schema.

## Inputs and purpose

Use the installation diagram/P&ID, process description, equipment and signal lists, electrical interfaces and known shared-use requirements. Identify each candidate by its technological purpose and responsibility; a label on a drawing, physical proximity or a variable in a program is insufficient on its own.

## Boundary criteria

For the workflow, first identify framework-defined CM LVL1 signal roles, then ordinary CM LVL2 basic-control mechanisms. Apply the criteria especially to the remaining apparatus/group candidates: decide whether they warrant a separate object and justify a composite CM, EM or Unit role rather than leaving every group unclassified or mechanically scoring every signal.

This is a full-analysis explanation order, not a mandatory iteration sequence. Known mechanisms can justify starting with a small CM LVL2/type inventory while deferring detailed signals and higher-role decisions. An existing I/O list may instead make CM LVL1 role assignment the entry point. Scope the accepted result and record deferred decisions explicitly; the complete example inventory is not required for every iteration.

Consider these together, according to the role and scale of the object:

- A coherent function that consumers can use or observe without reproducing private signal processing.
- An identifiable state, such as position, running, readiness or product presence. State can be computed from signals; an explicit transition engine or step number is not universally required.
- Commands, modes or command-source selection where relevant. Observation-only objects need not have physical outputs or manual mode.
- Meaningful diagnostic responsibility and recovery. Do not invent alarms merely to justify an object.
- An explicit interface grouping the relevant signals, parameters and external interactions.
- Independent/shared use or scheduling where applicable; production scheduling is not a prerequisite for every CM.
- Object-specific performance indicators where useful; KPI are not mandatory for every CM LVL2 or LVL1 signal.

Checked implementation patterns include apparatus objects with few signals and computed states, separately processed machine drives, and procedural phases coordinating equipment commands and states. These are examples supporting the criteria, not a mandatory class catalog or complete verification of every equipment type.

## Model distinctions

Equipment composition answers what performs the work; procedure decomposition answers which actions execute and in what coordination. A dosing vessel is equipment; dosing is an action using it. Procedure use or recipe parameters do not automatically classify an apparatus as EM or make it a procedural element. Follow [procedural-control.md](procedural-control.md).

Keep belonging, shared use, product/energy flow and command ownership distinct. Model a shared item once and list consumers separately. Exclusive use needs an explicit request/ownership/release and interruption contract; no universal protocol is established here. Do not infer parentage, nested FB calls, scheduling or write permissions from a flow connection or group membership.

CM LVL2 may contain other CM LVL2 and CM LVL1 without creating a new LVL or EM. Both CM levels lack own ISA-88 procedural control. Assign signal roles explicitly; physical addresses, I/O modules and tasks are implementation concerns. A role hierarchy can omit an intermediate equipment object, but higher technological logic still uses LVL2 interfaces rather than bypassing them to LVL1. Reserve variables without roles need no synthetic equipment parent. Do not restore CM LVL0.

## Deliverables and iteration

In the working preparation example, the justified role proposal is a Process Cell/Work Center with two tank Units, a shared dosing EM containing two composite dosing-vessel CM LVL2, and a separate shared two-position selector CM. The dosing CM represents basic vessel control/state and may count completed portions; the target-N repetition and resource coordination belong to procedural behavior. The EM is justified by that auxiliary work, not aggregation alone; the Unit by complete batch processing with its recipe and local/borrowed equipment. These are example design conclusions, not a universal implemented EM/Unit API. A three-port valve with two controlled/confirmed positions can use the same type as another two-position valve when the command/state/diagnostic contract agrees; port count alone does not warrant a type.

Record object identifiers, purpose, boundary rationale, role/status, composition, belonging, use relationships and known signals. Workflow step 2 supplies a working type-and-instance inventory; step 3 refines interface and behavior contracts. Concrete LVL2 types are application-defined or supplied by an additional library, not an existing mandatory PFw catalog.

Masterdata artifacts can accumulate during these activities. Their representation does not replace the object explanation; step 4 consolidates/checks them for manual or automated deployment. Revisit boundaries when interfaces reveal multiple output owners, hidden independently controlled mechanisms, mixed basic/procedural responsibilities or unclear purpose. Update human descriptions, type/instance inventories and masterdata consistently.
