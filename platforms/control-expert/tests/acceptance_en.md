# Control Expert acceptance

[English](acceptance_en.md) | [Українська](acceptance_uk.md)

**Status.** These scenarios have not been run for the new contract. Work on a copy in the [verified simulator environment](control_expert_environment_en.md). Record commit, environment version, CPU, tasks and periods, inputs, expected and observed states, scan numbers, verdict and evidence link. Capture single-scan events in a PLC trace or counters. OPC UA polling may miss them.

## CE01. Exchange order

1. Set up task 0 in MAST with `AREA[0]`. Wait for a stable zero snapshot. Before `PLCFN`, issue one area acknowledgment through `PLC_HMI`.
2. In scan k check delivery to `TASK_HMI`, acceptance by `TASKFN` and one response from the probe. After command processing, simulate one contribution to `CNTALM` in scan k only. Disable other sources.
3. Record the values after both handlers in each scan. Check that the command does not repeat.

Table 1. Expected area counts following a contribution in scan k

| Scan | Local TASK_HMI | External PLC_HMI |
|---|---:|---:|
| k | 0 | 0 |
| k+1 | 1 | 0 |
| k+2 | 0 | 1 |
| k+3 | 0 | 0 |

## CE02. Timing and alarms

Check `SCN1`, `TQMS` updates, rollover and restart against the [core plan](../../../tests/plcfn_en.md). Use an independent time reference. Reflect one pump alarm in two consumers. Check one source contribution per scan, no accumulation across scans and area acknowledgment after removing the cause. In a second configuration with two areas, verify area 0 does not total the other area.

## CE03. Two tanks

Run the [T1/T2 sequence](../demo_en.md). Delay open feedback from the T2 fill valve. Verify that T1 filling does not close prematurely. Confirm both level thresholds, dosing completion before heating, 10% opening, hold time and drain closure delay. Record timing tolerances considering task period.

## CE04. Contention and diagnostics

Extend T1 dosing until T2 requests a dose. Trace diverter demand and direction feedback. Verify that the diverter does not switch to T2 while feeding T1. Repeat with missing direction feedback. Check that command issuance does not count as confirmation. Assess fault response against agreed requirements. If using allocation, also record owner, communication supervision and release time.

## CE05. Clean deployment

Create a separate project without earlier types. Reproduce configuration and import from the prepared sources. Require zero errors and warnings on full build. Repeat CE01–CE04 within the declared scope. Separate passes, failures, skipped and blocked checks. The [previous report](plcfn_agent/validation_en.md) covers a different version.
