[PFw2](../README.md) > [Procedural control](README_EN.md) > [Entity inventory](program_entities_en.md)

# Route sequencers — equipment startup and shutdown

[English](sequencers_en.md) | [Українська](sequencers_uk.md)

> **Deferred.** Final agreement on [the scope of procedural, recipe and coordination control](README_EN.md) is pending.

## Purpose and use

A sequencer executes an agreed series of actions within part of a technological algorithm: give a startup warning, start mechanisms, wait for states and delays, or clear a transport path and stop it. It remains a helper function of the phase.

The material-flow model is separate from the active phase algorithm. A path collects the states of its part of the scheme; a route combines the required paths. These objects are needed where there is an independent aggregate state, direction selection or shared use, rather than for every physical segment.

**Status.** Description of an existing component; the example was checked by static analysis of the export dated 12 November 2026.

## Data and interface

Table 1. Sequencer data and results.

| Representation | Use |
| --- | --- |
| Phase step and time | STEP2/T_STEP2; in the checked ROUTE sequencers, binding can also use a global phase. |
| Route option number | Selects mechanisms and the technological branch. |
| CM commands and states | Form actions and check completion. |
| BOOL result or state-completion flag | Depends on the sequencer; do not substitute it for checking all phase conditions. |

## Behavior

A typical startup sequence gives a warning, checks the already established route and starts mechanisms with delays. For restart, the same sequence can use an offset range of RESTARTING steps. Shutdown first stops incoming material, lets downstream sections empty, and completes after confirmations.

## Application rules

For transport flow, start from the receiver toward the source and stop from the source toward the receiver. Check each step against its specific CM so that the aggregate state of the entire route does not create circular waiting for steps not yet performed.

Under the example rules, the phase sets divert gates after allocation in STARTING. Typical startup/shutdown/restart sequencers do not change direction. If a machine has its own technological work, the corresponding phase or special algorithm controls it. Do not require an intermediate PATH sequence for a path with a single drive.

## Implementation example

The example reproduces the corresponding mechanism of the checked Machine Expert basis. Comments are shortened and ST formatting is aligned; technological names in adapted fragments are illustrative. This text is not a compilation or execution report. The application must supply the required types and services.

```st
// Адаптований крок фактичного ROUTE-секвенсера запуску.
CASE localStep OF
    3:
        IF useReceiverConveyor THEN
            ReceiverConveyor.C.CMD.START := TRUE;
            PROC_TRANS_A(
                COND := ReceiverConveyor.C.STA.STRTD
                    AND (ReceiverConveyor.C.T_STEP1 >= 5000),
                TOSTEP := Phase.STEP2 + 1,
                CFG := Phase, HMI := PhaseHMI);
        ELSE
            PROC_TRANS_A(COND := TRUE, TOSTEP := Phase.STEP2 + 1,
                CFG := Phase, HMI := PhaseHMI);
        END_IF
END_CASE
```

## Specifics and limits

The checked separation sequencer also contains direction-setting commands in STARTING. This deviates from the responsibility split in the rules; it does not justify those commands in every sequencer. The 5000 ms value in the fragment is an example delay, not a general PFw constant. Exact step ranges and warning signals belong to the specific type contract.

[Phase](phase_en.md), [transitions](proc_trans_a_en.md), [residual PATH sequencers](path_ctrl_legacy_en.md).

## Verification

Criteria and procedures for this component are in the [procedural-component verification plan](../tests/procedural_components_en.md). Integration scenarios are in the [general plan](../tests/procedural_control_en.md). No runtime checks were performed while preparing this description.
