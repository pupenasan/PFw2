# Історичний тестовий приклад параметризованого PLCFN

[English](plcfn_previous_example_en.md) | [Українська](plcfn_previous_example_uk.md)

Це збережений тест попереднього параметризованого блока з `PLC_CFG`. Він не перевіряє нові `TASKFN`, `TASK_CFG`, `AREA` або координатор `PLCFN();`. Для поточного контракту використовують [тести TASKFN](../../../tests/taskfn_uk.md) і [тести координатора](../../../tests/plcfn_uk.md). Фрагмент не є протоколом виконання тесту.

## 5. Приклад тестової програми для попередньої реалізації

Програма перевіряє окремий екземпляр `PLCFN` із власними `PLC_CFG` та `PLC_HMI`. Вона не викликає обладнання, не записує `SYS.PLCCFG` і не приєднує тестові запити до фізичної сирени. Це приклад для тестового застосунку, а не звіт про виконану перевірку.

Оголошення POU:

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

Тіло:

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

Порядок перевірки:

1. Створити тестовий застосунок із типами й `PLCFN` із [прикладу реалізації PLCFN](../../../runtime/plcfn_example_uk.md), налаштувати залежності та виконати компіляцію. Створити `TS_PLCFN` і викликати його один раз за цикл тестової задачі, наприклад із періодом 10 мс.
2. Почати із заново ініціалізованих даних POU. Після запуску `CYCLES` має зростати, `SCN1_COUNT` та `SCN1_CYCLE` мають дорівнювати 1, а `FAIL_FIRST` — залишатися `FALSE`.
3. Простежити збільшення `P1S_COUNT` та відсутність `FAIL_PULSE`. Перевірка виявляє два послідовні активні цикли, але сама не доводить точності періоду; для цього потрібний незалежний еталон із розділу 3.
4. Після першого циклу одноразово встановити `RUN_CASE := TRUE`. `CASE_COUNT` має зрости на 1; `FAIL_CASE` і `FAIL_CMD` мають залишитися `FALSE`. Перевіряються публікація внеску в статистику, очищення та перенесення команди. `16#1234` — довільний тестовий код, а не означення нової команди каркасу.
5. Дати виконатися наступним циклам без нового запису команди. `CMDHMI` має стати нульовим, `CASE_COUNT` не має зростати. Прапорці `FAIL_*` запам'ятовують порушення. Повний повтор тесту потребує повторної ініціалізації всього тестового екземпляра й лічильників.

Програма не забезпечує приросту локального `CFG.TQMS` і не перевіряє точності RTC, усіх періодів, енергонезалежного збереження, сигналізації чи системної діагностики. Для цих функцій виконуються процедури розділу 3. Інтеграційний тест збирання внесків наведено в [окремому описі EQ_TO_PLCSTAT](../../../tests/eq_to_plcstat_uk.md).
