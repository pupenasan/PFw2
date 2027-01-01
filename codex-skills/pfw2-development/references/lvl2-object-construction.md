# LVL2 Object Code Construction

Цей reference описує типову конструкцію коду LVL2-об'єкта PFw2. Це не готовий код для копіювання без змін, а переносимий шаблон секцій, залежностей і точок прийняття рішень.

Використовуй його, коли треба створити, перевірити або переписати функціональний блок LVL2-обладнання.

Наведені нижче фрагменти з `SYS.PLCCFG.CMDHMI = 16#7007` зберігають старий спосіб обміну лише як історичний приклад конструкції коду. У поточному контракті використовують контекст власної задачі та області й декодують `16#7010..16#7017`: біт 1 — квітування, біт 2 — деблокування. Не копіювати підтримку `16#7007` або неявне квітування при деблокуванні до нових обробників. Джерело чинних правил — [контракт виконання](runtime-contract.md).

## Принцип

LVL2-об'єкт є власником технологічної логіки обладнання. Він агрегує LVL1-змінні, формує команди до підлеглих виходів, публікує compact HMI state, обробляє параметри, тривоги, блокування та імітацію.

Якщо реалізація використовує один екземпляр FB для багатьох об'єктів одного типу, локальні змінні FB не є пам'яттю конкретного об'єкта. Пер-об'єктний стан має зберігатися в `EQCFG.C`, `EQCFG.RT` або іншій структурі, яка передається для конкретного обладнання.

## Мінімальна структура інтерфейсу

Типовий LVL2 FB має:

- `ID` як ідентифікатор об'єкта;
- `EQCFG` як конфігурацію, runtime/common state і параметри обладнання;
- `EQHMI` як компактний HMI/debug образ;
- набір `VAR_IN_OUT` LVL1-змінних, які належать цьому обладнанню;
- локальні змінні тільки для розрахунків поточного виклику.

Умовний IEC ST шаблон:

```iecst
FUNCTION_BLOCK SomeEqFB
VAR_INPUT
    ID : UDINT;
END_VAR

VAR_IN_OUT
    EQCFG : SomeEq_CFG;
    EQHMI : SomeEq_HMI;

    RDY   : DIVAR;
    RUN   : DIVAR;
    CSTRT : DQVAR;
END_VAR

VAR
    alcrit_prev : BOOL;
    alwrn_prev  : BOOL;
    albad_prev  : BOOL;

    bReady   : BOOL;
    bRunning : BOOL;
    cmdStart : BOOL;
    cmdStop  : BOOL;

    R0 : REAL;
    D0 : DINT;
    W0 : WORD;
END_VAR
```

Не вигадуй IO за аналогією з іншим типом. Спочатку перевір фактичний інтерфейс у masterdata або native artifact проєкту.

## Типовий порядок секцій

Порядок важливий, бо частина помилок PFw2 виникала саме через старий `AL3`, недоставлений `ACK` або передчасне скидання команд.

