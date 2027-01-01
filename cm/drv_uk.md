# DRV — приводний механізм

[English](drv_en.md) | [Українська](drv_uk.md)



## Призначення та основа прикладу

DRV є прикладом CM LVL2 для приводного механізму з дискретною командою пуску: насоса, вентилятора, шнека або конвеєра. Об'єкт поєднує приймання команд, передпускове попередження, керування, оцінювання роботи, тривоги, статистику й інтерфейс оператора.

За основу взято готовий `driveFB`. Його алгоритм, типи `drive_CFG` / `drive_HMI` та імітатор `driveSml` перенесено з перевіреного експорту без зміни виконуваних операторів. Опис стосується дискретного привода; аналогового завдання швидкості в інтерфейсі `driveFB` немає. У споріднених `driveAtvFB` і `driveAtsFB` перевірено таку саму матрицю основного автомата, але їхні додаткові функції сюди не перенесено.

Загальні принципи — [CM LVL2](lvl2_uk.md), метод опису поведінки — [автомати обладнання](../general/FSM.md), навігація — [приклади LVL2](lvl2_examples_uk.md).

## Інтерфейс і власні дані

`driveFB` має вхід `ID : UDINT`. Дані об'єкта, HMI та сигнали передаються через `VAR_IN_OUT`. Пам'ять стану, передпуску, режиму, тривог і статистики зберігається в даних конкретного обладнання. Локальні булеві змінні FB є проміжними обчисленнями поточного виклику.

Таблиця 1. Параметри VAR_IN_OUT обробника driveFB

| Параметр | Тип | Призначення |
| --- | --- | --- |
| EQCFG | drive_CFG | Власні дані обладнання, ядро, налаштування та статистика |
| EQHMI | drive_HMI | Команда оператора, слово стану та діагностика сигналів |
| RMT | DIVAR | Дистанційне керування |
| LRUN | DIVAR | Місцевий запит на роботу |
| QYS | DIVAR | Живлення / дозвіл по місцю |
| CSTRT | DQVAR | Утримуваний вихід пуску |
| RUN | DIVAR | Підтвердження роботи |
| RDY | DIVAR | Готовність кола керування |

Обробник активує RDY, RUN, QYS, RMT і CSTRT. Для LRUN задіяність встановлюється як `NOT EQCFG.PRM.3`. Поле `drive_CFG.PRM : DWORD` є параметром цього типу й не тотожне вилученому старому `MACHCORE.PRM`.

Дані вхідних і вихідних LVL1 обробляються своїми функціями. `driveFB` формує `CSTRT.V`, а для оцінювання автомата читає `CSTRT.STA.V`. Це різні поля й різні фази циклу: граф не слід тлумачити як негайну реакцію на щойно прийняту команду HMI.

## Підготовка значень для автомата

Для звичайного залученого сигналу обробник обчислює булеву оцінку як `STA.ENBL AND STA.V AND NOT STA.ALBAD`. Зокрема:

```st
bRUN := RUN.STA.ENBL AND RUN.STA.V AND NOT RUN.STA.ALBAD;
bCSTRT := CSTRT.STA.ENBL AND CSTRT.STA.V AND NOT CSTRT.STA.ALBAD;
```

У графі нижче `C = bCSTRT`, `R = bRUN`. Окремого загального прапорця Q, який зупиняє всі переходи за поганої якості, тут немає. Недостовірний сигнал дає хибну булеву оцінку; службова діагностика збирається окремо.

Є явні конфігураційні винятки: dummy RDY, QYS і RMT дають відповідний дозвіл TRUE. Якщо одночасно dummy RDY, RUN і CSTRT, значення bRUN і bCSTRT приймаються рівними bQYS. Це конкретна поведінка цього прикладу, а не загальне правило для відсутнього датчика в будь-якому CM.

## Автомат операційного стану

Цей граф описує лише операційний стан привода. Режими, передпуск, блокування й тривоги не є його вузлами. Автомат оцінює вже доступні керування й підтвердження. Він не формує CSTRT та не обирає джерело команд. Передпуск, режими й тривоги обробляються окремо.

Таблиця 2. Стани driveFB

| Код | Стан | Публічна ознака |
| --- | --- | --- |
| 0 | Ініціалізація | Жодна з чотирьох операційних ознак ще не встановлена |
| 1 | Зупинено | STPD |
| 2 | Працює | STRTD |
| 3 | Зупиняється | STPING |
| 4 | Запускається | STRTING |

