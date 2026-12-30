# Попередня реалізація PLCFN у Machine Expert

[English](plcfn_example_en.md) | [Українська](plcfn_example_uk.md)

У цьому прикладі `PLCFN` — функціональний блок з параметрами. Він суміщає сервіси задачі й обмін із ПЛК. Для нового застосунку див. [контракт TASKFN і координатора PLCFN](plcfn_uk.md), розділ 3.

## 1. Інтерфейс і виклик

```pascal
FUNCTION_BLOCK PLCFN
VAR_IN_OUT
    PLC: PLC_CFG; // дані контексту виконання
    PLCHMI: PLC_HMI; // зовнішній інтерфейс стану та команд
END_VAR
```

У наведеному варіанті основну задачу обслуговує пара `SYS.PLCFN` та `SYS.PLCCFG`, яка одночасно представляє загальний стан runtime PLC. В аргумент `PLCHMI` передається відповідний зовнішній об'єкт, наприклад `HMI.PLC1`.

```pascal
SYS.PLCFN(PLC := SYS.PLCCFG, PLCHMI := HMI.PLC1);
```

Пам'ять екземпляра включає `FirstScan`, `NextScan`, попередній набір часових бітів `TMBITS_PREV`, екземпляри `BLINK`, змінні RTC та діагностики задачі. `LocalTime_ofset` має початкове значення `2` і використовується як фіксований зсув у годинах від UTC. Автоматичного переходу на літній час у перевіреному тілі блока немає.

У прикладі реалізації для цього використовують внутрішні ознаки `FirstScan` і `NextScan`. Обнуляються `TQ`, `TQMS`, часові біти `TMBITS_CUR/TMBITS_PREV` та `BELLON`, `BELLALM`, `BELLBAD`. `TQM` цим кодом не обнуляється.

У цьому блоці `TQ` збільшується за `P1S`, а `TQM` — за `P60S`, окрім першого скану. Обидва лічильники обмежено значенням `16#7FFF_FFFF`.

Частина оголошених допоміжних змінних не використовується. Їхня наявність не визначає додаткових функцій блока.

## 2. Обмін, команди та сигналізація

У прикладі реалізації `PLCHMI.STA := PLC.STA_PERM`, `PLCHMI.ALM := PLC.ALM1_PERM`. Шість лічильників передаються перед очищенням накопичувачів. `ALM2_PERM`, часові поля й діагностика в поточний `PLC_HMI` не копіюються.

У попередньому прикладі реалізації наприкінці виклику блока виконують такі присвоєння.

```pascal
PLC.CMDHMI := PLCHMI.CMD;
PLCHMI.CMD := 0;
```

Наступні обробники того самого циклу бачать `CMDHMI`. За відсутності нової команди наступний виклик замінить його нулем. Окремий біт підтвердження проходження команди в цьому інтерфейсі не використовується.

Обнулення `PLCHMI.CMD` після перенесення потрібне, щоб той самий запис не приймався повторно кожним циклом. Завдяки цьому на наступному виклику, якщо нової команди немає, в `CMDHMI` потрапляє нуль і обробники обладнання не виконують попередню команду знову.

У прикладі реалізації загальне деблокування `16#7007` поєднано з квітуванням. `NWALM` запам'ятовує запит у `BELLALM`, `NWBAD` — у `BELLBAD`. Обидва запити скидаються при `CMDHMI = 16#0001` або `16#7007`. Обробка сигналізації розташована до приймання нової команди HMI, тому тут перевіряється команда попереднього проходу.

У попередній реалізації `BELLALM` та `BELLBAD` копіюються в `ALM2_PERM.0` і `.1` до їхнього оновлення в поточному виклику. Це додає один цикл між зміною запам'ятованого запиту та її появою в цьому знімку.

`BELLMAN`, `BELLPROCSTRT`, `BELLON` передаються через `ALM1_PERM`. Фізичною сиреною керує зовнішній код після `PLCFN`; сам блок не записує апаратний вихід.

Обнуляються всі шість `CNT*`, `STA.ALDIS`, `STA.SMLALL`, прапорці нових і неквітованих тривог, `EMCYSTP`, `PLCERR`, `BELLMAN`, `BELLPROCSTRT`, `BELLON`.

У прикладі реалізації `BELLALM` та `BELLBAD` зберігаються до виконання умов скидання. `SCN1` оновлюється окремо.

У попередній реалізації `ALM2_PERM.0` відповідає `BELLALM`, а `.1` — `BELLBAD`.

## 3. Дані блока

Таблиця 1. PLC_CFG

