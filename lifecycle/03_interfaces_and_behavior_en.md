[Center for software development using PFw2](README_EN.md)

# 3. Definition of interfaces and behavior of objects

[English](03_interfaces_and_behavior_en.md) | [Українська](03_interfaces_and_behavior_uk.md)

> **Deferred.** Final agreement on [the scope of the lifecycle method](README_EN.md) is pending.

At step 2, we get equipment types and their instances. Here, for each type, we define a contract: what signals it receives and forms, what commands it accepts, what it reports on its state, what parameters it has and how it behaves.

**Status: working description of the design procedure; specific demo type contracts are still being worked out.** Software handlers and platform data structures are implemented on [steps 5](05_implementation_en.md).

## Input data

We use [requirements](01_requirements_en.md), [list of types and instances](02_equipment_model_en.md) and accumulated masterdata. A common basis is given [principles of LVL2](../cm/lvl2_en.md), [data and external exchange](../general/object_data_and_exchange_EN.md) and [signal processing LVL1](../cm/lvl1_en.md).

## Iteration entry options

- New type: we define the necessary contract of one mechanism according to the known requirements and equipment.
- Type from the additional library: we check the suitability of the contract and the required settings.
- Change or discovered problem: We refine the relevant part of the interface or behavior and evaluate the impact on consumers.

It is not necessary to complete all types of contracts at the same time. The agreed part can be transferred to the implementation and preparation of inspections, clearly indicating its limits.

## What do we mean by type

Table 1. Composition of the equipment type contract.

| Part of the contract | What needs to be described |
| --- | --- |
| Communication with the process | Purpose, direction and type of each signal, units and ranges, binding and behavior in the absence or invalidity |
| Control and monitoring | Commands, conditions for their acceptance, priorities of control sources, states, modes and information available to the operator |
| Parameters | Purpose, units, permissible values and rules for applying settings |
| Behavior | Functional elements, states and transitions, conditions for completion of actions, time control |
| Diagnostics | alarm, blocking, reactions to violations, acknowledgment and recovery |

Commands and states are specified together with the behavior, not independently of it. We draw up a detailed contract of the required type in a separate description, which we refer to from this route. The contract must be understandable without knowing the format of the masterdata tables.

## Application to the example

For `VLV2LS`, we are working on valve control and control of both positions, for `VLV1LS` — control of only the closed position. The absence of the "closed" signal does not replace the confirmation of full opening. The switching valve `P1_VST1T2` belongs to the same type as `VLV2LS`: for its instance, we define the correspondence of the positions to the directions "on T1" and "on T2", commands and limit switches. We do not introduce a separate type through three nozzles. For the heating valve and stirrer, we specify the composition of the interfaces according to the initial data and open questions. The type designations are the working designations of the example, not the names of the finished FB.

According to the results of these works, we check the division into types. If it is advisable to implement valves with different composition of limit switches with one adjustable type, we justify this decision and return it to the information of step 2.

For the assembled type `DOSECM`, we describe the basic commands of the measuring container, states of filling and emptying, interaction with two valves, diagnostics and the method of reporting the fact of the completed portion. Next, we separately define contracts for the use of `EMDozators` by two Units: request and release of a shared resource, parameter of the number of portions, direction of supply, result and interruption. For two units, we are working out the performance of the party according to the recipe. We clearly agree with the owner of the switch valve commands.

The sequence of preparation and execution of a given number of doses remains the procedural coordination of equipment. CM LVL1 and CM LVL2 do not get their own procedural control due to the presence of states, timers or a counter of completed portions. Role solutions of step 2 do not mean ready universal FB for EM or Unit.

After defining the signals of the interface, we connect them with the signals of specific instances and supplement the corresponding masterdata. The physical connection and the technological role of the signal remain different information.

This may clarify the previous listing of I/O. A completed map of channels and addresses is not yet required at this step; it is obtained or formed during a separate [layout of the PLC](hardware_configuration_en.md).

**PFw does not contain a ready-made list of LVL2 types.** Contracts are developed according to the framework principles. If the additional library already provides a suitable type, we check its compliance with the task contract and fix the necessary settings or deviations.

## Result and transmission further

At the output of the 3 step, we have the contracts of interfaces and behavior of types, a specified list of types and instances, definitions of interface signals, their connections and parameters in masterdata. Matters impeding the implementation of the contract must remain clearly marked.

U [section 4](04_project_data_en.md) compile and verify this result before deploying. On [steps 5](05_implementation_en.md) under contracts, we implement or adapt handlers, FB and data structures of the target platform. Contract descriptions and masterdata records by themselves do not imply the availability of ready-made software code.
