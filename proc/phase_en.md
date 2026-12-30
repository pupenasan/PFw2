[PFw2](../README.md) > [Procedural control](README_EN.md) > [Entity list](program_entities_en.md)

# Equipment phase—building a process algorithm

[English](phase_en.md) | [Українська](phase_uk.md)

> [Equipment procedural control contract](README_EN.md). Recipe control and routing are deferred.

## Purpose and use

A phase performs a complete process task: receiving material, cleaning, feeding product to a receiver, or dispensing a portion. Its description allows the process engineer, operator, and developer to share an understanding of startup, results, and responses to deviations.

An equipment phase has separate internal memory, external representation, and application parameters. A recipe or operator request starts the work, while actual equipment states confirm its result. The numeric representation and fields of the educational Batch CMD/STA/MODE interface are not identical to this contract.

**Status.** Description of an existing component; the example was checked by static analysis of the export dated 12 November 2026.

## Data and interface

Table 1. Phase interfaces.

| Part | Purpose |
| --- | --- |
| `ENBL` | Required for `START`, `RESUME` and `RESTART`. Does not affect `PAUSE` or `RESET`. |
| CFG: PROC_CFG | Separate instance memory with commands and states. |
| HMI: PROC_HMI | Operator commands, state, step, time, and application values. |
| PARA1: PRC_PARA4 or a specialized type | Process setpoints with documented units. |
| CM, PATH, ROUTE | Equipment and flow models used by the phase. |

## Behavior

First, route selection, equipment states, usage rights, and auxiliary processes are checked. The STARTING, RUNNING, PAUSING/PAUSED, HOLDING/HELD, RESTARTING, COMPLETING, and STOPPING algorithms then generate actions and confirmations. PROC_MACH is called last. Some phases may also perform process actions in IDLE, such as local packaging support subject to explicit permissions. Document this rather than treating idle operation as an unconditional absence of commands.

## Application rules

Process every instance cyclically regardless of its active state. Unambiguously bound global objects are acceptable for a single project-specific phase; for a reusable type, pass different bindings through the interface. Do not add formal arguments that have no process meaning.

Select ROUTE before work begins. Once all required PATH resources have been allocated, the phase establishes the direction; loss of ESTABLISHED during execution causes the defined response—HOLDING under the transport example's rules. Do not arbitrarily restore direction while flow is active.

The phase issues commands through CM and waits for actual CM states. For a three-position gate, the application rules prescribe OPEN70 → OPND70 confirmation → OPEN30 → OPND30 confirmation if the mechanics require it; the phase must not depend on the physical percentage of a particular design's upper position. The base CM also monitors its mechanical constraints.

A hopper/silo is the boundary between inlet and outlet operations; the outlet valve is a separate CM. The main flow starts the process machine through its sequencer, while recirculation does not automatically receive the same start/stop rights. For shared transport, define direction, start rights, stop rights, and dependencies on other users. In the example, the direct flow may complete independently, while the recirculation phase checks for a direct-flow user before STOP and does not wait for STPD if that user still needs the equipment.

## Implementation example

### Process policies of the verified application

By default, stable states do not execute a typical start or stop sequencer for all equipment. A special action, such as resuming feed from PAUSED or local packaging, must be explicitly described. Normal startup belongs to STARTING/RESTARTING; normal completion belongs to COMPLETING. After a short indication delay in COMPLETE, the application phase generates RESET and returns to IDLE without manual confirmation of normal completion; this is a phase policy, not an automatic PROC_MACH rule. STOPPED/ABORTED persist until operator action, except for explicitly documented exceptions.

In this example, PAUSING means a temporary process-flow restriction with possible automatic recovery. HOLDING applies when external ENBL, confirmed allocation, readiness, established direction, required equipment, or an auxiliary process is lost. Initial resource waiting in STARTING differs from losing an already confirmed condition. ESTABLISHED is monitored continuously after the route has been assembled. Each project defines how each phase responds to loss of `ENBL`. The `PROC` core does not automatically request `HOLD`.

In PAUSING/PAUSED, do not require every STRTD/OPND if the pause itself normally stopped an actuator or shut off flow. Monitor components that must keep running, along with usage rights, readiness, blocking, and established direction. RESTARTING does not assemble the route again; loss of prerequisites returns execution to HOLDING/HELD.

