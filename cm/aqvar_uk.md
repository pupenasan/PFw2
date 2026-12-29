[CM LVL1](lvl1_uk.md) > AQVAR

# AQVAR — аналогова вихідна змінна

[English](aqvar_en.md) | [Українська](aqvar_uk.md)



## Призначення та використання

`AQVAR` представляє аналогове завдання від обладнання: швидкість, положення або іншу керуючу величину. LVL2 формує `V` у технічних одиницях, а LVL1 перетворює його в код вихідного каналу. Тип належить до CM LVL1; технологічне формування завдання залишається відповідальністю обладнання.

Завдання й виміряне положення або швидкість є різними сигналами. Для зворотного зв'язку можуть використовуватися [AIVAR](aivar_uk.md) чи інші типи. [Спільні правила](lvl1_uk.md) пояснюють власність даних, якість, обмін і задіяність.

## Дані та інтерфейс

Таблиця 1. Дані та інтерфейс

| Поле | Тип | Призначення |
| --- | --- | --- |
| `V` | `REAL` | Вихідне завдання в технічних одиницях |
| `STA` | `VAR_STA` | Ознаки та службовий стан |
| `LORAW`, `HIRAW` | `INT` | Коди, що відповідають кінцям технічної шкали |
| `LOENG`, `HIENG` | `REAL` | Кінці технічної шкали |
| `T_PREV` | `UDINT` | Час попереднього виклику |
| `STEP1` | `UINT` | Внутрішня пам'ять сирого вихідного коду з обмеженням для від'ємних значень |
| `T_STEP1` | `UDINT` | Внутрішній накопичувач часу від зміни коду |

`AQFN` приймає `ID : UDINT`, `CHBAD : BOOL`; має `IN_OUT VARCFG : AQVAR`, `VARHMI : VARHMI` і вихід `AQ : INT`. У структурі прикладу початкові точки масштабу — 4000…20000 та 0…100; проєкт має задати шкалу свого каналу.

## Оброблення сигналу

За `STA.SML = TRUE` обробник зберігає програмно задане `STA.ALBAD` за [правилом LVL1](lvl1_uk.md). У прикладі коду нижче `CHBAD` ще копіюється безумовно.

Після початкового налаштування часу обробник перевіряє масштаб. За майже нульової технічної ширини він підставляє 0…100, а за сирої ширини менше 1000 — 0…20000. Це захисна поведінка прикладу, а не вимога до всіх аналогових виходів.

За активного форсування команда встановлення приймає `VARHMI.V`, MIN/MAX вибирають числовий мінімум/максимум технічної шкали. Якщо форсування відсутнє та `ENBL = FALSE`, установлюється `V := LOENG`. Далі `V` обмежується числовими межами шкали й перетворюється:

```text
AQ = roundToINT((V − LOENG) × (HIRAW − LORAW) / (HIENG − LOENG) + LORAW)
```

Точні правила округлення й допустимість перетворення залежать від цільової платформи. За зворотної шкали `LOENG` може бути чисельно більшою межею: незадіяний вихід переходить саме до точки `LOENG`, а не обов'язково до найменшого числа.

Під час імітації `AQFN` передає в `AQ` результат масштабування `VARCFG.V`. Ознака `SML` не змінює цього присвоєння й наприкінці скидається. За потреби відокремлення фізичного каналу передбачають на рівні I/O. Фільтрування та обмеження швидкості зміни завдання в цьому обробнику не реалізовані.

## Стан, час і сервісний перегляд

`ALBAD` відображає `CHBAD` лише за `SML = FALSE`, а запам'ятована несправність обробляється за [спільним правилом](lvl1_uk.md). `STA.V` означує положення понад 5 % шкали. `VARHMI.V` містить технічне значення, `VPRC` — відсоток із обмеженням 0…100, `STA` — упакований стан. `SET` повідомляє про прийняте сервісне встановлення.

`T_STEP1` скидається при зміні `AQ` відносно пам'яті `STEP1`, потім накопичує час; `T_PREV` оновлюється кожного виклику. Від'ємний код зберігається в `STEP1` як 0. Тому для від'ємних виходів ця пам'ять не представляє повний попередній код і накопичення часу має обмеження. Використовувати його як загальний технологічний таймер не можна.

Наприклад, LVL2 регулювального клапана задає 25 %, а шкала 0…100 % → 4000…20000 дає код 8000. Це запит до каналу, а не доказ фактичного положення клапана. Перевірки масштабу, безпечної точки, форсування й часу наведено в [плані LVL1](../tests/lvl1_uk.md).


## Приклад реалізації

