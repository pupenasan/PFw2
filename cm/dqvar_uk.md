[CM LVL1](lvl1_uk.md) > DQVAR

# DQVAR — дискретна вихідна змінна

[English](dqvar_en.md) | [Українська](dqvar_uk.md)



## Призначення та використання

`DQVAR` представляє дискретну команду від обладнання до виходу: пуск двигуна, відкривання клапана або дозвіл роботи. Значення `V` формується власником LVL2; обробник LVL1 передає його адаптеру I/O та супроводжує якістю й сервісними ознаками.

Команда пуску не є підтвердженням роботи. Результат дії перевіряється окремими сигналами, наприклад [DIVAR](divar_uk.md), у логіці LVL2. Правила власності й оброблення наведено в [загальному описі](lvl1_uk.md).

## Дані та інтерфейс

Таблиця 1. Дані та інтерфейс

| Поле | Тип | Призначення |
| --- | --- | --- |
| `V` | `BOOL` | Вихідне значення, сформоване LVL2 або форсуванням |
| `STA` | `VAR_STA` | Ознаки та службовий стан |
| `T_PREV` | `UDINT` | Пам'ять часової основи |
| `T_STEP1` | `UDINT` | Внутрішній накопичувач часу від зміни виходу |

`DQFN` приймає `ID : UDINT`, `CHBAD : BOOL`, отримує `VARCFG : DQVAR` та `VARHMI : VARHMI` через `IN_OUT` і формує вихід `DQ : BOOL`.

## Оброблення сигналу

За `STA.SML = TRUE` обробник зберігає програмно задане `STA.ALBAD` за [правилом LVL1](lvl1_uk.md). У прикладі коду нижче `CHBAD` ще копіюється безумовно.

На першому скані ініціалізується час, обнуляється `T_STEP1` та встановлюється `ENBL := TRUE`. Без форсування значення `V` передається у `DQ`. Під час зміни значення внутрішній накопичувач часу скидається; далі він збільшується на різницю часової основи.

Форсування обробляється подібно до `DIVAR`: за `STA.SET` береться `STA.V`, інакше використовується утримане значення; сервісні команди MIN/MAX задають 0/1. Після оброблення `STA.V` відповідає виходу, `ALBAD` отримує `CHBAD` лише за `SML = FALSE`, а `SET` і `SML` скидаються. Оновлюються `T_PREV`, сервісна публікація та пам'ять несправності.

`T_STEP1` є пам'яттю обробника, а не таймером роботи двигуна чи клапана. Статистику й технологічні витримки часу веде відповідний об'єкт обладнання.

## Незадіяний вихід та імітація

За загальним правилом незадіяний власником вихід не повинен отримувати технологічне керування. **У перевіреному `DQFN` немає блокування виходу за `NOT ENBL`: виконується `DQ := V`.** Саме скидання `ENBL` не вимикає фізичний вихід у цьому прикладі. Погоджене безпечне значення має забезпечувати інтеграція; для повного дотримання загального правила потрібна перевірка й адаптація реалізації.

Під час імітації `DQFN` передає `VARCFG.V` у `DQ`. Ознака `SML` не змінює цього присвоєння. За потреби відокремлення фізичного каналу передбачають на рівні I/O.

## Сервісне відображення і приклад

`VARHMI.V` містить 0.0/1.0, `STA` формується спільним відображенням; `VPRC` не оновлюється. Інверсія виходу цим алгоритмом не виконується. Поза імітацією якість виходу відображає вхід `CHBAD`; вона не доводить фактичного спрацювання виконавчого механізму.

Наприклад, LVL2 насоса формує `CSTRT.V`, а `DQFN` передає його в адаптер виходу. Інші алгоритми мають впливати на насос через його командний інтерфейс, не створюючи другого власника `CSTRT`.

Перевірки виходу, форсування та меж безпечного вимкнення наведено в [плані LVL1](../tests/lvl1_uk.md).


## Приклад реалізації

