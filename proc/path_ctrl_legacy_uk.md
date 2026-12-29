[PFw2](../README_UA.md) > [Процедурне керування](README.md) > [Перелік сутностей](program_entities_uk.md)

# PATH_CTRL і PATH-секвенсери — історичний механізм

[English](path_ctrl_legacy_en.md) | [Українська](path_ctrl_legacy_uk.md)

> **Відкладено** [остаточне узгодження процедурного, рецептурного й координаційного керування](README.md).

## Призначення та використання

Історичний автомат показує попередній спосіб активного керування шляхом: вхідні CMD перетворюються на REQ для спеціалізованого виконавця. Його опис потрібен для розуміння наявних артефактів і запобігання змішуванню архітектур.

Модель матеріального потоку відокремлена від активного алгоритму фази. Шлях збирає стани своєї частини схеми; маршрут поєднує потрібні шляхи. Ці об’єкти потрібні там, де є самостійний агрегований стан, вибір напряму або спільне використання, а не для кожної фізичної ділянки.

**Статус.** Історична реалізація в шаблоні; не опис активного обов’язкового компонента поточної архітектури.

## Дані та інтерфейс

PATH_CTRL має IN_OUT PATH: PATH_CFG, локальний canOperate: BOOL і повертає UINT. У стані без надання повертає 0; наприкінці — поточний STEP1. STEP1 обслуговує запуск/зупинку, STEP2 — відкриття/закриття. У шаблоні є також пара спеціалізованих SEQ_STRT_PATH_*/SEQ_STP_PATH_*, що використовують SEQ_TRANS_A.

## Поведінка

Спочатку перевіряється строк надання. Без нього функція завершується; за чинного надання очищає REQ, обробляє ABORT, виконує два CASE і споживає CMD. Основні коди обох автоматів: 0 — ініціалізація, 10 — зупинено/закрито, 20 — запускається/відкривається, 30 — працює/відкрито, 40 — зупиняється/закривається, 50 — переривання, 60 — перервано.

## Правила застосування

Не вводити цей автомат як обов’язковий командний рівень поточного PFw. Пасивний PATH агрегує, а фаза та ROUTE-секвенсер командують CM. Залишкові прямі виклики потрібно відрізняти від тексту в коментарях; декларації або локальні виклики не доводять залучення всієї гілки.

## Приклад реалізації

Приклад відтворює відповідний механізм перевіреної основи Machine Expert. Коментарі скорочено, оформлення ST узгоджено; технологічні імена в адаптованих фрагментах умовні. Цей текст не є протоколом компіляції або виконання. Залежності на типи та сервіси мають бути надані застосунком.

