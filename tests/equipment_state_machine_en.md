# Equipment state-machine verification

[English](equipment_state_machine_en.md) | [Українська](equipment_state_machine_uk.md)




## Purpose and conditions

Verify a specific type's behavior against the [equipment state-machine description](../general/FSM_EN.md). Before running, record the type version, platform, call period and order, signal configuration, quality policy, command arbitration and timeouts. Use an agreed test environment with controlled signals and time base.

Observe: accepted command, held request, control output, current state, transition flag, timers, quality, alarm causes/latches and published HMI data. Restore the defined initial conditions before each independent scenario. Also retain multistep scenarios without resetting between actions.

## Type-contract scenarios

Table 1. Scenarios and verification criteria

| Scenario | Actions | Expected result |
| --- | --- | --- |
| Initial state | Begin processing stationary, running and unknown equipment | Contract-defined synchronization; zero memory alone does not prove stopped equipment |
| Every transition | Reproduce each condition from every permitted initial state | Next state and actions match the type table |
| State retention | Repeat calls without changing conditions | No repeated entry action or time reset |
| Conflicting conditions | Simultaneously activate permitted competing conditions/commands | Documented priority applies; output is unambiguous |
| Fast response | Change request and feedback between two calls | Permitted direct transition; no artificial intermediate-state delay |
| Cancellation | Cancel startup; start again during shutdown | Type-defined behavior; no output self-latch through status |
| Modes | Switch control source and supply local feedback | Commands accepted according to mode; mode does not replace physical state |
| Quality and configuration | Lose/restore quality, remove an optional signal, supply conflicting feedback | Explicit state/diagnostic policy; no false success |
| Timing | Check before, at and after timeout; repeated entry and a missed call | Units, comparisons and resets follow the contract |
| Alarms and ACK | Trigger timeout, remove the cause and acknowledge; repeat ACK with an active cause | Contract-defined latching and unblocking; ACK does not start equipment |
| Recovery | Reinitialize; restart from retained state | Reconciliation with actual equipment and defined request policy |
| Isolation and publication | Process two objects sequentially; observe HMI during transitions | Independent memory, consistent state number/flags and documented interaction latency |

For the existing driveFB example in `general/FSM.md`, enumerate all four C/R combinations for each state 0–4. Verify exactly the ten specified edges and state retention when no guard is true. Separately check state 2 with C and NOT R: the operational machine does not enter 4; another handler forms USTP. Quality must not introduce an invented universal Q gate into the graph. Modes, prestart and alarms are not additional nodes of this operational machine.

## Limits and report

Check the specific `MachEngFN` separately using the [common LVL2 elements plan](lvl2_common_en.md). Those checks do not prove that the technological transition table is correct. For equipment integration, also use the [CM LVL2 plan](lvl2_en.md).

Record version, initial conditions, timed sequence of commands/signals, expected and actual values, result and deviations. The presence of this plan does not establish executed runtime tests.
