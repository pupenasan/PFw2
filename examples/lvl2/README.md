# Програмні приклади LVL2

[English](README_EN.md) | [Українська](README.md)

> **Межі прикладу.** Глобальний `SYS.PLCCFG` належить до попередньої реалізації. Для [контексту задачі](../../runtime/plcfn_uk.md) потрібно адаптувати доступ до часу, команд і накопичувачів області.

Для [DRV](../../cm/drv_uk.md) використано готові `driveFB`, `drive_CFG`, `drive_HMI` та `driveSml` із перевіреного експорту. Виконувані оператори перенесено без змін.

[VLVD](../../cm/vlvd_uk.md) і [VLVA](../../cm/vlva_uk.md) поки містять нові навчальні реалізації EX_VLVD/EX_VLVA. Їх не слід вважати перенесеними з готового проєкту або runtime-перевіреними. Звірка driveFB не підтверджує їхніх алгоритмів.

## Готовий приклад DRV

Файли зберігаються зі скілом, щоб залишатися доступними після його окремого встановлення:

- [drive-types.st](../../codex-skills/pfw2-development/references/lvl2-types/examples/drive-types.st) — типи drive_CFG та drive_HMI з початковими значеннями експорту.
- [driveFB.st](../../codex-skills/pfw2-development/references/lvl2-types/examples/driveFB.st) — декларація та повне тіло FB.
- [driveSml.st](../../codex-skills/pfw2-development/references/lvl2-types/examples/driveSml.st) — готовий імітатор із дзеркальним інтерфейсом.
- [drive-support.st](../../codex-skills/pfw2-development/references/lvl2-types/examples/drive-support.st) — MachEngFN, ReadyRmtCtrl, PRESTART_CTRL і EQ_ALM_MOTOR.

Це текстове представлення окремих POU й типів, а не універсальний імпортний формат проєкту. Використати сумісні наявні спільні типи або [знімок ядра](../../codex-skills/pfw2-development/references/lvl2-types/examples/core.st) відповідно до [поточного опису](../../cm/machcore_uk.md). Не імпортувати дублікати; не повертати вилучене MACHCORE.PRM із попереднього експорту. Структура drive_CFG.PRM залишається типоспецифічним DWORD.

Обробнику також потрібні DIVAR/DQVAR, EQ_BUF, EQCMD_TO_VAR, VAR_TO_EQSTAIO, EQALM_ACK, F_EQBUF_HASH з допоміжними функціями та EQ_TO_PLCSTAT. Їхні контракти й приклади наведені в [CM LVL1](../../cm/lvl1_uk.md), [спільних елементах LVL2](../../cm/lvl2_uk.md) та [описі буфера](../../general/bufer.md). Вони не дублюються новими довільними алгоритмами.

Необхідний контекст містить SYS.PLCCFG з часовою основою, імпульсами, командами й агрегатами; SYS.EQ_CMD_ZERO; HMI.EQBUF. Його обслуговує погоджена інтеграція, зокрема PLCFN. Цей приклад не створює вигаданого замінника контексту або готового нового PLC-проєкту.

### Фрагмент виклику

```st
VAR
    DriveHandler : driveFB;
    DriveData : drive_CFG;
    DriveHmi : drive_HMI;
    RmtSignal : DIVAR;
    LocalRunSignal : DIVAR;
    IsolatorSignal : DIVAR;
    StartSignal : DQVAR;
    RunSignal : DIVAR;
    ReadySignal : DIVAR;
END_VAR

(* Після оброблення входів LVL1; до наступного оброблення виходу LVL1. *)
DriveHandler(
    ID := 1,
    EQCFG := DriveData,
    EQHMI := DriveHmi,
    RMT := RmtSignal,
    LRUN := LocalRunSignal,
    QYS := IsolatorSignal,
    CSTRT := StartSignal,
    RUN := RunSignal,
    RDY := ReadySignal
);
```

Це фрагмент виклику з умовним ID, без прив'язки до фізичних каналів. Для кількох об'єктів потрібні окремі CFG/HMI й сигнали; один локальний FB можна викликати послідовно, оскільки історія обладнання належить CFG. Порядок входів, LVL2, виходів, імітатора й PLCFN потрібно узгодити з обраною задачею.

Автомат driveFB читає CSTRT.STA.V до нового запису CSTRT.V, тому стан не обов'язково зміниться в циклі приймання команди. ACK доставляється сигналам самим обробником до очищення команд. Пакування HMI, читання/запис PRM і внесок у статистику PLC вже включені в наявний код; їх не потрібно описувати як відсутні заглушки. T_PRESTART_SP при цьому не входить до буферного зіставлення.

driveSml лише відтворює RUN.V=CSTRT.V без інерції й затримки. Особливості порядку обчислень, місцевої гілки, AL3 та нечинного відновлення з 5–7 описані в [документі DRV](../../cm/drv_uk.md). Вони збережені як спостереження про вихідний код, не як рекомендована поведінка всього каркасу.

## Навчальні приклади клапанів

Для EX_VLVD/EX_VLVA використати [types.st](../../codex-skills/pfw2-development/references/lvl2-types/examples/types.st), [common.st](../../codex-skills/pfw2-development/references/lvl2-types/examples/common.st), [vlvd.st](../../codex-skills/pfw2-development/references/lvl2-types/examples/vlvd.st) або [vlva.st](../../codex-skills/pfw2-development/references/lvl2-types/examples/vlva.st). Ці функції мають інший інтерфейс: окремі EX_*_DATA, EX_*_INPUT, INIT та DT_MS, прямий EX_STATE й насичення часу на 2 000 000 000. Ці механізми не належать готовому driveFB.

Їхній адаптер формує знімки входів, перевіряє скінченність REAL, передає виходи LVL1 та доставляє ACK_TO_IO до наступного оброблення сигналів. Імітатори, упакований HMI, буфер і енергонезалежне збереження для них ще не реалізовані. Межі, реакції виходів і відсутні можливості наведені в окремих описах типів.

## Перевірки

Виконано статичне порівняння перенесеного DRV з експортом. Нової компіляції та runtime-випробувань не виконано. [План перевірок](../../tests/lvl2_examples_uk.md) відокремлює готовий driveFB від навчальних клапанних обробників.