| Поле | Тип | Призначення та життєвий цикл |
| --- | --- | --- |
| `STA` | `PLC_STA` | Внутрішні службові ознаки; див. таблицю 2 |
| `CMDPRG` | `UINT` | Лише в попередній структурі. Звернень до поля в прикладі немає |
| `CMDHMI` | `UINT`, початково 0 | Команда для обробників цієї задачі в поточному проході; перезаписується наприкінці `PLCFN` |
| `PRM1`, `PRM2` | `UINT` | Лише в попередній структурі. Звернень до цих полів у прикладі немає |
| `PLS` | `PLS` | Часові сигнали |
| `ALM1` | `PLC_ALM1` | Накопичувані та запам'ятовані ознаки, див. оголошення нижче |
| `ALM2` | `INT` | У тілі `PLCFN` не обробляється |
| `TQ`, `TQM` | `UDINT` | Секунди від старту та накопичувані хвилини; див. 4.3 |
| `NOW` | `ARRAY[0..3] OF UINT` | Календарний час BCD; оновлює `PLCFN` |
| `CNTALM`, `CNTWRN`, `CNTBAD` | `UINT` | Кількість обладнання з активними групами тривог; очищаються кожним викликом |
| `CNTFRC`, `CNTMAN`, `CNTBLCK` | `UINT` | Кількість форсованого, ручного та заблокованого обладнання; очищаються кожним викликом |
| `TSK_LTIME`, `TSK_MAXTIME` | `UINT` | Поточний та максимальний час циклу задачі в мс |
| `STA_PERM` | `DWORD` | Упакований знімок станів |
| `ALM1_PERM`, `ALM2_PERM` | `WORD` | Упаковані знімки тривог і сигналізації |
| `CNTALM_PERM`, `CNTWRN_PERM`, `CNTBAD_PERM` | `UINT` | Знімки відповідних лічильників до очищення |
| `CNTFRC_PERM`, `CNTMAN_PERM`, `CNTBLCK_PERM` | `UINT` | Знімки відповідних лічильників до очищення |
| `NOWns` | `UDINT` | Додаткове поле часу з особливістю перетворення, див. 4.4 |
| `TQMS` | `UDINT` | Часова основа в мілісекундах; спосіб і крок оновлення залежать від реалізації. У наведеному прикладі оновлюється задачею `T5MS` |

Таблиця 2. PLC_STA

| Поле | Тип | Поведінка |
| --- | --- | --- |
| `ALDIS` | `BOOL` | Попередня ознака, яку блок копіює в біт 3 і очищає |
| `SMLALL` | `BOOL` | Ознака загальної імітації; `PLCFN` копіює та очищає. Її утримання й використання визначає викликаючий код |
| `SCN1` | `BOOL` | Формується на першому виклику екземпляра |

Таблиця 3. PLC_STA

| Біти | Значення |
| --- | --- |
| 0, 1, 6, 10–14 | Примусово `FALSE`; зокрема `SCN1` не передається в біт 12 |
| 2 | `CNTBLCK > 0` |
| 3 | `STA.ALDIS` |
| 7 | `CNTFRC > 0` |
| 8 | `STA.SMLALL` |
| 9 | `CNTMAN > 0` |
| 15 | `FALSE`, резерв |
| 4, 5, 16–31 | Не присвоюються поточним `PLCFN` |

Таблиця 4. PLC_HMI попередньої реалізації

| Поле | Тип | Напрямок |
| --- | --- | --- |
| `STA` | `DWORD` | PLC → HMI, з `STA_PERM` |
| `ALM` | `WORD` | PLC → HMI, з `ALM1_PERM` |
| `CMD` | `UINT` | HMI → PLC, переноситься та очищається `PLCFN` |
| `CNTALM`, `CNTWRN`, `CNTBAD` | `UINT` | PLC → HMI, статистика груп тривог |
| `CNTFRC`, `CNTMAN`, `CNTBLCK` | `UINT` | PLC → HMI, статистика режимів та блокувань |

## 4. Приклади використання

Фрагменти пояснюють інтеграцію; вони не є окремою перевіреною імпортною бібліотекою. Імена `INPUTS1`, `EQ_PLC1`, `OUTPUTS1`, `EQCFG`, `HMI` ілюструють організацію застосунку в Machine Expert; їхні оголошення й реалізації має надати проєкт користувача.

### 4.1. Мінімальний цикл програми

```pascal
SYS.PLCFN(PLC := SYS.PLCCFG, PLCHMI := HMI.PLC1);
INPUTS1();
EQ_PLC1();
OUTPUTS1();
```

Це скорочена схема порядку викликів. Технологічні процедури, маршрути, обмін та сигналізація додаються у визначені проєктом місця.

Розширення циклу та правила розміщення цих частин наведені в [загальному описі структури програми](../general/program_structure_UA.md).

### 4.2. Збирання статистики обладнання

Приклад приєднання обладнання до загальної статистики наведено в [описі EQ_TO_PLCSTAT](eq_to_plcstat_uk.md).

### 4.3. Передавання команди з HMI

```pascal
(* Еквівалент одиничного запису зовнішнього клієнта *)
HMI.PLC1.CMD := 16#7007;
```

Запис не слід виконувати безумовно кожним циклом: інакше команда повторюватиметься. Реакцію на деблокування перевіряють у відповідних об'єктах, а не лише за очищенням `CMD`.

### 4.4. Використання часових сигналів

Після `PLCFN`, у тому самому циклі:

