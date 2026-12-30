# Testing TASKFN and PLCFN

[English](plcfn_en.md) | [Українська](plcfn_uk.md)

The [TASKFN and PLCFN contract](../runtime/plcfn_en.md) describes responsibilities and data structures. This document contains verification plans and test code. General organization rules are in [tests/README.md](README_EN.md).

Platform-specific automation and result recording are discussed separately in [PLCFN for Control Expert](../platforms/control-expert/tests/plcfn_control_expert_en.md). That is a working proposal, not an executed-test report.

## 1. Conditions and verification tools

The method adapts PACFramework v1 to the current interface. No separate `TS_PLCFN` was found in the checked current `plc_template.xml`. This plan does not report executed tests.

Use an isolated test context, separate variables, observations before/after calls and an independent time reference. Also verify timing accuracy on the target PLC under final load. Perform clock changes, restarts and output control only in an agreed test environment.

## 2. Tests and acceptance criteria

Table 1. 2. Tests and acceptance criteria

| No. | Check | Expected result |
| --- | --- | --- |
| 1 | First instance invocation | `SCN1` active for one call; `TQ`, `TQMS` initialized; subsequent calls do not repeat initialization |
| 2 | Restart modes | STOP/RUN, download, resets and power-loss behavior recorded separately |
| 3 | RTC and BCD | `NOW` matches system time with configured fixed offset |
| 4 | `TQ` and `TQM` | Correct increment/start state; `TQ` wraps across UDINT maximum without saturation; `TQM` behavior/retention checked separately |
| 5 | `TQMS` | Millisecond units; implementation-defined update method/increment; startup reset and near-overflow time difference checked |
| 6 | Pulses and square waves | Correct nominal periods; pulses last one cycle; error and missed events assessed |
| 7 | Hour/day start | One event in the respective first minute, accounting for actual `P60S` algorithm |
| 8 | Aggregation | Counts match objects with corresponding flags; no duplicate collection |
| 9 | Snapshots and clearing | Defined HMI/`*_PERM` fields retain the result before clearing; accumulators cleared |
| 10 | New alarms | Group-edge event; additional bit within an active group documented |
| 11 | Commands | Code transferred to `CMDHMI`, input cleared; consumers process one pass for one write |
| 12 | Audible signaling | `BELLALM`, `BELLWRN` and `BELLBAD` latch in the appropriate area and are readable immediately after `TASKFN`. |
| 13 | Task diagnostics | `TSK_LTIME` belongs to the target task; `TSK_MAXTIME` updates/resets by its algorithm |
| 14 | Time-base error | Measured `TQMS` increment error against an independent reference meets project tolerance |
| 15 | `TQMS` wraparound | Crossing `UDINT` maximum and modular difference preserve interval measurement on the target runtime |

## 3. Verification procedures

For every test, set initial conditions, perform actions, compare against criteria and record deviations. Test first scan on a newly initialized instance; begin other tests after its startup pass.

**First scan.** Increment a test cycle counter before each call. After the call, when `SCN1` is true, increment its occurrence counter and retain cycle number. A newly initialized instance must have one occurrence on cycle 1. Repeat separately for each restart mode.

**Restart modes.** Separately test STOP/RUN, download, platform reset types and recovery after power loss. Record `SCN1`, `TQ`, `TQM`, `TQMS` and latched sound state before/after each experiment. Record retention settings and whether instance memory was reinitialized. Do not generalize one startup mode to others.

**Calendar time.** Compare `NOW[0..3]` against the project's chosen UTC/local representation. For Machine Expert account for fixed `LocalTime_ofset`. Check seconds and minute/day/month/year transitions; after setting test time, read again on later calls. For example, 14:35 requires `NOW[1] = 16#1435`. For fractional time, account separately for `NOWns` in the [implementation notes](../runtime/plcfn_example_en.md).

**Seconds/minutes counters.** For pulse-based implementations, observe the source counters for `TQ` increments on seconds pulses and `TQM` on minute pulses. Calls without pulses must not increment them. After restart, compare initial `TQ` and continuation of `TQM` when retained. In isolation, test `TQ` across `16#7FFF_FFFF → 16#8000_0000` and `16#FFFF_FFFE → 16#FFFF_FFFF → 0 → 1`; saturation is prohibited. An interval consumer must obtain 5 s for `16#FFFF_FFFD → 2`. Do not require the same lifecycle for `TQM`: its limits/retention follow a separate contract. Record old example TQ saturation as a deviation, not a passing result. Compare accuracy against independent time, not just the pulses counted.

