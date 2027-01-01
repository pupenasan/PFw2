# Platform-independent PLCFN coordinator tests

[English](plcfn_en.md) | [Українська](plcfn_uk.md)

## 1. Scope

Verify the new physical-PLC coordinator: a public project POU called as `PLCFN();`. Its configuration identifies local TASK_HMI structures, the external PLC_HMI and areas. It aggregates completed snapshots and delivers commands. It does not generate task pulses, initialize every task or clear local counters. It clears only accepted `ACC.NW*` bits in task accumulators.

Scenarios follow the [TASKFN/PLCFN contract](../runtime/plcfn_en.md), [statistics rules](../runtime/plc_statistics_en.md) and [TASKFN tests](taskfn_en.md). This plan replaces the mixed suite covering the old FB and new coordinator together. The [historical TS_PLCFN](../platforms/machine-expert/tests/plcfn_previous_example_en.md) is preserved separately.

Status: platform-independent scenarios prepared for discussion and implementation, not evidence of multi-task or AREA runtime readiness. This plan introduces no interface fields, command queue, task-liveness supervision or alternative API.

## 2. Fixture and observations

For isolated tests seed controlled completed TASK_HMI snapshots instead of running equipment. The platform adapter maps project structure names to the agreed roles; PLCFN remains a parameterless POU. Record source snapshots, external/local commands, post-call results and invocation count.

Run with one task/one area, one task/multiple areas and several tasks with different periods. Example multi-task IDs are 0, 7 and 11; a nonzero-ID task can host the coordinator. The profile specifies periods and coherent snapshot/command transfer. Isolated-test sources remain stable throughout a call; concurrency is checked separately.

Table 1. Test responsibilities

| Suite | Responsibility |
| --- | --- |
| TFN-* | Local services, area publication/clearing and local command intake |
| PFN-* | Completed-snapshot transfer/aggregation and delivery to local interfaces |
| RTI-* | Combined coordinator, TASKFN and test-consumer sequence |

## 3. Coordinator scenarios

### Data

**PFN-001. One task, one area.** Prepare a completed TASK_HMI.AREA[0] with known six counts and defined stable bits. Invoke PLCFN. External area 0 contains the result; the local snapshot remains intact. Repeating the call without a new snapshot yields the same result rather than doubled sums.

**PFN-002. Source and write boundaries.** Give completed TASK_HMI and working TASK_CFG accumulators different values. External results come from local HMI. Verify that the coordinator clears only accepted NW* bits in ACC. DSBL, EMCYSTP, working counts, time fields and SCN1 are unchanged. Command fields follow their separate rules; snapshot preservation does not prohibit command delivery.

**PFN-003. Sums by matching AREAID.** Apply table 2 to one of the six counters, initially zeroing the others. External results are `(5, 10, 6)` for areas 0, 1, 2. Repeat independently for CNTALM, CNTWRN, CNTBAD, CNTFRC, CNTMAN and CNTBLCK. Include each task contribution once.

Table 2. Controlled vector for one counter

| Source | AREA[0] | AREA[1] | AREA[2] |
| --- | --- | --- | --- |
| Task 0 | 2 | 4 | 0 |
| Task 7 | 3 | 0 | 5 |
| Task 11 | 0 | 6 | 1 |
| Expected PLC_HMI | 5 | 10 | 6 |

**PFN-004. Area and snapshot independence.** Change only task 7 AREA[1] from 0 to 2. The next aggregation yields `(5, 12, 6)` with other areas unchanged. Area 0 is not a total of all zones. Until a task publishes another snapshot, use its latest completed snapshot without adding it repeatedly to the existing output.

**PFN-005. Area states.** Distribute bits 0–3 (BLCK, DSBL, FRC, MAN) among tasks. Verify OR in PLCHMI.AREA[i].STA and matching PLCCFG.AREA[i] flags. Removing the last contribution clears each flag without affecting other areas.

**PFN-006. Area alarms.** Inject ALM, WRN, BAD, EMCYSTP individually from different tasks. Expect PLCHMI.AREA[i].ALM values 1, 2, 4, 8 respectively and 15 together. Check matching PLCCFG flags. Without contributions or project indication expect zero. Bits 5–15 always clear.

**PFN-007. Simulation.** Supply agreed PLC-wide SMLALL and verify external PLC_HMI.STA bit 8. Do not introduce task-specific simulation selection. Artificial disagreement between local copies of the shared mode requires a project decision; baseline arbitration is not defined. Toggle PLCCFG.PLCERR on and off. Verify PLCHMI.STA.14 independently of bit 8 with no contribution to area 0.

### Commands

**PFN-008. Nonzero global command.** Write one PLC_HMI.CMD code and pre-seed different local incoming values. After PLCFN, every target TASK_HMI.CMD contains the new code regardless of its previous content; external CMD is zero. Local area-command fields are not substituted by this operation.

**PFN-009. Zero preserves a pending command.** With external CMD = 0, leave a nonzero pending code in a task that has not run TASKFN. Reinvoke PLCFN: the local code remains. Repeat for an area field. This differs from local TASKFN replacing its CMDHMI with zero on the next pass without a new command.

**PFN-010. Area delivery.** For every index, including 0, write nonzero PLC_HMI.AREA[i].CMD. The matching local area inputs of target tasks receive it and the source is cleared. Other areas and global inputs remain unchanged. For a task without equipment in that zone, check configured target relationships rather than requiring absent equipment to execute.

