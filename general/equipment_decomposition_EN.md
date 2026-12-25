[PFw2](../README.md) > [Equipment model](equipment_hierarchy_EN.md)

# Equipment decomposition rules

[English](equipment_decomposition_EN.md) | [Українська](equipment_decomposition_UA.md)




Decomposition is needed to represent the installation through objects with meaningful boundaries, own data, and understandable interactions. It is more convenient for the technological algorithm to open the valve and check the result than to independently process its output, limit switches, travel time and malfunctions. We concentrate this basic behavior in the valve object and reuse it for its instances.

The document explains how to choose object boundaries and check solutions. The place of objects in the role hierarchy is described in [Equipment models](equipment_hierarchy_EN.md), their software construction — in the descriptions [CM LVL2](../cm/lvl2_en.md) and [CM LVL1](../cm/lvl1_en.md).

**Status: PFw working recommendations.** CM fixed limits and separation of procedures are aligned with the Equipment model. The criteria below help you make a decision; they do not establish the mandatory presence of all signs in each object. The names of the intermediate levels and the universal programming representation of the EM/Unit are still being negotiated.

## 1. On the basis of which to carry out decomposition

A diagram of the installation, a description of its operation, and a list of equipment and signals are required. P&ID explains devices and flows, electrical schematics and device documentation - controls and controls are available. The description of the process sequence helps to see which parts are used together, independently or jointly by different consumers. The composition of inputs is discussed in more detail at [at the stage of problem analysis](../lifecycle/01_requirements_en.md).

For each candidate object, you should first explain its purpose in one sentence: what it is, what opportunity it provides, and where the line of responsibility passes. The very name on the diagram or the presence of a variable in the program is not enough for this.

## 2. Object selection criteria

It is practically convenient to first highlight the technological signals clearly defined by the frame CM LVL1, then typical tasks of the basic control of mechanisms CM LVL2. Then, based on the criteria below, we justify which of the rest of the equipment should be presented separately and what role it has: assembled CM LVL2, EM or Unit. This allows you to focus on meaningful boundaries, and not to repeatedly prove the need for each ending.

