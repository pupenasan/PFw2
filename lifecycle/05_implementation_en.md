[Center for software development using PFw2](README_EN.md)

# 5. Implementation of the application

[English](05_implementation_en.md) | [Українська](05_implementation_uk.md)

> **Deferred.** Final agreement on [the scope of the lifecycle method](README_EN.md) is pending.

Agreed objects, interfaces and design data receive programmatic and operator representation.

**Status: working structure. [Machine Expert](../platforms/machine-expert/README_EN.md) is the first platform selected for reproducing the shared example; its self-contained package and imports are still in preparation.**

## Input data

Needed [object contracts](03_interfaces_and_behavior_en.md), [project data](04_project_data_en.md), implementation environment and applicable components of PFw. The general basis is in [manual](../guide/README_EN.md).

Physical exchange requires matching results [layout of PLC and hardware bindings](hardware_configuration_en.md). If they are still being worked out, we separate the work with the agreed simulated signals from the unfinished connection of the real I/O.

## Iteration entry options

- There is a contract of the type: we implement one component, its imitator or HMI representation.
- There are ready-made components and fragment data: we integrate instances or one technological action.
- There is a change to the existing application: we implement it together with the necessary dependent changes.

PLC and HMI can be developed in parallel with an agreed interface. Completion of the entire hardware configuration is not required to verify the logic with the agreed mock.

## Solutions and actions by example

It is necessary to build signal processing [LVL1](../cm/lvl1_en.md), handlers equipment for [by the rules of LVL2](../cm/lvl2_en.md), applied algorithms for preparation and coordination of dispensers and HMI.

We consider the service base according to the descriptions [HAL](../general/platform_abstraction_EN.md), [TASKFN and PLCFN](../runtime/plcfn_en.md) and [aggregation of states](../runtime/eq_to_plcstat_en.md). We agree the order of execution and interaction of program elements with their contracts; role nesting does not mean nesting handler calls.

LVL2 types are implemented for an example or taken from an additional library if it is available and appropriate for the task. Manual deployment and automated preparation of parts of the project can be separate routes for implementing the same solutions.

## The result

We need to get a reproducible application from an agreed set of data and components, and a description of the launch. We confirm the working capacity during [checks](06_verification_and_commissioning_en.md).

## Questions for processing

For Machine Expert, prepare the simulator project, whole-library import, adapted masterdata, both deployment routes and HMI scope. See the [platform section](../platforms/machine-expert/README_EN.md) for sequence and status. Reproduce the shared example for other platforms subsequently.