```iecst
// ================================== Identification
EQCFG.ID := ID;
EQHMI.ID := ID;
EQHMI.CULTUREID := EQCFG.CULTURE_ID;

alcrit_prev := EQCFG.C.ALM.AL1;
alwrn_prev  := EQCFG.C.ALM.AL2;
albad_prev  := EQCFG.C.ALM.AL3;

// ================================== LVL1 activation
RDY.STA.ENBL := NOT RDY.STA.DUMMY;
RUN.STA.ENBL := NOT RUN.STA.DUMMY;
CSTRT.STA.ENBL := NOT CSTRT.STA.DUMMY;

// ================================== HMI/equipment commands
cmdStart := EQHMI.CMD = 16#2011;
cmdStop  := EQHMI.CMD = 16#2012;

IF EQHMI.CMD = 16#2031 THEN
    EQCFG.C.STA.MAN := TRUE;
END_IF

IF EQHMI.CMD = 16#2032 THEN
    EQCFG.C.STA.MAN := FALSE;
END_IF

IF EQHMI.CMD = 16#2033 THEN
    EQCFG.C.STA.MAN := NOT EQCFG.C.STA.MAN;
END_IF

IF EQHMI.CMD = 16#2006 THEN
    EQCFG.C.STA.BLCK := TRUE;
END_IF

IF EQHMI.CMD = 16#2007 OR SYS.PLCCFG.CMDHMI = 16#7007 THEN
    EQALM_ACK(EQCFG.C);
    EQCFG.C.STA.BLCK := FALSE;
END_IF

// ================================== Commands to LVL1
EQCMD_TO_VAR(1, 0, 1, EQHMI.CMD, RDY.STA, R0, D0, W0, EQCFG.C);
EQCMD_TO_VAR(2, 0, 1, EQHMI.CMD, RUN.STA, R0, D0, W0, EQCFG.C);
EQCMD_TO_VAR(3, 0, 1, EQHMI.CMD, CSTRT.STA, R0, D0, W0, EQCFG.C);

// ================================== IO analysis
bReady := RDY.STA.ENBL AND RDY.STA.V AND NOT RDY.STA.ALBAD;
bRunning := RUN.STA.ENBL AND RUN.STA.V AND NOT RUN.STA.ALBAD;

// ================================== Core/common state
EQCFG.C.STA.RDY := bReady;
EQCFG.C.STA.RMT := TRUE;
EQCFG.C.STA.RMTREADY := bReady AND EQCFG.C.STA.RMT AND NOT EQCFG.C.STA.BLCK;

// ================================== Type-specific control logic
IF cmdStart AND EQCFG.C.STA.RMTREADY THEN
    CSTRT.V := TRUE;
END_IF

IF cmdStop OR EQCFG.C.STA.BLCK OR NOT bReady THEN
    CSTRT.V := FALSE;
END_IF

// ================================== State machine or state-oriented logic
// Update STEP/TRANS here or call the selected CORE helper.

// ================================== Technological alarms
EQCFG.C.ALM.AL1 := FALSE;
EQCFG.C.ALM.AL2 := FALSE;
// Type-specific latched alarms are reset only by ACK/unblock rules.

// ================================== Service aggregation from LVL1
EQCFG.C.STA.FRC := FALSE;
EQCFG.C.STA.DSBL := FALSE;
EQCFG.C.ALM.AL3 := FALSE;

VAR_TO_EQSTAIO(1, RDY.STA, EQHMI.IOSTA1, EQCFG.C);
VAR_TO_EQSTAIO(2, RUN.STA, EQHMI.IOSTA1, EQCFG.C);
VAR_TO_EQSTAIO(3, CSTRT.STA, EQHMI.IOSTA1, EQCFG.C);

// ================================== Auto block by actual current-cycle alarms
IF EQCFG.C.ALM.AL1 OR EQCFG.C.ALM.AL3 THEN
    EQCFG.C.STA.BLCK := TRUE;
END_IF

// ================================== HMI state
EQHMI.STA := 0;
EQHMI.STA.0 := EQCFG.C.STA.STRTD;
EQHMI.STA.3 := EQCFG.C.STA.STPD;
EQHMI.STA.12 := EQCFG.C.STA.FRC;
EQHMI.STA.13 := EQCFG.C.STA.BLCK;
EQHMI.STA.14 := NOT EQCFG.C.STA.RMTREADY;
EQHMI.STA.15 := EQCFG.C.STA.DSBL;
EQHMI.STA.16 := EQCFG.C.ALM.AL1;
EQHMI.STA.17 := EQCFG.C.ALM.AL2;
EQHMI.STA.18 := EQCFG.C.ALM.AL3;

// ================================== Clear transient commands
EQCFG.C.CMD := SYS.EQ_CMD_ZERO;
EQHMI.CMD := 0;

// ================================== PLC-level aggregation
EQ_TO_PLCSTAT(
    alcrit_prev := alcrit_prev,
    alwrn_prev := alwrn_prev,
    albad_prev := albad_prev,
    EQC := EQCFG.C
);
```

## Командні правила

- Команди HMI або PLC-level мають бути декодовані до виконання залежної від них логіки.
- Якщо команда представлена прапорцем у `EQCFG.C.CMD`, цей прапорець треба сформувати до виклику helper-функцій LVL1. Якщо helper явно приймає сирий `EQHMI.CMD`, як у наведеному шаблоні, не потрібно паралельно створювати друге неузгоджене представлення тієї самої команди.
- Якщо `EQALM_ACK` формує `ACK` для LVL1, він має виконатися до `EQCMD_TO_VAR`.
- `EQCFG.C.CMD` не можна скидати до того, як всі LVL1-змінні отримали команду.
- Фізичний вихід `C*` повинен мати одного власника. Для LVL2 це зазвичай сам equipment FB.
- Вихід не треба самозащіплювати від станів `STRTING` / `STRTD`; він має бути наслідком команди, готовності, блокування і типоспецифічної логіки.

## AL3 і блокування

`AL3` у common/core частині LVL2 є агрегатом службових помилок підлеглих LVL1-змінних. Його типова схема:

1. Перед `VAR_TO_EQSTAIO` скинути `EQCFG.C.ALM.AL3 := FALSE`.
2. `VAR_TO_EQSTAIO` або аналогічний helper агрегує актуальні `ALBADL`/діагностику у `AL3`.
3. Автоматичне блокування виконувати після формування актуального `AL3`.

Не блокувати обладнання за `AL3`, який залишився з попереднього циклу.

## Параметри та буфер

Конфігураційний параметр означується своїм призначенням налаштовувати поведінку, а набір доступних через буфер параметрів — його явним контрактом, наприклад зіставленням `PRM[n]` і `R_PRM[n]`. Для оцінки фактично реалізованого параметричного обміну перевіряти присвоєння читання й запису. Поле в `EQCFG` не стає persistent/configurable автоматично, а відсутність у буфері сама по собі не змінює його семантичного призначення.

Під час аналізу persistent-пам'яті рахувати не структуру `EQCFG` цілком, а фактичні присвоєння у секціях `REQBUF_READ` / `REQBUF_WRITE`.
