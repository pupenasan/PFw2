[PFw2](../README.md) > [procedural control](README_EN.md) > [List of entities](program_entities_en.md)

# Programs for cyclic processing of procedures and routes

[English](cycle_programs_en.md) | [Українська](cycle_programs_uk.md)

> **Deferred.** Final agreement on [the scope of procedural, recipe and coordination control](README_EN.md) is pending.

## Purpose and use

Calling programs ensure that each instance is serviced each cycle and in a predictable order. This is necessary for single-cycle instructions, HMI, and temporary memory.

The equipment phase has separate internal memory, external representation, and application parameters. A recipe or operator request starts the job, and the actual states of the equipment confirm its result. The numerical representation and fields of the training Batch interface CMD/STA/MODE are not identical to this contract.

**Status.** Description of the available component; example tested by static analysis of export from 12 November 2026.

## Data and interface

Table 1. Organizational programs of the example.

| The family | Function |
| --- | --- |
| PROC_PLC1/2 | Unconditional call of configured equipment phases. |
| PATH_PLC* | Start of aggregates, contributions CM, applied passage conditions and publication PATHHMI. |
| ROUTE_PLC* | Calling groups of paths and formation of formations, states and allocation of routes. |

## Behavior

In the tested application, the main loop handles inputs, routes, phases, interlocks, CM, and outputs. As a result, the phase command can be consumed by CM in this pass, and the new physical state comes from subsequent inputs. The simulation program also calls the corresponding procedural and routing programs; presence in two shells does not mean simultaneous dual service.

## Application rules

Call all independent phases without the condition of their activity. Nested calls of grouping programs and auxiliary functions do not mean nested execution of equipment by role hierarchy. The same instance should not be received by two loop owners. Various tasks/PLC require an explicit exchange with a check of the relevance and delivery of the commands.

## An example of implementation

The example reproduces the corresponding mechanism of the proven basis of Machine Expert. Comments shortened, design of ST agreed; technological names in adapted fragments are conditional. This text is not a compilation or execution protocol. Dependencies on types and services must be provided by the application.

```st
// Фрагмент фактичного порядку головної програми прикладу.
INPUTS1();
ROUTE_PLC1();
PROC_PLC1();
INTERLOCK_PLC1();
EQ_PLC1();
OUTPUTS1();
```

## Features and limits

The fragment is not a complete main program: PLC-services are served before it, and exchange and diagnostics can follow. An external command written after the consumer will be read only in the next cycle. Exporting bodies POU is not a substitute for checking the actual task configuration.

[Containers](containers_en.md), [path aggregation](path_aggr_init_en.md), [route aggregation](route_aggr_init_en.md).

## Checks

The criteria and procedures for this component are given in [the plan of inspections of procedural components](../tests/procedural_components_en.md). Integration scenarios — in [in general](../tests/procedural_control_en.md). Runtime checks were not performed during description preparation.
