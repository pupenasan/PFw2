# LVL2 Equipment

For the equipment behavior model and design method, read [equipment-state-machines.md](equipment-state-machines.md): functional elements, operational states versus modes/alarms, guards, actions, timing and initialization. This is separate from the implementation of a transition engine.

LVL2 equipment aggregates LVL1 variables into a coherent equipment object and owns equipment control logic, technological alarms, simulation, dummy-variable adaptation, compact HMI state, and subordinate-state aggregation.

Apply the [eight aggregate status flags and group command rules](equipment-hierarchy.md#aggregated-equipment-status) to composite CM LVL2. Keep descendant indications distinct from the CM's own mode and state, even for identical flag names such as MAN or BLCK.

PFw2 should standardize interaction patterns with LVL1, HMI, buffers, commands, configuration, and interfaces. It should not require one fixed global list of LVL2 classes.

The framework materials include an initial example set based on the first version: DRV, VLVD and VLVA. These illustrate construction principles without imposing a required catalog. See [lvl2-types/README.md](lvl2-types/README.md) for routing and preparation status; do not equate existing patterns with complete implementations.

The LVL2 type catalog and domain behavior belong to the concrete application, implementation library, or industry standard. A drive/valve pattern is an example of applying common construction principles, not a mandatory core type. Common principles cover isolated per-object memory, signal-role/quality contracts, command ownership and priorities, current diagnostic aggregation before final output decisions, explicit state semantics, parameter exchange and external presentation. The general human description is maintained in `cm/lvl2_uk.md` in the documentation repository; detailed procedures belong in `tests/lvl2_uk.md`. These locations are documentation navigation, not runtime dependencies of this skill.

Distinguish intended principles from observed source order. In one reviewed drive example, the AL3-dependent block is evaluated before AL3 is rebuilt, a separate local-run branch can assert the output, and derived mode flags are computed before processing a mode-change command. Do not promote these details into universal priority/latency rules or present that example as fully conforming without verification. No unique textual section order is mandatory; specify dependencies and observable latency. Review ACK delivery against the actual LVL1/LVL2 call order.

## General Object Description

For the shared data types and helper-function contracts, read [lvl2-common-elements.md](lvl2-common-elements.md). Optional family-specific helpers are outside that inventory.

The general human description in `cm/lvl2_uk.md` covers role, functional responsibilities, data, interfaces, lifecycle and examples. Its principles apply to driven, non-driven and composite CM; a drive is illustrative, not a mandatory type. The following points complement the detailed implementation rules below:

- Process object handlers independently without hierarchy-based handler nesting, expecting interaction in the same task. Explicitly define data availability and cross-task exchange rather than assuming simultaneous execution.
- Distinguish identity, per-object runtime/common core, type-specific parameters/statistics, LVL1 signal roles, compact external representation and on-demand parameter exchange. CFG is broader than configuration; do not store or publish all its fields automatically.
- In MachEngFN, T_PREV is the previous invocation timestamp, T_STEP1 accumulates elapsed time in the current state, and the function result is the previous state. A start-timestamp engine has a different memory contract. The current core description omits obsolete MACHCORE.PRM/VAR_PRM; keep type-specific equipment parameters.
- Real unused LVL1 signals retain processing and diagnostic visibility. LVL2 owns use configuration and selects their contribution to technology and totals. Dummy/optional/mandatory signal cases differ; unused outputs need defined safe behavior or explicit service forcing.
- Deliver equipment ACK to all intended LVL1 signals before clearing transient commands. Acknowledgement must not start equipment or change MAN/AUTO. Account for the subsequent LVL1 invocation before promising cleared latch indications.
- Apply force values before dependent technological alarm calculations. Rebuild diagnostic aggregates before final output/blocking decisions according to the type's latency contract; preserve observed source deviations separately.
- Keep I/O numbering consistent between command dispatch and status packing. HMI clients include external integrations. Show actual BLCK separately from alarm aggregates and trace group causes to signals.
- Capture previous alarm groups before recomputation, then publish consistent current state via the aggregator. CNTALM/CNTWRN/CNTBAD count equipment with an active group, not individual bits. Composite CM accounting must avoid double counting.
- Define parameter ranges/units, application timing, symmetric buffer mapping and explicit persistence scope. Mirror the simulator parameter interface while separating state ownership; retain the constraints in simulation.md. Detailed human simulation guidance is in `cm/lvl2_simulation_uk.md` in the documentation repository.
- A type document covers purpose/configurations, interfaces, memory, commands/modes, outputs, states/time, alarms/ACK, HMI/I/O mapping, parameter exchange, simulation, implementation example and a separate test-plan link. Share common guidance by reference rather than duplicating it.

## Function Block Instance Rule

Some PFw2 projects use one local FB instance per equipment type in `EQ_PLCx`, called sequentially for all objects of that type. Therefore local FB variables are not per-object memory across cycles. Any state that belongs to a specific equipment object must live in `EQCFG.C`, `EQCFG.RT`, or another per-object structure. Local `b*` variables should be treated as calculation values for the current call only.

## Interface Rule

Recommend a separate simulator with a mirrored parameter interface and the same object/signal instances. It models feedback from control outputs while the main handler continues control and diagnostics. See [simulation.md](simulation.md) for ownership, call-order, time and simulation-mode boundaries.

An LVL2 FB may expose the maximum set of possible LVL1 variables. If a concrete signal is absent, connect a same-type dummy variable such as `TMPL.DIVARDUMMY`.

For a new or temporary LVL2 FB, do not copy IO signals from another type by analogy. Inspect the actual interface in `masterdata` or the selected platform's native implementation artifact, such as PLCopen XML where applicable. If the type does not have `RUN2`, `CSTRT2`, or similar, do not invent it.

## Command Ownership

In IO names, prefix `C` means command/control signal, such as `CSTRT`, `CSTCL`, `CENBL`, `CPOS`. By default it has one owner: the equipment FB. External logic should affect it through the agreed equipment command interface.

Direct writes to `C*` from another POU are rare project-specific exceptions. Before changing such a signal, inspect all write sources and do not create a second owner.

Local feedback/request such as `LRUN` should not be mixed directly into PLC output commands such as `CSTRT.V`. Use it for state, diagnostics, or a separately agreed bypass rule.

## Drives

For driven LVL2 objects, the physical start output (`CSTRT`, `CSTRT2`, etc.) is a held equipment command. Do not self-latch the output from the state-machine states `STRTING` / `STRTD`. The state machine should evaluate command results using feedback such as `RUN`, `RUN2`, or `STA`.

The output is set by explicit `cmdStart` / sequence logic and reset by explicit `cmdStop`, blocking, loss of readiness, or another explicitly defined condition.

For equipment where `CSTRT` is only an enable/held permission and actual starting is local to the equipment, `RUN` is visual feedback only. In such FBs, do not use `RUN` for `NSTRT`, `NSTP`, `USTP`, blocking, or readiness unless the type-specific reference says otherwise.

For start/prestart equipment, use `EQCFG.C.STA.PRESTART`. In compact HMI state, publish it consistently as `EQHMI.STA.6`; keep `STA.0..5` for operation states and avoid using `STA.7` for prestart.

## VFD Speed Setpoints

For LVL2 mechanisms with VFDs, `MAN/AUTO` does not define the source of speed setpoint. The control section forms the internal working setpoint `EQCFG.CSPD`.

If process logic wants to set speed, it writes `EQCFG.CSPD` and sets `EQCFG.C.CMD.MOVETO`. If `MOVETO = FALSE`, process logic does not hold the setpoint and `EQCFG.CSPD` follows `EQHMI.CSPD`.

Local increase/decrease buttons (`LCUP`/`LCDN`) affect `EQCFG.CSPD` regardless of `MAN/AUTO`, only while the drive runs, commonly by 1.0 Hz on `SYS.PLCCFG.PLS.P500MS`.

If `EQHMI.CSPD` is also used as force value for `ANVAR_FORCE_FROM_HMI`, forcing `CSPD` must not affect `EQCFG.CSPD`. Synchronize `EQHMI.CSPD := EQCFG.CSPD` and `CSPD.V := EQCFG.CSPD` only when `CSPD.STA.FRC = FALSE`.

Copy actual speed `SPD.V` to `EQCFG.SPD` and `EQHMI.SPD`.
