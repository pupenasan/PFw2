[PFw2](../README.md)

# Life cycle of software development of control systems using PFw2

[English](README_EN.md) | [Українська](README.md)

> **Deferred.** The stages, deliverables and change management rules remain under review. This guide and its running example present a working method.

This is a practical guide to the development, implementation and maintenance of the PLC and SCADA/HMI programs. It explains the desired results, the organization of work and the use of PFw2. Technical works are considered at [demonstration installation](example_en.md) with tanks T1/T2 and dispensers D1/D2.

**Status: working version of the recommendations.** An iterative-incremental organization is adopted as a basis: we develop the system in parts, check the result and, if necessary, refine previous decisions. Contracts and example implementation are still being worked out.

## What do we get?

At the beginning of the project, we agree on the composition of the results and the method of their transmission. An approximate set is given in table 1.

Table 1. The main results of the development.

| The result | What is included in it |
| --- | --- |
| Software for PLC | Project, code and used components; hardware and exchange configuration |
| Software for SCADA/HMI | Project, screens, commands, alarm, archives and communication settings |
| Project data | masterdata equipment, signals, procedural elements and hardware configuration in the required volume |
| Documentation | Requirements, schematics, descriptions of interfaces and behavior, startup and maintenance instructions |
| Inspection materials | Plans and criteria, protocols of actual results, deviations and outstanding issues |
| Transmission kit | Agreed versions of projects, data and documentation, required dependencies, and deployment and recovery order |

We also store simulators, generators and supporting scripts if they are needed for playback or support. The report records the work performed and the verified result; having a test plan or example does not mean passing the test.

## What is needed for work

A description of the technological task, diagrams, information about equipment and signals, and device documentation are required. Inputs may come gradually; We write down gaps and assumptions clearly. Details — in [problem analysis](01_requirements_en.md).

The work requires competent participants, PFw2 and applicable libraries, PLC and SCADA/HMI environments, code and data storage, verification tools, and access to the appropriate equipment or simulator. Before starting, we agree on the scope, terms, available resources and limitations. LVL2 specific types are developed for the application or obtained from an optional library; PFw2 does not install a ready-made catalog of such types.

## Who is participating?

The customer and the technologist explain the required work and agree on the result. The hardware designer prepares connection and configuration; developers PLC and SCADA/HMI are the respective programs. The debugging and operation participants check the system and specify the requirements for its use. The development coordinator coordinates tasks, dependencies, changes, and readiness for handover.

One person can perform several roles. For a specific project, it is enough to clearly agree on who prepares, who checks and who approves each result.

## How to manage development

The following processes are combined in the development:

- **Technical:** requirements generation, design, implementation, integration, verification of compliance with requirements and confirmation of suitability for the task, deployment and support.
- **Management of works:** planning of iterations, allocation of responsibilities and resources, control of execution and approval of changes.
- **Ensuring consistency:** version and configuration management, masterdata and documentation management, audit results accounting.

These processes are repeated as the system develops. One iteration covers the work required for its task, such as adding a mechanism from signal refinement to verification on HMI (Fig. 1).

```mermaid
flowchart TD
    A["Select a task and expected result"] --> B["Perform the required work"]
    B --> C["Verify the result"]
    C -->|"Clarification or correction needed"| B
    C -->|"Result accepted"| D["Record the result and open issues"]
    D -->|"Next iteration"| A
```

Figure 1. Repetition of works in the process of iterative development.

Based on the results of the check, you can specify the task itself. The composition of documents and other artifacts may differ in different iterations: some are created for the first time, some are supplemented. The first iteration should be completed as soon as possible with a sufficient minimum of materials to obtain and check its result, without waiting for a complete set for all further work.

For each iteration:

1. Define the task and the expected result, the person responsible and the conditions of the inspection.
2. Find out what data, interfaces, components, and external connections are changing.
3. Perform the required technical work by updating the artifacts in a coordinated manner.
4. Check the result and record the actual conclusions and open questions.
5. Record the agreed control status or the list of necessary improvements.

