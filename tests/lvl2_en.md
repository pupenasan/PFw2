# Verification of LVL2 construction principles

[English](lvl2_en.md) | [Українська](lvl2_uk.md)

This is a verification plan, not an execution report. Component description: [CM LVL2](../cm/lvl2_en.md). General rules: [PFw2 testing](README_EN.md).

## Conditions

Use isolated simulation or a test environment without controlling physical equipment. Record handler version, specific type contract, configuration, initial modes and PLC-service/LVL1/LVL2 call order. For repeat runs, restore objects, signals, buffers and statistics to the recorded initial state.

## Contract scenarios

Table 1. Contract scenarios

| Purpose | Actions | Criterion |
| --- | --- | --- |
| Object isolation | Alternate one handler between two data sets; start only the first and change only its parameters | The second retains its own states, parameters, alarms and time; no local-memory carryover |
| Modes and priorities | Supply commands from different sources, simultaneous start/stop and mode change with a command | Acceptance, rejection and latency match the type contract; a rejected command is not accidentally executed later |
| Output ownership | Start a drive, then remove readiness or assert blocking/stop | Final output follows type priorities and is not self-latched through operational status |
| Service cabinet or box | Request audible/visual signaling through the agreed service-CM LVL2 interface and inspect its owned LVL1 outputs and HMI | Actions follow the type contract and defined output ownership, without two conflicting control requests. Aggregate PLC status does not substitute for the cabinet's own state |
| Quality and missing signals | Independently test healthy, invalid, unused and dummy signals | Consequences match the contract; invalidity is not implicit confirmation and a reserve adds no unagreed alarm |
| Service-aggregation freshness | Introduce a new LVL1 fault before the LVL2 call | AL3, blocking, output and HMI change with explicitly defined latency; stale aggregation is not an accidental decision source |
| Acknowledgment | Form a blocking alarm, remove its condition and acknowledge; repeat with an active condition | Latching/unblocking follow the contract; ACK reaches subordinate signals before clearing and does not mask an active fault |
| Parameter buffer | Read/write; repeat with a foreign ID, repeated request, invalid integrity and invalid value | Only valid requests/parameters are accepted under the contract; operation outcome is observable |
| Statistics and external state | Run/start-stop cycles; compare internal data, HMI and PLC contribution | No double counting; CNTALM/CNTWRN/CNTBAD count objects with an active group, not individual bits |

## Additional overview checks

- For a matrix engine, verify time-memory meaning and function result: MachEngFN returns the previous state and T_PREV is the previous invocation time. Check that it has not been replaced by another algorithm's state-entry timestamp.
- Deliver acknowledgment to every subordinate signal and verify consumption according to call order. General acknowledgment must not start equipment or change mode.
- When forcing an analog value, verify that dependent technological alarms use the final value of the agreed cycle rather than the previous value.
- Compare every I/O number in commands and external status. A command addressed to one signal must not change another.
- For a composite CM, define the counting unit and ensure overall totals do not add the same contributions twice.
- Check the current core layout: obsolete MACHCORE.PRM is excluded. Its presence in an old export is an implementation-migration issue, not a reason to restore it to the current description.

## Separate drive-example check

For the reviewed `driveFB`, record cycle by cycle: current mode and derived values, HMI command, `RUN`, `LRUN`, `RMT`, `AL3`, `BLCK`, `CSTRT`, operational state and external bits. Separately reproduce a new ALBADL, local start and a mode change simultaneous with start. Determine the actual latency/priorities of this code rather than claiming its section order is universal.

## Mirrored simulator checks

1. Compare parameter names, types, directions and actual bindings of the main handler and simulator. Criterion: both use the same instances; differences in FC/FB form, function result and private memory do not violate mirrored parameters.
2. On a bench with physical outputs isolated, verify call order, `SML` and forcing priority. Inputs retain simulated values unless forced. Output handlers still pass computed values. Simulation itself does not isolate outputs.
3. Run the main handler and simulator together, issue start/stop and then hold RUN in a failed state. Criterion: the main algorithm forms its own states and alarms; the simulator does not repair them by direct writes.
4. Assign different delays/positions to two objects, change model-call period and test a missed call. Criterion: isolated memory, timing consistent with defined resolution and no dependence on unagreed access to the control automaton. Mark timing scenarios inapplicable for an instantaneous model.

## Result report

For every scenario, record initial conditions, action sequence, contract-expected result, actual values/reaction cycles, deviations and conclusion. Contract or code changes require repeating affected scenarios. Check timing boundaries with call quantization and time-base wraparound accounted for.