Under the application rules, HOLDING normally reuses the COMPLETING completion sequencer but ends in HELD. An explicitly documented exception is allowed for a parallel supporting phase: close only its own feed without stopping shared transport. STOPPING is a separate abnormal stop, while ABORTING is an operator escape from a stuck sequence without equipment control. Automatic protective responses must not substitute ABORT for HOLD.

### Flow and horizontal dependencies

Serially connected phases without intermediate buffering coordinate feed according to the immediately downstream phase's state. Its PAUSING/PAUSED indicates a temporary inability to accept product; the upstream phase shuts off its own feed and resumes when the downstream phase recovers. The downstream phase does not send PAUSE/START/RESUME to the upstream phase or wait for its confirmation. This creates a restriction cascade toward the source without requiring knowledge of every upstream phase.

A mandatory horizontal dependency has different semantics: the main phase may send it START and wait for the required equipment to operate. Loss after the first confirmation causes HOLD. Each phase monitors only its immediate dependencies; intermediate phases handle their transitive dependencies. Under the example's general rule, completing the main phase does not automatically stop the dependent phase.

Mandatory aspiration requires explicit confirmation conditions. The project also has a specific exception for transport crossing two zone boundaries: requests go to both zones without necessarily waiting for their confirmations in STARTING. Document this difference for the particular algorithm rather than declaring one universal policy. `PHREQ_ASPIRATION` itself remains a project-specific function.

### Completion with cleaning

Two verified phases implement the application command `HMI.CMD=16#0501`, allowed from RUNNING/PAUSED. It does not add a CLEANING state to PROC_MACH: the phase starts a special COMPLETING branch with base 14100, while normal completion uses 14000. The command is decoded before the engine; the selected route is fixed and allocation is retained until work ends.

The algorithm stops normal feed, confirms product absence, and performs the route-specific residual-discharge actions and verification dwell. Product reappearance cancels confirmation and restarts the absence dwell. The range 14100…14199 is a convention of this extension, not a system requirement for all phases.

For the drum feeder, the example has a type-specific cleaning command through `C.CMD.OPEN`; this is not a universal valve-open command. The phase does not write HMI.CMD or a physical CM signal. Normal completion/holding respects the `STA33` discharge permission; a fault or abnormal STOP must not wait for that permission. Cleaning completion also requires a consistent sequence: the low-level signal clears, then the machine's own gate closure is confirmed; renewed level detection resets the current confirmation. These details belong to the equipment-type contract, not the universal phase engine.

### Pause-algorithm fragment

The example reproduces the corresponding mechanism from the verified Machine Expert basis. Comments are shortened and ST formatting is consistent; process names in adapted fragments are illustrative. This text is not a compilation or execution report. The application must provide dependencies on types and services.

```st
// Адаптований фрагмент алгоритму паузи: подавання припиняється,
// а транспорт рециркуляції може продовжувати роботу.
IF CFG.STA.PAUSING THEN
    CASE CFG.STEP2 OF
        3000:
            SourceGate.C.CMD.CLOSE := TRUE;
            Separator.C.CMD.STOP := TRUE;
            PROC_TRANS_A(
                COND := SourceGate.C.STA.CLSD AND Separator.C.STA.STPD,
                TOSTEP := 1, CFG := CFG, HMI := HMI);
        ELSE
            CFG.STEP2 := 3000;
            CFG.T_STEP2 := 0;
    END_CASE
END_IF

// Інші стани фази обробляються до цього виклику.
PROC_MACH(ID := ID, CFG := CFG, HMI := HMI);
```

## Particulars and boundaries

This is a fragment of a real separation-phase structure with illustrative CM names, not a complete standalone type. PAUSED does not mean all equipment is stopped. ABORT and completion of the state machine do not prove that actuators are in a safe state. Auxiliary aspiration requests remain project logic; PHREQ_ASPIRATION is not a framework component.

[Memory](proc_cfg_en.md), [engine](proc_mach_en.md), [sequencers](sequencers_en.md), [parameters](prc_para4_en.md).

## Verification

Criteria and procedures for this component are given in the [procedural-component test plan](../tests/procedural_components_en.md). Integration scenarios are in the [general plan](../tests/procedural_control_en.md). No runtime checks were performed while preparing the description.
