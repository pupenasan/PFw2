# VLVD framework example

## Scope and status

Human description: `cm/vlvd_uk.md`. VLVD illustrates a discrete two-position valve/gate as CM LVL2. It is a behavioral description, not a complete integrated library or evidence of runtime tests. Read [../lvl2-equipment.md](../lvl2-equipment.md), [../equipment-state-machines.md](../equipment-state-machines.md) and [valve-two-position.md](valve-two-position.md). The type-specific description takes precedence over generic assumptions.

## Configurations and interface

Distinguish a single-output actuator returning on de-energization from separate open/close outputs. Output count alone does not determine pulse versus held behavior. Support only explicitly configured combinations of two, one or no end switches.

Descriptive roles: COPN/DQVAR, optional CCLS/DQVAR, optional SOPN/SCLS as DIVAR. Do not invent a physical RDY absent from the actual interface. Keep core, target, output/sensor configuration, movement settings and timers per object. Use matching dummy for absent signals; real unused signals retain LVL1 diagnostics/service visibility.

## Documented control and states

Commands are OPEN/CLOSE, mode selection, ACK and permitted unblock. Define optional TOGGLE for unknown position before use. In the base example simultaneous OPEN/CLOSE are rejected with conflict indication. Blocking takes precedence over movement; a new command is required after unblock or return from local control.

For two outputs ensure mutual exclusion, define reversal dead time where required, and specify output hold/release at target according to the hardware. Do not assume both outputs can be removed on arrival. For one-output spring return, removing COPN produces physical return, not a guaranteed stop. Define the configured block reaction from the actual circuit; the description intentionally does not invent a universally safe position.

Operational states: initialization/unknown, closed, opening, opened, closing, and intermediate idle where physically meaningful. Prioritize invalid/conflicting evidence, then valid arrival, active movement and intermediate position. Initial absence of both switches is not automatically a fault. Invalid required feedback cancels the request, invokes configured output reaction and publishes invalidity. Incompatible switches active together do not confirm both end positions.

One switch being inactive does not prove the opposite position. With no switches, a travel-time estimate must be marked calculated, never measured confirmation; absent-switch timeouts are disabled. Distinguish local movement from unauthorized remote movement according to the source/mode contract. Publish mode, BLCK and alarms independently from operational state.

## Diagnostics, exchange and simulator

Causes: failed open/close, incompatible switches, unexpected position change, service signal faults. Start movement checks at actual corresponding control; use independent opening/closing seconds, boundary `elapsed >= limit`, explicit enable (zero is immediate, not disable). Timeout does not establish success. Define output reaction, latch/reset and retry permissions. ACK cannot command movement or hide active causes.

Count accepted moves, confirmed arrivals and new alarm events separately. Define reset/persistence. HMI exposes target, outputs, direction, intermediate/unknown/invalid states, actual versus calculated position, signal quality/forcing/use and causes. Parameter mapping covers declared configuration/time settings with validation and a defined application point, especially during motion; not arbitrary step writes.

The separate mirrored-interface simulator evolves a physical position from COPN/CCLS and elapsed time; a one-output configuration includes return on de-energization. Derive switches from modeled position and support jam/sensor failure. Do not derive movement from the main engine's private step.

## Verification

Detailed plan: `tests/lvl2_examples_uk.md`, VLVD scenarios. Verify output exclusivity/reversal, configured holding/spring return, every sensor combination, missing versus bad sensors, intermediate initialization, timeout/retry/ACK, local movement and model feedback. Old ACT layouts, PRM bits, command numbers and HMI addresses require explicit migration, not automatic reuse.


## ST source and graph contract

A minimal implementation is now included: [types.st](examples/types.st), [common.st](examples/common.st), [vlvd.st](examples/vlvd.st). The self-contained dependency snapshot is [core.st](examples/core.st); reuse compatible project core types instead of importing duplicates; declarations must be adapted to the platform import format. Full handler text is also shown in the human type document. Source files here are canonical. Compilation and runtime validation have not been performed. The example implements a subset of the broader type description.

EX_VLVD implements single-output spring return or mutually exclusive held outputs, optional end switches, reversal dead time, latched movement timeouts and command conflict. No pulse protocol or calculated arrival without switches is implemented. Its human document uses one fixed-layout SVG: all directed transitions between states 1–4 are inside a dashed grouping frame; common edges from/to the frame encode transitions to/from 0 and 5 for every contained state, with target selected by guard. The frame adds no stored state. The complete guard table applies from any current state: invalid/conflicting signals -> 0; valid opened -> 2; else closed -> 1; else remote direction 1 -> 3; direction 2 -> 4; else -> 5. Output direction is calculated after block/reversal. End switches take precedence over active direction, so movement timing is tied to control, not exclusively to the operational step.

All object history is in EX_*_DATA. INIT is per object; DT_MS is actual elapsed milliseconds. EX_STATE performs direct selection rather than using TRANS/MachEngFN, changes P0 only on a different number and resets state time only then. Time/counters saturate at 2,000,000,000; settings must fit this range. ACK_TO_IO must reach every intended signal before the next LVL1 processing, even though consumed core commands have been cleared. HMI/packed I/O, parameter buffer, simulator and persistence require an adapter and are not complete in these minimal handlers.
