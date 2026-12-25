[CM LVL2](lvl2_uk.md) > VAR_TO_EQSTAIO

# VAR_TO_EQSTAIO — діагностика сигналів обладнання

[English](var_to_eqstaio_en.md) | [Українська](var_to_eqstaio_uk.md)



## Призначення

Функція перетворює стан одного LVL1-сигналу на його компактне представлення в обладнанні й додає внесок до спільних ознак LVL2. Вона допомагає побачити, який сигнал спричинив форсування, незадіяність або службову несправність.

## Інтерфейс

Таблиця 1. Інтерфейс

| Аргумент | Тип, напрямок | Призначення |
| --- | --- | --- |
| `N` | `USINT`, INPUT | Номер сигналу, починаючи з 1 |
| `VARSTA` | `VAR_STA`, IN_OUT | Стан сигналу; наведене тіло лише читає його |
| `EQHMISTA` | `DWORD`, IN_OUT | Вибране слово IOSTA обладнання |
| `EQCORE` | `MACHCORE`, IN_OUT | Ядро, до якого додаються DSBL, FRC та AL3 |

Результат BOOL у наведеному тілі не встановлюється. Значущі результати — змінене слово й агрегати ядра.

## Формат слова IOSTA

Позиція всередині групи означується як `b = (N − 1) MOD 8`.

Таблиця 2. Формат слова IOSTA

| Позиція | Реальний сигнал | Dummy-сигнал |
| --- | --- | --- |
| `b` | `VARSTA.V` | FALSE |
| `b + 8` | `VARSTA.FRC` | FALSE |
| `b + 16` | `VARSTA.ALBADL` | FALSE |
| `b + 24` | FALSE | TRUE |

Для сигналів 1…8 обирають перше слово, для 9…16 — друге. Функція **не обирає слово за N**: воно передається аргументом. Тому сигнал 9, помилково переданий у перше слово, перезапише позицію сигналу 1. Нульовий N не має оговореного змісту й не повинен передаватися.

Місткість діагностичних слів і адресація команд різні: можливість показати сигнал 16 не означає, що його можна адресувати 4-бітовим номером у поточному EQCMD_TO_VAR. Для розширення потрібне узгодження командного формату.

## Агрегація

Для реального сигналу виконується логічне OR: `DSBL` із `NOT ENBL`, `FRC` із FRC сигналу, `AL3` із ALBADL. Dummy-сигнал лише отримує спеціальне представлення в слові й не додає цих внесків.

DSBL означає відключену участь реальної змінної LVL1 у логіці обладнання. Її значення та якість не повинні породжувати залежні технологічні тривоги; сам сигнал продовжує базове оброблення LVL1. Цей helper лише збирає ознаки: наведений безумовний внесок ALBADL не доводить виконання потрібного відбору за ENBL. Відповідність правилу забезпечують обробники сигналів та обладнання і перевіряють інтеграційними тестами.

Перед повним обходом своїх сигналів обробник обладнання очищує агрегати, а після всіх викликів використовує поточний результат. Очищення між сигналами втратить попередні внески. Інші біти EQHMISTA не змінюються цим викликом, тому неоновлювані позиції потрібно ініціалізувати за контрактом типу.

```st
EQCFG.C.STA.DSBL := FALSE;
EQCFG.C.STA.FRC := FALSE;
EQCFG.C.ALM.AL3 := FALSE;
VAR_TO_EQSTAIO(N := 1, VARSTA := Ready.STA,
    EQHMISTA := EQHMI.IOSTA1, EQCORE := EQCFG.C);
VAR_TO_EQSTAIO(N := 9, VARSTA := Pressure.STA,
    EQHMISTA := EQHMI.IOSTA2, EQCORE := EQCFG.C);
```

Приклад передбачає тип обладнання з двома словами IOSTA. Загальні правила вимагають, щоб незадіяний сигнал не створював непогодженої технологічної тривоги. Наведена функція сама **не перевіряє ENBL при додаванні ALBADL**. Очищення пам'яті несправності обробником LVL1 і порядок викликів можуть впливати на перехідний результат; потрібний відбір не гарантується лише назвою helper.

## Приклад реалізації

Використовуються [VAR_STA](lvl1_uk.md#спільні-елементи-прикладів-реалізації), [MACHCORE](machcore_uk.md) і наведена нижче операція встановлення біта.

```st
FUNCTION VAR_TO_EQSTAIO : BOOL
VAR_INPUT
    N : USINT;
END_VAR
VAR
    BitNo : USINT;
END_VAR
VAR_IN_OUT
    VARSTA : VAR_STA;
    EQHMISTA : DWORD;
    EQCORE : MACHCORE;
END_VAR

BitNo := (n - 1) MOD 8 ;
IF VARSTA.DUMMY THEN
    SetBitDWord (BitNo, FALSE, EQHMISTA);
    SetBitDWord (BitNo + 8, FALSE, EQHMISTA);
    SetBitDWord (BitNo + 16, FALSE, EQHMISTA);
    SetBitDWord (BitNo + 24, TRUE, EQHMISTA);
ELSE
    SetBitDWord (BitNo, VARSTA.V, EQHMISTA);
    SetBitDWord (BitNo + 8, VARSTA.FRC, EQHMISTA);
    SetBitDWord (BitNo + 16, VARSTA.ALBADL, EQHMISTA);
    SetBitDWord (BitNo + 24, FALSE, EQHMISTA);
    EQCORE.STA.DSBL := EQCORE.STA.DSBL OR NOT VARSTA.ENBL;
    EQCORE.STA.FRC := EQCORE.STA.FRC OR VARSTA.FRC;
     EQCORE.ALM.AL3:= EQCORE.ALM.AL3 OR VARSTA.ALBADL;
END_IF
END_FUNCTION
```

### Залежність SetBitDWord

Операція змінює рівно один біт переданого DWORD і повертає отримане слово. Допустимий номер біта для цього використання — 0…31.

```st
FUNCTION SetBitDWord : DWORD
VAR_INPUT
    BitNo : USINT;
    V : BOOL;
END_VAR
VAR_IN_OUT
    DWValue : DWORD;
END_VAR

IF V THEN
    DWValue := DWValue OR SHL(DWORD#1, BitNo);
ELSE
    DWValue := DWValue AND NOT SHL(DWORD#1, BitNo);
END_IF
SetBitDWord := DWValue;
END_FUNCTION
```

## Перевірка

[План перевірок представлення та агрегації I/O](../tests/lvl2_common_uk.md#представлення-сигналів).