**PFN-011. Simultaneous global and area writes.** Submit global A and area B together. Both are delivered independently with the area index preserved. If A = B both source fields may hold the code; consumer deduplication is tested by TFN-019 or RTI-003, not by inventing coordinator-side suppression.

**PFN-012. Replacement and outcome.** Execute two different nonzero external writes and two PLCFN calls without TASKFN between them. The local input contains the second code. Do not expect a queue or guaranteed first-command execution. A client checks target state; repetition follows command semantics. Repeated input clearing is not execution confirmation.

**PFN-013. Responsibility boundary.** PLCFN does not reinitialize TASKFN, generate its pulses, alter externally owned NEWMIN/NEWSHIFT or create independent task simulation modes. A physical siren is not an output of this HMI-aggregation test.

**PFN-014. Aggregation saturation.** For each counter in one area, supply two task snapshots with `65534 + 1`, `65534 + 2` and `65535 + 65535`. Expect `65535` in each case. In the next aggregation supply `2 + 3` and expect `5`.

## 4. Combined execution scenarios

**RTI-001. Single-task publication delay.** Execute `PLCFN → TASKFN → test contribution`. Initially both local and external counts are zero. Inject one contribution only at the end of k and none afterwards. Verify table 3 at defined structure-observation points rather than through an asynchronously polled SCADA screen.

Table 3. Single contribution across cycles

| Point | Working count after point | Local TASK_HMI | External PLC_HMI |
| --- | --- | --- | --- |
| End of k, after contribution | 1 | 0 | 0 |
| After PLCFN in k+1 | 1 | 0 | 0 |
| After TASKFN in k+1 | 0 | 1 | 0 |
| After PLCFN in k+2 | 0 | 1 | 1 |
| After TASKFN in k+2 without contributions | 0 | 0 | 1 |
| After PLCFN in k+3 | 0 | 0 | 0 |

**RTI-002. Different task periods.** Execute a controlled fast/slow task schedule, with PLCFN before local TASKFN in the coordinator task. At every fold record the test-snapshot version completed by each task; versions are fixture labels, not new contract fields. Results match the latest completed snapshots. Do not require identical physical timestamps, task-stoppage supervision or guaranteed delivery of one-cycle task events.

**RTI-003. Delivery to consumers.** Write global and area commands before PLCFN. Its local TASKFN receives them during that cycle; other tasks receive them on their subsequent invocations. Consumers check both CMDHMI fields, perform one action for matching codes and both independent actions for different codes. Without new writes the next pass does not repeat the previous action. Cover area 0 and area 1 consumers.

**RTI-004. Cross-task consistency.** In the platform adapter verify that completed-snapshot copying and command read/clear do not lose a new write due to unaccounted preemption. Record synchronization and permitted update points. Verify implementation of the contract without prescribing a mutex, interrupt suppression or buffer format. This does not guarantee retention of all commands: PFN-012 replacement remains accepted behavior.

**RTI-005. Shared-siren handler task.** In a multitask configuration, replace the physical siren output with an observable test result. Record the task executing PLCFN and the project-specific shared-siren handler in the fixture trace. Both must execute in the same coordinator task. Verify that the handler is not additionally called from another task. Call markers belong to the fixture, not new contract fields. This scenario checks the agreed execution location, not the still-unagreed exact order or request-collection algorithm. After aggregation before publication set BELLON for area 1 alone. With all four states active expect ALM = 31 and then 15 on the next scan without project assignment. Other areas remain unchanged.

**RTI-006. Aggregate state.** Add one alarm in area 1 in the fast task. After propagation both tasks see STA.ALM in area 1 only. PLCHMI.AREA[1].CNTALM stays 1 across repeated folds, with zero slow-task contribution. Clearing the cause clears both flags and the total after propagation. Swap task roles.

**RTI-007. Area delivery.** For each of the five flags separately set a contribution in fast-task `ACC` for area 1. Run two more scans without contributions before collection. The bit must persist and source `STA` stay FALSE. After `PLCFN` the `ACC` bit clears and every task’s `RCV` bit is set for area 1. Each task including the source sees one TRUE then FALSE. Other areas and flags remain unchanged. Swap task roles.

**RTI-008. Coalescing.** Repeat the same event before collection and contribute it from two tasks. Check that both sources clear. Before one task consumes its bit, run an empty fold, then repeat the event and fold again. Expect one reception in that task and two in a task that consumed the first event before the repeat.

**RTI-009. Preemption.** At both stages inject a set after a FALSE read. The event must remain pending for the next reception. A repeat between a TRUE read and clear merges with that reception. Set another bit while clearing one and check both outcomes. Verify atomic writes on the platform.

## 5. Results and open questions

For each PFN-* and RTI-* record revision, tasks/areas, call schedule, input snapshots, expected and actual values and PASS, FAIL, NOT RUN or BLOCKED. Passing single-task tests does not count as executing multi-task scenarios.

Table 4. Questions affecting complete acceptance

| Question | Current test boundary |
| --- | --- |
| Coherent asynchronous client reads | Observe completed structures; whole-HMI read transactionality is not guaranteed |
| Task suspension | Calendar events following suspension are covered by the TASKFN plan |
| Stopped-task behavior | Task-liveness monitoring is outside baseline PLCFN duties; test a project extension separately |
| Conflicting command priority | Test matching and independent commands only; add no arbitration |

Platform programs, imports and execution reports belong under `platforms/<platform>/tests/` and refer to these stable scenario IDs. Reusing old results without verifying the new contract is invalid.