Нижче наведено структуру даних і повний текст обробника `AQFN` мовою ST. Спільні типи й допоміжні функції (`VAR_STA`, `VARHMI`, `VARSTA_TO_HMI`, `SCALEOUT`) наведено в [загальному описі LVL1](lvl1_uk.md#спільні-елементи-прикладів-реалізації). У середовищі з окремими редакторами декларацій і тіла функції відповідні частини тексту вводяться окремо.

Склад структури відповідає поточному опису PFw. Код відтворює описаний вище алгоритм та його обмеження; відмінності й умови використання спільної основи наведено в загальному описі.

### Структура даних

```st
TYPE AQVAR :
STRUCT
    STA : VAR_STA;
    V : REAL;
    LORAW : INT := 4000;
    HIRAW : INT := 20000;
    LOENG : REAL := 0.0;
    HIENG : REAL := 100.0;
    T_PREV : UDINT;
    STEP1 : UINT;
    T_STEP1 : UDINT;
END_STRUCT
END_TYPE
```

### Обробник AQFN

```st
FUNCTION AQFN : BOOL
VAR_INPUT
    ID : UDINT := 0;
    CHBAD : BOOL;
END_VAR
VAR_IN_OUT
    VARCFG : AQVAR;
    VARHMI : VARHMI;
END_VAR
VAR_OUTPUT
    AQ : INT;
END_VAR
VAR
    VALPRC : REAL;
    dT1 : UDINT;
    bSetFromHMI : BOOL;
    vMin : REAL;
    vMax : REAL;
END_VAR

// Початкове налаштування часової пам’яті.
IF SYS.PLCCFG.STA.SCN1 THEN
    VARCFG.T_PREV := SYS.PLCCFG.TQMS;
    VARCFG.T_STEP1 := 0;
END_IF

dT1 := SYS.PLCCFG.TQMS - VARCFG.T_PREV;

IF ABS(VARCFG.HIENG - VARCFG.LOENG) < 0.0001 THEN
    VARCFG.LOENG := 0.0;
    VARCFG.HIENG := 100.0;
END_IF

IF ABS(VARCFG.HIRAW - VARCFG.LORAW) < 1000 THEN
    VARCFG.LORAW := 0;
    VARCFG.HIRAW := 20000;
END_IF

IF VARCFG.LOENG <= VARCFG.HIENG THEN
    vMin := VARCFG.LOENG;
    vMax := VARCFG.HIENG;
ELSE
    vMin := VARCFG.HIENG;
    vMax := VARCFG.LOENG;
END_IF

// Сервісні команди форсування та повернення до звичайного оброблення.
IF VARHMI.STA.13 THEN
    VARCFG.STA.FRC := TRUE;
END_IF

IF VARHMI.STA.14 THEN
    VARCFG.STA.FRC := FALSE;
END_IF

bSetFromHMI := FALSE;

IF VARCFG.STA.FRC THEN
    IF VARHMI.STA.10 THEN
        bSetFromHMI := TRUE;
    END_IF

    IF VARHMI.STA.11 THEN
        VARHMI.V := vMin;
        bSetFromHMI := TRUE;
    END_IF

    IF VARHMI.STA.12 THEN
        VARHMI.V := vMax;
        bSetFromHMI := TRUE;
    END_IF

    IF bSetFromHMI THEN
        VARCFG.V := VARHMI.V;
    END_IF
ELSIF NOT VARCFG.STA.ENBL THEN
    VARCFG.V := VARCFG.LOENG;
END_IF

IF VARCFG.V < vMin THEN
    VARCFG.V := vMin;
ELSIF VARCFG.V > vMax THEN
    VARCFG.V := vMax;
END_IF

AQ := SCALEOUT(SCALEIN := VARCFG.V, RAWMIN := VARCFG.LORAW, RAWMAX := VARCFG.HIRAW, SCALEMIN := VARCFG.LOENG, SCALEMAX := VARCFG.HIENG);

IF AQ <> UINT_TO_INT(VARCFG.STEP1) THEN
    VARCFG.T_STEP1 := 0;
END_IF

IF AQ < 0 THEN
    VARCFG.STEP1 := 0;
ELSE
    VARCFG.STEP1 := INT_TO_UINT(AQ);
END_IF

VALPRC := (VARCFG.V - VARCFG.LOENG) * 100.0 / (VARCFG.HIENG - VARCFG.LOENG);

IF VALPRC < 0.0 THEN
    VALPRC := 0.0;
ELSIF VALPRC > 100.0 THEN
    VALPRC := 100.0;
END_IF

VARCFG.STA.V := VALPRC > 5.0;
VARCFG.STA.SET := bSetFromHMI;
// Поточна якість надходить від адаптера I/O.
VARCFG.STA.ALBAD := CHBAD;
VARCFG.STA.SML := FALSE;

VARHMI.V := VARCFG.V;
VARHMI.VPRC := REAL_TO_UINT(VALPRC);
VARHMI.STA := VARSTA_TO_HMI(VARCFG.STA);

VARCFG.T_STEP1 := VARCFG.T_STEP1 + dT1;
IF VARCFG.T_STEP1 > 16#7FFF_FFFF THEN
    VARCFG.T_STEP1 := 16#7FFF_FFFF;
END_IF

// Запам’ятовування несправності та оброблення квітування.
IF (VARCFG.STA.ENBL AND VARCFG.STA.ALBAD AND SYS.PLCCFG.TQ>=10) THEN
    VARCFG.STA.ALBADL := TRUE;
ELSIF NOT VARCFG.STA.ENBL OR VARCFG.STA.CMDACK THEN
    VARCFG.STA.ALBADL := FALSE;
END_IF
VARCFG.STA.CMDACK := FALSE;

VARCFG.T_PREV := SYS.PLCCFG.TQMS;
AQFN := TRUE;
END_FUNCTION
```
