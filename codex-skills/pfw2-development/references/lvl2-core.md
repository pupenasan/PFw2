# LVL2 CORE Pattern

Проєктування поведінки обладнання, функціональних елементів, станів і переходів описано в [equipment-state-machines.md](equipment-state-machines.md). Конструкція ядра нижче не замінює означення автомата конкретного типу.

`CORE` у PFw2 - це common/per-object частина LVL2-об'єкта: стан, команди, агреговані тривоги, блокування, readiness, статистика та, за потреби, матриця переходів автомата станів.

Цей reference описує конструкцію `CORE` і дає переносимий приклад реалізації. Назви полів можна адаптувати до конкретної платформи, але семантику бажано зберігати.

## Що входить у CORE

Точний контракт перевіреного MachEngFN та актуального MACHCORE відокремлено від умовного патерна нижче в [lvl2-common-elements.md](lvl2-common-elements.md). Описи для людини: `cm/machcore_uk.md` і `cm/machengfn_uk.md` у репозиторії документації.

Типова структура `CORE` містить:

- `STA` - common state обладнання;
- `CMD` - transient-команди від HMI/PLC/procedure;
- `ALM` - агреговані та latched-тривоги;
- `STEP1` - поточний стан автомата;
- `T_PREV` або аналог - часова пам'ять обраного алгоритму: попередній виклик для накопичення тривалості або час входу у стан для прямої різниці; ці способи не змішуються;
- `T_STEP1` або аналог - час перебування у стані;
- `TRANS` або інший опис дозволених переходів;
- лічильники і статистику, якщо вони є частиною common-рівня.

Ідентичність об'єкта зазвичай зберігається на рівні `EQCFG.ID` і дублюється в `EQHMI.ID`, а не всередині `EQCFG.C`. Якщо конкретна реалізація включає `ID` у `CORE`, це має бути явним контрактом цієї реалізації, а не загальним правилом PFw2.

Не клади в `CORE` приватну runtime-пам'ять LVL1-функцій. Наприклад, `AIVAR.T_PREV` або `DIFN`-таймери належать LVL1, а не LVL2.

У поточному описі ядра вилучено старе невикористане `MACHCORE.PRM : VAR_PRM`. Не відновлювати це поле під час звірки з попереднім експортом. Параметри самого обладнання не вилучено: вони належать даним конкретного типу.

## Умовні структури

```iecst
TYPE EQ_CORE_STA :
STRUCT
    RDY      : BOOL;
    QYS      : BOOL;
    RMT      : BOOL;
    RMTREADY : BOOL;
    MAN      : BOOL;
    BLCK     : BOOL;
    FRC      : BOOL;
    DSBL     : BOOL;

    STRTD    : BOOL;
    STPD     : BOOL;
    STRTING  : BOOL;
    STPING   : BOOL;
    PRESTART : BOOL;

    OPND     : BOOL;
    CLSD     : BOOL;
    OPNING   : BOOL;
    CLSING   : BOOL;
END_STRUCT
END_TYPE

TYPE EQ_CORE_CMD :
STRUCT
    START  : BOOL;
    STOP   : BOOL;
    OPEN   : BOOL;
    CLOSE  : BOOL;
    ACK    : BOOL;
    MOVETO : BOOL;
END_STRUCT
END_TYPE

TYPE EQ_CORE_ALM :
STRUCT
    AL1  : BOOL; // critical/process alarm aggregate
    AL2  : BOOL; // warning aggregate
    AL3  : BOOL; // service/channel bad aggregate
    SNSR : BOOL; // optional type-specific sensor alarm
    USTP : BOOL; // optional unexpected stop
    NOPN : BOOL; // optional not opened
    NCLS : BOOL; // optional not closed
END_STRUCT
END_TYPE

TYPE EQ_CORE :
STRUCT
    STA     : EQ_CORE_STA;
    CMD     : EQ_CORE_CMD;
    ALM     : EQ_CORE_ALM;
    STEP1   : UINT;
    T_PREV  : UDINT;
    T_STEP1 : UDINT;
    TRANS   : ARRAY[0..15, 0..15] OF BOOL;
END_STRUCT
END_TYPE
```

Це приклад структури, а не вимога мати саме такі DUT. У конкретній реалізації частина полів може називатися інакше або бути винесена в `RT`.

## Приклад CORE state engine

У наведеному нижче умовному рушії `T_PREV` зберігає час входу у стан. Це не дослівний алгоритм `MachEngFN`: той використовує `T_PREV` як час попереднього виклику, накопичує `T_STEP1` і повертає попередній номер стану. Семантику конкретного helper потрібно зберігати разом із його контрактом.