**Millisecond time.** Identify producer, method and update increment. Verify millisecond meaning and implementation-defined progression. For the example, check `TQMS` program binding to `T5MS` at 5 ms and increment by 5; other implementations use their own mechanism. Separately check startup clearing and consumers at different call periods. Use the following procedures for error and overflow.

**Time signals.** Count each pulse over an authorized test interval while measuring independent time. Check both totals and absence of two consecutive active cycles for one pulse. Do not assess `P1S` accuracy solely through `TQ`, which counts that same signal.

**External NEWMIN field.** In isolation set `PLS.NEWMIN=TRUE` before the first TASKFN call; TRUE must remain afterward. Repeat with FALSE on the next call and TRUE on a normal pass. TASKFN must preserve the supplied value in every case. This verifies noninterference, not calendar-event generation. Check an external producer/reset separately if present.

**External NEWSHIFT field.** Repeat TRUE/FALSE preservation for `PLS.NEWSHIFT` on first/subsequent calls. TASKFN must not modify it. Check scheduling/event generation/reset separately only if an external handler exists.

Over 120 s, nominal pulse counts are 1200 for `P100MS`, 600 for `P200MS`, 240 for `P500MS`, 120 for `P1S`, 60 for `P2S`, 24 for `P5S`, 12 for `P10S` and 2 for `P60S`. Account for start/end phase, execution quantization and specified tolerance. A long task may miss short periods; record this limitation. For `M1S` and `M2S`, measure both level durations and the period rather than watching slow HMI flashing.

**Hour/day start.** Set test time before the boundary and separately count `NEWHR` and `NEWDAY`. Expect one active cycle within the first calendar minute of the hour, or for `NEWDAY` the day. Any second, including 25 or 59, is acceptable; do not require exact `00` seconds or special `P60S` phase alignment. The checked example's approximately 30th-second phase is implementation-specific, not a general criterion. Verify no further events in subsequent minutes.

**Tasks with different periods.** Trace tasks with periods of 10 and 50 ms. Verify that `P1S` lasts one local scan in each task. The edges need not coincide. At midnight, verify that both tasks assert `NEWHR` and `NEWDAY` once each for one local scan within the first minute of the same day.

**Time-base error.** Project requirements define accuracy/tolerance. At observation start/end, record `TQMS` and independent-reference readings. Compute wrapping `TQMS` increment and signed error:

```text
error, ms = TQMS increment, ms − reference interval, ms
```

Record observation duration, reference source, task periods, load, measured error and tolerance. Repeat under representative project conditions. Reference accuracy and timestamp capture must support the tolerance. Neither `TQMS` nor a derived counter is independent; a calendar clock sharing the hardware source does not prove absolute PLC clock accuracy. Exclude/account for calendar corrections. This is a method, not execution evidence.

For long process delays, repeat the comparison over a representative long interval for the selected seconds counter too. For `TQ`, record `error, s = TQ increment, s − reference interval, s`, accounting for seconds resolution and sampling phase. Establish suitability for the actual project duration, not merely a short experiment.