```st
FUNCTION PATH_CTRL : UINT
VAR_IN_OUT
    PATH : PATH_CFG;
END_VAR
VAR
    canOperate : BOOL;
END_VAR

canOperate := PATH.STA.RMTREADY;

PATH_ALLOC_CTRL(PATH := PATH);

IF NOT PATH.STA.ALLOCATED THEN
    PATH_CTRL := 0;
    RETURN;
END_IF

PATH.REQ.START := FALSE;
PATH.REQ.OPEN  := FALSE;
PATH.REQ.CLOSE := FALSE;
PATH.REQ.STOP  := FALSE;
PATH.REQ.ABORT := FALSE;

IF PATH.CMD.ABORT THEN
    PATH.STEP1 := 50;
    PATH.T_STEP1 := SYS.PLCCFG.TQMS;

    PATH.STEP2 := 50;
    PATH.T_STEP2 := SYS.PLCCFG.TQMS;
END_IF

CASE PATH.STEP1 OF

    0:

        IF PATH.STA.STRTD THEN
            PATH.STEP1 := 30;
        ELSE
            PATH.STEP1 := 10;
        END_IF

        PATH.T_STEP1 := SYS.PLCCFG.TQMS;

    10:

        IF PATH.CMD.START AND canOperate THEN
            PATH.STEP1 := 20;
            PATH.T_STEP1 := SYS.PLCCFG.TQMS;
        END_IF

    20:

        PATH.REQ.START := TRUE;

        IF PATH.CMD.STOP THEN
            PATH.STEP1 := 40;
            PATH.T_STEP1 := SYS.PLCCFG.TQMS;

        ELSIF PATH.STA.STRTD THEN
            PATH.STEP1 := 30;
            PATH.T_STEP1 := SYS.PLCCFG.TQMS;
        END_IF

    30:

        IF PATH.CMD.STOP THEN
            PATH.STEP1 := 40;
            PATH.T_STEP1 := SYS.PLCCFG.TQMS;
        END_IF

    40:

        PATH.REQ.STOP := TRUE;

        IF PATH.STA.STPD THEN
            PATH.STEP1 := 10;
            PATH.T_STEP1 := SYS.PLCCFG.TQMS;
        END_IF

    50:

        PATH.REQ.ABORT := TRUE;

        IF PATH.STA.STPD THEN
            PATH.STEP1 := 60;
            PATH.T_STEP1 := SYS.PLCCFG.TQMS;
        END_IF

    60:

        IF PATH.CMD.RESET AND PATH.STA.STPD THEN
            PATH.STEP1 := 10;
            PATH.T_STEP1 := SYS.PLCCFG.TQMS;
        END_IF

ELSE

    PATH.STEP1 := 0;
    PATH.T_STEP1 := SYS.PLCCFG.TQMS;

END_CASE

CASE PATH.STEP2 OF

    0:

        IF PATH.STA.OPND THEN
            PATH.STEP2 := 30;
        ELSE
            PATH.STEP2 := 10;
        END_IF

        PATH.T_STEP2 := SYS.PLCCFG.TQMS;

    10:

        IF PATH.CMD.OPEN AND canOperate THEN
            PATH.STEP2 := 20;
            PATH.T_STEP2 := SYS.PLCCFG.TQMS;
        END_IF

    20:

        PATH.REQ.OPEN := TRUE;

        IF PATH.CMD.CLOSE THEN
            PATH.STEP2 := 40;
            PATH.T_STEP2 := SYS.PLCCFG.TQMS;

        ELSIF PATH.STA.OPND THEN
            PATH.STEP2 := 30;
            PATH.T_STEP2 := SYS.PLCCFG.TQMS;
        END_IF

    30:

        IF PATH.CMD.CLOSE THEN
            PATH.STEP2 := 40;
            PATH.T_STEP2 := SYS.PLCCFG.TQMS;
        END_IF

    40:

        PATH.REQ.CLOSE := TRUE;

        IF PATH.CMD.OPEN AND canOperate THEN
            PATH.STEP2 := 20;
            PATH.T_STEP2 := SYS.PLCCFG.TQMS;

        ELSIF PATH.STA.CLSD THEN
            PATH.STEP2 := 10;
            PATH.T_STEP2 := SYS.PLCCFG.TQMS;
        END_IF

    50:

        PATH.REQ.ABORT := TRUE;

        IF PATH.STA.CLSD THEN
            PATH.STEP2 := 60;
            PATH.T_STEP2 := SYS.PLCCFG.TQMS;
        END_IF

    60:

        IF PATH.CMD.RESET AND PATH.STA.CLSD THEN
            PATH.STEP2 := 10;
            PATH.T_STEP2 := SYS.PLCCFG.TQMS;
        END_IF

ELSE

    PATH.STEP2 := 0;
    PATH.T_STEP2 := SYS.PLCCFG.TQMS;

END_CASE

PATH.CMD.START := FALSE;
PATH.CMD.OPEN  := FALSE;
PATH.CMD.CLOSE := FALSE;
PATH.CMD.STOP  := FALSE;
PATH.CMD.ABORT := FALSE;
PATH.CMD.RESET := FALSE;

PATH_CTRL := PATH.STEP1;
END_FUNCTION
```

## Особливості та межі

Залишковий PATH-секвенсер використовує той самий простий механізм кроку, але має власну командну логіку. Нижче адаптовано його пуск для шляху з одним конвеєром; `sequenceDone` — умовне ім'я BOOL-результату, решта дій відповідає перевіреній послідовності.

```st
sequenceDone := FALSE;
IF PATH.STA.STRTD THEN
    PATH.STEP1 := 1;
    PATH.T_STEP1 := 0;
    sequenceDone := TRUE;
ELSE
    CASE PATH.STEP1 OF
        1001:
            ReceiverConveyor.C.CMD.START := TRUE;
            sequenceDone := SEQ_TRANS_A(
                COND := ReceiverConveyor.C.STA.STRTD
                    AND (ReceiverConveyor.C.T_STEP1 >= 5000),
                TOSTEP := 1,
                STEP_NMB := PATH.STEP1, T_STEP := PATH.T_STEP1);
        ELSE
            SEQ_TRANS_A(COND := TRUE, TOSTEP := 1001,
                STEP_NMB := PATH.STEP1, T_STEP := PATH.T_STEP1);
    END_CASE
END_IF
```

Активних прямих викликів PATH_CTRL й залишкової пари PATH-секвенсерів у тілах POU не знайдено. Час T_STEP тут записується як TQMS-мітка, що несумісно з накопиченням тривалості в PATH_TIME_UPDATE. Відсутність виклику не є дозволом вилучати типи, функції або поля.

[Командні типи](path_commands_uk.md), [простий перехід](seq_trans_a_uk.md), [актуальні секвенсери](sequencers_uk.md).

## Перевірки

Критерії та процедури для цього компонента наведено в [плані перевірок процедурних компонентів](../tests/procedural_components_uk.md). Інтеграційні сценарії — у [загальному плані](../tests/procedural_control_uk.md). Runtime-перевірки під час підготовки опису не виконувалися.
