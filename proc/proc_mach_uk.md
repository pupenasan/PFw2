[PFw2](../README_UA.md) > [Процедурне керування](README.md) > [Перелік сутностей](program_entities_uk.md)

# PROC_MACH — рушій життєвого циклу фази

[English](proc_mach_en.md) | [Українська](proc_mach_uk.md)

> **Відкладено** [остаточне узгодження процедурного, рецептурного й координаційного керування](README.md).

## Призначення та використання

Спільний рушій обслуговує стан апаратурного етапу, типові команди, індикацію й часові перевірки. Він дозволяє технологічній фазі зосередитися на діях обладнання, не повторюючи однакове оброблення життєвого циклу.

Апаратурний етап має відокремлені внутрішню пам’ять, зовнішнє представлення й прикладні параметри. Рецептурний або операторський запит запускає роботу, а фактичні стани обладнання підтверджують її результат. Числове представлення та поля навчального Batch-інтерфейсу CMD/STA/MODE не тотожні цьому контракту.

**Статус.** Опис наявного компонента; приклад перевірено статичним аналізом експорту від 12 листопада 2026 року.

## Дані та інтерфейс

Таблиця 1. Зовнішні аргументи.

| Напрям | Аргумент | Зміст |
| --- | --- | --- |
| INPUT | ID: UINT | Ідентифікатор, який записується в CFG.ID. |
| IN_OUT | CFG: PROC_CFG | Внутрішні дані фази. |
| IN_OUT | HMI: PROC_HMI | Зовнішня команда й публікація статусу. |

Залежності: SYS.PLCCFG.STA.SCN1, SYS.PLCCFG.TQ та STAPRC_TO_DWORD. Номінальний INT-результат у тілі не присвоюється; він не є контрактом успіху або поточного стану.

## Поведінка

Рушій записує ID і успадкований CLSID, обробляє перший скан, частково фільтрує HMI-команди, поєднує їх із програмними запитами й обробляє зміну режиму. CMD_ABORT перед CASE переводить STEP1 у 11. Далі виконується гілка стану, після неї — формування STA, очищення команд, публікація HMI та оновлення часу.

Таблиця 2. Фактичні переходи основних гілок; перелічення відбиває порядок перевірок.

| Поточний стан | Умови й цілі |
| --- | --- |
| 1 IDLE | START AND ENBL → 13 |
| 13 STARTING | STARTING_CMPLT → 2; штатне завершення → 14; HOLD → 5; STOP → 9 |
| 2 RUNNING | штатне завершення → 14; PAUSE → 3; HOLD → 5; STOP → 9 |
| 14 COMPLETING | COMPLETING_CMPLT → 8; STOP → 9; програмний START → 13 |
| 3 PAUSING | PAUSING_CMPLT → 4; HOLD → 5; STOP → 9; штатне завершення → 14 |
| 4 PAUSED | RESUME → 2; штатне завершення → 14; HOLD → 5; STOP → 9 |
| 5 HOLDING | HOLDING_CMPLT → 6; STOP → 9; штатне завершення → 14 |
| 6 HELD | RESTART → 7; STOP → 9; штатне завершення → 14 |
| 7 RESTARTING | RESTARTING_CMPLT або штатне завершення спершу → 2; HOLD → 5; STOP → 9; штатне завершення пізніше → 14 |
| 8 COMPLETE | RESET → 1 |
| 9 STOPPING | STOPPING_CMPLT або службове завершення → 10; програмний START → 13 |
| 10 STOPPED | RESET → 1 |
| 11 ABORTING | ABORTING_CMPLT або T_STEP2>3000 або службове завершення → 12 |
| 12 ABORTED | RESET або START → 1 |

"Штатне завершення" тут — локальний CMD_CMPLT, сформований із CFG.CMD.RUNING_CMPLT або HMI-коду 9. В одному CASE працюють незалежні IF, тому пізніший істинний запис може перекрити попередній. Таблиця описує фактичний код, а не рекомендовану універсальну матрицю пріоритетів.

