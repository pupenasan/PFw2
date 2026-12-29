[Center for software development using PFw2](README_EN.md)

# 2. Formation of the equipment model

[English](02_equipment_model_en.md) | [Українська](02_equipment_model_uk.md)

> **Deferred.** Final agreement on [the scope of the lifecycle method](README_EN.md) is pending.

We form the equipment model gradually. Below, for a complete analysis of the example, we highlight technological signals CM LVL1, typical mechanisms CM LVL2, and then devices, composite objects and the installation in general. For them [decomposition criteria](../general/equipment_decomposition_EN.md) justify the limits and role of CM LVL2, EM or Unit. This order of presentation does not limit the selection of the first result of the iteration.

**Status: Working demo decomposition result.** Equipment roles are proposed based on the task. The universal software interface EM/Unit and contracts of specific types are not approved by this description.

## Input data

We use [installation description and P&ID](example_en.md), [analysis results](01_requirements_en.md) and [model Equipment PFw](../general/equipment_hierarchy_EN.md). Management of terminals and outputs, fulfillment of the specified number of doses and preparation of the batch are considered as different responsibilities. Types and instances are recorded in masterdata as solutions are obtained.

## Iteration entry options

- There is a scheme with mechanisms: we start with a simple list of valves and drives CM LVL2, their purpose and previous types. The complete list of tags and hierarchy of EM/Unit is not yet required.
- There is a list of I/O: first we find out the technological roles of CM LVL1 and group them by mechanisms.
- There is a ready-made component or fragment model: we select the necessary instances, check the boundaries and connections; we supplement only the changed part.
- There is a need for a joint resource or coordination: we return to the criteria and review the boundaries of the composite CM, EM or Unit.

For the first iteration, the CM LVL2 knowledge of one fragment with types and open questions can be a sufficient result. We complete the rest of the model in subsequent iterations; the following tables show the broader working result of the example, not the required minimum of each pass.

## 1. We highlight technological signals — CM LVL1

First, we give each signal a technological role. The type of processing is chosen according to the value and direction of the signal; we fix the physical address separately. For this level, you do not need to re-prove the presence of a recipe, KPI or your own procedure - its purpose and contracts are already described in [CM LVL1](../cm/lvl1_en.md).

Table 1. Technological signals known from the initial problem.

| Signals | Quantity | Role and representation of PFw |
| --- | --- | --- |
| Tank inlet and outlet valve ends | 8 | "Open" and "closed" for each mechanism; discrete input variables `DIVAR` |
| The ends of the intake and drain valves of dispensers | 4 | "Closed"; `DIVAR` |
| The ends of the common switching valve | 2 | "On T1" and "on T2"; `DIVAR` |
| Upper and lower levels of D1/D2 | 4 | Control of filling and emptying; `DIVAR` |
| Level and temperature T1/T2 | 4 | Measurements 0–100% and 0–100 °C; analog input variables `AIVAR` |
| Assignment of the position of the heating valves | 2 | Control value 0–100%; analog output variables `AQVAR` |
| Control of discrete valves and agitators | It is being clarified | Discrete output variables `DQVAR` if physical discrete control is selected; we specify the composition of outputs and additional signals by interfaces |

This is a technological representation of the signals, not a finished map of physical I/O. For another exchange method, you need to check the corresponding type and adaptation. Recipes, HMI commands and step numbers are not included in the list of field signals only because they are also program data.

## 2. We highlight typical mechanisms — CM LVL2

Next, we combine the signals into basic control objects: the valve must process its control influence, confirmation of positions and diagnostics; the drive is its own management and control. Higher logic requires commands and machine states. These CM do not perform their own procedures for preparing or serving a given number of doses.

Table 2. Working list of types and instances of mechanisms CM LVL2.

| type | Purpose and known interface | Specimens |
| --- | --- | --- |
| `VLV2LS` | Two-position valve with two position confirmations | `T1_VSLD`, `T1_VSUNL`, `T2_VSLD`, `T2_VSUNL`, `P1_VST1T2` — 5 |
| `VLV1LS` | Two-position valve with closed position confirmation only | `D1_VSLD`, `D1_VSUNL`, `D2_VSLD`, `D2_VSUNL` — 4 |
| `VLVHEAT` | Heating valve with opening task 0–100%; position feedback is not set | `T1_VRHEA`, `T2_VRHEA` — 2 |
| `MIXDRV` | Stirrer drive; specific control and feedback signals are still being refined | `T1_SCMIX`, `T2_SCMIX` — 2 |

