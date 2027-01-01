# Historical test example for the parameterized PLCFN

[English](plcfn_previous_example_en.md) | [Українська](plcfn_previous_example_uk.md)

This preserves a test of the previous parameterized block with `PLC_CFG`. It does not verify the new `TASKFN`, `TASK_CFG`, `AREA` or the `PLCFN();` coordinator. Use the current [TASKFN tests](../../../tests/taskfn_en.md) and [coordinator tests](../../../tests/plcfn_en.md). This example is not an execution report.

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

1. Create a test application with types/`PLCFN` from the [implementation example](../../../runtime/plcfn_example_en.md), configure dependencies and compile. Create `TS_PLCFN` and call once per test-task cycle, for example every 10 ms.
2. Begin with newly initialized POU data. `CYCLES` must increase, `SCN1_COUNT` and `SCN1_CYCLE` must equal 1, and `FAIL_FIRST` must remain `FALSE`.
3. Observe `P1S_COUNT` increments and absence of `FAIL_PULSE`. This detects two consecutive active cycles, not accurate period; use section 3's independent reference for accuracy.
4. After cycle 1 set `RUN_CASE := TRUE` once. `CASE_COUNT` must increase by 1; `FAIL_CASE` and `FAIL_CMD` remain `FALSE`. This checks statistics publication, clearing and command transfer. `16#1234` is an arbitrary test code, not a new framework command.
5. Let later cycles execute without another command write. `CMDHMI` must become zero; `CASE_COUNT` must not increase. `FAIL_*` flags latch violations. A full rerun requires reinitializing the entire test instance/counters.

The program does not advance local `CFG.TQMS` or verify RTC accuracy, all periods, nonvolatile retention, sound logic or system diagnostics. Use section 3's procedures for those services. Contribution integration is covered in the [separate EQ_TO_PLCSTAT description](../../../tests/eq_to_plcstat_en.md).