![Автомат готового привода driveFB](media/lvl2/driveFB-states.svg)

Рис. 1. Автомат операційного стану driveFB: початкові й робочі переходи

Таблиця 3. Повний перелік переходів driveFB для станів 0–4

| Ребро | Звідки → куди | Умова |
| --- | --- | --- |
| T01 | 0 → 1 | NOT R |
| T02 | 0 → 2 | R |
| T12 | 1 → 2 | C AND R |
| T14 | 1 → 4 | C AND NOT R |
| T21 | 2 → 1 | NOT C AND NOT R |
| T23 | 2 → 3 | NOT C AND R |
| T31 | 3 → 1 | NOT C AND NOT R |
| T32 | 3 → 2 | C AND R |
| T41 | 4 → 1 | NOT C AND NOT R |
| T42 | 4 → 2 | C AND R |

Це дві початкові та вісім робочих стрілок. Якщо для поточного стану жодна умова не істинна, він зберігається. Зокрема, за `C AND NOT R` стан 2 не переходить назад у 4: зникнення RUN під час роботи обробляється тривогою USTP. Так само немає прямих переходів 3 → 4, 4 → 3 або 1 → 3. Не слід домальовувати їх за аналогією з універсальною класифікацією C/R.

Підготовлену матрицю обробляє [MachEngFN](machengfn_uk.md). За виклик виконується щонайбільше один перехід; час стану скидається при переході. Функція повертає попередній STEP1, а публічні ознаки формуються з нового `EQCFG.C.STEP1`. У стані 0 рушій очищає рядки переходів 1–7; обробник заповнює їх знову наступного виклику.

## Команди, передпуск і керування

Для автоматичного режиму використовуються `EQCFG.C.CMD.START` і `STOP`. Для ручного режиму HMI передає `16#2011` — пуск, `16#2012` — стоп. Команди `16#2031`, `16#2032`, `16#2033` відповідно вмикають ручний режим, автоматичний режим або перемикають їх. Місцевий запит LRUN є окремою гілкою керування.

`cmdStop` поєднує стоп обраного джерела та BLCK. `PRESTART_CTRL` пропускає автоматичний START без передпуску. У ручному режимі він запускає витримку `T_PRESTART_SP`, подає одноцикловий запит попереджувального звуку й після витримки повертає імпульс дозволу пуску. STOP, блокування або неготовність скасовують передпуск. Ознака PRESTART не є додатковим кроком основного автомата.

Після прийнятого пуску CSTRT.V утримується: за відсутності умови нового присвоювання попереднє значення не змінюється. Це утримуваний вихід, а не самопідхоплення через STRTING/STRTD.

```st
IF (cmdStart AND EQCFG.C.STA.RMTREADY AND NOT cmdStop) OR (bLRUN AND NOT bRMT) THEN
    CSTRT.V := TRUE;
ELSIF cmdStop OR NOT EQCFG.C.STA.RMTREADY AND NOT bLRUN THEN
    CSTRT.V := FALSE;
END_IF;
```

Готовність до дистанційного керування формує `ReadyRmtCtrl` з RDY, QYS і RMT, враховуючи dummy та незадіяні сигнали. Конкретний порядок обчислень і вплив місцевої гілки наведено нижче серед особливостей реалізації.

## Тривоги та статистика

`EQ_ALM_MOTOR` викликається після оновлення операційних ознак. Він фіксує причини, а AL1 збирає як їхнє логічне АБО. У цьому обробнику bSPDC встановлено TRUE, bLSA — FALSE; фізичних сигналів контролю швидкості та підпору інтерфейс не містить.

Таблиця 4. Контроль привода у виклику EQ_ALM_MOTOR

| Причина | Умова встановлення |
| --- | --- |
| NSTRT | STRTING, T_STEP1 > 2000 мс, немає bRUN |
| NSTP | STPD або STPING, T_STEP1 > 2000 мс, bRUN активний |
| USTP | STRTD, bCSTRT активний, bRUN зник |
| FLWBLCK | STRTING або STRTD і команда CMD.FLWBLCK |
| SPD | STRTD, T_STEP1 > 5000 мс, немає bSPDC; у цьому прикладі bSPDC=TRUE |
| LSAH | STRTING або STRTD і bLSA; у цьому прикладі bLSA=FALSE |

