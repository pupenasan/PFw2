# Equipment Decomposition

Use this reference to justify equipment boundaries before designing detailed type contracts. The human explanation is `general/equipment_decomposition_UA.md` in the documentation repository. Apply the role semantics in [equipment-hierarchy.md](equipment-hierarchy.md); the hierarchy description provides the level names; these recommendations do not finalize common Work Center/Unit/EM software contracts, shared-use protocols or a masterdata schema.

## Inputs and purpose

Use the installation diagram/P&ID, process description, equipment and signal lists, electrical interfaces and known shared-use requirements. Identify each candidate by its technological purpose and responsibility; a label on a drawing, physical proximity or a variable in a program is insufficient on its own.

## Boundary criteria

Decomposition may start from the installation as a whole, individual mechanisms or a signal list, depending on available information. For a signal-led analysis, first identify framework-defined CM LVL1 signal roles, then ordinary CM LVL2 basic-control mechanisms. Apply the criteria especially to the remaining apparatus/group candidates: decide whether they warrant a separate object and justify a composite CM, EM or Unit role rather than leaving every group unclassified or mechanically scoring every signal.

This is a full-analysis explanation order, not a mandatory iteration sequence. Known mechanisms can justify starting with a small CM LVL2/type inventory while deferring detailed signals and higher-role decisions. An existing I/O/tag list may instead make CM LVL1 role assignment the entry point. Establish technological roles explicitly rather than equating an I/O list with the completed variable model. Variables may use physical I/O, network interfaces or computed values. Scope the accepted result and record deferred decisions explicitly; the complete example inventory is not required for every iteration.

Choose boundaries that let each object perform its task with only the necessary dependencies on other objects, and coordinate their shared work explicitly. This functional independence does not require separate PLC execution tasks. Do not introduce intermediate equipment objects merely to fill every hierarchy level; justify each by purpose and responsibility.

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

Choose equipment boundaries from clear, stable technological capabilities and control responsibility. ISA-88.00.01-2010 clause 4.4.3.1 recommends a clear equipment function usable for its processing task regardless of the product currently made; clause 6.6.3 distinguishes product-specific recipe information from equipment processing capabilities. These are ISA-88 batch-control source principles; their application to other production types here is PFw2 guidance, not a claim that ISA-88 prescribes every non-batch architecture.

Equipment entities include physical means and their associated control, so decomposition considers the actions an object can carry out as well as its mechanisms and signals. Equipment procedural elements describe executable technological actions and are part of equipment control. Procedural control ensures their execution in the defined order according to transition and completion conditions. They may be initiated by an operator, coordination program or recipe control. If a recipe is used, it states requirements for a particular production and its procedural part uses equipment capabilities. Neither an equipment object nor procedural control requires a recipe; the PFw2 approach applies to batch and other production types. Do not equate an equipment procedural element with a recipe procedural element or exclude all procedural behavior from equipment.

Control responsibility helps classify boundaries: CM LVL2 and CM LVL1 provide basic control without own ISA-88 procedural control; an EM needs justification by its processing action and responsibility for executing it; a Unit by a complete process stage. Mere aggregation, states, timers or internal transitions do not establish these classifications. Identify independently executed actions, incoming commands/parameters and reported outcomes. Product, recipe parameter or usage-order changes alone do not require different equipment objects. These principles do not establish a generic implemented EM/Unit/recipe API. Follow [procedural-control.md](procedural-control.md).

Keep belonging, shared use, product/energy flow and command ownership distinct. Place shared equipment in the hierarchy portion common to its consumers, model it once and list those consumers separately. For example, a dosing device serving two tanks may belong to their common Work Center rather than being duplicated under both tanks. Coordinate its occupancy when simultaneous use is not possible. A pipe connection represents material transfer, not equipment containment. Exclusive use needs an explicit request/ownership/release and interruption contract; no universal protocol is established here. Do not infer parentage, nested FB calls, scheduling or write permissions from a flow connection or group membership.

Composite CM remain LVL2 even when they contain other CM LVL2 and CM LVL1 technological variables; nesting does not create an EM or another LVL. Signal-interface access and reserve-variable service views are described in [equipment-hierarchy.md](equipment-hierarchy.md) and [lvl1-vars.md](lvl1-vars.md), rather than requiring a separate wrapper CM for every measurement during decomposition.

## Deliverables and iteration

In the working preparation example, the justified role proposal is a Process Cell/Work Center with two tank Units, a shared dosing EM containing two composite dosing-vessel CM LVL2, and a separate shared two-position selector CM. The dosing CM represents basic vessel control/state and may count completed portions; the target-N repetition and resource coordination belong to procedural behavior. The EM is justified by that auxiliary work, not aggregation alone; the Unit by complete batch processing with its recipe and local/borrowed equipment. These are example design conclusions, not a universal implemented EM/Unit API. A three-port valve with two controlled/confirmed positions can use the same type as another two-position valve when the command/state/diagnostic contract agrees; port count alone does not warrant a type.

The decomposition result is an equipment model describing each selected object's designation, purpose, technological capabilities, composition, place in the hierarchy and accepted classification (CM LVL1, CM LVL2, EM, Unit, etc.), with shared-use relationships recorded separately. A hierarchy diagram and a list of objects with short descriptions should explain why each object was selected, its function and its parent equipment. Record unresolved questions explicitly.

The model supports later type, interface and control-algorithm design; do not turn the decomposition result into a requirement to complete those design activities or a masterdata schema immediately. Refine object boundaries when interface and interaction design reveals duplicated responsibility or required functions assigned to no object. This conceptual review is not runtime validation. Keep the general human recommendations focused on the equipment model and link to the worked example for detailed application design.