```pascal
IF SYS.PLCCFG.PLS.P1S THEN
    TEST_SECONDS := TEST_SECONDS + 1;
END_IF
```

`TEST_SECONDS` — окремо оголошений лічильник прикладу. Фрагмент показує використання періодичного імпульсу в тій самій задачі. Для вимірювання довільних тривалостей використовується різниця мілісекундного часу з урахуванням переповнення, а не кількість проходів програми чи припущення про їхній період; див. 4.3.

### 4.5. Взаємодія із зовнішнім обробником сирени

У прикладі реалізації після `PLCFN` зовнішній обробник читає `ALM1_PERM.10` для ручного пуску, `.11` для запуску процедури, `.12` для активної сигналізації та `ALM2_PERM.0/.1` для запам'ятованих запитів аварії/недостовірності. Він визначає пріоритети, тривалість і періодичність гудків та передає команду об'єкту сирени.

У проєкті ця логіка розташована у викликаючих програмах. Параметри гудків і конкретний виконавчий об'єкт не є універсальними параметрами `PLCFN`.

### 4.6. Приклад реалізації для Machine Expert

Нижче наведено оголошення типів і приклад коду на основі розглянутого PLCopen XML-експорту. З інтерфейсу прикладу прибрано невикористаний біт підтвердження команди; біт 15 `STA_PERM` обнулюється як резервний. Інші особливості алгоритму наведені в розділі 6.1. Приклад не означує вимогу використовувати саме ці бібліотеки на інших PLC.

Кожен тип створюється окремим DUT. Для POU оголошення та тіло наведені окремо: їх потрібно розміщувати у відповідних областях редактора Machine Expert. Наявність цих фрагментів не замінює налаштування бібліотек, задач і пам'яті цільового застосунку.

#### 4.6.1. Оголошення типів

**PLC_STA**

```pascal
TYPE PLC_STA :
STRUCT
	// не актуально BLK: BOOL; // =1 – є хоча б один заблокований ВМ
	ALDIS: BOOL; // є хоча б одна відключена тривога
	// не актуально FRC: BOOL; // =1 - йде опитування по мережі (MODBUS або аналогічній) засобів віддаленого вводу/виводу
	SMLALL: BOOL; // ознака загальної імітації; джерело задається програмою користувача
	// не актуально DISP: BOOL; // =1 – хоча б один елемент в режимі ручного управління
	SCN1: BOOL; // перший виклик після ініціалізації екземпляра
END_STRUCT
END_TYPE
```

**PLC_ALM1**

```pascal
TYPE PLC_ALM1 :
STRUCT
	NWALM        : BOOL := FALSE; // нова активація групи AL1
	ALMNACK      : BOOL := FALSE; // є неквітовані аварії
	NWWRN        : BOOL := FALSE; // нова активація групи AL2
	WRNNACK      : BOOL := FALSE; // є неквітовані попередження
	NWBAD        : BOOL := FALSE; // нова активація групи AL3
	BADNACK      : BOOL := FALSE; // є неквітовані тривоги недостовірності
	NWBLCK       : BOOL := FALSE; // поле нового блокування; у наведеному алгоритмі не обробляється
	EMCYSTP      : BOOL := FALSE; // загальна ознака аварійного зупину
	PLCERR       : BOOL := FALSE; // загальна помилка PLC; джерело діагностики задається проєктом
	CONHIERR     : BOOL := FALSE; // помилка зв'язку з верхнім рівнем
	BELLMAN      : BOOL := FALSE; // запит гудка перед ручним пуском
	BELLPROCSTRT : BOOL := FALSE; // запит гудка перед запуском процедури
	BELLON       : BOOL := FALSE; // ознака активної звукової сигналізації від її обробника
	BELLALM      : BOOL := FALSE; // запам’ятований запит сигналізації нової AL1
	BELLBAD      : BOOL := FALSE; // запам’ятований запит сигналізації нової AL3

END_STRUCT
END_TYPE
```

**PLS**

```pascal
TYPE PLS :
STRUCT
	P100MS: BOOL; // 100 мс
	P200MS: BOOL; // 200 мс
	P500MS: BOOL; // 500 мс
	P1S: BOOL; // 1 с
	P2S: BOOL; // 2 с
	P5S: BOOL; // 5 с
	P10S: BOOL; // 10 с
	P60S: BOOL; // 1 хв
	M1S: BOOL; // меандр з періодом 1 с (0.5 с + 0.5 с)
	M2S: BOOL; // меандр з періодом 2 с (1 с + 1 с)
	b10: BOOL; // резерв; не формується
	b11: BOOL; // резерв; не формується
	NEWMIN: BOOL; // для опціонального зовнішнього обробника; PLCFN не змінює
	NEWHR: BOOL; // імпульс у першій хвилині години; див. 11.1
	NEWDAY: BOOL; // імпульс у першій хвилині доби; див. 11.1
	NEWSHIFT: BOOL; // для опціонального зовнішнього обробника змін; PLCFN не змінює
END_STRUCT
END_TYPE
```

**PLC_CFG**

