[CM LVL1](lvl1_uk.md) > WQVAR

# WQVAR — вихідна словна змінна

[English](wqvar_en.md) | [Українська](wqvar_uk.md)



## Призначення та використання

`WQVAR` передає 16-бітове командне слово або код від LVL2 до адаптера I/O. Наприклад, обладнання формує слово керування мережевим приводом. Значення його бітів належить профілю пристрою; універсальний обробник не означує команди пуску чи скидання аварії для довільного пристрою.

Тип є CM LVL1; вихідним словом володіє відповідне обладнання LVL2. [Спільні правила](lvl1_uk.md) описують власність, якість, незалежне оброблення й сервісний доступ.

## Дані та інтерфейс

Таблиця 1. Дані та інтерфейс

| Поле | Тип | Призначення |
| --- | --- | --- |
| `V` | `WORD` | Вихідне слово |
| `STA` | `VAR_STA` | Ознаки та службовий стан |

`WQFN` приймає `ID : UDINT`, `CHBAD : BOOL`, отримує `VARCFG : WQVAR`, `VARHMI : VARHMI` через `IN_OUT` і формує `WQ : WORD`.

## Оброблення сигналу

За `STA.SML = TRUE` обробник зберігає програмно задане `STA.ALBAD` за [правилом LVL1](lvl1_uk.md). У прикладі коду нижче `CHBAD` ще копіюється безумовно.

Без форсування використовується `V`, сформоване LVL2. Якщо при цьому `ENBL = FALSE`, значення скидається в 0. Після оброблення виконується `WQ := V`.

За активного форсування сервісне встановлення перетворює `VARHMI.V` у `DINT`, обмежує результат діапазоном 0…65535 та записує `WORD`. MIN задає 0, MAX — `16#FFFF`. За одночасних команд застосовується порядок: установлення, MIN, MAX, тому останньою є MAX. Форсування має пріоритет над гілкою `NOT ENBL`.

Обмеження після перетворення не гарантує коректності самого `REAL_TO_DINT` для надмірного, нечислового або іншого неприпустимого вхідного значення. Сервісний інтерфейс має передавати припустимі скінченні числа; граничні перетворення слід перевіряти на платформі.

`STA.V` формується як `V <> 0`, `SET` указує на прийняту команду встановлення, `ALBAD` копіюється з `CHBAD` лише за `SML = FALSE`, `SML` скидається. Під час імітації `WQFN` передає `VARCFG.V` у `WQ`. Ознака `SML` не змінює цього присвоєння. Запам'ятована несправність обробляється за спільним правилом.

## Застосування та сервісне відображення

`VARHMI.V` містить беззнакове число 0…65535, `STA` — упаковані ознаки; `VPRC` не оновлюється. MAX означає встановлення всіх бітів, а не універсальну команду "пуск". Для реального пристрою допустимість такого слова має оцінювати його профіль і погоджений сервісний режим.

Нуль — фактичне значення для незадіяного виходу в цьому прикладі. Чи є воно безпечним для конкретного пристрою, встановлює інтеграція. Сам по собі типовий обробник слова цього не доводить.

Наприклад, LVL2 формує потрібну комбінацію бітів у `CMD.V`, а `WQFN` передає слово адаптеру. Підтвердження команди надходить окремим [WIVAR](wivar_uk.md) та оцінюється обладнанням. Перевірки наведено в [плані LVL1](../tests/lvl1_uk.md).


## Приклад реалізації

Нижче наведено структуру даних і повний текст обробника `WQFN` мовою ST. Спільні типи й допоміжні функції (`VAR_STA`, `VARHMI`, `VARSTA_TO_HMI`) наведено в [загальному описі LVL1](lvl1_uk.md#спільні-елементи-прикладів-реалізації). У середовищі з окремими редакторами декларацій і тіла функції відповідні частини тексту вводяться окремо.

Склад структури відповідає поточному опису PFw. Код відтворює описаний вище алгоритм та його обмеження; відмінності й умови використання спільної основи наведено в загальному описі.

### Структура даних

```st
TYPE WQVAR :
STRUCT
    STA : VAR_STA;
    V : WORD;
END_STRUCT
END_TYPE
```

### Обробник WQFN

```st
FUNCTION WQFN : BOOL
VAR_INPUT
    ID : UDINT := 0;
    CHBAD : BOOL;
END_VAR
VAR_IN_OUT
    VARCFG : WQVAR;
    VARHMI : VARHMI;
END_VAR
VAR_OUTPUT
    WQ : WORD;
END_VAR
VAR
    dSetValue : DINT;
    bSetFromHMI : BOOL;
END_VAR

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
        dSetValue := REAL_TO_DINT(VARHMI.V);

        IF dSetValue < 0 THEN
            dSetValue := 0;
        ELSIF dSetValue > 65535 THEN
            dSetValue := 65535;
        END_IF

        VARCFG.V := UINT_TO_WORD(DINT_TO_UINT(dSetValue));
        bSetFromHMI := TRUE;
    END_IF

    IF VARHMI.STA.11 THEN
        VARCFG.V := 0;
        bSetFromHMI := TRUE;
    END_IF

    IF VARHMI.STA.12 THEN
        VARCFG.V := 16#FFFF;
        bSetFromHMI := TRUE;
    END_IF
ELSIF NOT VARCFG.STA.ENBL THEN
    VARCFG.V := 0;
END_IF

WQ := VARCFG.V;

VARCFG.STA.V := VARCFG.V <> 0;
VARCFG.STA.SET := bSetFromHMI;
// Поточна якість надходить від адаптера I/O.
VARCFG.STA.ALBAD := CHBAD;
VARCFG.STA.SML := FALSE;

// Запам’ятовування несправності та оброблення квітування.
IF (VARCFG.STA.ENBL AND VARCFG.STA.ALBAD AND SYS.PLCCFG.TQ>=10) THEN
    VARCFG.STA.ALBADL := TRUE;
ELSIF NOT VARCFG.STA.ENBL OR VARCFG.STA.CMDACK THEN
    VARCFG.STA.ALBADL := FALSE;
END_IF
VARCFG.STA.CMDACK := FALSE;

VARHMI.V := UINT_TO_REAL(WORD_TO_UINT(VARCFG.V));
VARHMI.STA := VARSTA_TO_HMI(VARCFG.STA);

WQFN := TRUE;
END_FUNCTION
```
