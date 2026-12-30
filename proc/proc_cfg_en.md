[PFw2](../README.md) > [procedural control](README_EN.md) > [List of entities](program_entities_en.md)

# PROC_CFG — internal phase data

[English](proc_cfg_en.md) | [Українська](proc_cfg_uk.md)

> [Equipment procedural control contract](README_EN.md). Recipe control and routing are deferred.

## Purpose and use

The structure stores the state of one equipment phase between cyclic calls. It combines RAM, program commands, settings and service data. Each independent phase requires its own instance.

The equipment phase has separate internal memory, external representation, and application parameters. A recipe or operator request starts the job, and the actual states of the equipment confirm its result. The numerical representation and fields of the training Batch interface CMD/STA/MODE are not identical to this contract.

**Status.** Description of the available component; example tested by static analysis of export from 12 November 2026.

## Data and interface

The default `PROC_CFG` omits both `ID` and `CLSID`.

Table 1. Fields `PROC_CFG`.

| field | type | Content and terms of use |
| --- | --- | --- |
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

## Implementation example

**Historical note.** PFw1 provided for exchanging procedure parameters with SCADA/HMI through a buffer. The Machine Expert example below retains two `UINT` fields, `ID` and `CLSID`. The [PROC_MACH](proc_mach_en.md) engine copies its `ID` argument to `CFG.ID` and writes the same value, `16#3000`, to `CFG.CLSID` for every instance. No read of `CFG.ID` for buffer addressing was found in this example. It declares `PROC_BUF` but does not implement the exchange.

A project may extend `PROC_CFG` with either field independently. `ID` identifies an instance, for example when selecting the target of a buffer exchange or integrating with a batch system. `CLSID` identifies the class of a procedural element. To distinguish classes, define the class codes in the project and replace the fixed `16#3000` assignment.

The declaration below preserves the field layout of the earlier Machine Expert example.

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

[Life cycle](proc_mach_en.md), [status](staprc_en.md), [commands](cmdprc_en.md), [HMI](proc_hmi_en.md).

## Checks

The criteria and procedures for this component are given in [the plan of inspections of procedural components](../tests/procedural_components_en.md). Integration scenarios — in [in general](../tests/procedural_control_en.md). Runtime checks were not performed during description preparation.
