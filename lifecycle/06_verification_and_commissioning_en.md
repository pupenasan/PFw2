[Center for software development using PFw2](README_EN.md)

# 6. Inspection and commissioning

[English](06_verification_and_commissioning_en.md) | [Українська](06_verification_and_commissioning_uk.md)

> **Deferred.** Final agreement on [the scope of the lifecycle method](README_EN.md) is pending.

Inspections should confirm the compliance of the implementation with the requirements and the suitability of the application for the technological task.

**Status: working structure; tests of the new demonstration example were not performed.**

## Input data

Needed [requirements](01_requirements_en.md), object contracts, project data and [implementation](05_implementation_en.md). The organization of detailed inspections is described in [tests/README.md](../tests/README_EN.md).

## Iteration entry options

- There is a requirement or a contract: we prepare the criteria and test scenarios for code completion.
- There is a component or an integrated fragment: we check it in the agreed environment.
- There is a fix or a new connection: we repeat the relevant checks and evaluate the impact on adjacent functions.

Completion can be a tested component or scenario rather than commissioning the entire installation. In the protocol, we indicate the scope, environment and actual result.

## Solutions and actions by example

It is necessary to coordinate the sequence of checking the components, their interaction and the technological scenario T1/T2 with D1/D2. Particular attention needs to be paid to the different composition of valve position confirmations, the common direction of supply and reactions to failures.

Initial component plans: [LVL1](../tests/lvl1_en.md), [LVL2](../tests/lvl2_en.md), [common elements LVL2](../tests/lvl2_common_en.md), [PLCFN](../tests/plcfn_en.md), [state aggregation](../tests/eq_to_plcstat_en.md). The installation inspection plan must be prepared separately in `tests/` after detailing the requirements; these plans do not replace it.

We store detailed actions, initial conditions, and expected results in `tests/`. Here we explain the order of work and the desired results. The simulation does not confirm the physical connections and behavior of real equipment.

## The result

We need to get the results of checks, a list of deviations and a verified composition of data and settings for [escort](07_operation_and_changes_en.md). Demonstration start-up and commissioning of a real installation require a different amount of checks.

## Questions for processing

The scope of the simulation, the demonstration readiness criteria and the limits of the description of the actual commissioning still need to be agreed.

Use the [preparation plant](example_en.md) to trace physical tags to the [simulation interface](../examples/simulation/README_EN.md). Run the [plant verification scenarios](../tests/simulation/plant_en.md) before relying on simulated feedback.