The [legacy PLCFN method](https://github.com/pupenasan/PACFramework/blob/master/cm/2_plcfn.md) compares `TQ` with a calendar clock and rechecks pulses on the real PLC after application completion. [DIVAR testing](https://github.com/pupenasan/PACFramework/blob/master/cm/2_divar.md) similarly compares millisecond step time with a clock and checks `TQMS` overflow. These provide a testing basis, not a universal numeric tolerance; project requirements define allowed error.

**Area snapshots.** After `TASKFN` in scan `k` contribute one alarm to `AREA[0]` and two warnings to `AREA[1]`. After `TASKFN` in `k+1` verify `CNT*_PERM`, packed flags, cleared working counters and the local `TASK_HMI.AREA[i]`. `PLC_HMI` must still hold the preceding snapshot. Make no further contributions. In `k+2` verify 1 and 2 externally after `PLCFN`, then zero locally after `TASKFN`.

**Equipment contributions and new alarms.** Use the [EQ_TO_PLCSTAT procedure](eq_to_plcstat_en.md) for contribution integration. Section 5's local `PLCFN` test checks publication of already prepared accumulators.

**Commands.** Write a nonzero `PLC_HMI.AREA[0].CMD` before `PLCFN`. Check transfer and clearing. Only area 0 receives the command for one pass. Test simultaneous controller and area codes. Identical actions execute once per recipient. Independent actions both execute within their scopes.

**Reserved ALM bits.** Check active groups at bits 0, 3 and 6. Verify that the HMI does not interpret bits 2, 5 and 8 as acknowledgment flags and the coordinator excludes them from cross-task aggregation.

**Area sounders.** Trigger `NWALM`, `NWWRN` and `NWBAD` separately. Read the corresponding requests in `AREA_CFG.ALM` immediately after `TASKFN`. Check retention and clearing on the command scan.

**Previous implementation.** **Sound signalling.** Contribute `NWALM` or `NWBAD`; verify latching and retention without new events. Issue reset and observe internal bits/`ALM2_PERM` with operation order accounted for. Test the physical siren separately from `PLCFN` logic.

**`TQMS` wraparound.** In a controlled environment, place the time base near maximum and initialize consumer previous timestamps consistently. Check `16#FFFF_FFFD + 5 → 2` and `16#FFFF_FFFD → 2 = 5 ms`. Duration processing must continue without a jump/lost time. Separately test consumers comparing differences directly to setpoints. Step-time saturation and arbitrary time-base reset are separate cases. Record expected/actual values and target runtime; this method is not an executed-test report.

**Task diagnostics.** Compare `TSK_LTIME` with diagnostics of the owning task; verify system `dwCycleTime` units on target runtime. Change load under control and observe `TSK_MAXTIME`. Separately check startup reset and the existing reset condition above 3000. Do not substitute call interval for execution duration without checking system-indicator meaning.

### Multitasking considerations

**Planned, untested.** Use two cyclic or periodic tasks with different periods. Run `PLCFN` only before the coordinator task’s `TASKFN`. Check area totals from the latest snapshots without double counting faster scans. A zero external command must leave pending local commands intact.

**Staggered task startup.** In a multitask implementation, start task A and let it run for several scans before starting task B. Verify that each task asserts `SCN1` once on its own first scan. When B starts, the occurrence count for A must remain 1 and the shared PLC clock must continue without a reset.

For PLC-wide counters, compare each task’s `TQ` and `TQM` with the source at context refresh. Starting another task must neither reset the counters nor add an extra increment. For task-local counters, test each task independently.

For each task, compare its invocations with refresh events for `TQMS` in its own `TASK_CFG`. Verify at least one refresh per scan. If clock readings repeat, use the execution trace to verify the read.

## 4. Recording results

For `DSBL` set `TASK_CFG.AREA[i].STA.DSBL = TRUE`. Verify local snapshot bit 3 and clearing after `TASKFN`, external bit 3 after the next `PLCFN` and a cleared local bit after a pass without contributions. The old ALDIS example needs adaptation.

Record artifact version, runtime/controller, task periods, startup conditions, expected/actual values, result and deviations. Historical passing v1 tests do not establish PFw2 operation.

## 5. Test program for the previous implementation

The program tests a dedicated `PLCFN` instance with its own `PLC_CFG` and `PLC_HMI`. It calls no equipment, does not write `SYS.PLCCFG` and connects no test requests to a physical siren. It is a test-application example, not an executed-verification report.

POU declaration:

```pascal
PROGRAM TS_PLCFN
VAR
    FN: PLCFN; // окремий тестовий екземпляр; не SYS.PLCFN
    CFG: PLC_CFG; // локальні дані тестового контексту
    HMI: PLC_HMI; // локальний тестовий інтерфейс без зовнішнього записувача
    CYCLES: UDINT;
    SCN1_COUNT: UDINT; // має залишатися рівним 1 після старту
    SCN1_CYCLE: UDINT; // номер проходу, у якому спрацював SCN1; очікується 1
    P1S_COUNT: UDINT;
    PREV_P1S: BOOL; // пам’ять для перевірки одноциклової тривалості імпульсу
    RUN_CASE: BOOL; // одноразовий запуск перевірки статистики та команди
    DO_CASE: BOOL; // ознака контрольного проходу після початкового скану
    CASE_COUNT: UDINT; // кількість фактично виконаних контрольних проходів
    FAIL_FIRST: BOOL; // запам’ятоване порушення першого скану
    FAIL_PULSE: BOOL; // імпульс P1S був активний два проходи поспіль
    FAIL_CASE: BOOL; // запам’ятована помилка публікації або очищення статистики
    FAIL_CMD: BOOL; // запам’ятована помилка перенесення або очищення команди
END_VAR
```

Body:

```pascal
(* Відомий внесок попереднього проходу; не на першому скані. *)
DO_CASE := RUN_CASE AND (CYCLES > 0);
RUN_CASE := FALSE;
IF DO_CASE THEN
    CFG.CNTALM := 2;
    CFG.CNTWRN := 1;
    CFG.CNTBAD := 3;
    CFG.CNTFRC := 1;
    CFG.CNTMAN := 2;
    CFG.CNTBLCK := 4;
    CFG.ALM1.NWALM := TRUE;
    HMI.CMD := 16#1234; (* Лише перевірка перенесення коду *)
END_IF
CYCLES := CYCLES + 1;
FN(PLC := CFG, PLCHMI := HMI);

IF CFG.STA.SCN1 THEN
    SCN1_COUNT := SCN1_COUNT + 1;
    SCN1_CYCLE := CYCLES;
END_IF
IF (SCN1_COUNT <> 1) OR (SCN1_CYCLE <> 1) THEN
    FAIL_FIRST := TRUE;
END_IF
IF CFG.PLS.P1S THEN
    P1S_COUNT := P1S_COUNT + 1;
END_IF
IF CFG.PLS.P1S AND PREV_P1S THEN
    FAIL_PULSE := TRUE;
END_IF
PREV_P1S := CFG.PLS.P1S;

IF DO_CASE THEN
    CASE_COUNT := CASE_COUNT + 1;
    IF (HMI.CNTALM <> 2) OR (HMI.CNTWRN <> 1)
        OR (HMI.CNTBAD <> 3) OR (HMI.CNTFRC <> 1)
        OR (HMI.CNTMAN <> 2) OR (HMI.CNTBLCK <> 4) THEN
        FAIL_CASE := TRUE;
    END_IF
    IF (CFG.CNTALM_PERM <> 2) OR (CFG.CNTWRN_PERM <> 1)
        OR (CFG.CNTBAD_PERM <> 3) OR (CFG.CNTFRC_PERM <> 1)
        OR (CFG.CNTMAN_PERM <> 2) OR (CFG.CNTBLCK_PERM <> 4) THEN
        FAIL_CASE := TRUE;
    END_IF
    IF NOT HMI.STA.2 OR NOT HMI.STA.7 OR NOT HMI.STA.9
        OR NOT HMI.ALM.0 OR NOT HMI.ALM.1
        OR NOT HMI.ALM.3 OR NOT HMI.ALM.6 THEN
        FAIL_CASE := TRUE;
    END_IF
    IF CFG.CMDHMI <> 16#1234 THEN
        FAIL_CMD := TRUE;
    END_IF
ELSE
    IF CFG.CMDHMI <> 0 THEN
        FAIL_CMD := TRUE;
    END_IF
END_IF
IF (CFG.CNTALM <> 0) OR (CFG.CNTWRN <> 0)
    OR (CFG.CNTBAD <> 0) OR (CFG.CNTFRC <> 0)
    OR (CFG.CNTMAN <> 0) OR (CFG.CNTBLCK <> 0)
    OR CFG.ALM1.NWALM THEN
    FAIL_CASE := TRUE;
END_IF
IF HMI.CMD <> 0 THEN
    FAIL_CMD := TRUE;
END_IF
```

Verification order:

1. Create a test application with types/`PLCFN` from the [implementation example](../runtime/plcfn_example_en.md), configure dependencies and compile. Create `TS_PLCFN` and call once per test-task cycle, for example every 10 ms.
2. Begin with newly initialized POU data. `CYCLES` must increase, `SCN1_COUNT` and `SCN1_CYCLE` must equal 1, and `FAIL_FIRST` must remain `FALSE`.
3. Observe `P1S_COUNT` increments and absence of `FAIL_PULSE`. This detects two consecutive active cycles, not accurate period; use section 3's independent reference for accuracy.
4. After cycle 1 set `RUN_CASE := TRUE` once. `CASE_COUNT` must increase by 1; `FAIL_CASE` and `FAIL_CMD` remain `FALSE`. This checks statistics publication, clearing and command transfer. `16#1234` is an arbitrary test code, not a new framework command.
5. Let later cycles execute without another command write. `CMDHMI` must become zero; `CASE_COUNT` must not increase. `FAIL_*` flags latch violations. A full rerun requires reinitializing the entire test instance/counters.

The program does not advance local `CFG.TQMS` or verify RTC accuracy, all periods, nonvolatile retention, sound logic or system diagnostics. Use section 3's procedures for those services. Contribution integration is covered in the [separate EQ_TO_PLCSTAT description](eq_to_plcstat_en.md).