**Control State** is a known set of compatible versions of PLC, SCADA/HMI, masterdata, required tools and documentation with test results and limitations noted. It can be intermediate; readiness for transfer or operation is assessed separately. Changing a generic component or generator requires evaluating the impact on all dependent instances.

## Working together throughout the life cycle

Multiple developers must work with agreed upon shared schemas, descriptions, repositories, and task lists. **masterdata is kept as the only up-to-date source of project data and the status of their processing.** Google Sheets is well suited for joint work; a specific editor is not a requirement of PFw2. Local exports are snapshots of the main source, changes to them are coordinated and returned to it.

A simple way of organizing work is a shared folder in Google Drive or a similar service for schemes, descriptions, projects and inspection results, supplemented by a shared list of tasks and a means of discussion. We agree on the folder structure, understandable file names, access rights and the location of relevant materials. If the team has the skills, GitHub/GitLab or similar platforms can be used to version code, discuss changes, and manage tasks. Means can be combined; it is important to clearly identify the primary storage location for each type of material and not to maintain multiple inconsistent copies.

We distinguish between proposed, agreed, implemented and verified. The updated masterdata record does not prove the change has been deployed. masterdata describe project information; software projects contain the implementation, and protocols contain the evidence of checks. In the control state, we link their editions, in particular, the version of the generator, if it was used.

## Where the technical works are described

This is a division by types of work to which we refer when a specific iteration is needed. The initial state can be different: a new task with incomplete data, a ready-made typical component, an existing program, or a problem detected during verification. You don't need to start with the first document every time and go through all the following ones. Each description lists the possible entry options; for iteration, we choose a limited result and write down what we leave for later.

Table 2. Types of works and their results.

| Document | The main result |
| --- | --- |
| [Demonstration installation](example_en.md) | Object and initial conditions of the example |
| [Problem analysis](01_requirements_en.md) | Features, modes, limitations and open questions are needed |
| [Equipment model](02_equipment_model_en.md) | Types, instances, ownership, usage, and known signals |
| [Interfaces and behavior](03_interfaces_and_behavior_en.md) | Type contracts, parameters, behavior and signal binding |
| [Summary of masterdata](04_project_data_en.md) | Validated accumulated data for manual or automated deployment |
| [Implementation](05_implementation_en.md) | Application PLC and SCADA/HMI |
| [Plant simulation](../examples/simulation/README_EN.md) | Process response and simulated feedback for checking the control sequence. |
| [Inspection and commissioning](06_verification_and_commissioning_en.md) | Test results and assessment of readiness for use |
| [Operation and modifications](07_operation_and_changes_en.md) | Coordinated maintenance and system updates |
| [PLC layout and hardware bindings](hardware_configuration_en.md) | List of I/O, Device configuration, channel and address map |

The rows of the table are navigation by types of work: we select the necessary work for the iteration task, perform it in parallel if there are appropriate inputs, and repeat as the solutions are refined. The I/O list and the PLC map can be received at the input, generated in parallel, or refined later. The hardware step has a flexible place in the work and rests on a separate [Device model](../general/device_model_EN.md).

Masterdata artifacts are accumulated already during analysis and design; section 4 summarizes them. Late changes bring us back to validating data and implementation. The data contract is given in [masterdata/](../masterdata/README_EN.md), equipment rules — in [Equipment models](../general/equipment_hierarchy_EN.md) and descriptions [LVL2](../cm/lvl2_en.md) and [LVL1](../cm/lvl1_en.md), procedures — in [proc/](../proc/README_EN.md). Detailed checks are stored in [tests/](../tests/README_EN.md).

Landmarks for working out the management of the residential complex — [processes and informational results of software engineering](../general/references_EN.md#software-development-life-cycle-and-management). This description adapts them to work with PFw2; the specific plan of the project is agreed upon by its participants.
