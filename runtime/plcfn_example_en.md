# Previous implementation of PLCFN in Machine Expert

[English](plcfn_example_en.md) | [Українська](plcfn_example_uk.md)

Here `PLCFN` is a parameterized function block combining task services and PLC exchange. For new applications see Section 3 of the [TASKFN and PLCFN contract](plcfn_en.md).

## 1. Interface and call

```pascal
FUNCTION_BLOCK PLCFN
VAR_IN_OUT
    PLC: PLC_CFG; // дані контексту виконання
    PLCHMI: PLC_HMI; // зовнішній інтерфейс стану та команд
END_VAR
```

In this variant, the pair `SYS.PLCFN` and `SYS.PLCCFG` services the main task and also represents the overall PLC runtime state. The corresponding external object, such as `HMI.PLC1`, is passed to the `PLCHMI` argument.

```pascal
SYS.PLCFN(PLC := SYS.PLCCFG, PLCHMI := HMI.PLC1);
```

Instance memory includes `FirstScan`, `NextScan`, the previous timing-bit set `TMBITS_PREV`, `BLINK` instances, RTC variables, and task diagnostics. `LocalTime_ofset` has the initial value `2` and serves as a fixed offset from UTC in hours. The verified block body has no automatic daylight-saving-time adjustment.

The example uses the internal flags `FirstScan` and `NextScan`. It resets `TQ`, `TQMS`, timing bits `TMBITS_CUR/TMBITS_PREV`, and `BELLON`, `BELLALM`, `BELLBAD`. This code does not reset `TQM`.

In this block `P1S` increments `TQ` and `P60S` increments `TQM` except on the first scan. Both counters saturate at `16#7FFF_FFFF`.

Some declared auxiliary variables are unused. Their presence does not establish additional block functions.

## 2. Exchange, commands and signaling

In the previous implementation, `PLCHMI.STA := PLC.STA_PERM`, `PLCHMI.ALM := PLC.ALM1_PERM`. The six counters are transferred before the accumulators are cleared. The current `PLC_HMI` receives no copies of `ALM2_PERM`, time fields, or diagnostics.

The previous combined implementation used the following statements.

```pascal
PLC.CMDHMI := PLCHMI.CMD;
PLCHMI.CMD := 0;
```

Subsequent handlers in the same cycle see `CMDHMI`. If no new command arrives, the next call replaces it with zero. This interface uses no separate command-delivery acknowledgment bit.

Clearing `PLCHMI.CMD` after copying prevents the same write from being accepted again on every cycle. As a result, if no new command arrives, zero is copied to `CMDHMI` on the next call, and equipment handlers do not execute the previous command again.

The example implementation combines PLC-wide unblocking `16#7007` with acknowledgement. `NWALM` latches a request in `BELLALM`; `NWBAD` latches one in `BELLBAD`. Both requests reset when `CMDHMI = 16#0001` or `16#7007`. Signaling is processed before the new HMI command is accepted, so the command from the previous pass is checked here.

In that earlier implementation, `BELLALM` and `BELLBAD` are copied to `ALM2_PERM.0` and `.1` before being updated in the current call. This adds one cycle between a change to a latched request and its appearance in that snapshot.

In the same example, `BELLMAN`, `BELLPROCSTRT`, `BELLON` are transferred through `ALM1_PERM`. External code after `PLCFN` controls the physical siren; the block itself does not write a hardware output.

In the earlier code, all six `CNT*`, `STA.ALDIS`, `STA.SMLALL`, flags of new and unacknowledged alarms, `EMCYSTP`, `PLCERR`, `CONHIERR`, `BELLMAN`, `BELLPROCSTRT`, `BELLON` are cleared.

Do not generalize this as “all bits are reset”: `BELLALM` and `BELLBAD` persist until their defined reset conditions; `NWBLCK` is not processed. `SCN1` is updated separately.

In the earlier implementation, `ALM2_PERM.0` corresponds to `BELLALM`, and `.1` to `BELLBAD`; this block does not define the remaining bits.

## 3. Block data

Table 1. PLC_CFG