Важлива точна межа часу — `>`, а не `>=`. Таймер береться з операційного стану, а не з доданого окремого таймера "доказу несправності". Причини скидає [EQALM_ACK](eqalm_ack_uk.md) при команді розблокування `16#2007` або загальній команді `16#7007`. Після цього поточні умови можуть знову встановити причину в тому самому виклику. Це поведінка попереднього коду нижче. Для нового контракту широкомовні квітування й деблокування задають незалежними бітами 1 і 2 групи `16#7010..16#7017`; `16#7007` не підтримується.

MTHR збільшується на одиницю за імпульсу P1S у стані STRTD: одиниці поля — секунди попри назву. STRSCNT збільшується при фактичному вході у стан 2; це не число натискань кнопки START. Переповнення, енергонезалежність і повний інтерфейс скидання цими операторами не встановлюються.

## HMI, I/O та параметричний буфер

RDY, RUN, QYS, RMT, LRUN і CSTRT мають відповідно I/O-номери 1, 2, 3, 4, 5 і 7. Номер 6 у цьому прикладі не зайнятий. Ця нумерація однакова для команд сигналам та пакування IOSTA1. ACK доставляється через EQCMD_TO_VAR до очищення ядра команд.

Слово HMI показує чотири операційні стани, PRESTART, живлення, режим, форсування, блокування, готовність, незадіяні сигнали, групи й окремі причини тривог. Конкретні позиції бітів наведено у повному коді нижче; вони є інтерфейсом цього прикладу, а не довільного LVL2. `PRESTART` передається через `EQHMI.STA.6`; біти `STA.0..5` відведено для операційних станів, з яких цей тип використовує чотири.

Через [буфер параметрів](../general/bufer.md) команда `16#0010` завантажує PRM у `PRM[0]`; команда `16#0011` записує його назад після перевірок ID, REQID/RESPID і HASH. `T_PRESTART_SP` цим обробником у буфер не передається. Наявність поля в CFG не означає його доступності через цей обмін.

## Імітація

Готовий `driveSml` має дзеркальний параметричний інтерфейс і працює з тими самими даними. Основний обробник та імітатор отримують `ID`, `EQCFG`, `EQHMI`, `RMT`, `LRUN`, `QYS`, `CSTRT`, `RUN`, `RDY`. Загальні рекомендації наведено в [описі імітації CM LVL2](lvl2_simulation_uk.md). Імітатор установлює SML сигналам, зокрема CSTRT, задає RDY/QYS/RMT=TRUE, LRUN=FALSE та `RUN.V := CSTRT.V`. Таким чином модель реагує на вихід, а не на приватний STEP1.

Це найпростіша модель без затримки, інерції, заклинювання чи відмов. Такі сценарії потребують окремої моделі або керованого тестового оточення. Повернене BOOL-значення driveSml у тілі не присвоюється; використовувати його як ознаку успіху не можна.

## Особливості й відхилення реалізації

Наведений код збережено як наявний приклад. Наступні спостереження не є рекомендованими правилами всіх об'єктів PFw2:

- Автомат і булеві оцінки обчислюються до команд та нового CSTRT.V. Реакція стану залежить від наступного оброблення LVL1 й порядку викликів.
- bAuto/bMan обчислюються до зміни MAN командою HMI; PRESTART_CTRL читає вже оновлений STA.MAN. Через це різні частини поточного виклику можуть бачити різні фази зміни режиму.
- Блокування читає AL3 до його нового збирання в кінці обробника. Новий службовий стан потрапляє до цього рішення лише наступного виклику.
- Умова `(bLRUN AND NOT bRMT)` стоїть у першій гілці встановлення CSTRT.V. Вона може мати пріоритет навіть за cmdStop або BLCK. Не слід описувати це як безумовну заборону будь-якого пуску блокуванням.
- Є присвоювання TRANS[5,0], [6,0], [7,0], але MachEngFN не перебирає ціль 0. Ці рядки не забезпечують заявленого повернення з 5–7; на робочий граф 0–4 вони не впливають.
- dT1 обчислюється після MachEngFN, який уже оновив T_PREV, і далі в цьому FB не використовується. Точний статус залежить від часової основи; цей вираз не є таймером автомата.
- Результат READ буфера й підтвердження WRITE не тотожні: очищення CMD після перевірки HASH змінює вміст, для якого рахувалась контрольна сума. Це слід враховувати клієнту за контрактом буфера.