Приріст часу дорівнює (TQ-T_PREV)*1000. T_STEP1 накопичується лише при підсумковому RUNNING, скидається в IDLE/HELD; T_STEP2 накопичується поза простоєм та скидається при переходах. HMI отримує час перед поточним додаванням. Перевірки AMINENBL/AMAXENBL фіксують часові помилки без автоматичного STOP/HOLD.

## Правила застосування

Викликати після технологічної логіки один раз на цикл для окремого CFG. Команди повинні бути доставлені до очищення. Умови аварії й втрати готовності формує фаза. Показувати оператору зміст очікування; якщо потрібен журнал, забезпечити захоплення переходів окремим механізмом.

## Приклад реалізації

Приклад відтворює відповідний механізм перевіреної основи Machine Expert. Коментарі скорочено, оформлення ST узгоджено; технологічні імена в адаптованих фрагментах умовні. Цей текст не є протоколом компіляції або виконання. Залежності на типи та сервіси мають бути надані застосунком.

```st
FUNCTION PROC_MACH : INT
VAR_INPUT
    ID : UINT;
END_VAR
VAR_IN_OUT
    CFG : PROC_CFG;
    HMI : PROC_HMI;
END_VAR
VAR
    CMD_ABORT : BOOL;
    CMD_HOLD : BOOL;
    CMD_PAUSE : BOOL;
    CMD_RESET : BOOL;
    CMD_RESTART : BOOL;
    CMD_RESUME : BOOL;
    CMD_START : BOOL;
    CMD_STOP : BOOL;
    CMD_CMPLT : BOOL;
    T_STEPHMI : UINT;
    dt1 : UDINT;
END_VAR

CFG.ID:=ID;
CFG.CLSID := 16#3000;
IF sys.PLCCFG.STA.SCN1 THEN
    CFG.STEP2 := 0;
    CFG.STEP1 := 1;
END_IF

IF NOT CFG.CMD.ENBL THEN
   CFG.STA.ENCMD_START:=FALSE;
   CFG.STA.ENCMD_PAUSE:=FALSE;

   CFG.STA.ENCMD_CANCEL:=FALSE;
   CFG.STA.ENCMD_NEXT:=FALSE;
   CFG.STA.ENCMD_OK:=FALSE;
END_IF

IF NOT (
 (HMI.CMD=1 AND CFG.STA.ENCMD_START)
 OR HMI.CMD=2
 OR (HMI.CMD=3 AND CFG.STA.ENCMD_PAUSE)
 OR (HMI.CMD=4 AND CFG.STA.ENCMD_RESET)
 OR HMI.CMD=5
 OR (HMI.CMD=6 AND CFG.STA.ENCMD_HOLD)
 OR (HMI.CMD=7 AND CFG.STA.ENCMD_STOP)
 OR HMI.CMD =8
 OR HMI.CMD=9
 OR HMI.CMD>10)
     THEN
     HMI.CMD:=0;
END_IF

CMD_ABORT := CFG.CMD.ABORT OR HMI.CMD=8;
CMD_HOLD := CFG.CMD.HOLD OR HMI.CMD=6;
CMD_PAUSE :=CFG.CMD.PAUSE OR HMI.CMD=3;
CMD_RESET :=CFG.CMD.RESET OR HMI.CMD=4 OR HMI.CMD=1;
CMD_RESTART := CFG.CMD.RESTART OR HMI.CMD=5 OR HMI.CMD=1;
CMD_RESUME :=CFG.CMD.RESUME OR HMI.CMD=2 OR HMI.CMD=1;
CMD_START :=CFG.CMD.START OR HMI.CMD=1;
CMD_STOP :=CFG.CMD.STOP OR HMI.CMD=7;
CMD_CMPLT := CFG.CMD.RUNING_CMPLT OR HMI.CMD=9;

CASE HMI.CMD OF
 16#0102:
  CFG.STA.MAN:= FALSE;
  CFG.STA.SEMI:=FALSE;
 16#0103:
  CFG.STA.MAN:= TRUE;
  CFG.STA.SEMI:=FALSE;
 16#104:
  CFG.STA.MAN:= NOT CFG.STA.MAN;
  CFG.STA.SEMI:=FALSE;
 16#105:
  CFG.STA.MAN:= FALSE;
  CFG.STA.SEMI:=TRUE;
END_CASE

dt1 := (SYS.PLCCFG.TQ - CFG.T_PREV)*1000;

IF CMD_ABORT THEN CFG.STEP1:=11; END_IF
CASE CFG.STEP1 OF
 0:
   CFG.STEP1:=1;
 1:
      CFG.T_STEP1:=0; CFG.STA.TMAXERR:=FALSE; CFG.STA.TMINERR:=FALSE;
    IF CMD_START AND CFG.CMD.ENBL THEN
       CFG.STEP1:=13; CFG.STEP2:=13000; CFG.T_STEP2:=0;
    END_IF
    IF CFG.STEP2<1000 OR CFG.STEP2>1999 THEN
       CFG.STEP2:=1000;
    END_IF
 13:
    IF CFG.STEP2<13000 OR CFG.STEP2>13999 THEN
       CFG.STEP2:=13000;
    END_IF
    IF CFG.CMD.STARTING_CMPLT THEN
       CFG.STEP1:=2;CFG.STEP2:=2000;
       CFG.T_STEP2:=0;
    END_IF
    IF CMD_CMPLT THEN
       CFG.STEP1:=14;CFG.STEP2:=14000;
       CFG.T_STEP2:=0;
        IF CFG.PRM.AMINENBL AND CFG.T_STEP1<CFG.TMIN THEN
           CFG.STA.TMINERR:=TRUE;
        END_IF
    END_IF
    IF CMD_HOLD THEN
        CFG.STEP1:=5; CFG.STEP2:=5000;
        CFG.T_STEP2:=0;
    END_IF
    IF CMD_STOP THEN
        CFG.STEP1:=9; CFG.STEP2:=9000;
    CFG.T_STEP2:=0;
    END_IF
    IF CMD_ABORT THEN
        CFG.STEP1:=11; CFG.STEP2:=11000;
        CFG.T_STEP2:=0;
    END_IF
 2:
    IF CFG.STEP2<2000 OR CFG.STEP2>2999 THEN
       CFG.STEP2:=2000;
    END_IF
    IF CMD_CMPLT THEN
       CFG.STEP1:=14;CFG.STEP2:=14000;
       CFG.T_STEP2:=0;
        IF CFG.PRM.AMINENBL AND CFG.T_STEP1<CFG.TMIN THEN
           CFG.STA.TMINERR:=TRUE;
        END_IF
    END_IF
    IF CMD_PAUSE THEN
        CFG.STEP1:=3; CFG.STEP2:=3000;
        CFG.T_STEP2:=0;
    END_IF
    IF CMD_HOLD THEN
        CFG.STEP1:=5; CFG.STEP2:=5000;
        CFG.T_STEP2:=0;
    END_IF
    IF CMD_STOP THEN
        CFG.STEP1:=9; CFG.STEP2:=9000;
        CFG.T_STEP2:=0;
    END_IF
    IF CMD_ABORT THEN
        CFG.STEP1:=11; CFG.STEP2:=11000;
        CFG.T_STEP2:=0;
    END_IF
    IF CFG.PRM.AMAXENBL AND CFG.T_STEP1>=CFG.TMAX THEN
       CFG.STA.TMAXERR:=TRUE;
    END_IF
14:
    IF CFG.STEP2<14000 OR CFG.STEP2>14999 THEN
       CFG.STEP2:=14000;
    END_IF
    IF CFG.CMD.COMPLETING_CMPLT THEN
       CFG.STEP1:=8; CFG.STEP2:=8000;
       CFG.T_STEP2:=0;
    END_IF
    IF CMD_STOP THEN
        CFG.STEP1:=9; CFG.STEP2:=9000;
        CFG.T_STEP2:=0;
    END_IF
    IF CMD_ABORT THEN
        CFG.STEP1:=11;CFG.STEP2:=11000;
        CFG.T_STEP2:=0;
    END_IF
    IF CMD_START THEN
       CFG.STEP1:=13;CFG.STEP2:=13000;
       CFG.T_STEP2:=0;
    END_IF
3:
    IF CFG.STEP2<3000 OR CFG.STEP2>3999 THEN
       CFG.STEP2:=3000;
    END_IF
    IF CFG.CMD.PAUSING_CMPLT THEN
       CFG.STEP1:=4;CFG.STEP2:=4000;
       CFG.T_STEP2:=0;
    END_IF
    IF CMD_HOLD THEN
        CFG.STEP1:=5; CFG.STEP2:=5000;
        CFG.T_STEP2:=0;
    END_IF
    IF CMD_STOP THEN
        CFG.STEP1:=9; CFG.STEP2:=9000;
        CFG.T_STEP2:=0;
    END_IF
    IF CMD_CMPLT THEN
        CFG.STEP1:=14; CFG.STEP2:=14000;
        CFG.T_STEP2:=0;
    END_IF
    IF CMD_ABORT THEN
        CFG.STEP1:=11;CFG.STEP2:=11000;
        CFG.T_STEP2:=0;
    END_IF
4:
   CFG.CMD.PAUSING_CMPLT:=FALSE;
    IF CFG.STEP2<4000 OR CFG.STEP2>4999 THEN
       CFG.STEP2:=4000;
    END_IF
   IF CMD_RESUME THEN
        CFG.STEP1:=2;CFG.STEP2:=2000;
        CFG.T_STEP2:=0;
   END_IF
   IF CMD_CMPLT THEN
        CFG.STEP1 := 14; CFG.STEP2:=14000;
        CFG.T_STEP2:=0;
   END_IF
    IF CMD_HOLD THEN
        CFG.STEP1:=5; CFG.STEP2:=5000;
        CFG.T_STEP2:=0;
    END_IF
    IF CMD_STOP THEN
        CFG.STEP1:=9;CFG.STEP2:=9000;
        CFG.T_STEP2:=0;
    END_IF
    IF CMD_ABORT THEN
        CFG.STEP1:=11;CFG.STEP2:=11000;
        CFG.T_STEP2:=0;
    END_IF
5:
    IF CFG.STEP2<5000 OR CFG.STEP2>5999 THEN
       CFG.STEP2:=5000;
    END_IF
    IF CFG.CMD.HOLDING_CMPLT THEN
       CFG.STEP1:=6; CFG.STEP2:=6000;
       CFG.T_STEP2:=0;
    END_IF
    IF CMD_STOP THEN
        CFG.STEP1:=9; CFG.STEP2:=9000;
        CFG.T_STEP2:=0;
    END_IF
    IF CMD_CMPLT THEN
        CFG.STEP1:=14; CFG.STEP2:=14000;
        CFG.T_STEP2:=0;
    END_IF
    IF CMD_ABORT THEN
        CFG.STEP1:=11;CFG.STEP2:=11000;
        CFG.T_STEP2:=0;
    END_IF
6:
   CFG.T_STEP1:=0;
    IF CFG.STEP2<6000 OR CFG.STEP2>6999 THEN
       CFG.STEP2:=6000;
    END_IF
    IF CMD_RESTART THEN
        CFG.STEP1:=7;CFG.STEP2:=7000;
        CFG.T_STEP2:=0;
    END_IF
    IF CMD_STOP THEN
        CFG.STEP1:=9;CFG.STEP2:=9000;
        CFG.T_STEP2:=0;
    END_IF
    IF CMD_CMPLT THEN
        CFG.STEP1:=14; CFG.STEP2:=14000;
        CFG.T_STEP2:=0;
    END_IF
    IF CMD_ABORT THEN
        CFG.STEP1:=11;CFG.STEP2:=11000;
        CFG.T_STEP2:=0;
    END_IF
    IF CMD_CMPLT THEN
       CFG.STEP1:=14;CFG.STEP2:=14000;
       CFG.T_STEP2:=0;
    END_IF
7:
    IF CFG.STEP2<7000 OR CFG.STEP2>7999 THEN
       CFG.STEP2:=7000;
    END_IF
    IF CFG.CMD.RESTARTING_CMPLT  OR CMD_CMPLT THEN
       CFG.STEP1:=2;CFG.STEP2:=2000;
       CFG.T_STEP2:=0;
    END_IF
    IF CMD_HOLD THEN
        CFG.STEP1:=5; CFG.STEP2:=5000;
        CFG.T_STEP2:=0;
    END_IF
    IF CMD_STOP THEN
        CFG.STEP1:=9; CFG.STEP2:=9000;
        CFG.T_STEP2:=0;
    END_IF
    IF CMD_CMPLT THEN
        CFG.STEP1:=14; CFG.STEP2:=14000;
        CFG.T_STEP2:=0;
    END_IF
    IF CMD_ABORT THEN
        CFG.STEP1:=11;CFG.STEP2:=11000;
        CFG.T_STEP2:=0;
    END_IF
8:
    IF CFG.STEP2<8000 OR CFG.STEP2>8999 THEN
       CFG.STEP2:=8000;
    END_IF
    IF CMD_RESET THEN
        CFG.STEP1:=1; CFG.STEP2:=1000;
        CFG.T_STEP2:=0;
    END_IF
9:
    IF CFG.STEP2<9000 OR CFG.STEP2>9999 THEN
       CFG.STEP2:=9000;
    END_IF
    IF CMD_ABORT THEN
        CFG.STEP1:=11;CFG.STEP2:=11000;
        CFG.T_STEP2:=0;
    END_IF
    IF CFG.CMD.STOPPING_CMPLT OR CMD_CMPLT THEN
       CFG.STEP1:=10;CFG.STEP2:=10000;
       CFG.T_STEP2:=0;
    END_IF
    IF CMD_START THEN
       CMD_STOP:=FALSE;
       CFG.STEP1:=13;CFG.STEP2:=13000;
       CFG.T_STEP2:=0;
    END_IF
10:
   CFG.CMD.STOPPING_CMPLT:=FALSE;
    IF CFG.STEP2<10000 OR CFG.STEP2>10999 THEN
       CFG.STEP2:=10000;
    END_IF
    IF CMD_RESET THEN
        CFG.STEP1:=1;CFG.STEP2:=1000;
        CFG.T_STEP2:=0;
    END_IF
 11:
    IF CFG.STEP2<11000 OR CFG.STEP2>11999 THEN
       CFG.STEP2:=11000;
    END_IF
    IF CFG.CMD.ABORTING_CMPLT OR CFG.T_STEP2>3000  OR CMD_CMPLT THEN
       CFG.STEP1:=12;CFG.STEP2:=12000;
       CFG.T_STEP2:=0;
    END_IF
12:
    IF CFG.STEP2<11000 OR CFG.STEP2>11999 THEN
       CFG.STEP2:=11000;
    END_IF
    IF CMD_RESET OR CMD_START THEN
        CFG.STEP1:=1;CFG.STEP2:=1000;
        CFG.T_STEP2:=0;
    END_IF
ELSE
   CFG.STEP1:=0;CFG.STEP2:=0;
END_CASE

CFG.STA.IDLE:=(CFG.STEP1=1);
CFG.STA.RUNNING:=(CFG.STEP1=2);
CFG.STA.PAUSING:=(CFG.STEP1=3);
CFG.STA.PAUSED:=(CFG.STEP1=4);
CFG.STA.HOLDING:=(CFG.STEP1=5);
CFG.STA.HELD:=(CFG.STEP1=6);
CFG.STA.RESTARTING:=(CFG.STEP1=7);
CFG.STA.COMPLETE:=(CFG.STEP1=8);
CFG.STA.STOPPING:=(CFG.STEP1=9);
CFG.STA.STOPPED:=(CFG.STEP1=10);
CFG.STA.ABORTING:=(CFG.STEP1=11);
CFG.STA.ABORTED:=(CFG.STEP1=12);
CFG.STA.STARTING:=(CFG.STEP1=13);
CFG.STA.COMPLETING:=(CFG.STEP1=14);
CFG.STA.WRK :=CFG.STA.RUNNING OR CFG.STA.STARTING OR CFG.STA.COMPLETING OR CFG.STA.RESTARTING;
CFG.STA.NOTWRK :=CFG.STA.COMPLETE OR CFG.STA.STOPPED OR CFG.STA.ABORTED OR CFG.STA.IDLE;

CFG.STA.ENCMD_START:= CFG.STA.ABORTED OR CFG.STA.STOPPED OR CFG.STA.COMPLETE OR CFG.STA.HELD OR CFG.STA.PAUSED OR CFG.STA.IDLE;
CFG.STA.ENCMD_PAUSE:= CFG.STA.RUNNING;
CFG.STA.ENCMD_RESET:= CFG.STA.STOPPED OR CFG.STA.ABORTED OR CFG.STA.COMPLETE;
CFG.STA.ENCMD_HOLD:= CFG.STA.RUNNING OR cfg.STA.PAUSING OR cfg.STA.PAUSED OR cfg.STA.COMPLETING;
CFG.STA.ENCMD_STOP:= CFG.STA.STARTING OR CFG.STA.RUNNING OR CFG.STA.COMPLETING OR CFG.STA.PAUSING OR CFG.STA.PAUSED OR CFG.STA.HOLDING OR CFG.STA.HELD;

CFG.STA.ALM := CFG.STA.TMINERR OR CFG.STA.TMAXERR;
CFG.STA.ENBL := CFG.CMD.ENBL;

CFG.CMD.ABORT := FALSE;
CFG.CMD.HOLD := FALSE;
CFG.CMD.PAUSE := FALSE;
CFG.CMD.RESET := FALSE;
CFG.CMD.RESTART := FALSE;
CFG.CMD.RESUME := FALSE;
CFG.CMD.START := FALSE;
CFG.CMD.STOP := FALSE;

CFG.CMD.PAUSING_CMPLT:= FALSE;
CFG.CMD.RUNING_CMPLT:= FALSE;
CFG.CMD.HL_RUNNING_CMPLT:= FALSE;
CFG.CMD.RESTARTING_CMPLT:= FALSE;
CFG.CMD.HOLDING_CMPLT:= FALSE;
CFG.CMD.STOPPING_CMPLT:= FALSE;
CFG.CMD.ABORTING_CMPLT:= FALSE;
CFG.CMD.STARTING_CMPLT:= FALSE;
CFG.CMD.COMPLETING_CMPLT:= FALSE;

HMI.CMD:=0;
HMI.STA:=STAPRC_TO_DWORD (CFG.STA);
HMI.T_STEP1:=CFG.T_STEP1;
HMI.STEP1 :=CFG.STEP1;

IF NOT (CFG.STA.IDLE) THEN
   HMI.T_STEP2 :=CFG.T_STEP2;
ELSE
   HMI.T_STEP2 := 0;
END_IF
HMI.STEP2 :=CFG.STEP2;

CFG.T_PREV := SYS.PLCCFG.TQ;

IF CFG.STEP1=2 THEN
   CFG.T_STEP1:=CFG.T_STEP1+ dt1;
    IF CFG.T_STEP1>16#7fffffff THEN CFG.T_STEP1:=16#7fffffff;END_IF
END_IF

CFG.T_STEP2:=CFG.T_STEP2+dt1;
IF CFG.T_STEP2>16#7fffffff THEN CFG.T_STEP2:=16#7fffffff;END_IF

IF CFG.STA.IDLE THEN
   CFG.T_STEP2 := 0;
END_IF
END_FUNCTION
```

## Особливості та межі

Секундна основа означає дискретність 1000 мс, хоча одиниці таймерів — мілісекунди. Після відновлення паузи крок стає 2000; довільна позиція не відновлюється автоматично. ENBL не маскує всі HMI-команди; програмний START у STOPPING/COMPLETING має окрему неперевірену цим дозволом гілку.

ABORTED помилково нормалізує STEP2 до діапазону 11000…11999. Попереднє присвоєння ABORT задає лише STEP1; попередній T_STEP2 може вплинути на тайм-аут ABORTING уже в цьому виклику. Прикладна ознака технологічної тривоги в STA.ALM перекривається OR часових помилок. Обмеження таймерів після додавання не є повним доведенням відсутності переповнення. Це явні особливості й дефекти основи; виправлення коду не проводилося.

[Команди](cmdprc_uk.md), [статус](staprc_uk.md), [відхилення](implementation_uk.md).

## Перевірки

Критерії та процедури для цього компонента наведено в [плані перевірок процедурних компонентів](../tests/procedural_components_uk.md). Інтеграційні сценарії — у [загальному плані](../tests/procedural_control_uk.md). Runtime-перевірки під час підготовки опису не виконувалися.