| Field | Type | Purpose and lifecycle |
| --- | --- | --- |
| `STA` | `PLC_STA` | Internal service flags; see Table 2 |
| `CMDPRG` | `UINT` | Program-command field; not processed in the `PLCFN` body |
| `CMDHMI` | `UINT`, initially 0 | Command for this task’s handlers in the current pass; overwritten at the end of `PLCFN` |
| `PRM1`, `PRM2` | `UINT` | Parameter fields; not processed in the `PLCFN` body |
| `PLS` | `PLS` | Timing signals |
| `ALM1` | `PLC_ALM1` | Accumulated and latched flags; see the declaration below |
| `ALM2` | `INT` | Not processed in the `PLCFN` body |
| `TQ`, `TQM` | `UDINT` | Seconds since startup and accumulated minutes; see 4.3 |
| `NOW` | `ARRAY[0..3] OF UINT` | BCD calendar time; updated by `PLCFN` |
| `CNTALM`, `CNTWRN`, `CNTBAD` | `UINT` | Counts of equipment with active alarm groups; cleared on every call |
| `CNTFRC`, `CNTMAN`, `CNTBLCK` | `UINT` | Counts of forced, manual, and blocked equipment; cleared on every call |
| `TSK_LTIME`, `TSK_MAXTIME` | `UINT` | Current and maximum task-cycle time in ms |
| `STA_PERM` | `DWORD` | Packed state snapshot |
| `ALM1_PERM`, `ALM2_PERM` | `WORD` | Packed alarm and signaling snapshots |
| `CNTALM_PERM`, `CNTWRN_PERM`, `CNTBAD_PERM` | `UINT` | Snapshots of the corresponding counters before clearing |
| `CNTFRC_PERM`, `CNTMAN_PERM`, `CNTBLCK_PERM` | `UINT` | Snapshots of the corresponding counters before clearing |
| `NOWns` | `UDINT` | Additional time field with a conversion peculiarity; see 4.4 |
| `TQMS` | `UDINT` | Millisecond time base; update method and step depend on the implementation. In this example, it is updated by task `T5MS` |

Table 2. PLC_STA

| Field | Type | Behavior |
| --- | --- | --- |
| `ALDIS` | `BOOL` | Earlier flag copied to bit 3 and then cleared |
| `SMLALL` | `BOOL` | General simulation flag; `PLCFN` copies and clears it. The calling code defines how it is maintained and used |
| `SCN1` | `BOOL` | Produced on the instance's first call |

Table 3. PLC_STA

| Bits | Value |
| --- | --- |
| 0, 1, 6, 10–14 | Forced to `FALSE`; in particular, `SCN1` is not transferred to bit 12 |
| 2 | `CNTBLCK > 0` |
| 3 | `STA.ALDIS` |
| 7 | `CNTFRC > 0` |
| 8 | `STA.SMLALL` |
| 9 | `CNTMAN > 0` |
| 15 | `FALSE`, reserved |
| 4, 5, 16–31 | Not assigned by the current `PLCFN` |

Table 4. PLC_HMI

| Field | Type | Direction |
| --- | --- | --- |
| `STA` | `DWORD` | PLC → HMI, from `STA_PERM` |
| `ALM` | `WORD` | PLC → HMI, from `ALM1_PERM` |
| `CMD` | `UINT` | HMI → PLC, copied and cleared by `PLCFN` |
| `CNTALM`, `CNTWRN`, `CNTBAD` | `UINT` | PLC → HMI, alarm-group statistics |
| `CNTFRC`, `CNTMAN`, `CNTBLCK` | `UINT` | PLC → HMI, mode and blocking statistics |

## 4. Usage examples

The fragments explain integration; they are not a separately verified importable library. Names `INPUTS1`, `EQ_PLC1`, `OUTPUTS1`, `EQCFG`, `HMI` illustrate application organization in Machine Expert; the user project must provide their declarations and implementations.

### 4.1. Minimal program cycle

```pascal
SYS.PLCFN(PLC := SYS.PLCCFG, PLCHMI := HMI.PLC1);
INPUTS1();
EQ_PLC1();
OUTPUTS1();
```

This is an abbreviated call-order outline. Process procedures, routes, exchange, and signaling are added at project-defined positions.

Extensions to the cycle and placement rules for these parts are given in the [general program-structure description](../general/program_structure_EN.md).

### 4.2. Collecting equipment statistics

An example of connecting equipment to general statistics is given in the [EQ_TO_PLCSTAT description](eq_to_plcstat_en.md).

### 4.3. Sending a command from HMI