Ці місця потребують окремого рішення щодо виправлення. У цьому описі вони не виправляються мовчки й не змінюються у вихідному проєкті.

## Реалізація ST і залежності

[Повний driveFB.st](../codex-skills/pfw2-development/references/lvl2-types/examples/driveFB.st), [типи drive_CFG / drive_HMI](../codex-skills/pfw2-development/references/lvl2-types/examples/drive-types.st), [driveSml.st](../codex-skills/pfw2-development/references/lvl2-types/examples/driveSml.st) та [чотири допоміжні обробники](../codex-skills/pfw2-development/references/lvl2-types/examples/drive-support.st) доступні окремими файлами. Підключення й інші залежності — [приклади LVL2](../examples/lvl2/README.md).

Декларації відновлено зі структурованого інтерфейсу експорту. З коментарів вилучено посилання на непублічний документ, а застарілі публічні посилання замінено посиланням на актуальний опис типу; виконувані оператори залишено без змін. Це статично звірений приклад, не нова компіляція або runtime-випробування. План перевірок — [окремо в tests](../tests/lvl2_examples_uk.md).

### Структури даних

```st
TYPE drive_CFG :
STRUCT
    ID : UDINT;
    C : MACHCORE;
    CULTURE_ID : UINT;
    MTHR : UDINT;
    STRSCNT : UDINT;
    PRM : DWORD;
    T_PRESTART : UDINT;
    T_PRESTART_SP : UDINT := 5000;
END_STRUCT
END_TYPE

TYPE drive_HMI :
STRUCT
    ID : UDINT;
    STA : DWORD;
    IOSTA1 : DWORD;
    CMD : UINT;
    CULTUREID : UINT;
END_STRUCT
END_TYPE
```

### Обробник driveFB