Автомат станів бажано робити пасивним спостерігачем: зовнішня логіка формує матрицю переходів або умови, а engine тільки обирає дозволений перехід і оновлює час стану.

```iecst
FUNCTION CORE_STATE_ENGINE : UINT
VAR_IN_OUT
    C : EQ_CORE;
END_VAR
VAR_INPUT
    NowMs : UDINT;
    MaxStep : UINT;
END_VAR
VAR
    i : UINT;
    nextStep : UINT;
    changed : BOOL;
END_VAR

// Time in current step. Use a monotonic source and rollover-safe subtraction
// appropriate for the selected runtime.
C.T_STEP1 := NowMs - C.T_PREV;

nextStep := C.STEP1;
changed := FALSE;

FOR i := 0 TO MaxStep DO
    IF C.TRANS[C.STEP1, i] THEN
        nextStep := i;
        changed := nextStep <> C.STEP1;
        EXIT;
    END_IF
END_FOR

IF changed THEN
    C.STEP1 := nextStep;
    C.T_PREV := NowMs;
    C.T_STEP1 := 0;
END_IF

CORE_STATE_ENGINE := C.STEP1;
```

Правило для переходів: логіка обладнання визначає, які переходи дозволені, але engine не має сам вирішувати технологічний сенс станів. Це зменшує ризик коду, який одночасно сам визначає поточний стан і сам собі наказує наступний стан без прозорої матриці.

## Приклад використання в LVL2

```iecst
// Clear transition matrix for current call if the platform does not do this elsewhere.
FOR i := 0 TO 15 DO
    FOR j := 0 TO 15 DO
        EQCFG.C.TRANS[i, j] := FALSE;
    END_FOR
END_FOR

// 0 - INIT
EQCFG.C.TRANS[0, 1] := NOT bReady;
EQCFG.C.TRANS[0, 2] := bReady AND NOT bRunning;
EQCFG.C.TRANS[0, 4] := bReady AND bRunning;

// 1 - STOPPED / NOT READY
EQCFG.C.TRANS[1, 2] := bReady;

// 2 - READY STOPPED
EQCFG.C.TRANS[2, 3] := cmdStart AND EQCFG.C.STA.RMTREADY;
EQCFG.C.TRANS[2, 1] := NOT bReady;

// 3 - STARTING
EQCFG.C.TRANS[3, 4] := bRunning;
EQCFG.C.TRANS[3, 2] := cmdStop OR EQCFG.C.STA.BLCK;

// 4 - STARTED
EQCFG.C.TRANS[4, 5] := cmdStop OR EQCFG.C.STA.BLCK OR NOT bReady;

// 5 - STOPPING
EQCFG.C.TRANS[5, 2] := NOT bRunning AND bReady;
EQCFG.C.TRANS[5, 1] := NOT bReady;

CORE_STATE_ENGINE(C := EQCFG.C, NowMs := SYS.PLCCFG.TQMS, MaxStep := 5);

EQCFG.C.STA.STPD := EQCFG.C.STEP1 = 1 OR EQCFG.C.STEP1 = 2;
EQCFG.C.STA.STRTING := EQCFG.C.STEP1 = 3;
EQCFG.C.STA.STRTD := EQCFG.C.STEP1 = 4;
EQCFG.C.STA.STPING := EQCFG.C.STEP1 = 5;
```

Для клапанів/засувок ті самі поля можуть відображатися як `OPND`, `CLSD`, `OPNING`, `CLSING`, а не `STRTD`/`STPD`.

## ACK і latched-стани

`CORE` повинен мати однозначне місце для ACK:

```iecst
IF unblockCommand THEN
    EQALM_ACK(EQCFG.C);
    EQCFG.C.STA.BLCK := FALSE;
END_IF
```

Якщо конкретний тип має latched-тривоги, які не покриває common helper, скидати їх у тій самій ACK/unblock-гілці.

Для LVL1 channel bad бажаний принцип такий:

- LVL1 може latch-ити коротку `ALBAD` у своєму стані, наприклад як `ALBADL`;
- LVL2 вирішує, чи агрегувати її в `AL3` і чи блокувати об'єкт;
- команда ACK має доходити з LVL2 до LVL1 до скидання transient-команд.

## Межа відповідальності

`CORE` не повинен знати конкретну електричну схему обладнання. Він не має сам читати `RDY`, `RUN`, `SOPN` або писати `CSTRT`. Це робить LVL2 FB. CORE лише зберігає common state, приймає підготовлені умови переходів і повертає узгоджений стан.