```pascal
(* Еквівалент одиничного запису зовнішнього клієнта *)
HMI.PLC1.CMD := 16#7007;
```

Do not perform this write unconditionally on every cycle, or the command will repeat. Check the unblocking response in the corresponding objects, not merely by observing that `CMD` was cleared.

### 4.4. Using timing signals

After `PLCFN`, in the same cycle:

```pascal
IF SYS.PLCCFG.PLS.P1S THEN
    TEST_SECONDS := TEST_SECONDS + 1;
END_IF
```

`TEST_SECONDS` is a separately declared example counter. The fragment shows use of a periodic pulse in the same task. To measure arbitrary durations, use the millisecond-time difference with overflow accounted for, rather than counting program passes or assuming their period; see 4.3.

### 4.5. Interaction with an external siren handler

After `PLCFN`, the external handler reads `ALM1_PERM.10` for manual start, `.11` for procedure start, `.12` for active signaling, and `ALM2_PERM.0/.1` for latched alarm/bad-quality requests. It determines beep priorities, duration, and repetition and sends a command to the siren object.

In the project, this logic is located in the calling programs. Beep parameters and the particular output object are not universal `PLCFN` parameters.

### 4.6. Machine Expert implementation example

The type declarations and code example below are based on the examined PLCopen XML export. The unused command-acknowledgment bit has been removed from the example interface; bit 15 of `STA_PERM` is cleared as reserved. Other algorithm particulars are given in section 6.1. The example does not define a requirement to use these particular libraries on other PLCs.

Create each type as a separate DUT. For POUs, declarations and bodies are provided separately: place them in the corresponding areas of the Machine Expert editor. These fragments do not replace configuration of the target application's libraries, tasks, and memory.

#### 4.6.1. Type declarations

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

Example comments have been clarified according to field purposes. In particular, `PLC_CFG.NOW` contains calendar time, not production-shift parameters.

#### 4.6.2. PLCFN function block

Declarations:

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

Body:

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

#### 4.6.3. Millisecond-time program

The program is called by task `T5MS` at a 5 ms interval. The fixed increment must match the configured period; its accuracy is checked using the [test procedure](../tests/plcfn_en.md).

Declarations:

```pascal
PROGRAM TQMS
VAR
END_VAR
```

Body:

```pascal
SYS.PLCCFG.TQMS := SYS.PLCCFG.TQMS + 5;
```

#### 4.6.4. Connecting to the application

The example creates separate global variable lists, `SYS` and `HMI`. If they already exist in the project, add only missing declarations.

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

Call `SYS.PLCFN(PLC := SYS.PLCCFG, PLCHMI := HMI.PLC1)` at the start of the main program. Equipment executes after it. Attach the `TQMS` program to a separate cyclic task, `T5MS`, with a 5 ms interval. If operating hours must accumulate across restarts, configure retention of `TQM`; an ordinary `VAR_GLOBAL` declaration does not provide it.

The example uses external environment types and functions: `BLINK`, `RTC`, `SYSTIMEDATE`, `RTS_IEC_RESULT`, `CmpIecTask.Task_Info2`, `IecTaskGetCurrent`, `IecTaskGetInfo3`, `SysTimeRtcGet`, `SysTimeRtcConvertUtcToDate`, and `INT_TO_BCD`. Provide them through the appropriate libraries of the installed Machine Expert version. After configuring dependencies, compile and then perform the checks in section 8.

The code does not correct the particulars of `NOWns`, `P60S`, incomplete packed-word assignment, or alarm latching. This matters for reproducing the described behavior; changes to these mechanisms must be accompanied by updates to the description and tests.

## 5. Differences from PACFramework v1

Table 5. Differences from PACFramework v1