```pascal
TYPE PLC_CFG :
STRUCT
	STA: PLC_STA;
	CMDPRG: UINT; // поле програмних команд; у наведеному PLCFN не обробляється
	CMDHMI: UINT :=0; // широкомовна команда поточного проходу
	PRM1: UINT; // поле параметрів; у наведеному PLCFN не обробляється
	PRM2: UINT; // поле параметрів; у наведеному PLCFN не обробляється
	PLS: PLS;
	ALM1: PLC_ALM1;
	ALM2: INT; // у наведеному PLCFN не обробляється
	TQ: UDINT; // секунди роботи від старту; обнуляється першим сканом
	TQM: UDINT; // накопичувані хвилини роботи; збереження налаштовується окремо
	NOW: ARRAY[0..3] OF UINT; // календарний час BCD: секунди, hhmm, mmdd, yyyy
	CNTALM: UINT; // кількість обладнання з активною групою AL1
	CNTWRN: UINT; // кількість обладнання з активною групою AL2
	CNTBAD: UINT; // кількість обладнання з активною групою AL3
	CNTFRC: UINT; // кількість обладнання з ознакою форсування
	CNTMAN: UINT; // кількість обладнання в ручному режимі
	CNTBLCK: UINT; // кількість заблокованого обладнання

	TSK_LTIME: UINT; // поточний показник часу циклу задачі, мс
	TSK_MAXTIME: UINT; // максимум часу циклу, мс; умови скидання див. 11.1
	STA_PERM: DWORD; // упакований підсумок станів завершеного проходу
	ALM1_PERM: WORD; // упакований підсумок тривог і запитів сигналізації
	ALM2_PERM: WORD; // біти 0 і 1 — знімки BELLALM та BELLBAD
	CNTALM_PERM: UINT := 0; // знімок CNTALM перед очищенням
	CNTWRN_PERM: UINT := 0; // знімок CNTWRN перед очищенням
	CNTBAD_PERM: UINT := 0; // знімок CNTBAD перед очищенням
	CNTFRC_PERM: UINT := 0; // знімок CNTFRC перед очищенням
	CNTMAN_PERM: UINT := 0; // знімок CNTMAN перед очищенням
	CNTBLCK_PERM: UINT; // знімок CNTBLCK перед очищенням
	NOWns: UDINT; // дробова частина календарного часу; особливість обчислення див. 11.1
	TQMS: UDINT; // часова основа в мс; циклічне переповнення UDINT
END_STRUCT
END_TYPE
```

**PLC_HMI**

```pascal
TYPE PLC_HMI :
STRUCT
	STA: DWORD; // упакований стан із STA_PERM
	ALM: WORD; // упаковані тривоги з ALM1_PERM
	CMD: UINT; // команда клієнта; очищається після перенесення в CMDHMI
	CNTALM: UINT; // кількість обладнання з активною групою AL1
	CNTWRN: UINT; // кількість обладнання з активною групою AL2
	CNTBAD: UINT; // кількість обладнання з активною групою AL3
	CNTFRC: UINT; // кількість обладнання з ознакою форсування
	CNTMAN: UINT; // кількість обладнання в ручному режимі
	CNTBLCK: UINT; // кількість заблокованого обладнання
END_STRUCT
END_TYPE
```

Коментарі прикладу уточнені відповідно до призначення полів. Зокрема, `PLC_CFG.NOW` містить календарний час, а не параметри виробничих змін.

#### 4.6.2. Функціональний блок PLCFN

Оголошення:

```pascal
FUNCTION_BLOCK PLCFN
VAR_IN_OUT
	PLC: PLC_CFG; // дані контексту виконання
	PLCHMI: PLC_HMI; // зовнішній інтерфейс стану та команд
END_VAR
VAR_STAT
	TMBITS_PREV: INT; // попереднє значення таймерних меандрів
	MEM_RT: LREAL; // оголошено, але в наведеному тілі не використовується
	Clock_10Hz: BOOL;
	Clock_5Hz: BOOL;
	Clock_2Hz: BOOL;
	Clock_1Hz: BOOL;
	Clock_0_5Hz: BOOL;
	BLINK_10Hz: BLINK;
	BLINK_5Hz: BLINK;
	BLINK_2Hz: BLINK;
	BLINK_1Hz: BLINK;
	BLINK_0_5Hz: BLINK;
	iecResult: RTS_IEC_RESULT; // код результату системного виклику
	pIecInfo: POINTER TO CmpIecTask.Task_Info2; // інформація про задачу поточного виклику
	LocalTime_ofset: INT := 2; // фіксований зсув від UTC у годинах; без автоматичного літнього часу
	FirstScan: BOOL:=FALSE; // ознака першого виклику екземпляра
	NextScan: BOOL:=FALSE; // пам’ять про виконану початкову ініціалізацію
END_VAR
VAR_TEMP
	TMBITS_CUR: INT; // поточні рівні часових сигналів для виявлення фронтів
	i: INT; // оголошено, але в наведеному тілі не використовується
END_VAR
VAR
	RTC: RTC; // оголошено, але в наведеному тілі не використовується
	NOW: SYSTIMEDATE; // проміжна структура календарної дати й часу
	NOWRTC: RTS_IEC_RESULT; // код результату читання RTC
	NOWSEC: DWORD; // оголошено, але в наведеному тілі не використовується
	tmp: INT:=0; // оголошено, але в наведеному тілі не використовується
END_VAR
```