These are 13 instances of mechanisms. Designation of working types; PFw does not contain a ready-made library with such a list. Implementations are developed according to [principles of LVL2](../cm/lvl2_en.md) or we take it from an additional library after checking compliance.

### Why the three-way valve has the same type

The `P1_VST1T2` has three pipe connections, but there are two positions and two limit switches for control. From a basic control point of view, this is the same task as for a two-acknowledge shut-off valve: to set a position, verify its achievement, and detect failure or conflicting assertions. The directions "on T1" and "on T2" are the technological content of the positions of a specific instance, not a third position or a separate machine.

Therefore, a separate type `VLV3WAY` is not required. Correspondence of two positions to commands and endings, the normal position "on T1" and the method of controlling influence are indicated for the instance. At step 3, we check the uniformity of the contract. For a separately detected difference in drive or command, we review exactly this difference, and not the number of nozzles.

The `VLV1LS` and `VLV2LS` types are still separated by available position control. They can be combined into one custom type after defining the behavior for the missing terminator.

## 3. We analyze the remaining equipment

After the selection of signals and mechanisms, measuring containers, tanks with strapping and the installation in general remain. For them, we check which liability is not covered by the already allocated CM. We apply the criteria to a specific decision, and not as a formal list of properties for each line.

### D1 and D2 are composed of CM LVL2

Each measuring container has two valves and two level indicators. Together they represent one physical means of measuring a portion. A separate object is justified by its own "full / empty" state, set and empty permission conditions, equipment diagnostics, and the same basic behavior of two instances.

We offer the composite type `DOSECM` with instances D1 and D2. It represents the basic management of the measuring container and its state. Detection and accounting of the fact of the completed portion can belong to this CM. Decisions to serve N portions for a specific tank, repeat an action, wait for a shared resource, or complete a recipe task belong to procedural coordination.

So a D1/D2 does not become a EM just by having two valves or internal transitions. They remain composed CM LVL2 without their own procedural control. Specific commands and the limit of basic behavior are defined in step 3.

### Common dosing unit — EM

It is necessary to provide both tanks with the ability to "give a specified number of doses of the component." For this, it is not enough just to group the states D1/D2: it is necessary to accept the quantity parameter, agree on the use of common equipment and the direction of delivery, organize repetition of doses and notify of completion or interruption.

This is limited assistive technology work; a completed batch of product is not prepared here. There is a custom usage limit, a required request-result interface, and procedural actions "add component 1" and "add component 2". According to these criteria, we offer the equipment `EMDozators` level EM unit. D1 and D2 are part of it. EM stands out because of this responsibility, not because of the aggregation of CM itself.

T1/T2 use the unit as a shared resource with exclusive use: the feed direction cannot correspond to two tanks at the same time. The right to use, setting the direction and actually performing the dosage are different conditions. Their contract is yet to be determined. The specific implementation of EM and allocation is not considered an out-of-the-box PFw2 capability.

We leave the `P1_VST1T2` switching valve directly in the technological cell: it is a common means of selecting the direction. The dosing unit uses it through the defined interface; we agree on the owner of the teams separately. Adding a valve to the EM would be another possible limit solution, but is not accepted for the current version.

### T1 and T2 with strap — Unit

In each tank, a complete cycle of processing a separate portion of the product takes place: collection, addition of components, heating, aging and draining. Each has its own recipe, has its own measurements and mechanisms, and the work of tanks can overlap in time. Everyone has the necessary local equipment and uses the services of a common dosing unit.

This justifies the two Unit level machines. Their limit is around the tank, its local equipment and the ability to handle the party. We do not assume complete independence of the tanks: recruitment is coordinated, and dosing requires a common resource. Assignment to Unit does not mean entering recipes or procedures inside CM valves and drives.

We do not add a separate EM only for combining local valves, a heater and agitator: no independent auxiliary procedural service for it was found in the task. If such responsibility appears at step 3, the decision can be revised.

### Installation in general — Process Cell / work center

The installation includes equipment for obtaining the finished product in one or two batches and coordinating two units with a common unit. Within the scope of the example, it is presented as a technological cell Process Cell, that is, a batch work center. We do not add requirements for separate MES-planning or KPI from this conclusion.

## 4. Decomposition result

The resulting role structure is shown in Fig. 1. This is a warehouse of equipment; procedures use it through interfaces and are not branches of this tree.

