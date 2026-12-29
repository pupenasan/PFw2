[PFw2](../README.md) > [procedural control](README_EN.md) > [List of entities](program_entities_en.md)

# PROC_CFG — internal phase data

[English](proc_cfg_en.md) | [Українська](proc_cfg_uk.md)

> **Deferred.** Final agreement on [the scope of procedural, recipe and coordination control](README_EN.md) is pending.

## Purpose and use

The structure stores the state of one equipment phase between cyclic calls. It combines RAM, program commands, settings and service data. Each independent phase requires its own instance.

The equipment phase has separate internal memory, external representation, and application parameters. A recipe or operator request starts the job, and the actual states of the equipment confirm its result. The numerical representation and fields of the training Batch interface CMD/STA/MODE are not identical to this contract.

**Status.** Description of the available component; example tested by static analysis of export from 12 November 2026.

## Data and interface

Table 1. Fields `PROC_CFG`.

| field | type | Content and terms of use |
| --- | --- | --- |
| `ID` | `UINT` | Instance identifier; PROC_MACH records the value of argument ID. |
| `CLSID` | `UINT` | Inherited designation; the driver records 16#3000. Not a general typification of PFw. |
| `STA` | `STAPRC` | Internal logical signs of states, modes and permissions; see STAPRC. |
| `CMD` | `CMDPRC` | Program commands and conditions for completion of state algorithms; see CMDPRC. |
| `PRM` | `PRMPRC` | Permits for time checks and reserve positions; see PRMPRC. |
| `STEP1` | `UINT` | Life cycle status code. Zero is initialization. |
| `STEP2` | `UINT` | Technological logic step; accepted grouping by thousands of states. |
| `T_STEP1` | `UDINT` | Accumulated time RUNNING, ms; reset in IDLE and HELD. |
| `T_STEP2` | `UDINT` | Time of the current step, ms; is reset on transition and in IDLE. |
| `T_DELAY` | `UDINT` | Available time setting field; its specific consumer and application are determined by the algorithm, not by the type itself. |
| `TMIN` | `UDINT` | Minimum execution time, ms, with AMINENBL permission. |
| `TMAX` | `UDINT` | Maximum execution time, ms, with permission AMAXENBL. |
| `T_PREV` | `UDINT` | Default second time base value TQ for PROC_MACH; it is not duration in ms. |
| `ROUTE_NMB` | `UINT` | The number of the selected route option in the application phase; not universal ID ROUTE. |

## Behavior

The application logic reads the state, executes the step, and forms the queries in the CMD; PROC_MACH changes life cycle, status and time. HMI receives only the agreed part through PROC_HMI. Changing STEP2 manually requires a coordinated reset of the time and compliance of STEP1.

## Application rules

Do not copy the entire structure to persistent storage as configuration. Do not transfer the same memory to two independent phases. Route selection is allowed in specified states, usually in IDLE; changing the selection during active work requires a separate algorithm.

## An example of implementation

The example reproduces the corresponding mechanism of the proven basis of Machine Expert. Comments shortened, design of ST agreed; technological names in adapted fragments are conditional. This text is not a compilation or execution protocol. Dependencies on types and services must be provided by the application.

```st
TYPE PROC_CFG :
STRUCT
    ID : UINT;
    CLSID : UINT;
    STA : STAPRC;
    CMD : CMDPRC;
    PRM : PRMPRC;
    STEP1 : UINT;
    STEP2 : UINT;
    T_STEP1 : UDINT;
    T_STEP2 : UDINT;
    T_DELAY : UDINT;
    TMIN : UDINT;
    TMAX : UDINT;
    T_PREV : UDINT;
    ROUTE_NMB : UINT;
END_STRUCT
END_TYPE
```

## Features and limits

A verified driver does not represent an independent abstract TASK context and refers to common PLC services. The first scan is not a one-size-fits-all recovery of an arbitrary stored step.

[Life cycle](proc_mach_en.md), [status](staprc_en.md), [teams](cmdprc_en.md), [HMI](proc_hmi_en.md).

## Checks

The criteria and procedures for this component are given in [the plan of inspections of procedural components](../tests/procedural_components_en.md). Integration scenarios — in [in general](../tests/procedural_control_en.md). Runtime checks were not performed during description preparation.