Тіло:

```pascal
(*--------------------------------- Визначення біту першого скану*)

	IF NOT FirstScan AND NOT NextScan THEN
		FirstScan := TRUE;
		NextScan:=TRUE;
	ELSE
		FirstScan := FALSE;
	END_IF



	PLC.STA.SCN1 := FirstScan;
	IF PLC.STA.SCN1 THEN (*при першому скані*)
	    PLC.TQ := 0;
	    TMBITS_CUR := 0;
	    TMBITS_PREV := 0;
		PLC.TQMS := 0;
		PLC.ALM1.BELLON := FALSE;
		PLC.ALM1.BELLALM := FALSE;
		PLC.ALM1.BELLBAD := FALSE;
	END_IF;
	PLC.STA_PERM.0 := FALSE;
	PLC.STA_PERM.1 := FALSE;
	PLC.STA_PERM.2 := PLC.CNTBLCK > 0; // BLK;
	PLC.STA_PERM.3 := PLC.STA.ALDIS;
	PLC.STA_PERM.6 := FALSE;
	PLC.STA_PERM.7 := PLC.CNTFRC > 0; //FRC;
	PLC.STA_PERM.8 := PLC.STA.SMLALL;
	PLC.STA_PERM.9 := PLC.CNTMAN > 0; //PLC.STA.DISP;
	PLC.STA_PERM.10 := FALSE;
	PLC.STA_PERM.11 := FALSE;
	PLC.STA_PERM.12 := FALSE;
	PLC.STA_PERM.13 := FALSE;
	PLC.STA_PERM.14 := FALSE;
	PLC.STA_PERM.15 := FALSE; // резерв

	PLC.ALM1_PERM.0 := plc.CNTALM > 0; // ALM;
	PLC.ALM1_PERM.1 := PLC.ALM1.NWALM;
	PLC.ALM1_PERM.2 := PLC.ALM1.ALMNACK;
	PLC.ALM1_PERM.3 := plc.CNTWRN > 0; //WRN;
	PLC.ALM1_PERM.4 := PLC.ALM1.NWWRN;
	PLC.ALM1_PERM.5 := PLC.ALM1.WRNNACK;
	PLC.ALM1_PERM.6 := plc.CNTBAD > 0; //BAD;
	PLC.ALM1_PERM.7 := PLC.ALM1.NWBAD;
	PLC.ALM1_PERM.8 := PLC.ALM1.BADNACK;
	PLC.ALM1_PERM.9 := PLC.ALM1.EMCYSTP;
	PLC.ALM1_PERM.10 := PLC.ALM1.BELLMAN;
	PLC.ALM1_PERM.11 := PLC.ALM1.BELLPROCSTRT;
	PLC.ALM1_PERM.12 := PLC.ALM1.BELLON;
	PLC.ALM1_PERM.13 := FALSE;
	PLC.ALM1_PERM.14 := PLC.ALM1.PLCERR;
	PLC.ALM1_PERM.15 := PLC.ALM1.CONHIERR;

	PLC.ALM2_PERM.0 := PLC.ALM1.BELLALM;
	PLC.ALM2_PERM.1 := PLC.ALM1.BELLBAD;

	PLCHMI.STA := PLC.STA_PERM;
	PLCHMI.ALM := PLC.ALM1_PERM;


	(*--------------------------------- таймерні біти та лічильники*)
	BLINK_10Hz(enable:=TRUE, timelow:=T#50MS, timehigh:=T#50MS, out=>Clock_10Hz);
	BLINK_5Hz(enable:=TRUE, timelow:=T#100MS, timehigh:=T#100MS, out=>Clock_5Hz);
	BLINK_2Hz(enable:=TRUE, timelow:=T#250MS, timehigh:=T#250MS, out=>Clock_2Hz);
	BLINK_1Hz(enable:=TRUE, timelow:=T#500MS, timehigh:=T#500MS, out=>Clock_1Hz);
	BLINK_0_5Hz(enable:=TRUE, timelow:=T#1000MS, timehigh:=T#1000MS, out=>Clock_0_5Hz);

	(*плинні значення*)
	TMBITS_CUR.0 := Clock_10Hz;         // 100MS
	TMBITS_CUR.1 := Clock_5Hz;        // 200MS
	TMBITS_CUR.2 := Clock_2Hz;        // 500MS
	TMBITS_CUR.3 := Clock_1Hz;      // 1S
	TMBITS_CUR.7 := PLC.NOW[0] > 16#29; //min

	(*відловлювання імпульсів необхідних часових періодів*)
	PLC.PLS.P100MS := TMBITS_CUR.0 AND NOT TMBITS_PREV.0; (*100 мс *)
	PLC.PLS.P200MS := TMBITS_CUR.1 AND NOT TMBITS_PREV.1; (*200 мс*)
	PLC.PLS.P500MS := TMBITS_CUR.2 AND NOT TMBITS_PREV.2; (*500 мс*)
	PLC.PLS.P1S := TMBITS_CUR.3 AND NOT TMBITS_PREV.3; (*1 с*)
	PLC.PLS.P60S := TMBITS_CUR.7 AND NOT TMBITS_PREV.7; (*1 хв*)
	(*підрахунок кількості секунд і хвилин*)
	IF PLC.PLS.P1S THEN
	    PLC.TQ := PLC.TQ + 1;
	END_IF;  (*загальний час з початку 1-го циклу контролера (в секундах)*)
	IF PLC.TQ > 16#7FFF_FFFF THEN
	    PLC.TQ := 16#7FFF_FFFF;
	END_IF;
	IF PLC.PLS.P60S AND NOT PLC.STA.SCN1 THEN
	    PLC.TQM := PLC.TQM + 1;
	END_IF; (*загальний час роботи ПЛК з моменту пуску (в хвилинах)*)
	IF PLC.TQM > 16#7FFF_FFFF THEN
	    PLC.TQM := 16#7FFF_FFFF;
	END_IF;

	(*розрахунок інших часових періодів*)
	PLC.PLS.P2S := (PLC.TQ MOD 2) = 0 AND PLC.PLS.P1S;(*2 с*)
	PLC.PLS.P5S := (PLC.TQ MOD 5) = 0 AND PLC.PLS.P1S;(*5 с*)
	PLC.PLS.P10S := (PLC.TQ MOD 10) = 0 AND PLC.PLS.P1S;(*10 с*)

	(* меандри *)
	PLC.PLS.M1S := Clock_1Hz;  (*меандр з періодом 1 с (0.5 с + 0.5 с)*)
	PLC.PLS.M2S := Clock_0_5Hz;(*меандр з періодом 2 с (1 с + 1 с) *)

	(* астрономічний час *)
	SysTimeRtcConvertUtcToDate(dwTimestampUtc:= SysTimeRtcGet (NOWRTC)+LocalTime_ofset*3600, pDate:=NOW );
	//NOWSEC:= SysTimeRtcGet (NOWRTC);
	PLC.NOW[0] := INT_TO_BCD(NOW.wSECOND); //NOW[0] seconds,-- (16ss,--)
	PLC.NOW[1] := SHL(INT_TO_BCD(NOW.wHOUR), 8) OR INT_TO_BCD(NOW.wMINUTE);//16hhmm
	PLC.NOW[2] := SHL(INT_TO_BCD(NOW.wMONTH), 8) OR INT_TO_BCD(NOW.wDAY);  //16mmdd
	PLC.NOW[3] := SHL(INT_TO_BCD(NOW.wYEAR / 100), 8) OR INT_TO_BCD(NOW.wYEAR MOD 100);; //16yyyy
	PLC.NOWns := INT_TO_BCD(UINT_TO_INT(now.wMilliseconds))*1000000;
	(* початок години *)
	PLC.PLS.NEWHR := (PLC.NOW[1] AND 16#00FF) = 0 (*хвилини*)AND PLC.PLS.P60S (*один раз за хвилину*);

	(* початок доби*)
	PLC.PLS.NEWDAY := PLC.NOW[1] = 0 (*години_хвилини*)AND PLC.PLS.P60S (*один раз за хвилину*);

	TMBITS_PREV := TMBITS_CUR;(*збереження попередніх значень*)

	(*цикли*)
	pIecInfo := IecTaskGetInfo3(hIecTask := IecTaskGetCurrent(pResult := ADR(iecResult)), pResult := ADR(iecResult));
	PLC.TSK_LTIME := DWORD_TO_UINT(pIecInfo^.dwCycleTime / 1000);


	IF NOT FirstScan THEN
	    //обмеження
	    IF PLC.TSK_MAXTIME > 3000 THEN
	        PLC.TSK_MAXTIME := 0;
	    END_IF;
	    IF PLC.TSK_MAXTIME < PLC.TSK_LTIME THEN
	        PLC.TSK_MAXTIME := PLC.TSK_LTIME;
	    END_IF;
	ELSE
	    PLC.TSK_MAXTIME := 0;
	END_IF;

	(* активація сигналізації по тривогам *)
	IF PLC.ALM1.NWALM THEN
		PLC.ALM1.BELLALM := TRUE;
	END_IF
	IF PLC.ALM1.NWBAD THEN
		PLC.ALM1.BELLBAD := TRUE;
	END_IF
	IF PLC.CMDHMI = 16#0001 OR PLC.CMDHMI = 16#7007 THEN
		PLC.ALM1.BELLALM := FALSE;
		PLC.ALM1.BELLBAD := FALSE;
	END_IF

	(*запамятовування лічильників*)
	PLC.CNTALM_PERM := PLC.CNTALM;
	PLC.CNTWRN_PERM := PLC.CNTWRN;
	PLC.CNTBAD_PERM := PLC.CNTBAD;
	PLC.CNTFRC_PERM := PLC.CNTFRC;
	PLC.CNTMAN_PERM := PLC.CNTMAN;
	PLC.CNTBLCK_PERM := PLC.CNTBLCK;

	PLCHMI.CNTALM :=  PLC.CNTALM;
	PLCHMI.CNTWRN :=  PLC.CNTWRN;
	PLCHMI.CNTBAD :=  PLC.CNTBAD;
	PLCHMI.CNTFRC :=  PLC.CNTFRC;
	PLCHMI.CNTMAN :=  PLC.CNTMAN;
	PLCHMI.CNTBLCK :=  PLC.CNTBLCK;

	(*скидання статусів і тривог*)
	PLC.STA.ALDIS := FALSE;
	PLC.STA.SMLALL := FALSE;

	PLC.ALM1.NWALM := FALSE;
	PLC.ALM1.ALMNACK := FALSE;
	PLC.ALM1.NWWRN := FALSE;
	PLC.ALM1.WRNNACK := FALSE;
	PLC.ALM1.NWBAD := FALSE;
	PLC.ALM1.BADNACK := FALSE;
	PLC.ALM1.EMCYSTP := FALSE;
	PLC.ALM1.PLCERR := FALSE;
	PLC.ALM1.CONHIERR := FALSE;
	PLC.ALM1.BELLMAN := FALSE;
	PLC.ALM1.BELLPROCSTRT := FALSE;
	PLC.ALM1.BELLON := FALSE;

	(*скидання лічильників*)
	PLC.CNTALM := 0;
	PLC.CNTWRN := 0;
	PLC.CNTBAD := 0;
	PLC.CNTFRC := 0;
	PLC.CNTMAN := 0;
	PLC.CNTBLCK := 0;

	// для обробки широкомовності
	PLC.CMDHMI := PLCHMI.CMD;
	PLCHMI.CMD := 0;
```

