# VLVA framework example — analog positioner command

## Scope and status

Human description: `cm/vlva_uk.md`. VLVA illustrates a CM LVL2 valve with an analog command to a positioner, following the functional scope of the first-version VLVA. The positioner owns physical positioning. This is a behavioral description, accompanied by a minimal ST POU below, without runtime validation. Read [../lvl2-equipment.md](../lvl2-equipment.md) and [../equipment-state-machines.md](../equipment-state-machines.md).

Do not substitute [valve-positioner.md](valve-positioner.md): that pattern drives discrete COPN/CCLS with analog position measurement. It describes a different actuator arrangement, potentially relevant to a separate future example; it is not the analog-output VLVA implementation.

## Interface and data

Descriptive role names: required CPOS/AQVAR analog position command; optional POS/AIVAR measured position; optional SOPN/SCLS DIVAR end switches. Add other readiness/mode/fault inputs only if the actual interface has them. Use engineering position 0–100 percent in the example, with separate physical scaling/direction: zero percent does not imply zero channel current.

Store core, feedback configuration, manual/automatic requested setpoints, accepted effective setpoint, range limits, evaluation bands and timing per object. Requested setpoint, actual analog output and measured position are distinct. Forcing an output must not silently rewrite stored requested setpoint. Missing feedback never proves arrival.

## Documented control and evaluation

Manual source is HMI; automatic source is program. Local control and the effect of the remote analog output need an explicit circuit contract. Validate a numeric request, reject invalid values with diagnosis and limit the effective output to permitted process bounds; expose requested versus accepted differences. Do not assume bumpless tracking between manual/automatic setpoints.

Blocking/data-loss output behavior is a required configuration boundary: choose hold-last or a defined fault setpoint for the actual valve, including validity of holding. No universal zero-percent fault policy is specified. ACK/unblock do not themselves edit setpoint. Optional OPEN/CLOSE HMI commands select analog endpoint setpoints, never create discrete movement outputs.

With valid POS evaluate unknown/invalid, target reached and awaiting movement. Use absolute percentage-point bands `D_IN >= 0`, `D_OUT > D_IN`: enter reached at `ABS(POS-SP) <= D_IN`; leave at error `> D_OUT`; retain state between bands. On initialization/quality recovery enter awaiting if not within the arrival band. This hysteresis evaluates feedback and is not an external position controller.

A significant effective setpoint change re-evaluates error and timing. Define a separate significance band for restarting a move check; noise/continuous commands must not indefinitely restart a supposedly fixed-move timer. Tracking a continuously changing trajectory requires a separate contract. With no POS, analog arrival remains unconfirmed. End switches can independently confirm their endpoints; both absent during intermediate travel is normal, incompatible active switches are diagnostic. State axes for reached target and endpoints can coexist.

## Diagnostics, statistics and exchange

The old VLVA description explicitly had no technological alarm checks. Do not interpret this as removal of PFw2 service diagnostics, or claim modern checks were implemented historically. Explain invalid included signals, rejected requests and invalid configuration. Target-not-reached, no-position-change and contradictory feedback checks are possible extensions, not established current implementation. When introduced define enable/validity/threshold/delay/latch/output reaction. A single-move timeout begins on accepted significant setpoint change, seconds, `elapsed >= limit`; invalid quality interrupts valid evidence.

Count significant accepted setpoint changes, not every REAL update, and distinguish confirmed arrivals. Define initial counting/reset/persistence. HMI exposes source/accepted command, output, actual POS or explicit absence, error/quality, mode/block, switches and causes. Never display command as measured position without clear calculated labeling. Parameter mapping validates limits/bands and application timing, and does not make actual POS, timers or steps normal writable settings.

The separate mirrored-interface simulator moves a modeled POS toward actual CPOS with configured rate/full-travel time, derives switches and supports jam/quality failures. It does not copy the main machine's successful state.

## Verification

Detailed plan: `tests/lvl2_examples_uk.md`, VLVA scenarios. Verify analog ownership, ranges/direction, mode transfer, chosen block reaction, arrival hysteresis/boundaries, quality recovery, absent feedback, optional diagnostics and significance counting. Old ACT/PRM/HMI layouts are not automatically restored. Inspect actual implementation before asserting conformance.


## ST source and graph contract

A minimal implementation is now included: [types.st](examples/types.st), [common.st](examples/common.st), [vlva.st](examples/vlva.st). The self-contained dependency snapshot is [core.st](examples/core.st); reuse compatible project core types instead of importing duplicates; declarations must be adapted to the platform import format. Full handler text is also shown in the human type document. Source files here are canonical. Compilation and runtime validation have not been performed. The example implements a subset of the broader type description.

EX_VLVA implements analog CPOS with optional POS, source selection, explicit hold/fault output policy, target hysteresis and significant-change counting. No end switches or technological alarm timers are implemented. Graph: unknown -> reached for valid error <= D_IN, otherwise awaiting; reached -> awaiting only above D_OUT; awaiting -> reached at <= D_IN; quality/configuration loss -> unknown. Error is against actual CPOS, including a fault setpoint. Local mode holds the remote output. Request quality flags must include platform finite-number validation.

All object history is in EX_*_DATA. INIT is per object; DT_MS is actual elapsed milliseconds. EX_STATE performs direct selection rather than using TRANS/MachEngFN, changes P0 only on a different number and resets state time only then. Time/counters saturate at 2,000,000,000; settings must fit this range. ACK_TO_IO must reach every intended signal before the next LVL1 processing, even though consumed core commands have been cleared. HMI/packed I/O, parameter buffer, simulator and persistence require an adapter and are not complete in these minimal handlers.