This is the order of the complete analysis, and not necessarily the sequence of each iteration. If the mechanisms are already known, you can start with a brief description of CM LVL2 and previous types, and refine the signals and the rest of the hierarchy further. With a ready-made list of I/O, a convenient start will be, on the contrary, the roles of CM and LVL1. Application options are given in [description of the formation of the equipment model](../lifecycle/02_equipment_model_en.md#iteration-entry-options).

It is appropriate to single out an object when it represents an integral role of equipment that needs to be used, observed, or serviced separately. The criteria in table 1 help to check this.

Table 1. Criteria for substantiating the boundaries of the equipment object.

| Criterion | Questions about the object | How to apply |
| --- | --- | --- |
| Functional integrity | Is it possible to explain its purpose and output without listing all the internal signals? | The valve provides the ability to open or close the flow; its limit switches and control outputs provide this capability |
| Own observable state | Need a holistic answer about the product's position, performance, availability or availability? | The state can be calculated from the signals; a separate step number or an explicit transition automaton is only required for appropriate behavior |
| Controls and modes | Are there custom commands, conditions for their acceptance, or a choice of control source? | Helps to highlight the controlled mechanism; the observed object may not have control outputs or manual mode |
| Diagnostics and recovery | Does it make sense to report the malfunction separately and explain to which equipment it belongs? | For example, incomplete opening of the valve or unreliable state of the container; there is no need to invent an alarm just for the sake of a separate object |
| Interface and settings | Can its signals, parameters and rules of interaction be concentrated in a single description? | Other objects use the specified interface, and internal processing remains the responsibility of the owner |
| Individual or shared use | Is this part used individually, in different operations, or by multiple consumers? | A weighty criterion for a dispenser or joint unit; separate production planning is not a requirement for each CM |
| Own performance indicators | Do you need run time, number of activations, performance or other indicators of this particular part? | Reinforces the rationale for limits, but KPI are not required for every mechanism or signal |

We consider the criteria together and taking into account the level of detail. For a work center, completed production work, loading and performance indicators may be relevant; for valve — position control, transition control and diagnostics. For CM LVL1, a meaningful technological role of the signal and its processing contract is sufficient.

## 3. Separate equipment from procedures

equipment answers the question "how the work is performed", the procedure - "what actions are performed and in what sequence". The tank, measuring container, valve and stirrer belong to equipment. Cooking, measuring the dose, heating and draining are actions with its use.

The technological function helps to explain the purpose of equipment, but the name of the operation should not be substituted for the description of the object. In the equipment model, we show, for example, a dispenser and its composition; in the procedural model — execution of dosing with its conditions, parameters and completion. The connection between the models is defined explicitly by [principles of procedural control](../proc/README_EN.md).

CM LVL2 and CM LVL1 do not have their own procedural control. Internal states, timers, or transitions do not make CM a procedural object. Likewise, using a tank in a recipe doesn't automatically mean it's role is EM or the Unit API.

## 4. Define composition and connections separately

**Ownership** shows which equipment the object is part of. **Usage** shows who is using it. **Material or energy connection** shows the flow between objects. None of these connections by themselves grant permission to record commands or control outputs.

We present the joint equipment as one copy and separately indicate its consumers. We do not duplicate the dispenser under each tank just because both use it. For exclusive use, you need to specify the order of request, busy, release and interrupt actions. The specific protocol of such an exchange belongs to the application contract.

Physical proximity is not a sufficient basis for association. At the same time, independent drives and valves do not need to be hidden inside one software object just because they are installed on a common machine. Borders are checked by their own responsibility and interfaces.

In a composition scheme, nesting shows belonging. Use connections and streams are shown separately or explained in a table. The figure or table has a caption and an unambiguous explanation of the types of connections. The hierarchy does not specify the nesting of FB calls, the order of execution, or the automatic propagation of states and commands.

## 5. Adhere to the limits of PFw levels

The managed mechanism or observable base control object with its own contract is represented as CM LVL2. Technological signals with a defined role are CM LVL1. Their addresses, I/O modules, and execution tasks are implementation-specific and do not indicate technological parents. Individual channel level CM LVL0 is not restored.

A stacked CM can contain other CM LVL2 and CM LVL1 and still remain a LVL2. Aggregation itself does not form EM or a new LVL. An intermediate object should be created when it has an explained role and responsibility, and not to fill all levels of the tree.

Signal ownership and software access to it are different issues. Role communication can lead directly to higher equipment, but higher-level technological logic uses LVL2 interfaces. If a signal is to be used in such logic, the corresponding object and its interface should be defined. Fallback variables without a technology role remain in the registry and service representation without an artificial parent in Equipment.

## 6. Check the limits on examples of use

Tested examples of PFw implementations show that an object can represent an apparatus with a small set of signals and a computable state. Such an object is not required to have an operating automaton with a step number. Another example is a machine and its drive, which have separate data and handlers. The procedural phase coordinates them through commands and states. This confirms the possibility of different object boundaries, rather than specifying a ready-made structure for any machine.

For the demonstration installation, the applicability of the criteria is explained in table 2. The final model is developed on [steps 2](../lifecycle/02_equipment_model_en.md).

Table 2. Application of the criteria to the demonstration installation.

| Part of the installation | What justifies the allocation | What else needs to be specified |
| --- | --- | --- |
| Shut-off valve with end caps | Integrated position management, team's own result and diagnostics; signals have roles in the same mechanism | The method of controlling influence, the conditions of movement control and recovery |
| Tank with a strap | A separate apparatus, a recipe and a complete batch processing cycle, own measurements and mechanisms; work may overlap with another tank | In the working example, Unit is proposed; the specific measurement presentation and interface are still being developed |
| Measuring container with valves | Separate equipment, basic control of filling and emptying, own state and the possibility of accounting for the fact of the portion | In the example, the assembled CM LVL2 is proposed; the task of submitting N portions remains with procedural coordination |
| Joint dosage installation | Auxiliary work of serving a given number of portions, own result and coordination of a common resource; ready batch is not produced here | In the example, a EM is proposed with two stacked CM; its selection does not follow from aggregation alone |
| Common three-way valve | One physical mechanism with its own position confirmations required by different consumers | The owner of the control and coordination of the choice of direction using dispensers |

## 7. Decomposition results and subsequent works

For each object, we get a symbolic designation, purpose, boundary justification, composition and ownership, usage relationships, and known signals. Disagreeing roles and boundaries are left clearly open.

Objects with the same interface purpose and behavior are grouped by type. A type and an instance are distinguished: a type describes a joint contract, an instance has its own signals, parameters, and state. At step 2, we compile a list of types and instances with known features; on [steps 3](../lifecycle/03_interfaces_and_behavior_en.md) we define detailed interfaces and behavior. PFw does not install a ready list of LVL2 types; implementations may be provided by an additional library.

The received information can already be recorded as masterdata artifacts. The format of their presentation does not replace the justification of the boundaries of the object. [Summary of masterdata](../lifecycle/04_project_data_en.md) summarizes and validates accumulated solutions before deployment.

Decomposition is reviewed if interfaces or scenarios show a contradiction: several consumers manage the same output, boundaries hide an independent mechanism, the object mixes basic and procedural control, or its purpose cannot be explained. We display the changes in a consistent manner in the scheme, type information and masterdata.