#### 4.6.3. Програма мілісекундного часу

Програма викликається задачею `T5MS` з інтервалом 5 мс. Фіксований приріст має відповідати налаштованому періоду; її точність перевіряється за [процедурою тестування](../tests/plcfn_uk.md).

Оголошення:

```pascal
PROGRAM TQMS
VAR
END_VAR
```

Тіло:

```pascal
SYS.PLCCFG.TQMS := SYS.PLCCFG.TQMS + 5;
```

#### 4.6.4. Приєднання до застосунку

Для прикладу створюються окремі глобальні списки змінних `SYS` та `HMI`. Якщо вони вже є в проєкті, додаються лише відсутні оголошення.

```pascal
(* GVL SYS *)
VAR_GLOBAL
    PLCCFG: PLC_CFG;
    PLCFN: PLCFN;
END_VAR
```

```pascal
(* GVL HMI *)
VAR_GLOBAL
    PLC1: PLC_HMI;
END_VAR
```

На початку основної програми викликається `SYS.PLCFN(PLC := SYS.PLCCFG, PLCHMI := HMI.PLC1)`. Обладнання виконується після нього. Програма `TQMS` приєднується до окремої циклічної задачі `T5MS` з інтервалом 5 мс. За потреби накопичення моточасу налаштовується збереження `TQM`; оголошення звичайного `VAR_GLOBAL` цього не забезпечує.

