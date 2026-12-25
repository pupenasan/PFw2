[CM LVL2](lvl2_uk.md) > EQALM_ACK

# EQALM_ACK — квітування тривог обладнання

[English](eqalm_ack_en.md) | [Українська](eqalm_ack_uk.md)



## Призначення

Квітування дозволяє об'єкту скинути пам'ять оговорених причин тривог і передати запит квітування підлеглим LVL1. Воно не є командою пуску, зміни режиму або доказом усунення несправності.

## Інтерфейс і результат

Аргумент `EQCORE : MACHCORE` передається як IN_OUT. Функція очищує конкретний набір бітів `ALM` і встановлює `CMD.ACK := TRUE`. BOOL-результат у наведеному тілі не присвоюється; підтвердження слід оцінювати за станом об'єкта й маршрутом команди.

Очищуються `SPD`, `NSTRT`, `NSTP`, `USTP`, `LSAH`, `LSAL`, `LSA4`, `CURHH`, `ZSAH`, `ZSAL`, `SNSR`, `LSH`, `PSA`, `BPS`, `FLWBLCK`, `HAL`, `NOPN`, `NCLS`, `NATSRT`, `NATSTP`, `UATS`.

Це явний перелік, а не операція очищення всієї структури. Функція не очищує `AL1/AL2/AL3`, не змінює `STA.BLCK`, не скидає `CURH` та довільні окремі структури тривог типу. Їхню поведінку означує обробник обладнання. Причина, що продовжує діяти, може бути знову встановлена наступним обробленням.

## Порядок використання

Для конкретного об'єкта запит може бути адресним або загальним. У прийнятому числовому інтерфейсі адресне квітування має код `16#2007`, загальне — `16#7007`. Ці значення належать цьому інтерфейсу команд; джерело загального запиту в інших контекстах може бути іншим.

```st
IF EQHMI.CMD = 16#2007 OR SYS.PLCCFG.CMDHMI = 16#7007 THEN
    EQALM_ACK(EQCORE := EQCFG.C);
    EQCFG.C.STA.BLCK := FALSE;
    // Тут же квітуються додаткові фіксовані тривоги цього типу.
END_IF

// Далі ACK передається всім потрібним LVL1 через EQCMD_TO_VAR.
// CMD.ACK очищується лише після останнього адресата.
```

Очищення BLCK у прикладі виконує зовнішня гілка, а не EQALM_ACK. Після квітування обробник має переоцінити актуальні причини блокування й допустимість виходу. Короткий скид пам'яті не повинен непомітно перетворюватися на дозвіл роботи за активної несправності.

Запит до LVL1 переносить [EQCMD_TO_VAR](eqcmd_to_var_uk.md), а `CMDACK` споживається його обробником. За порядку «LVL1 → LVL2» результат може бути видимим наступного циклу. Публікувати ACK як гарантію одночасного очищення всіх рівнів не можна.

## Приклад реалізації

Використовується [MACHCORE та EQ_ALM](machcore_uk.md). Перелік типоспецифічних тривог не розширюється автоматично при додаванні нових полів до структури.

```st
FUNCTION EQALM_ACK : BOOL
VAR_IN_OUT
    EQCORE : MACHCORE;
END_VAR

EQCORE.ALM.SPD := FALSE;
EQCORE.ALM.NSTRT := FALSE;
EQCORE.ALM.NSTP := FALSE;
EQCORE.ALM.USTP := FALSE;
EQCORE.ALM.LSAH := FALSE;
EQCORE.ALM.LSAL := FALSE;
EQCORE.ALM.LSA4 := FALSE;
EQCORE.ALM.CURHH := FALSE;
EQCORE.ALM.ZSAH := FALSE;
EQCORE.ALM.ZSAL:= FALSE;
EQCORE.ALM.SNSR:= FALSE;
EQCORE.ALM.LSH := FALSE;
EQCORE.ALM.PSA := FALSE;
EQCORE.ALM.BPS := FALSE;
EQCORE.ALM.FLWBLCK := FALSE;
EQCORE.ALM.HAL := FALSE;
EQCORE.ALM.NOPN := FALSE;
EQCORE.ALM.NCLS := FALSE;
EQCORE.ALM.NATSRT := FALSE;
EQCORE.ALM.NATSTP := FALSE;
EQCORE.ALM.UATS := FALSE;

EQCORE.CMD.ACK := TRUE;
END_FUNCTION
```

## Перевірка

[План перевірок квітування](../tests/lvl2_common_uk.md#квітування).
