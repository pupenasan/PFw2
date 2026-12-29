[Center for software development using PFw2](README_EN.md)

# 7. Operation and modification

[English](07_operation_and_changes_en.md) | [Українська](07_operation_and_changes_uk.md)

> **Deferred.** Final agreement on [the scope of the lifecycle method](README_EN.md) is pending.

During maintenance, it is necessary to understand the state of objects and maintain consistency of requirements, project data, program and operator representation after changes.

**Status: working structure; a specific change scenario has not yet been selected.**

## Input data

We use a proven application, its data, documentation and [inspection results](06_verification_and_commissioning_en.md). For diagnosis, we rely on [object interfaces](../general/object_data_and_exchange_EN.md), [states and statistics of PLC](../runtime/plc_statistics_en.md) and component descriptions.

## Iteration entry options

- There is a message about a malfunction: we are clarifying the conditions of manifestation and a correction is required.
- There is a new operational need: we form a change task and define its dependencies.
- There are library, generator, or hardware updates: Applicability is evaluated and rechecks are required.

The change triggers the desired types of work from this manual, and not necessarily a complete repetition of all descriptions. We associate the agreed result with the actual control state of the system.

## Solutions and actions by example

It is necessary to describe the use of states, alarm and service view to find the reasons for the unexecuted command. Next, choose one setup change and walk it through requirements, model, interfaces, data, implementation, and validation.

For name changes, we take into account the consequences for identification and external relations [naming rules](../general/naming_EN.md). The procedure for updating data and components and returning to the previous version should be described after choosing a platform.

## The result

We should receive an updated set of data, programs and documentation, an explanation of the impact of the change and the results of the necessary re-checks. We show a return to previous works for a specific scenario, starting with [requirements](01_requirements_en.md).

## Questions for processing

You need to choose the change scenario, the version accounting method, and the amount of rechecking. The inclusion of plant decommissioning in the recommendations is considered separately.