Приклад використовує зовнішні типи й функції середовища: `BLINK`, `RTC`, `SYSTIMEDATE`, `RTS_IEC_RESULT`, `CmpIecTask.Task_Info2`, `IecTaskGetCurrent`, `IecTaskGetInfo3`, `SysTimeRtcGet`, `SysTimeRtcConvertUtcToDate` та `INT_TO_BCD`. Їх потрібно забезпечити відповідними бібліотеками встановленої версії Machine Expert. Після налаштування залежностей виконують компіляцію, а потім — перевірки розділу 8.

Код не виправляє особливості `NOWns`, `P60S`, неповного заповнення упакованих слів та запам'ятовування сигналізації. Це важливо для відтворення описаної поведінки; зміна цих механізмів має супроводжуватися оновленням опису й тестів.

## 5. Відмінності від PACFramework v1

Таблиця 5. Відмінності від PACFramework v1

| Аспект | PACFramework v1 | Перевірена реалізація PFw2 |
| --- | --- | --- |
| Інтерфейс | Основний `PLC_CFG`, HMI міг виділятися додатково | Явні `PLC` та `PLCHMI` типів `PLC_CFG`, `PLC_HMI` |
| Ідентифікація | Поля `ID`, `CLSID` | У `PLC_CFG` відсутні |
| Команди | `PLC.CMD` та окремий біт підтвердження проходу | Перенесення `PLCHMI.CMD` у `PLC.CMDHMI` з очищенням вхідного поля |
| Загальні ознаки | Зокрема прямі накопичувані біти станів і наявності тривог | Основні ознаки наявності формуються з лічильників `> 0` |
| Блокування | Загальний біт | Додано `CNTBLCK`, його знімок та поле HMI |
| Мілісекундний час | У старому прикладі Machine Expert збільшується в `PLCFN` на `TSK_LTIME` | Програма `TQMS` у задачі `T5MS` |
| Звукова сигналізація | Загальна можливість розширення | Запам'ятовування `BELLALM/BELLBAD`, ознаки пускових гудків, зовнішня логіка сирени |
| Виробничі зміни | `SHIFTPARA`, `SHIFTNMB`, обробка початку зміни | Поля конфігурації змін прибрані; `NEWSHIFT` у `PLS` залишений без обробки |
| Інші поля | Лічильники каналів, `STEP1`, `T_STEP1`, `MSG` | У цьому `PLC_CFG` відсутні |