```text
PREP — preparation unit, Process Cell / Work Center
├── T1 with local equipment — Unit
│   ├── T1_VSLD — CM LVL2, VLV2LS
│   ├── T1_VSUNL — CM LVL2, VLV2LS
│   ├── T1_VRHEA — CM LVL2, VLVHEAT
│   ├── T1_SCMIX — CM LVL2, MIXDRV
│   └── level and temperature measurements — CM LVL1
├── T2 with local equipment — Unit, similar composition
├── EMDozators — shared EM
│   ├── D1 — composite CM LVL2, DOSECM
│   │   ├── D1_VSLD — CM LVL2, VLV1LS
│   │   ├── D1_VSUNL — CM LVL2, VLV1LS
│   │   └── high- and low-level switches — CM LVL1
│   └── D2 — composite CM LVL2, DOSECM, similar composition
└── P1_VST1T2 — CM LVL2, VLV2LS, shared feed direction
```

Figure 1. The working result of the decomposition of the preparation unit.

Each mechanism CM contains its CM LVL1 technological signals, abbreviated in the tree. Level and temperature measurements belong directly to the Unit and may be used by its logic through the agreed LVL1 interface. No CM LVL2 is required merely to forward these values. Use by procedural elements requires defined access, quality evaluation and diagnostic responsibility. Valve and drive signals remain the responsibility of their respective CM LVL2. The [LVL1 access rules](../cm/lvl1_en.md#direct-use-of-technological-variables) also identify required ENBL, forcing and aggregation work for other owners; this example does not establish that those services are ready.

In addition to 13 CM mechanisms, we get two folded CM measuring containers, two Unit and one EM. Composite CM and their subordinate mechanisms remain on the same LVL2. This is the number of role objects of this variant; they do not yet specify the full list of FB or statistical counting rules.

### Information equipment

Figure 1 stores the overview of the structure. In the 3 table, each instance of equipment has a separate row so that its designation, role, ownership, and type can be transferred to masterdata. `PREP` is proposed as the working designation of the entire installation. The absence of a parent in its line represents the upper limit of this example, not the absence of a plant belonging in production.

Table 3. Information about equipment and its belongings in a demonstration example.

| Designation | Name | The role | Parent object | type |
| --- | --- | --- | --- | --- |
| `PREP` | Cooking setting | Process Cell / work center | — | `PREPCELL` |
| `T1` | 1 tank with local binding | Unit | `PREP` | `TANKUNIT` |
| `T2` | 2 tank with local binding | Unit | `PREP` | `TANKUNIT` |
| `EMDozators` | Joint dosage installation | EM | `PREP` | `DOSEEM` |
| `D1` | The measured capacitance of the 1 component with a strap | Folded CM LVL2 | `EMDozators` | `DOSECM` |
| `D2` | The measured capacitance of the 2 component with a strap | Folded CM LVL2 | `EMDozators` | `DOSECM` |
| `T1_VSLD` | Basis set valve in T1 | CM LVL2 | `T1` | `VLV2LS` |
| `T1_VSUNL` | Drain valve T1 | CM LVL2 | `T1` | `VLV2LS` |
| `T1_VRHEA` | T1 heating valve | CM LVL2 | `T1` | `VLVHEAT` |
| `T1_SCMIX` | Agitator drive T1 | CM LVL2 | `T1` | `MIXDRV` |
| `T2_VSLD` | Basis set valve in T2 | CM LVL2 | `T2` | `VLV2LS` |
| `T2_VSUNL` | Drain valve T2 | CM LVL2 | `T2` | `VLV2LS` |
| `T2_VRHEA` | T2 heating valve | CM LVL2 | `T2` | `VLVHEAT` |
| `T2_SCMIX` | Agitator drive T2 | CM LVL2 | `T2` | `MIXDRV` |
| `D1_VSLD` | Set valve D1 | CM LVL2 | `D1` | `VLV1LS` |
| `D1_VSUNL` | Drain valve D1 | CM LVL2 | `D1` | `VLV1LS` |
| `D2_VSLD` | Set valve D2 | CM LVL2 | `D2` | `VLV1LS` |
| `D2_VSUNL` | Drain valve D2 | CM LVL2 | `D2` | `VLV1LS` |
| `P1_VST1T2` | Common tank selection valve | CM LVL2 | `PREP` | `VLV2LS` |

In table 3 we get 19 instances of equipment, including the work center; signals CM LVL1 are listed separately in table 1. The name register of the signals and their connections to the interfaces are completed during the work on the step 3. Possible additional objects LVL2 to represent measurements in procedural logic are not yet included in this information as agreed.

### Information of types and instances

Table 4 table summarizes all equipment types of this variant, including the composite CM, EM, Unit and cell. The same type T1/T2 or D1/D2 follows from the same purpose and equipment; Each instance's recipes, signals, and state are unique.

Table 4. Summary list of types and instances belonging to them.

| Type designation | Name and purpose | Characteristic properties | Specimens |
| --- | --- | --- | --- |
| `PREPCELL` | Technological preparation cell | Coordination of two units with a common unit; general procedural representation is being developed | `PREP` — 1 |
| `TANKUNIT` | Apparatus for batch preparation | Local mechanisms, level and temperature, separate recipe, use of a common unit | `T1`, `T2` — 2 |
| `DOSEEM` | Common dosing unit | Two stacked CM measuring containers; execution of auxiliary work with a given number of doses and coordination of the resource | `EMDozators` — 1 |
| `DOSECM` | Measured capacity with basic control | Two valves, upper and lower levels, filling/emptying states and the fact of the completed portion; without own recipe task N servings | `D1`, `D2` — 2 |
| `VLV2LS` | Two-position valve with two confirmations | Position management and control; the technological content of the items is specified for the instance | `T1_VSLD`, `T1_VSUNL`, `T2_VSLD`, `T2_VSUNL`, `P1_VST1T2` — 5 |
| `VLV1LS` | Two-position valve with closing confirmation | Only one terminal; behavior in the absence of confirmation of discovery needs to be defined | `D1_VSLD`, `D1_VSUNL`, `D2_VSLD`, `D2_VSUNL` — 4 |
| `VLVHEAT` | Heating valve | Opening task 0–100%, position feedback is not set | `T1_VRHEA`, `T2_VRHEA` — 2 |
| `MIXDRV` | Stirrer drive | The same purpose; the composition of signals and modes are still being clarified | `T1_SCMIX`, `T2_SCMIX` — 2 |

All type designations in the 4 table are working designations for this example. `PREPCELL`, `TANKUNIT`, `DOSEEM` and `DOSECM` still need to define contracts; we do not assume the availability of ready-made FB with such names.

### Sharing links

Assets from table 3 do not replace usage relationships. We also make them separate entries: one line per connection without duplicating equipment instances.

Table 5. Connections for the use of common equipment.

| The consumer | equipment | Purpose of communication | Terms of use |
| --- | --- | --- | --- |
| `T1` | `EMDozators` | Submission of components for a batch in T1 | Exclusive provision of the unit; the request and release contract is still being worked out |
| `T2` | `EMDozators` | Submission of components for a batch in T2 | Exclusive provision of the unit; the request and release contract is still being worked out |
| `EMDozators` | `P1_VST1T2` | Selection of the direction of supply to the current consumer tank | Confirmation of the desired position; the owner of the teams and the terms of the switch are still being worked out |

Tables 3–5 are table artifacts of the decomposition result. They prepare records of equipment, types and relationships for masterdata; the names of the columns here explain the content and do not approve the universal scheme of the tables. The format of identifiers, ownership and usage fields, and the representation of EM/Unit are agreed in a separate contract. The update of the solution should be simultaneously displayed in fig. 1, in information and in their presentation in masterdata.

## 5. Comparison with the old example and further data

The resulting structure matches the main decomposition result of the old demo example: Process Cell, two Unit tanks, a shared EM dispenser, two stacked CM measuring containers, and a separate shared diverter valve. The basis is the described work of equipment; the ready-made software contract of the old version is not inherited from this correspondence.

In the old description, all nine discrete valves are assigned to one adjustable type. In our version, the difference between one and two endings is represented by two types; at step 3, we check the possibility of a joint contract. Also, in PFw2, we clearly maintain the boundary between the basic management of the measuring capacity, the accounting of the fact of the portion and the procedure for the execution of the given number of portions. We do not transfer the old wording about the calculation of doses in CM as a right to place a prescription procedure in it.

Masterdata can already record types, instances, role and ownership, known signals and usage relationships. Mandatory fields and representations of EM/Unit still belong to the negotiated contract. On [steps 3](03_interfaces_and_behavior_en.md) define interfaces, parameters, behavior, team owners and access to shared resources; in [section 4](04_project_data_en.md) compile and verify the results for deployment.