Нижче наведено структуру даних і повний текст обробника `DQFN` мовою ST. Спільні типи й допоміжні функції (`VAR_STA`, `VARHMI`, `VARSTA_TO_HMI`) наведено в [загальному описі LVL1](lvl1_uk.md#спільні-елементи-прикладів-реалізації). У середовищі з окремими редакторами декларацій і тіла функції відповідні частини тексту вводяться окремо.

Склад структури відповідає поточному опису PFw. Код відтворює описаний вище алгоритм та його обмеження; відмінності й умови використання спільної основи наведено в загальному описі.

### Структура даних

```st
TYPE DQVAR :
STRUCT
    STA : VAR_STA;
    V : BOOL;
    T_PREV : UDINT;
    T_STEP1 : UDINT;
END_STRUCT
END_TYPE
```

### Обробник DQFN

```st
FUNCTION DQFN : BOOL
VAR_INPUT
    ID : UDINT := 0;
    CHBAD : BOOL;
END_VAR
VAR_IN_OUT
    VARCFG : DQVAR;
    VARHMI : VARHMI;
END_VAR
VAR_OUTPUT
    DQ : BOOL;
END_VAR
VAR
    dT1 : UDINT;
END_VAR

// Початкове налаштування часової пам’яті.
IF SYS.PLCCFG.STA.SCN1 THEN
    VARCFG.T_PREV := SYS.PLCCFG.TQMS;

    VARCFG.T_STEP1 := 0;
    VARCFG.STA.ENBL := TRUE;
END_IF

dT1 := SYS.PLCCFG.TQMS - VARCFG.T_PREV;

// Сервісні команди форсування та повернення до звичайного оброблення.
IF VARHMI.STA.13 THEN
    VARCFG.STA.FRC := TRUE;
END_IF
IF VARHMI.STA.14 THEN
    VARCFG.STA.FRC := FALSE;
END_IF
IF VARCFG.STA.FRC THEN
    IF VARHMI.STA.11 THEN
        VARCFG.STA.VPREV := FALSE;
    END_IF
    IF VARHMI.STA.12 THEN
        VARCFG.STA.VPREV := TRUE;
    END_IF
END_IF

IF VARCFG.STA.FRC THEN
    IF VARCFG.STA.SET THEN
        IF VARCFG.V <> VARCFG.STA.V THEN
            VARCFG.T_STEP1 := 0;
        END_IF
        VARCFG.V := VARCFG.STA.V;
    ELSE
        VARCFG.V := VARCFG.STA.VPREV;
    END_IF
ELSE
    IF VARCFG.V <> VARCFG.STA.VPREV THEN
        VARCFG.T_STEP1 := 0;
    END_IF
END_IF
DQ := VARCFG.V;
VARCFG.STA.VPREV := DQ;

VARCFG.STA.V := VARCFG.V;
VARCFG.STA.SML := FALSE;
VARCFG.STA.SET := FALSE;
// Поточна якість надходить від адаптера I/O.
VARCFG.STA.ALBAD := CHBAD;

VARHMI.STA := VARSTA_TO_HMI(VARCFG.STA);

VARCFG.T_STEP1 := VARCFG.T_STEP1 + dT1;
IF VARCFG.T_STEP1 > 16#7FFF_FFFF THEN
    VARCFG.T_STEP1 := 16#7FFF_FFFF;
END_IF
VARCFG.T_PREV := SYS.PLCCFG.TQMS;

// Запам’ятовування несправності та оброблення квітування.
IF (VARCFG.STA.ENBL AND VARCFG.STA.ALBAD AND SYS.PLCCFG.TQ>=10) THEN
    VARCFG.STA.ALBADL := TRUE;
ELSIF NOT VARCFG.STA.ENBL OR VARCFG.STA.CMDACK THEN
    VARCFG.STA.ALBADL := FALSE;
END_IF
VARCFG.STA.CMDACK := FALSE;

VARHMI.STA := VARSTA_TO_HMI(VARCFG.STA);
VARHMI.V := BOOL_TO_REAL (VARCFG.STA.V);
END_FUNCTION
```