Перший скан, часові імпульси, меандри, BCD-час, діагностика циклу та принцип збереження результату перед очищенням накопичувачів збережені. Модель `TASKFN`/`TASKS` та `AREA` з раннього опису не є реалізованою поведінкою поточного блока.

## 6. Джерела та стан перевірки опису

### 6.1. Особливості прикладу

Наведені нижче зауваження стосуються конкретного алгоритму. Їх слід враховувати під час тестування та перенесення на іншу платформу:

- У прикладі Machine Expert календарний час читається через `SysTimeRtcGet` і перетворюється через `SysTimeRtcConvertUtcToDate` після додавання `LocalTime_ofset * 3600`. Це спосіб реалізації, а не вимога до API інших платформ. Фіксований початковий зсув становить 2 години; автоматичного переходу на літній час цей код не виконує.
- Часові сигнали в прикладі формуються п'ятьма екземплярами `BLINK` і виявленням фронтів. `P2S`, `P5S`, `P10S` отримуються з `P1S` та кратності `TQ`. Інша реалізація може використовувати інший механізм зі збереженням потрібної поведінки сигналів.
- Діагностика задачі отримується через `IecTaskGetCurrent` та `IecTaskGetInfo3`, а `TSK_LTIME` — як `dwCycleTime / 1000` із перетворенням у `UINT`. Зміст та одиниці системного показника перевіряються для цільового runtime.
- `P60S` визначається за фронтом умови `PLC.NOW[0] > 16#29`, тобто приблизно на 30-й секунді хвилини. Значення `NOW` читається до його оновлення в поточному виклику. Тому `NEWHR` та `NEWDAY` не є імпульсами точної календарної межі.
- `NOWns` обчислюється як `INT_TO_BCD(milliseconds) * 1000000`. Це не звичайне числове перетворення мілісекунд у наносекунди; перед використанням потрібне уточнення реалізації.
- `TSK_MAXTIME` обнуляється на першому скані та якщо його попереднє значення перевищило 3000. Тому це не безумовний максимум за весь час роботи.
- Біти 4, 5 та 16–31 `STA_PERM` і біти 2–15 `ALM2_PERM` не присвоюються тілом `PLCFN`. Їх не можна використовувати як визначені цим блоком ознаки.
- `NEWMIN`, `NEWSHIFT`, резервні поля `PLS`, `NWBLCK` та частина інших оголошених полів не мають обробки в `PLCFN`. Біт 15 `STA_PERM` у прикладі зарезервовано й обнулюється; окремого біта підтвердження команди немає.
- `BELLALM` та `BELLBAD` передаються у знімок до їхнього оновлення, а нова команда HMI приймається після обробки сигналізації. Ці операції мають описану в 4.10 та 6.2 циклову затримку.

### 6.2. Джерела

Опис підготовлено за статичною перевіркою PLCopen XML-експорту реалізації Machine Expert. Перевірені `PLCFN`, структури `PLC_CFG`, `PLC_HMI`, `PLC_STA`, `PLC_ALM1`, `PLS`, обробник `EQ_TO_PLCSTAT`, програма `TQMS`, конфігурація задач та виклики з основних програм. Вихідний прикладний проєкт не входить до цього репозиторію; наведені фрагменти не утворюють повного виконуваного застосунку.

Джерела першої версії:

- [Публічний технічний звіт PACFramework v1](https://www.preprints.org/manuscript/202507.1180/v1).
- [Загальний опис PLCFN та методика тестування v1](https://github.com/pupenasan/PACFramework/blob/master/cm/2_plcfn.md).
- [Старий приклад Machine Expert / CODESYS](https://github.com/pupenasan/PACFramework/blob/master/platforms/machinestruxure/PLC.md).

Для перевірки відповідності іншому проєкту необхідно звірити його інтерфейси та алгоритми з описаним варіантом. Історичні документи v1 пояснюють походження механізмів, але не визначають поведінку PFw2.

Перевірка була статичною: компіляція, запуск тестів та перевірка на фізичному PLC під час підготовки документа не виконувалися. Особливості `P60S`, `NOWns`, неповного присвоєння упакованих слів, невикористаних полів та затримок сигналізації описують наявний код, а не рекомендують відтворювати їх у майбутніх реалізаціях.