| Aspect | PACFramework v1 | Verified PFw2 implementation |
| --- | --- | --- |
| Interface | Main `PLC_CFG`; HMI could be separated additionally | Explicit `PLC` and `PLCHMI` of types `PLC_CFG`, `PLC_HMI` |
| Identification | Fields `ID`, `CLSID` | Absent from `PLC_CFG` |
| Commands | `PLC.CMD` and a separate pass-acknowledgment bit | Copying `PLCHMI.CMD` to `PLC.CMDHMI` and clearing the input field |
| General flags | Included directly accumulated state and alarm-presence bits | Main presence flags are produced from counters `> 0` |
| Blocking | General bit | Added `CNTBLCK`, its snapshot, and an HMI field |
| Millisecond time | The old Machine Expert example increments it in `PLCFN` by `TSK_LTIME` | `TQMS` program in task `T5MS` |
| Audible signaling | General extension capability | Latching `BELLALM/BELLBAD`, start-beep flags, external siren logic |
| Production shifts | `SHIFTPARA`, `SHIFTNMB`, shift-start processing | Shift-configuration fields removed; `NEWSHIFT` remains in `PLS` without processing |
| Other fields | Channel counters, `STEP1`, `T_STEP1`, `MSG` | Absent from the current `PLC_CFG` |

The first scan, timing pulses, square waves, BCD time, cycle diagnostics, and the principle of saving results before clearing accumulators are retained. The `TASKFN`/`TASKS` and `AREA` models from the early description are not implemented behavior of the current block.

## 6. Sources and verification status of the description

### 6.1. Implementation details

The notes below concern the specific algorithm. Account for them during testing and porting to another platform:

- In the Machine Expert example, calendar time is read through `SysTimeRtcGet` and converted through `SysTimeRtcConvertUtcToDate` after adding `LocalTime_ofset * 3600`. This is an implementation method, not an API requirement for other platforms. The fixed initial offset is 2 hours; this code performs no automatic daylight-saving-time adjustment.
- The example generates timing signals using five `BLINK` instances and edge detection. `P2S`, `P5S`, `P10S` come from `P1S` and divisibility of `TQ`. Another implementation may use another mechanism while preserving the required signal behavior.
- Task diagnostics are obtained through `IecTaskGetCurrent` and `IecTaskGetInfo3`, with `TSK_LTIME` calculated as `dwCycleTime / 1000` and converted to `UINT`. Verify the system metric's meaning and units for the target runtime.
- `P60S` is detected from the rising edge of `PLC.NOW[0] > 16#29`, approximately at the minute's 30th second. The value of `NOW` is read before its update in the current call. Therefore, `NEWHR` and `NEWDAY` are not exact-calendar-boundary pulses.
- `NOWns` is calculated as `INT_TO_BCD(milliseconds) * 1000000`. This is not an ordinary numeric conversion from milliseconds to nanoseconds; the implementation needs clarification before use.
- `TSK_MAXTIME` resets on the first scan and when its previous value exceeded 3000. It is therefore not an unconditional maximum over the entire operating time.
- Bits 4, 5, and 16–31 of `STA_PERM` and bits 2–15 of `ALM2_PERM` are not assigned by the `PLCFN` body. They cannot be used as flags defined by this block.
- `NEWMIN`, `NEWSHIFT`, reserved `PLS` fields, `NWBLCK`, and some other declared fields have no processing in `PLCFN`. Bit 15 of `STA_PERM` is reserved and cleared in the example; there is no separate command-acknowledgment bit.
- `BELLALM` and `BELLBAD` are copied to the snapshot before being updated, and a new HMI command is accepted after signaling is processed. These operations have the cycle delays described in 4.10 and 6.2.

### 6.2. Sources

The description was prepared through static inspection of a PLCopen XML export of the Machine Expert implementation. The inspection covered `PLCFN`, structures `PLC_CFG`, `PLC_HMI`, `PLC_STA`, `PLC_ALM1`, `PLS`, handler `EQ_TO_PLCSTAT`, program `TQMS`, task configuration, and calls from the main programs. The original application project is not included in this repository; the provided fragments do not form a complete executable application.

Sources for the first version:

- [Public PACFramework v1 technical report](https://www.preprints.org/manuscript/202507.1180/v1).
- [General PLCFN description and v1 testing methodology](https://github.com/pupenasan/PACFramework/blob/master/cm/2_plcfn.md).
- [Old Machine Expert / CODESYS example](https://github.com/pupenasan/PACFramework/blob/master/platforms/machinestruxure/PLC.md).

To verify correspondence with another project, compare its interfaces and algorithms with the described variant. Historical v1 documents explain the mechanisms' origins but do not define PFw2 behavior.

Verification was static: compilation, test execution, and checks on a physical PLC were not performed while preparing this document. The particulars of `P60S`, `NOWns`, incomplete packed-word assignment, unused fields, and signaling delays describe existing code rather than recommending that future implementations reproduce them.