```st
FUNCTION_BLOCK driveFB
VAR_INPUT
    ID : UDINT;
END_VAR
VAR_IN_OUT
    EQCFG : drive_CFG;
    EQHMI : drive_HMI;
    RMT : DIVAR;
    LRUN : DIVAR;
    QYS : DIVAR;
    CSTRT : DQVAR;
    RUN : DIVAR;
    RDY : DIVAR;
END_VAR
VAR
    REQBUF_READ : BOOL;
    REQBUF_WRITE : BOOL;
    EQBUF : EQ_BUF;
    D0 : DINT;
    R0 : REAL;
    W0 : WORD;
    STEP1_PREV : UINT;
    dT1 : UDINT;
    bAuto : BOOL;
    bMan : BOOL;
    cmdStart : BOOL;
    cmdStop : BOOL;
    cmdLoadToBuf : BOOL;
    cmdWriteFromBuf : BOOL;
    alcrit_prev : BOOL;
    alwrn_prev : BOOL;
    albad_prev : BOOL;
    bRDY : BOOL;
    bQYS : BOOL;
    bRUN : BOOL;
    bRMT : BOOL;
    bLRUN : BOOL;
    bSPDC : BOOL;
    bLSA : BOOL;
    bCSTRT : BOOL;
END_VAR

// ініціалізація
IF SYS.PLCCFG.STA.SCN1 THEN
    ;
END_IF;
EQBUF := HMI.EQBUF;
EQCFG.ID := ID;

//запис попередніх станів для статистики
alcrit_prev := EQCFG.C.ALM.AL1;
alwrn_prev := EQCFG.C.ALM.AL2;
albad_prev := EQCFG.C.ALM.AL3;

// ---------------------- активація змінних
RDY.STA.ENBL   := TRUE;
RUN.STA.ENBL   := TRUE;
QYS.STA.ENBL   := TRUE;
RMT.STA.ENBL   := TRUE;
CSTRT.STA.ENBL := TRUE;
LRUN.STA.ENBL  := NOT EQCFG.PRM.3;


// ---------------------- IO аналіз
bRDY := RDY.STA.ENBL AND RDY.STA.V AND NOT RDY.STA.ALBAD;
bRUN := RUN.STA.ENBL AND RUN.STA.V AND NOT RUN.STA.ALBAD;
bQYS := QYS.STA.ENBL AND QYS.STA.V AND NOT QYS.STA.ALBAD;
bRMT := RMT.STA.ENBL AND RMT.STA.V AND NOT RMT.STA.ALBAD;
bLRUN := LRUN.STA.ENBL AND LRUN.STA.V AND NOT LRUN.STA.ALBAD;
bSPDC := TRUE;
bCSTRT := CSTRT.STA.ENBL AND CSTRT.STA.V AND NOT CSTRT.STA.ALBAD;
bLSA := FALSE;

IF RDY.STA.DUMMY THEN
    bRDY := TRUE;
END_IF
IF QYS.STA.DUMMY THEN
    bQYS := TRUE;
END_IF
IF RMT.STA.DUMMY THEN
    bRMT := TRUE;
END_IF

IF RDY.STA.DUMMY AND RUN.STA.DUMMY AND CSTRT.STA.DUMMY THEN
    bRUN := bQYS;
    bCSTRT := bQYS;
END_IF



// -------------- автомат станів
//0	ініціалізація
EQCFG.C.TRANS[0,1] := NOT bRUN;
EQCFG.C.TRANS[0,2] := bRUN;
//1	зупинена
EQCFG.C.TRANS[1,2] := bCSTRT AND bRUN;
EQCFG.C.TRANS[1,4] := bCSTRT AND NOT bRUN;
//2	запущена
EQCFG.C.TRANS[2,1] := NOT bCSTRT AND NOT bRUN;
EQCFG.C.TRANS[2,3] := NOT bCSTRT AND bRUN;
//3	зупиняється
EQCFG.C.TRANS[3,1] := NOT bCSTRT AND NOT bRUN;
EQCFG.C.TRANS[3,2] := bCSTRT AND bRUN;
//4	запускається
EQCFG.C.TRANS[4,1] := NOT bCSTRT AND NOT bRUN;
EQCFG.C.TRANS[4,2] := bCSTRT AND bRUN;
//5-7
EQCFG.C.TRANS[5,0] := TRUE;
EQCFG.C.TRANS[6,0] := TRUE;
EQCFG.C.TRANS[7,0] := TRUE;

STEP1_PREV := MachEngFN (EQCFG.C);
dT1 := SYS.PLCCFG.TQMS - EQCFG.C.T_PREV;

//-> STA oper
EQCFG.C.STA.STPD := EQCFG.C.STEP1 = 1;
EQCFG.C.STA.STRTD := EQCFG.C.STEP1 = 2;
EQCFG.C.STA.STPING := EQCFG.C.STEP1 = 3;
EQCFG.C.STA.STRTING := EQCFG.C.STEP1 = 4;
// -> STA mode
EQCFG.C.STA.RDY := bRDY; // є живлення на щиті
EQCFG.C.STA.RMT := bRMT; // в режимі керування від системи керувння
EQCFG.C.STA.QYS := bQYS; // є живлення по місцю
EQCFG.C.STA.RMTREADY := ReadyRmtCtrl (RDY := RDY, QYS:=QYS,  RMT:= RMT);
//FRC та DSBL обробляються нижче

bAuto := NOT EQCFG.C.STA.MAN;
bMan := EQCFG.C.STA.MAN;

// ================================== Commands
// Команди  https://github.com/pupenasan/PFw2/blob/main/codex-skills/pfw2-development/references/lvl2-types/drv.md
// руч/авт
IF EQHMI.CMD = 16#2031 THEN
    EQCFG.C.STA.MAN := TRUE;
END_IF;
IF EQHMI.CMD = 16#2032 THEN
    EQCFG.C.STA.MAN := FALSE;
END_IF;
IF EQHMI.CMD = 16#2033 THEN
    EQCFG.C.STA.MAN := NOT EQCFG.C.STA.MAN;
END_IF;
cmdLoadToBuf	:= EQHMI.CMD = 16#0010;

// заблокувати
IF EQHMI.CMD = 16#2006 THEN
    EQCFG.C.STA.BLCK := TRUE;
END_IF
// розблокувати
IF EQHMI.CMD = 16#2007 OR SYS.PLCCFG.CMDHMI = 16#7007 THEN
    EQALM_ACK (EQCFG.C);
    EQCFG.C.STA.BLCK := FALSE;
END_IF

EQ_ALM_MOTOR(
    bRUN := bRUN,
    bCSTRT := bCSTRT,
    bSPDC := bSPDC,
    bLSA := bLSA,
    T_NSTRT_SP_MS := 2000,
    T_NSTP_SP_MS := 2000,
    T_SPD_SP_MS := 5000,
    C := EQCFG.C
);
EQCFG.C.ALM.AL2 := FALSE;
//EQCFG.C.ALM.AL3 обробляються ничже

// ================================== Auto Blocks
IF EQCFG.C.ALM.AL1 OR EQCFG.C.ALM.AL3 THEN
    EQCFG.C.STA.BLCK := TRUE;
END_IF;

 // ================================== Controls
cmdStop := (bAuto AND EQCFG.C.CMD.STOP) OR (bMan AND EQHMI.CMD = 16#2012) OR EQCFG.C.STA.BLCK;
cmdStart := PRESTART_CTRL(
    CMD_START := (bAuto AND EQCFG.C.CMD.START) OR (bMan AND EQHMI.CMD = 16#2011),
    CMD_STOP := cmdStop,
    TSP_MS := EQCFG.T_PRESTART_SP,
    STA := EQCFG.C.STA,
    T_PRESTART := EQCFG.T_PRESTART
);
IF (cmdStart AND EQCFG.C.STA.RMTREADY AND NOT cmdStop) OR (bLRUN AND NOT bRMT)  THEN
    CSTRT.V :=	TRUE;
ELSIF cmdStop OR NOT EQCFG.C.STA.RMTREADY AND NOT bLRUN THEN
    CSTRT.V :=	FALSE;
END_IF;

//=================================== Статистика
IF sys.PLCCFG.PLS.P1S AND EQCFG.C.STA.STRTD THEN
    EQCFG.MTHR := EQCFG.MTHR + 1;
END_IF;
IF (EQCFG.C.STEP1 = 2 AND STEP1_PREV <> 2) THEN
    EQCFG.STRSCNT := EQCFG.STRSCNT + 1;
END_IF;

//================================== робота з буфером
REQBUF_READ := cmdLoadToBuf; (*запит на заповнення буферу*)
IF REQBUF_READ THEN
    EQBUF.ID := ID;
    EQBUF.REQID := EQBUF.REQID + 1;
    IF EQBUF.REQID >= 16#7FFF_FFFF THEN
        EQBUF.REQID :=1;
    END_IF
    EQBUF.CMD :=0;
    EQBUF.PRM[0] := EQCFG.PRM;
    EQBUF.HASH := F_EQBUF_HASH(EQBUF);
    EQBUF.RESPID := EQBUF.REQID;
END_IF
cmdWriteFromBuf	:= EQBUF.CMD = 16#0011;
REQBUF_WRITE :=
    cmdWriteFromBuf
    AND (EQBUF.ID = ID)
    AND (EQBUF.REQID <> EQBUF.RESPID)
    AND (EQBUF.HASH = F_EQBUF_HASH(EQBUF));
IF REQBUF_WRITE THEN
    EQCFG.PRM := EQBUF.PRM[0];
    EQBUF.CMD := 0;
    EQBUF.RESPID := EQBUF.REQID;
END_IF

// ================================== HMI
EQHMI.ID := ID;
// iovars
// Команди  https://github.com/pupenasan/PFw2/blob/main/codex-skills/pfw2-development/references/lvl2-types/drv.md
EQCMD_TO_VAR (1,0,1,EQHMI.CMD, RDY.STA, R0,D0,W0, EQCFG.C);
EQCMD_TO_VAR (2,0,1,EQHMI.CMD, RUN.STA, R0,D0,W0, EQCFG.C);
EQCMD_TO_VAR (3,0,1,EQHMI.CMD, QYS.STA, R0,D0,W0, EQCFG.C);
EQCMD_TO_VAR (4,0,1,EQHMI.CMD, RMT.STA, R0,D0,W0, EQCFG.C);
EQCMD_TO_VAR (5,0,1,EQHMI.CMD, LRUN.STA, R0,D0,W0, EQCFG.C);
//
EQCMD_TO_VAR (7,0,1,EQHMI.CMD, CSTRT.STA, R0,D0,W0, EQCFG.C);



EQCFG.C.ALM.AL3 := FALSE;
EQCFG.C.STA.FRC := FALSE;
EQCFG.C.STA.DSBL := FALSE;

VAR_TO_EQSTAIO (1,RDY.STA, EQHMI.IOSTA1, EQCFG.C);
VAR_TO_EQSTAIO (2,RUN.STA, EQHMI.IOSTA1, EQCFG.C);
VAR_TO_EQSTAIO (3,QYS.STA, EQHMI.IOSTA1, EQCFG.C);
VAR_TO_EQSTAIO (4,RMT.STA, EQHMI.IOSTA1, EQCFG.C);
VAR_TO_EQSTAIO (5,LRUN.STA, EQHMI.IOSTA1, EQCFG.C);
//
VAR_TO_EQSTAIO (7,CSTRT.STA, EQHMI.IOSTA1, EQCFG.C);

//скидання команд
EQCFG.C.CMD := sys.EQ_CMD_ZERO;
EQHMI.CMD := 0;
EQHMI.STA := 0;
EQHMI.STA.0 := EQCFG.C.STA.STRTD; 	// у роботі
EQHMI.STA.1 := EQCFG.C.STA.STRTING; 	// запускається
EQHMI.STA.2 := EQCFG.C.STA.STPING; 	// зупиняється
EQHMI.STA.3 := EQCFG.C.STA.STPD; 	// зупинений
EQHMI.STA.4 := FALSE;	//
EQHMI.STA.5 := FALSE;	//
EQHMI.STA.6 := EQCFG.C.STA.PRESTART; // передпускова затримка

EQHMI.STA.8 := NOT EQCFG.C.STA.QYS; 	// вікдлючене жвилення по місцю QYS
EQHMI.STA.9 := NOT EQCFG.C.STA.RDY; 	// немає жвилення на щиті QF1
EQHMI.STA.10 := NOT EQCFG.C.STA.RMT; 	// відключено за місцем
EQHMI.STA.11 := EQCFG.C.STA.MAN; 	// ручний режим зі SCADA
EQHMI.STA.12 := EQCFG.C.STA.FRC; 	// є форсовані канали
EQHMI.STA.13 := EQCFG.C.STA.BLCK; 	// заблокований
EQHMI.STA.14 := NOT EQCFG.C.STA.RMTREADY; 	// не готовий до керування з PLC/SCADA
EQHMI.STA.15 := EQCFG.C.STA.DSBL;

EQHMI.STA.16 := EQCFG.C.ALM.AL1; 	// є критична тривога 0x00010000
EQHMI.STA.17 := EQCFG.C.ALM.AL2; 	// є попредження 0x00020000
EQHMI.STA.18 := EQCFG.C.ALM.AL3; 	// є помилка наналу 0x00040000
EQHMI.STA.19 := EQCFG.C.ALM.SPD; 	// помилка по швидкості 0x00080000
EQHMI.STA.20 := EQCFG.C.ALM.NSTRT; 	// не запустився(немає зз з контактора) 0x00100000
EQHMI.STA.21 := EQCFG.C.ALM.NSTP; 	// не зупинився(немає зз з контактора) 0x00200000
EQHMI.STA.22 := EQCFG.C.ALM.LSAH; 	// помилка по підпору 0x00400000
EQHMI.STA.23 := FALSE; 	// високий струм - попередження
EQHMI.STA.24 := FALSE; 	// критично високий струм
EQHMI.STA.25 := EQCFG.C.ALM.USTP; 	// довільна зупинка / RUN зник без команди STOP
EQHMI.STA.26 := FALSE; //
EQHMI.STA.27 := FALSE; //
EQHMI.STA.28 := FALSE; //
EQHMI.STA.29 := FALSE; //
EQHMI.STA.30 := EQCFG.C.ALM.FLWBLCK; // блокування за потоком
EQHMI.STA.31 := FALSE; //

HMI.EQBUF := EQBUF;

EQ_TO_PLCSTAT (alcrit_prev := alcrit_prev, alwrn_prev := alwrn_prev, albad_prev := albad_prev, EQC:= EQCFG.C);
END_FUNCTION_BLOCK
```

### Імітатор driveSml

```st
FUNCTION driveSml : BOOL
VAR_INPUT
    ID : UDINT;
END_VAR
VAR_IN_OUT
    EQCFG : drive_CFG;
    EQHMI : drive_HMI;
    RMT : DIVAR;
    LRUN : DIVAR;
    QYS : DIVAR;
    CSTRT : DQVAR;
    RUN : DIVAR;
    RDY : DIVAR;
END_VAR
VAR
    step1prev : UINT;
END_VAR

RMT.STA.SML := TRUE;
LRUN.STA.SML := TRUE;
QYS.STA.SML := TRUE;
CSTRT.STA.SML := TRUE;
RUN.STA.SML := TRUE;
RDY.STA.SML := TRUE;

RDY.V := TRUE;
QYS.V := TRUE;
RMT.V := TRUE;
LRUN.V := FALSE;
RUN.V := CSTRT.V;
END_FUNCTION
```
