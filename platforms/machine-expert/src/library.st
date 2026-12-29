(* PFw2 Machine Expert: VAR_STA
   Generated reading view of src/dut/VAR_STA.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

TYPE VAR_STA :
STRUCT
	V:BOOL;		//0 - значення біту для булевого 
	FRC: BOOL; //1 = 1 – значення форсоване
	DISAL: BOOL; //2 =1 – Тривога виведена з експлуатації
	ENBL: BOOL; //3 =1 – змінна задіяна
	DUMMY: BOOL; //4 = 1 - змінна є template/dummy-заглушкою, не відповідає за реальний канал
	//5
	//6
	//7
	//8
	//9
	ALBAD: BOOL; //10 – є якась помилка каналу
	INBUF: BOOL; //11 = 1 – обєкт завантажений в буфер
	ALBADL: BOOL; //12 latch: була помилка каналу, скидається через ACK/reset
	CMDACK: BOOL; //13 - команда скинути latched службові стани LVL1
	//14
	CMDLOAD: BOOL; //15 =1 - завантажити  в буфер
	//без HMI
	VPREV: BOOL; //=1 - попереднє значення булевої величини
	SML: BOOL; //=1 - TRUE
	SET: BOOL; //=1 - у режимі FRC команда виставлення значення VAL з VAR а не VARHMI  
END_STRUCT
END_TYPE


(* PFw2 Machine Expert: AIVAR
   Generated reading view of src/dut/AIVAR.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

TYPE AIVAR :
STRUCT
	STA: VAR_STA;
	V: REAL;
	LORAW: INT := 4000;
	HIRAW: INT :=20000;
	LOENG: REAL := 0.0;
	HIENG: REAL := 100.0;
	T_FLTSP : REAL;  // AI - час фільтрації в секундах
	T_PREV: UDINT;
	STEP1: UINT;
	T_STEP1: UDINT;  
END_STRUCT
END_TYPE


(* PFw2 Machine Expert: ALM
   Generated reading view of src/dut/ALM.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

TYPE ALM :
STRUCT
END_STRUCT
END_TYPE


(* PFw2 Machine Expert: ANALM
   Generated reading view of src/dut/ANALM.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

TYPE ANALM :
STRUCT
	LOLO : BOOL;
    LO   : BOOL;
    HI   : BOOL;
    HIHI : BOOL;
	STEP1    : UINT;   // 0 none, 1 LOLO, 2 LO, 3 HI, 4 HIHI
    T_STEP1  : UDINT;  // час у поточному STEP
    T_PREV  : UDINT;  // час попереднього виклику
END_STRUCT
END_TYPE


(* PFw2 Machine Expert: AQVAR
   Generated reading view of src/dut/AQVAR.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

TYPE AQVAR :
STRUCT
	STA: VAR_STA;
	V: REAL;
	LORAW: INT := 4000;
	HIRAW: INT :=20000;
	LOENG: REAL := 0.0;
	HIENG: REAL := 100.0;
	T_FLTSP : REAL;  // AI - час фільтрації в секундах
	T_PREV: UDINT;
	STEP1: UINT;
	T_STEP1: UDINT;  
END_STRUCT
END_TYPE


(* PFw2 Machine Expert: VAR_PRM
   Generated reading view of src/dut/VAR_PRM.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

TYPE VAR_PRM :
STRUCT
	INVERS: BOOL; //0 =1 - необхідна інверсія
	ALLOENBL: BOOL; //1 =1
	ALHIENBL: BOOL; //2 =1
	ALLOLOENBL: BOOL; //3 =1
	ALHIHIENBL: BOOL; //4 =1
    ALQALENBL: BOOL; //5 =1
    VARDSBL: BOOL; //6 =1
END_STRUCT
END_TYPE


(* PFw2 Machine Expert: DIVAR
   Generated reading view of src/dut/DIVAR.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

TYPE DIVAR :
STRUCT
	STA: VAR_STA;
	PRM: VAR_PRM;
	V: BOOL;
	T_FLTSP : UINT := 5;     // час фільтрації в 0.1 сек
	T_PREV: UDINT;
	T_STEP1: UDINT;  
END_STRUCT
END_TYPE


(* PFw2 Machine Expert: DQVAR
   Generated reading view of src/dut/DQVAR.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

TYPE DQVAR :
STRUCT
	STA: VAR_STA;
	PRM: VAR_PRM;
	V: BOOL;
	T_PREV: UDINT;
	T_STEP1: UDINT;  
END_STRUCT
END_TYPE


(* PFw2 Machine Expert: DWIVAR
   Generated reading view of src/dut/DWIVAR.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

TYPE DWIVAR :
STRUCT
	STA: VAR_STA;
	PRM: VAR_PRM;
	T_PREV: UDINT;
	V: DINT;
END_STRUCT
END_TYPE


(* PFw2 Machine Expert: EQ_ALM
   Generated reading view of src/dut/EQ_ALM.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

TYPE EQ_ALM :
STRUCT
	AL1 : BOOL;
	AL2 : BOOL;
	AL3 : BOOL;
	NOPN: BOOL; 	// не відкрився
	NCLS: BOOL; 	// не закрився
	NSTRT: BOOL; 	// не запустився
	NSTP: BOOL; 	// не зупинився
	SPD: BOOL; 		// швидкість не відповідає дійсній  
	LSAH: BOOL;		// Підпір верхній
	LSAL: BOOL;		// Підпір нижній
	LSA4: BOOL;  	// решітний підпір 4
	ZSAH: BOOL;		// Схід стрічки верхній
	ZSAL: BOOL;		// Схід стрічки нижній
	CURH: BOOL;		// високий струм попередження
	CURHH: BOOL;	// критично високий струм 
	SNSR: BOOL;		// помилка датчика, наприклад спрацювання відкритості та закритості
	LSH: BOOL; 		// верхній рівень
	USTP: BOOL; 	// довільна зупинка / RUN зник без команди STOP
	PSA: BOOL; 		// аварія по реле тиску
	BPS: BOOL;  	// спрацювання датчика вибухової панелі
	FLWBLCK: BOOL; 	// блокування за потоком в лінії
	PSAH:BOOL;		// високий тиск 
	PSAL:BOOL; 		// низький тиск
	HAL: BOOL; 		// сигнал аварії від механізму
	NATSRT: BOOL; 	// ПП/ATS не підтвердив запуск
	NATSTP: BOOL; 	// ПП/ATS не зупинився
	UATS: BOOL; 	// ПП/ATS самовільно зник під час роботи
END_STRUCT
END_TYPE


(* PFw2 Machine Expert: EQ_BUF
   Generated reading view of src/dut/EQ_BUF.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

TYPE EQ_BUF :
STRUCT
    ID : UDINT;         	// 0 Унікальний ідентифікатор завантаженої в буфер змінної
    REQID: UDINT;       	// 2 Ідентифікатор запиту (рандомайзом від клієнту)
	CMD : UINT;         	// 4 команда 
	PRM: ARRAY [0..1] OF DWORD;			// 6,8 бітові параметри 
	R_PRM: ARRAY [0..31] OF REAL ; //10 
	HASH   : UDINT;
	RESPID : UDINT;     	// 74 ідентифікатор відповіді, дубль REQID для перевірки цілісності
END_STRUCT
END_TYPE


(* PFw2 Machine Expert: EQ_CMD
   Generated reading view of src/dut/EQ_CMD.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

TYPE EQ_CMD :
STRUCT
	START: BOOL :=FALSE;
	STRTRVRS: BOOL := FALSE;
	STOP: BOOL :=FALSE;
	OPEN: BOOL :=FALSE; // відкрити на 100 %
	OPEN30: BOOL :=FALSE; // відкрити на 30 %
	OPEN70: BOOL :=FALSE; // відкрити на 70 %
	CLOSE: BOOL :=FALSE;
	MOVETO: BOOL := FALSE; //рухатися до вказаної позиції
	TOMAN: BOOL :=FALSE;
	TOAUTO: BOOL :=FALSE;
	SIRENON : BOOL :=FALSE; // включити сирену
	SIRENOFF : BOOL :=FALSE; // виключити сирену
	FLWBLCK: BOOL := FALSE; //заблокувати за потоком
	ACK: BOOL := FALSE; // відправити команду підтвердження
	TTLRST: BOOL := FALSE; //команда обнулення лічильника 
END_STRUCT
END_TYPE


(* PFw2 Machine Expert: EQ_STA
   Generated reading view of src/dut/EQ_STA.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

TYPE EQ_STA :
STRUCT
	P0          : BOOL; // виставляється в 1 на один цикл при активації кроку
	RMT         : BOOL; // дистанційний режим, 0 - місцеивй
	MAN         : BOOL; // 1 ручний режим зі SCADA, 0 - автоматичний
	OPNING      : BOOL; // 1 - відкривається 
	CLSING      : BOOL; // 1 - закривається
	STRTING     : BOOL; // 1 - запускається
	STPING      : BOOL; // 1 - зупиняється
	OPND        : BOOL; // 1 - відкритий на 100%
	OPND30      : BOOL; // 1 - відкритий на 30%
	OPND70      : BOOL; // 1 - відкритий на 70%
	CLSD        : BOOL; // 1 - закритий
	STRTD       : BOOL; // 1 - запщуений в роботі
	STPD        : BOOL; // 1 - зупинений
	SMLON       : BOOL; // 1 - імітація
	RDY         : BOOL; // 1 - готовність - подане живлення
	ISDBG       : BOOL; // 1 - знаходиться в наладці
	ISBLCKM     : BOOL; // 1 - заблоковано за причини неготовності наступного ВМ 
	BLCK        : BOOL; // 1 - заблоковано по причині аварії, розблоковується тільки командою
	FRC         : BOOL; // 1 - є хоча б одна форосван змінна
	QYS         : BOOL; // 1 - живлення по місцю є на сервісному вимикачу QYS1
	RMTREADY    : BOOL; // 1 - готовність до роботи у віддаленому режимі 
	DSBL        : BOOL; // 1 - є хоча б одна незадіяна змінна
	PRODIN      : BOOL; // 1 - продукт на вході 
	PRODOUT     : BOOL; // 1 - продукт на виході
	INROUTE     : BOOL; // 1 - обладнання в маршруті
	PRESTART    : BOOL; // 1 - триває передпускова затрикма
	RVRSREQ     : BOOL; // 1 - збережений запит старту в реверсному напрямку
	MVNGTO      : BOOL; // 1 - рухається в задану позицію
	LSH         : BOOL; // 1 - верхній рівень 
	LSM         : BOOL; // 1 - середінй рівент 
	LSL         : BOOL; // 1 - нижній рівень
	NEEDTOCLEAN : BOOL; // 1 - потрібне очищення
	CLEANING    : BOOL; // 1 - очищення виконується
	ISCLEAN     : BOOL; // 1 - чистоту підтверджено
	STA33       : BOOL;
	STA34       : BOOL;
	STA35       : BOOL;
	STA36       : BOOL;
END_STRUCT
END_TYPE


(* PFw2 Machine Expert: MACHCORE
   Generated reading view of src/dut/MACHCORE.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

TYPE MACHCORE :
STRUCT
	STA: EQ_STA; //бітові статуси
	ALM: EQ_ALM; //бітові тривоги
	CMD: EQ_CMD; //бітові команди
	PRM: VAR_PRM; //бітові параметри
	STEP1: UINT; // номер стану
	T_STEP1: UDINT; // час стану
	T_PREV: UDINT; // попередній час виклику в мс
	TRANS: ARRAY [0..7,0..7] OF BOOL; // спрацюв умов переходу з кроку i на j
END_STRUCT
END_TYPE


(* PFw2 Machine Expert: PLC_ALM1
   Generated reading view of src/dut/PLC_ALM1.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

TYPE PLC_ALM1 :
STRUCT
	NWALM        : BOOL := FALSE; // =1 - є нова тривога
	ALMNACK      : BOOL := FALSE; // =1 - біт підтвердження тривоги
	NWWRN        : BOOL := FALSE; // =1 - є нове попередження
	WRNNACK      : BOOL := FALSE; // =1 - біт підтвердження попередження
	NWBAD        : BOOL := FALSE; // =1 - є нова тривога недостовірності даних
	BADNACK      : BOOL := FALSE; // =1 - біт підтвердження тривоги недостовірності даних
	NWBLCK       : BOOL := FALSE; // =1 - є нове блокування 
	EMCYSTP      : BOOL := FALSE; // =1, аварійний зупин (грибок)
	PLCERR       : BOOL := FALSE; // =1 - є помилка звязку з сусідні ПЛК в парі (для теплого резерування)
	CONHIERR     : BOOL := FALSE; // =1 – єпомилка звязку з верхнім рівнем
	BELLMAN      : BOOL := FALSE; // =1 - увімкунти короткий гудок перед ручним пуском
	BELLPROCSTRT : BOOL := FALSE; //=1 - увімкнути гудок перед запуском процедури 
	BELLON       : BOOL := FALSE; //=1 - звучить принймані одне звукове оповіщення
	BELLALM      : BOOL := FALSE; // =1 - увімкнути звукове оповіщення про нову критичну тривогу AL1
	BELLBAD      : BOOL := FALSE; // =1 - увімкнути звукове оповіщення про нову тривогу недостовірності AL3
	
END_STRUCT
END_TYPE


(* PFw2 Machine Expert: PLC_STA
   Generated reading view of src/dut/PLC_STA.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

TYPE PLC_STA :
STRUCT
	// не актуально BLK: BOOL; // =1 – є хоча б один заблокований ВМ
	ALDIS: BOOL; // =1 – є хоча б одна відключена тривога
	// не актуально FRC: BOOL; // =1 - йде опитування по мережі (MODBUS або аналогічній) засобів віддаленого вводу/виводу
	SMLALL: BOOL; // =1 – все в режимі в імітації, примушує усі CM перейти в режим імітації
	// не актуально DISP: BOOL; // =1 – хоча б один елемент в режимі ручного управління
	SCN1: BOOL; // =1 – перший скан
	CMDACK: BOOL; // =1 - підтвердження команди, команда пройшла через весь цикл задачі і отримана усіма	
END_STRUCT
END_TYPE


(* PFw2 Machine Expert: PLS
   Generated reading view of src/dut/PLS.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

TYPE PLS :
STRUCT
	/// 100 мс
	P100MS: BOOL;
	/// 200 мс
	P200MS: BOOL;
	/// 500 мс
	P500MS: BOOL;
	/// 1 с
	P1S: BOOL;
	/// 2 с
	P2S: BOOL;
	/// 5 с
	P5S: BOOL;
	/// 10 с
	P10S: BOOL;
	/// 1 хв
	P60S: BOOL;
	/// меандр з періодом 1 с (0.5 с + 0.5 с)
	M1S: BOOL;
	/// меандр з періодом 2 с (1 с + 1 с)
	M2S: BOOL;
	b10: BOOL;
	b11: BOOL;
	/// =1 (на один цикл основної задачі) – початок хвилини
	NEWMIN: BOOL;
	/// =1 (на один цикл основної задачі) – початок години
	NEWHR: BOOL;
	/// =1 (на один цикл основної задачі) – початок доби
	NEWDAY: BOOL;
	/// =1 (на один цикл основної задачі) – початок зміни
	NEWSHIFT: BOOL;
END_STRUCT
END_TYPE


(* PFw2 Machine Expert: PLC_CFG
   Generated reading view of src/dut/PLC_CFG.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

TYPE PLC_CFG :
STRUCT
	STA: PLC_STA;
	CMDPRG: UINT;
	CMDHMI: UINT :=0; //широкомовні команди HMI
	PRM1: UINT;
	PRM2: UINT;
	PLS: PLS;
	ALM1: PLC_ALM1;
	ALM2: INT;
	TQ: UDINT; // 
	TQM: UDINT; // загальний час роботи ПЛК з моменту пуску (в хвилинах)
	NOW: ARRAY[0..3] OF UINT; // Години передачі змін (максимум 3 зміни): SHIFT[0] – кількість змін SHIFT[1] – передача 1-ї зміни (BCD 16hhmm) SHIFT[2] – передача 2-ї зміни (BCD 16hhmm)  SHIFT[3] – передача 3-ї зміни (BCD 16hhmm)
	CNTALM: UINT; 
	CNTWRN: UINT; // лічильник кількостіактивних тривог попередження
	CNTBAD: UINT; // лічильник кількостіактивних тривог недостовірність
	CNTFRC: UINT; // лічильник кількостіфорсованих об'єктів
	CNTMAN: UINT; // лічильник кількості механінзмів в ручному режимі
	CNTBLCK: UINT; // лічильник кількості заблокованих механінзмів
	
	TSK_LTIME: UINT; // плинний (останній) час задачі в мілісекундах
	TSK_MAXTIME: UINT;// максимальний час задачі в мілісекундах
	STA_PERM: DWORD; // повторює STA, який був на початку виклику функції
	ALM1_PERM: WORD; // повторює ALM1, який був на початку виклику функції
	ALM2_PERM: WORD; // повторює ALM1, який був на початку виклику функції
	CNTALM_PERM: UINT := 0; // лічильник кількості активних тривог аварія
	CNTWRN_PERM: UINT := 0;// лічильник кількостіактивних тривог попередження
	CNTBAD_PERM: UINT := 0; // лічильник кількостіактивних тривог недостовірність
	CNTFRC_PERM: UINT := 0; // лічильник кількостіфорсованих об'єктів
	CNTMAN_PERM: UINT := 0; // лічильник кількості ВМ в ручному режимі
	CNTBLCK_PERM: UINT; // лічильник кількості заблокованих механінзмів
	NOWns: UDINT; // нс (наносекунди) для плинного астрономічного часу 
	TQMS: UDINT; // мілісекундний лічильник, скидається при старті або після переповнення
END_STRUCT
END_TYPE


(* PFw2 Machine Expert: PLC_HMI
   Generated reading view of src/dut/PLC_HMI.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

TYPE PLC_HMI :
STRUCT
	STA: DWORD;
	ALM: WORD;
	CMD: UINT;
	CNTALM: UINT;
	CNTWRN: UINT;
	CNTBAD: UINT;
	CNTFRC: UINT;
	CNTMAN: UINT;
	CNTBLCK: UINT;
END_STRUCT
END_TYPE


(* PFw2 Machine Expert: VARHMI
   Generated reading view of src/dut/VARHMI.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

TYPE VARHMI :
STRUCT
	V: REAL;
	STA: WORD;
	VPRC: UINT;
END_STRUCT
END_TYPE


(* PFw2 Machine Expert: VAR_BUF
   Generated reading view of src/dut/VAR_BUF.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

TYPE VAR_BUF :
STRUCT
    ID : UDINT;         // 0 Унікальний ідентифікатор завантаженої в буфер змінної
    REQID: UDINT;       // 2 Унікальний ідентифікатор запитаної в буфер змінної
    CMD : UINT;         // 4 команда   
	STA : WORD;         // 5 статус + біт команди завантаження в буфер
    PRM : WORD;         // 6 бітові параметри
	STEP1 : UINT;       // 7 номер кроку
	T_STEP1 : UDINT;   	// 8 час кроку в мілісекундах
    V : REAL;        	// 10 масштабоване значення
    VRAW : DINT;       	// 12 сире значення
    LORAW : DINT;       // 14 AI/AO - сире значення мінімуму
    HIRAW : DINT;       // 16 AI/AO - сире значення максимуму
    LOENG : REAL;       // 18 AI/AO - інженерне значення мінімуму
    HIENG : REAL;       // 20 AI/AO - інженерне значення максимуму
    T_FLTSP : REAL;     // 22 AI - час фільтрації в секундах
	HIHISP : REAL;      // 24 AI - уставка тривоги HIHI
    HISP : REAL;        // 26 AI - уставка тривоги HI
    LOSP : REAL;        // 28 AI - уставка тривоги LO
    LOLOSP : REAL;      // 30 AI - уставка тривоги LOLO
	RESPID : UDINT;     // 32 Унікальний ідентифікатор завантаженої в буфер змінної, дублю ID для перевірки цілісності
END_STRUCT
END_TYPE


(* PFw2 Machine Expert: WIVAR
   Generated reading view of src/dut/WIVAR.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

TYPE WIVAR :
STRUCT
	STA: VAR_STA;
	PRM: VAR_PRM;
	V: WORD;
END_STRUCT
END_TYPE


(* PFw2 Machine Expert: WQVAR
   Generated reading view of src/dut/WQVAR.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

TYPE WQVAR :
STRUCT
	STA: VAR_STA;
	PRM: VAR_PRM;
	V: WORD;
END_STRUCT
END_TYPE


(* PFw2 Machine Expert: AIFN
   Generated reading view of src/pou/AIFN.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

FUNCTION AIFN : BOOL
VAR_INPUT
	ID : UDINT :=0;
	CHBAD: BOOL;
	AI : INT;
END_VAR
VAR_IN_OUT
	VARCFG : AIVAR;
	VARHMI: VARHMI;
END_VAR;
VAR
	VALPRC: REAL; 
	REQBUF_READ: BOOL; //запит на заповнення буферу
	REQBUF_WRITE: BOOL; //запит на запис в буфер
	VARBUF: VAR_BUF; 
	VNOFLT: REAL;
	dT1: UDINT;
	bSetFromHMI : BOOL;
END_VAR

(* Implementation *)
(*ініціалізація змінної на першому циклі обробки*)
IF SYS.PLCCFG.STA.SCN1 THEN
    VARCFG.T_PREV := SYS.PLCCFG.TQMS; (*збереження часу виклику*)
    (*запис сирого значення з каналу для подальшої обробки*)
END_IF;
 // у даній версії PFW2 керування станами та тривогами проводиться ззовні
 // тут - масштабування, та типові функції vars 
 // визначення часу між викликами функції по різниці між мілісікундним лічильником та часом який пройшов з попереднього виклику 
dT1 := SYS.PLCCFG.TQMS - VARCFG.T_PREV;

(* нормалізація *)	
IF ABS(VARCFG.HIENG - VARCFG.LOENG) < 0.0001 THEN
	VARCFG.LOENG := 0.0;
   	VARCFG.HIENG := 100.0;
END_IF;
IF ABS(VARCFG.HIRAW - VARCFG.LORAW) < 1000 THEN
	VARCFG.LORAW := 0;	
	VARCFG.HIRAW := 20000;	
END_IF;

(*команди HMI*)
IF VARHMI.STA.13 THEN // - форсувати
	VARCFG.STA.FRC := TRUE;
END_IF
IF VARHMI.STA.14 THEN // - дефорсувати
	VARCFG.STA.FRC := FALSE;
END_IF
bSetFromHMI := FALSE;
IF VARCFG.STA.FRC THEN
	IF VARHMI.STA.10 THEN //команда виставити вказане значення при форсуванні
		bSetFromHMI := TRUE;
	END_IF; 
	IF VARHMI.STA.11 THEN //команда MIN при форсуванні
		VARHMI.V := VARCFG.LOENG;
		bSetFromHMI := TRUE;
	END_IF; 
	IF VARHMI.STA.12 THEN // команда MAX при форсуванні
		VARHMI.V := VARCFG.HIENG;
		bSetFromHMI := TRUE;
	END_IF; 
END_IF;
	
IF VARCFG.STA.FRC THEN
    IF bSetFromHMI THEN 
        VARCFG.V := VARHMI.V;
    END_IF;  		
ELSIF NOT VARCFG.STA.SML THEN
	VNOFLT := SCALEIN (INT_TO_REAL(AI), INT_TO_REAL(VARCFG.LORAW), INT_TO_REAL(VARCFG.HIRAW), VARCFG.LOENG, VARCFG.HIENG);
	VARCFG.V := A_FLTR (VNOFLT, dT1, VARCFG.T_FLTSP ,VARCFG.V);
END_IF
VARHMI.V := VARCFG.V;


VALPRC := (VARCFG.V-VARCFG.LOENG)*100.0/(VARCFG.HIENG - VARCFG.LOENG);
VARCFG.STA.V := VALPRC > 5.0; 
VARCFG.STA.SET := bSetFromHMI;
VARCFG.STA.ALBAD := CHBAD; 
VARCFG.STA.SML := FALSE;

//latch ALBAD
IF (VARCFG.STA.ENBL AND VARCFG.STA.ALBAD AND SYS.PLCCFG.TQ>=10) THEN 
	VARCFG.STA.ALBADL := TRUE;
ELSIF NOT VARCFG.STA.ENBL OR VARCFG.STA.CMDACK THEN
	VARCFG.STA.ALBADL := FALSE;
END_IF; 
VARCFG.STA.CMDACK := FALSE;

//to HMI
VARHMI.STA := VARSTA_TO_HMI(VARCFG.STA);
END_FUNCTION


(* PFw2 Machine Expert: ANALOG_ALARM
   Generated reading view of src/pou/ANALOG_ALARM.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

FUNCTION ANALOG_ALARM : bool
VAR_INPUT
	ENBL: BOOL; // включити перевірку тривоги
	HISP: REAL; 
	HIHISP: REAL; 
	LOSP: REAL;
	LOLOSP: REAL;
	HYS: REAL; 
	PRM: WORD;
	TSP_MS: UDINT;
END_VAR
VAR_IN_OUT
	AIVAR : AIVAR;
	ALM: ANALM;
END_VAR
VAR
	dT1: UDINT;
    bValid      : BOOL;
    useLOLO     : BOOL;
    useLO       : BOOL;
    useHI       : BOOL;
    useHIHI     : BOOL;
	newStep   : UINT;
	confirmed : BOOL;
END_VAR

(* Implementation *)
// PRM.0 = LOLO enabled
// PRM.1 = LO enabled
// PRM.2 = HI enabled
// PRM.3 = HIHI enabled

ANALOG_ALARM := FALSE;

ALM.LOLO := FALSE;
ALM.LO := FALSE;
ALM.HI := FALSE;
ALM.HIHI := FALSE;


useLOLO := PRM.0;
useLO   := PRM.1;
useHI   := PRM.2;
useHIHI := PRM.3;

bValid := ENBL AND AIVAR.STA.ENBL AND NOT AIVAR.STA.DISAL AND NOT AIVAR.STA.ALBAD;

IF NOT bValid THEN
    ALM.STEP1 := 0;
    ALM.T_STEP1 := 0;
    ALM.T_PREV := SYS.PLCCFG.TQMS;
    RETURN;
END_IF;

newStep := ALM.STEP1;

// Вихід з поточного стану з гістерезисом.
CASE ALM.STEP1 OF
    1: // LOLO
        IF (NOT useLOLO) OR (AIVAR.V > LOLOSP + HYS) THEN
            newStep := 0;
        END_IF;

    2: // LO
        IF (NOT useLO) OR (AIVAR.V > LOSP + HYS) THEN
            newStep := 0;
        END_IF;

    3: // HI
        IF (NOT useHI) OR (AIVAR.V < HISP - HYS) THEN
            newStep := 0;
        END_IF;

    4: // HIHI
        IF (NOT useHIHI) OR (AIVAR.V < HIHISP - HYS) THEN
            newStep := 0;
        END_IF;

ELSE
    newStep := 0;
END_CASE;

// Переоцінка поточного значення.
// Critical має пріоритет, тому можливий прямий перехід 0 -> LOLO / HIHI.
IF useHIHI AND (AIVAR.V >= HIHISP) THEN
    newStep := 4;
ELSIF useLOLO AND (AIVAR.V <= LOLOSP) THEN
    newStep := 1;
ELSIF useHI AND (AIVAR.V >= HISP) THEN
    newStep := 3;
ELSIF useLO AND (AIVAR.V <= LOSP) THEN
    newStep := 2;
ELSIF newStep = 0 THEN
    newStep := 0;
END_IF;

// T_STEP1 - час перебування в поточному STEP1, включно з STEP1 = 0.
IF newStep <> ALM.STEP1 THEN
    ALM.STEP1 := newStep;
    ALM.T_STEP1 := 0;
ELSE
    dT1 := SYS.PLCCFG.TQMS - ALM.T_PREV;
    ALM.T_STEP1 := ALM.T_STEP1 + dT1;

    IF ALM.T_STEP1 > 16#7FFF_FFFF THEN
        ALM.T_STEP1 := 16#7FFF_FFFF;
    END_IF;
END_IF;

ALM.T_PREV := SYS.PLCCFG.TQMS;

confirmed := (ALM.STEP1 <> 0) AND (ALM.T_STEP1 >= TSP_MS);

ALM.LOLO := confirmed AND (ALM.STEP1 = 1);
ALM.LO   := confirmed AND (ALM.STEP1 = 2);
ALM.HI   := confirmed AND (ALM.STEP1 = 3);
ALM.HIHI := confirmed AND (ALM.STEP1 = 4);


ANALOG_ALARM := ALM.LOLO OR ALM.LO OR ALM.HI OR ALM.HIHI;
END_FUNCTION


(* PFw2 Machine Expert: ANVAR_FORCE_FROM_HMI
   Generated reading view of src/pou/ANVAR_FORCE_FROM_HMI.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

FUNCTION ANVAR_FORCE_FROM_HMI : BOOL
VAR_INPUT
    HMI_VALUE : REAL;
    EPS : REAL := 0.01;
END_VAR
VAR_IN_OUT
    STA : VAR_STA;
    V : REAL;
END_VAR

(* Implementation *)
IF STA.FRC AND NOT STA.SET AND ABS(V - HMI_VALUE) > EPS THEN
    V := HMI_VALUE;
    STA.SET := TRUE;
    ANVAR_FORCE_FROM_HMI := TRUE;
ELSE
    ANVAR_FORCE_FROM_HMI := FALSE;
END_IF
END_FUNCTION


(* PFw2 Machine Expert: AQFN
   Generated reading view of src/pou/AQFN.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

FUNCTION AQFN : BOOL
VAR_INPUT
	ID : UDINT :=0;
	CHBAD: BOOL;
END_VAR
VAR_IN_OUT
	VARCFG : AQVAR;
	VARHMI: VARHMI;
END_VAR;
VAR_OUTPUT
	AQ : INT;
	
END_VAR
VAR
	VALPRC : REAL;
    dT1 : UDINT;
    bSetFromHMI : BOOL;
    vMin : REAL;
    vMax : REAL;
END_VAR

(* Implementation *)
IF SYS.PLCCFG.STA.SCN1 THEN
    VARCFG.T_PREV := SYS.PLCCFG.TQMS;
    VARCFG.T_STEP1 := 0;
END_IF;

dT1 := SYS.PLCCFG.TQMS - VARCFG.T_PREV;

IF ABS(VARCFG.HIENG - VARCFG.LOENG) < 0.0001 THEN
    VARCFG.LOENG := 0.0;
    VARCFG.HIENG := 100.0;
END_IF;

IF ABS(VARCFG.HIRAW - VARCFG.LORAW) < 1000 THEN
    VARCFG.LORAW := 0;
    VARCFG.HIRAW := 20000;
END_IF;

IF VARCFG.LOENG <= VARCFG.HIENG THEN
    vMin := VARCFG.LOENG;
    vMax := VARCFG.HIENG;
ELSE
    vMin := VARCFG.HIENG;
    vMax := VARCFG.LOENG;
END_IF;

IF VARHMI.STA.13 THEN
    VARCFG.STA.FRC := TRUE;
END_IF;

IF VARHMI.STA.14 THEN
    VARCFG.STA.FRC := FALSE;
END_IF;

bSetFromHMI := FALSE;

IF VARCFG.STA.FRC THEN
    IF VARHMI.STA.10 THEN
        bSetFromHMI := TRUE;
    END_IF;

    IF VARHMI.STA.11 THEN
        VARHMI.V := vMin;
        bSetFromHMI := TRUE;
    END_IF;

    IF VARHMI.STA.12 THEN
        VARHMI.V := vMax;
        bSetFromHMI := TRUE;
    END_IF;

    IF bSetFromHMI THEN
        VARCFG.V := VARHMI.V;
    END_IF;
ELSIF NOT VARCFG.STA.ENBL THEN
    VARCFG.V := VARCFG.LOENG;
END_IF;

IF VARCFG.V < vMin THEN
    VARCFG.V := vMin;
ELSIF VARCFG.V > vMax THEN
    VARCFG.V := vMax;
END_IF;

AQ := SCALEOUT(SCALEIN := VARCFG.V, RAWMIN := VARCFG.LORAW, RAWMAX := VARCFG.HIRAW, SCALEMIN := VARCFG.LOENG, SCALEMAX := VARCFG.HIENG);

IF AQ <> UINT_TO_INT(VARCFG.STEP1) THEN
    VARCFG.T_STEP1 := 0;
END_IF;

IF AQ < 0 THEN
    VARCFG.STEP1 := 0;
ELSE
    VARCFG.STEP1 := INT_TO_UINT(AQ);
END_IF;

VALPRC := (VARCFG.V - VARCFG.LOENG) * 100.0 / (VARCFG.HIENG - VARCFG.LOENG);

IF VALPRC < 0.0 THEN
    VALPRC := 0.0;
ELSIF VALPRC > 100.0 THEN
    VALPRC := 100.0;
END_IF;

VARCFG.STA.V := VALPRC > 5.0;
VARCFG.STA.SET := bSetFromHMI;
VARCFG.STA.ALBAD := CHBAD;
VARCFG.STA.SML := FALSE;

VARHMI.V := VARCFG.V;
VARHMI.VPRC := REAL_TO_UINT(VALPRC);
VARHMI.STA := VARSTA_TO_HMI(VARCFG.STA);

VARCFG.T_STEP1 := VARCFG.T_STEP1 + dT1;
IF VARCFG.T_STEP1 > 16#7FFF_FFFF THEN
    VARCFG.T_STEP1 := 16#7FFF_FFFF;
END_IF;

//latch ALBAD
IF (VARCFG.STA.ENBL AND VARCFG.STA.ALBAD AND SYS.PLCCFG.TQ>=10) THEN 
	VARCFG.STA.ALBADL := TRUE;
ELSIF NOT VARCFG.STA.ENBL OR VARCFG.STA.CMDACK THEN
	VARCFG.STA.ALBADL := FALSE;
END_IF; 
VARCFG.STA.CMDACK := FALSE;

VARCFG.T_PREV := SYS.PLCCFG.TQMS;
AQFN := TRUE;
END_FUNCTION


(* PFw2 Machine Expert: A_FLTR
   Generated reading view of src/pou/A_FLTR.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

FUNCTION A_FLTR : REAL
VAR_INPUT
	IN: REAL;
	dT1: UDINT; //час між викликами в мс
	T_FLT:REAL; //час фільтрації в c
	VALPRV: REAL; //значення з поепереднього та для наступного виклику
END_VAR
VAR
	dTr: REAL;
END_VAR
VAR_IN_OUT
	
END_VAR

(* Implementation *)
IF T_FLT <= 0.0 THEN
    A_FLTR := IN;
ELSE
    dTr := UDINT_TO_REAL(dT1);
    A_FLTR := VALPRV + dTr / (T_FLT * 0.001 + dTr) * (IN - VALPRV);
END_IF;
END_FUNCTION


(* PFw2 Machine Expert: DIFN
   Generated reading view of src/pou/DIFN.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

FUNCTION DIFN : BOOL
VAR_INPUT
	ID : UDINT :=0;
	CHBAD: BOOL;
	DI : BOOL;
END_VAR
VAR_IN_OUT
	VARCFG : DIVAR;
	VARHMI: VARHMI;
END_VAR;
VAR
	dT1: UDINT;
END_VAR

(* Implementation *)
(*ініціалізація змінної на першому циклі обробки*)
IF SYS.PLCCFG.STA.SCN1 THEN
    VARCFG.T_PREV := SYS.PLCCFG.TQMS; (*збереження часу виклику*)
    (*запис сирого значення з каналу для подальшої обробки*)
    VARCFG.T_STEP1 := 0; (*онулення часу кроку*)
	VARCFG.STA.ENBL := TRUE;
END_IF;
 //визначення часу між викликами функції по різниці між мілісікундним лічильником та часом який пройшов з попереднього виклику 
dT1 := SYS.PLCCFG.TQMS - VARCFG.T_PREV;

(*команди HMI*)
IF VARHMI.STA.13 THEN // - форсувати
	VARCFG.STA.FRC := TRUE;
END_IF
IF VARHMI.STA.14 THEN // - дефорсувати
	VARCFG.STA.FRC := FALSE;
END_IF
IF VARCFG.STA.FRC THEN
    IF VARHMI.STA.11 THEN //команда MIN при форсуванні
        VARCFG.STA.VPREV := FALSE;
    END_IF;
    IF VARHMI.STA.12 THEN // команда MAX при форсуванні
        VARCFG.STA.VPREV := TRUE;
    END_IF;
END_IF;

IF VARCFG.STA.FRC THEN
	IF VARCFG.STA.SET THEN // з LVL2
		IF VARCFG.V <> VARCFG.STA.V THEN
			VARCFG.T_STEP1 := 0;
		END_IF	
		VARCFG.V := VARCFG.STA.V;
	ELSE 
		VARCFG.V := VARCFG.STA.VPREV;
	END_IF
	VARCFG.STA.VPREV := VARCFG.V; 
ELSIF NOT VARCFG.STA.SML THEN
	IF DI <> VARCFG.STA.VPREV THEN
		VARCFG.T_STEP1 := 0;
	END_IF
	IF VARCFG.T_STEP1 >= UINT_TO_UDINT(VARCFG.T_FLTSP * 100) THEN
		VARCFG.V := DI;  	
	END_IF;
	VARCFG.STA.VPREV := DI;
ELSE 
	VARCFG.STA.VPREV := VARCFG.V; 	
END_IF



VARCFG.STA.V := VARCFG.V; 
VARCFG.STA.SML := FALSE;
VARCFG.STA.SET := FALSE;
VARCFG.STA.ALBAD := CHBAD; 

VARSTA_TO_HMI (VARCFG.STA);

VARCFG.T_STEP1 := VARCFG.T_STEP1 + dT1;
IF VARCFG.T_STEP1 > 16#7FFF_FFFF THEN
    VARCFG.T_STEP1 := 16#7FFF_FFFF;
END_IF;
VARCFG.T_PREV := SYS.PLCCFG.TQMS;

//latch ALBAD
IF (VARCFG.STA.ENBL AND VARCFG.STA.ALBAD AND SYS.PLCCFG.TQ>=10) THEN 
	VARCFG.STA.ALBADL := TRUE;
ELSIF NOT VARCFG.STA.ENBL OR VARCFG.STA.CMDACK THEN
	VARCFG.STA.ALBADL := FALSE;
END_IF; 
VARCFG.STA.CMDACK := FALSE;

//to HMI
VARHMI.STA := VARSTA_TO_HMI(VARCFG.STA);
VARHMI.V := BOOL_TO_REAL (VARCFG.STA.V);
END_FUNCTION


(* PFw2 Machine Expert: DQFN
   Generated reading view of src/pou/DQFN.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

FUNCTION DQFN : BOOL
VAR_INPUT
	ID : UDINT :=0;
	CHBAD: BOOL;
END_VAR
VAR_IN_OUT
	VARCFG : DQVAR;
	VARHMI: VARHMI;
END_VAR;
VAR_OUTPUT
	DQ : BOOL;
END_VAR
VAR
	dT1 : UDINT ;
END_VAR

(* Implementation *)
(*ініціалізація змінної на першому циклі обробки*)
IF SYS.PLCCFG.STA.SCN1 THEN
    VARCFG.T_PREV := SYS.PLCCFG.TQMS; (*збереження часу виклику*)
    (*запис сирого значення з каналу для подальшої обробки*)
    VARCFG.T_STEP1 := 0; (*онулення часу кроку*)
	VARCFG.STA.ENBL := TRUE;
END_IF;
 //визначення часу між викликами функції по різниці між мілісікундним лічильником та часом який пройшов з попереднього виклику 
dT1 := SYS.PLCCFG.TQMS - VARCFG.T_PREV;

IF VARHMI.STA.13 THEN // - форсувати
	VARCFG.STA.FRC := TRUE;
END_IF
IF VARHMI.STA.14 THEN // - дефорсувати
	VARCFG.STA.FRC := FALSE;
END_IF
IF VARCFG.STA.FRC THEN
	IF VARHMI.STA.11 THEN //команда MIN при форсуванні
        VARCFG.STA.VPREV := FALSE;
    END_IF;
    IF VARHMI.STA.12 THEN // команда MAX при форсуванні
        VARCFG.STA.VPREV := TRUE;
    END_IF;
END_IF;

IF VARCFG.STA.FRC THEN
	IF VARCFG.STA.SET THEN // з LVL2
		IF VARCFG.V <> VARCFG.STA.V THEN
			VARCFG.T_STEP1 := 0;
		END_IF	
		VARCFG.V := VARCFG.STA.V;	
	ELSE 
		VARCFG.V := VARCFG.STA.VPREV;
	END_IF	
ELSE 
	IF VARCFG.V <> VARCFG.STA.VPREV THEN
		VARCFG.T_STEP1 := 0;
	END_IF
END_IF
DQ := VARCFG.V;
VARCFG.STA.VPREV := DQ; 


VARCFG.STA.V := VARCFG.V; 
VARCFG.STA.SML := FALSE;
VARCFG.STA.SET := FALSE;
VARCFG.STA.ALBAD := CHBAD; 

VARHMI.STA := VARSTA_TO_HMI(VARCFG.STA);

VARCFG.T_STEP1 := VARCFG.T_STEP1 + dT1;
IF VARCFG.T_STEP1 > 16#7FFF_FFFF THEN
    VARCFG.T_STEP1 := 16#7FFF_FFFF;
END_IF;
VARCFG.T_PREV := SYS.PLCCFG.TQMS;

//latch ALBAD
IF (VARCFG.STA.ENBL AND VARCFG.STA.ALBAD AND SYS.PLCCFG.TQ>=10) THEN 
	VARCFG.STA.ALBADL := TRUE;
ELSIF NOT VARCFG.STA.ENBL OR VARCFG.STA.CMDACK THEN
	VARCFG.STA.ALBADL := FALSE;
END_IF; 
VARCFG.STA.CMDACK := FALSE;

//to HMI
VARHMI.STA := VARSTA_TO_HMI(VARCFG.STA);
VARHMI.V := BOOL_TO_REAL (VARCFG.STA.V);
END_FUNCTION


(* PFw2 Machine Expert: DWIFN
   Generated reading view of src/pou/DWIFN.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

FUNCTION DWIFN : BOOL
VAR_INPUT
	ID : UDINT :=0;
	CHBAD: BOOL;
	DWI : DINT;	
END_VAR
VAR_IN_OUT
	VARCFG : DWIVAR;
	VARHMI: VARHMI;
END_VAR;
VAR
	VALPRC: REAL; 
	REQBUF_READ: BOOL; //запит на заповнення буферу
	REQBUF_WRITE: BOOL; //запит на запис в буфер
	VARBUF: VAR_BUF; 
	VNOFLT: REAL;
	dT1: UDINT;
	bSetFromHMI : BOOL;
END_VAR

(* Implementation *)
(*ініціалізація змінної на першому циклі обробки*)
IF SYS.PLCCFG.STA.SCN1 THEN
    VARCFG.T_PREV := SYS.PLCCFG.TQMS; (*збереження часу виклику*)
    (*запис сирого значення з каналу для подальшої обробки*)
END_IF;
dT1 := SYS.PLCCFG.TQMS - VARCFG.T_PREV;

(*команди HMI*)
IF VARHMI.STA.13 THEN // - форсувати
	VARCFG.STA.FRC := TRUE;
END_IF
IF VARHMI.STA.14 THEN // - дефорсувати
	VARCFG.STA.FRC := FALSE;
END_IF
bSetFromHMI := FALSE;
IF VARCFG.STA.FRC THEN
	IF VARHMI.STA.10 THEN //команда виставити вказане значення при форсуванні
		bSetFromHMI := TRUE;
	END_IF; 
END_IF;
	
IF VARCFG.STA.FRC THEN
    IF bSetFromHMI THEN 
        VARCFG.V := REAL_TO_DINT (VARHMI.V);
    END_IF;  		
ELSIF NOT VARCFG.STA.SML THEN
	VARCFG.V := DWI;
	
END_IF
VARHMI.V := VARCFG.V;
VARCFG.STA.SET := bSetFromHMI;
VARCFG.STA.ALBAD := CHBAD; 
VARCFG.STA.SML := FALSE;

//latch ALBAD
IF (VARCFG.STA.ENBL AND VARCFG.STA.ALBAD AND SYS.PLCCFG.TQ>=10) THEN 
	VARCFG.STA.ALBADL := TRUE;
ELSIF NOT VARCFG.STA.ENBL OR VARCFG.STA.CMDACK THEN
	VARCFG.STA.ALBADL := FALSE;
END_IF; 
VARCFG.STA.CMDACK := FALSE;

//to HMI
VARHMI.STA := VARSTA_TO_HMI(VARCFG.STA);
END_FUNCTION


(* PFw2 Machine Expert: EQALM_ACK
   Generated reading view of src/pou/EQALM_ACK.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

FUNCTION EQALM_ACK : bool
VAR_IN_OUT
	EQCORE: MACHCORE;
END_VAR
VAR
END_VAR

(* Implementation *)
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


(* PFw2 Machine Expert: EQCMD_TO_VAR
   Generated reading view of src/pou/EQCMD_TO_VAR.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

FUNCTION EQCMD_TO_VAR : bool
VAR_INPUT
	N: UINT;
	VMIN: REAL :=0.0;
	VMAX: REAL :=100.0;
END_VAR
VAR
	CMD: UINT; 
END_VAR
VAR_IN_OUT
	HMICMD: UINT;
	STA: VAR_STA;
	RVAL: REAL;
	DVAL: DINT;
	WVAL: WORD;
	C: MACHCORE;
END_VAR

(* Implementation *)
IF C.CMD.ACK THEN
	STA.CMDACK := TRUE;
END_IF

//16#21xx - команди для VARS https://github.com/pupenasan/PFw2/blob/main/general/CMD.md#1621xx---%D0%BA%D0%BE%D0%BC%D0%B0%D0%BD%D0%B4%D0%B8-%D0%B4%D0%BB%D1%8F-vars
IF (HMICMD AND 16#FF00) <> 16#2100 THEN 
	RETURN;
END_IF
//16#21Nx - Команди для N-го VARS
IF (HMICMD AND 16#00F0) <> N*16#10 THEN 
	RETURN;
END_IF
CMD := HMICMD AND 16#000F;
IF STA.DUMMY THEN
	RETURN;
END_IF
CASE CMD OF
	1: //виставити в 1/MAX (при форсуванні)
		IF STA.FRC THEN 
			STA.V := TRUE;
			RVAL := VMAX;
			STA.SET := TRUE;
		END_IF
	2: //виставити в 0/MIN (при форсуванні)
		IF STA.FRC THEN 
			STA.V := FALSE;
			RVAL := VMIN;
			STA.SET := TRUE;
		END_IF	
	3: //TOGGLE (при форсуванні)
		IF STA.FRC THEN 
			STA.V := NOT STA.V;
			RVAL := VMIN + (VMAX - VMIN)/2.0;
			STA.SET := TRUE;
		END_IF	
	5: //перемкнути форсування
		STA.FRC := NOT STA.FRC;
	6: //ввімкнути форсування
		STA.FRC := TRUE;
	7: //вимкнути форсування
		STA.FRC := FALSE;
END_CASE
END_FUNCTION


(* PFw2 Machine Expert: EQ_TO_PLCSTAT
   Generated reading view of src/pou/EQ_TO_PLCSTAT.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

PROGRAM EQ_TO_PLCSTAT
VAR_INPUT
	alcrit_prev: BOOL;
	alwrn_prev: BOOL;
	albad_prev: BOOL;
END_VAR
VAR_IN_OUT
	EQC: MACHCORE;
END_VAR

(* Implementation *)
IF EQC.ALM.AL1 THEN 
	sys.PLCCFG.CNTALM := sys.PLCCFG.CNTALM + 1;
END_IF;
IF EQC.ALM.AL2 THEN
	sys.PLCCFG.CNTWRN := sys.PLCCFG.CNTWRN + 1;
END_IF;
IF EQC.ALM.AL3 THEN
	sys.PLCCFG.CNTBAD := sys.PLCCFG.CNTBAD + 1;
END_IF;
IF EQC.STA.FRC THEN 
	sys.PLCCFG.CNTFRC := sys.PLCCFG.CNTFRC + 1;
END_IF
IF EQC.STA.MAN THEN 
	sys.PLCCFG.CNTMAN := sys.PLCCFG.CNTMAN + 1;
END_IF	
IF EQC.STA.BLCK THEN
	sys.PLCCFG.CNTBLCK := sys.PLCCFG.CNTBLCK + 1;	
END_IF
IF EQC.ALM.AL1 AND NOT alcrit_prev THEN 
	sys.PLCCFG.ALM1.NWALM := TRUE;	
END_IF
IF EQC.ALM.AL2 AND NOT alwrn_prev THEN
	sys.PLCCFG.ALM1.NWWRN := TRUE;
END_IF
IF EQC.ALM.AL3 AND NOT albad_prev THEN 
	sys.PLCCFG.ALM1.NWBAD := TRUE;	
END_IF
END_PROGRAM


(* PFw2 Machine Expert: F_EQBUF_HASH
   Generated reading view of src/pou/F_EQBUF_HASH.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

FUNCTION F_EQBUF_HASH : UDINT
VAR_INPUT
	BUF : EQ_BUF;
END_VAR
VAR
    h : UDINT; 
    i : INT;
    x : DINT;
END_VAR

(* Implementation *)
h := 16#811C9DC5;
h := F_HASH_ADD_DWORD(h, UDINT_TO_DWORD(BUF.ID));
h := F_HASH_ADD_DWORD(h, UDINT_TO_DWORD(BUF.REQID));
h := (h XOR UINT_TO_UDINT(BUF.CMD)) * 16#01000193;
h := F_HASH_ADD_DWORD(h, BUF.PRM[0]);
h := F_HASH_ADD_DWORD(h, BUF.PRM[1]);

// R_PRM як фіксована точка, наприклад 0.001
FOR i := 0 TO 31 DO
    x := REAL_TO_DINT(BUF.R_PRM[i] * 1000.0);
    h := (h XOR DINT_TO_UDINT(x)) * 16#01000193;
END_FOR

F_EQBUF_HASH := h;
END_FUNCTION


(* PFw2 Machine Expert: F_HASH_ADD_DWORD
   Generated reading view of src/pou/F_HASH_ADD_DWORD.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

FUNCTION F_HASH_ADD_DWORD : UDINT
VAR_INPUT
    h : UDINT;
    v : DWORD;
END_VAR
VAR
    r1 : UDINT;
END_VAR

(* Implementation *)
r1 := (h XOR DWORD_TO_UDINT(v AND 16#0000FFFF)) * 16#01000193;
r1 := (r1 XOR DWORD_TO_UDINT(SHR(v, 16) AND 16#0000FFFF)) * 16#01000193;

F_HASH_ADD_DWORD := r1;
END_FUNCTION


(* PFw2 Machine Expert: MachEngFN
   Generated reading view of src/pou/MachEngFN.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

FUNCTION MachEngFN : UINT;
VAR_INPUT
END_VAR
VAR_IN_OUT
	CORE: MACHCORE;
END_VAR
VAR
	dT1: UDINT; //час з попереднього виклику в мс
	n: UINT; //максимальний номер кроку
    STEP1_PREV: UINT; //попередній крок
	i: UINT;
	j: UINT;
	isdbg: BOOL;
END_VAR

(* Implementation *)
//функція для обробки автомату стану до n станів на базі переходів
//0-й стан завжди вважати як стан ініціалізації
n:=7;
CORE.STA.P0 := FALSE;
STEP1_PREV:= CORE.STEP1;

//визначення часу між викликами функції по різниці між мілісікундним лічильником та часом який пройшов з попереднього виклику 
dT1 := SYS.PLCCFG.TQMS - CORE.T_PREV;
//підрахунок часу стану та обмеження його по верхній межі діапазону
CORE.T_STEP1 := CORE.T_STEP1 + dT1;

IF CORE.STEP1>n THEN CORE.STEP1:=0; END_IF;
//обробка переходів
//чистка усіх переходів крім початкового
IF (CORE.STEP1 = 0) THEN 
	FOR i:=1 TO n DO
		FOR j:=1 TO n DO
			CORE.TRANS[i,j]:=FALSE;
		END_FOR
	END_FOR
END_IF;
FOR i:=1 TO n DO
	IF CORE.STEP1 = i THEN CONTINUE; END_IF;
	IF CORE.TRANS[CORE.STEP1, i] THEN 
		CORE.STA.P0:=TRUE;
		CORE.T_STEP1:=0;
		CORE.STEP1:=i;
		EXIT ;
	END_IF
END_FOR


IF CORE.T_STEP1 > 16#7FFF_FFFF THEN
    CORE.T_STEP1 := 16#7FFF_FFFF;
END_IF;
CORE.T_PREV := SYS.PLCCFG.TQMS;

MachEngFN := STEP1_PREV;
END_FUNCTION


(* PFw2 Machine Expert: PLCFN
   Generated reading view of src/pou/PLCFN.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

FUNCTION_BLOCK PLCFN
VAR_IN_OUT
	PLC: PLC_CFG;
	PLCHMI: PLC_HMI;
END_VAR
VAR_STAT
	/// попереднє значення таймерних меандрів
	TMBITS_PREV: INT;
	/// память для вимірювання часу циклу
	MEM_RT: LREAL;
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
	iecResult: RTS_IEC_RESULT;
	pIecInfo: POINTER TO CmpIecTask.Task_Info2;
	LocalTime_ofset: INT := 2;
	FirstScan: BOOL:=FALSE;
	NextScan: BOOL:=FALSE;
END_VAR
VAR_TEMP
	TMBITS_CUR: INT;
	i: INT;
END_VAR
VAR
	RTC: RTC;
	NOW: SYSTIMEDATE;
	NOWRTC: RTS_IEC_RESULT;
	NOWSEC: DWORD;
	tmp: INT:=0;
END_VAR

(* Implementation *)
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
	PLC.STA_PERM.15 := PLC.STA.CMDACK;
		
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
END_FUNCTION_BLOCK


(* PFw2 Machine Expert: SCALEIN
   Generated reading view of src/pou/SCALEIN.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

FUNCTION SCALEIN : REAL
VAR_INPUT
	RAWIN: REAL;
	RAWMIN: REAL;
	RAWMAX: REAL;
	SCALEMIN: REAL;
	SCALEMAX: REAL;
END_VAR
VAR
END_VAR

(* Implementation *)
SCALEIN := (RAWIN - RAWMIN) * (SCALEMAX - SCALEMIN)/(RAWMAX - RAWMIN) + SCALEMIN;
END_FUNCTION


(* PFw2 Machine Expert: SCALEOUT
   Generated reading view of src/pou/SCALEOUT.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

FUNCTION SCALEOUT : INT
VAR_INPUT
	SCALEIN: REAL;
	RAWMIN: INT;
	RAWMAX: INT;
	SCALEMIN: REAL;
	SCALEMAX: REAL;
END_VAR
VAR
	RAWMINr : REAL;
	RAWMAXr : REAL;
END_VAR

(* Implementation *)
IF ABS(SCALEMAX - SCALEMIN) < 0.0001 THEN
    SCALEOUT := RAWMIN;
ELSE
    RAWMINr := INT_TO_REAL(RAWMIN);
    RAWMAXr := INT_TO_REAL(RAWMAX);
    SCALEOUT := REAL_TO_INT(
        (SCALEIN - SCALEMIN) * (RAWMAXr - RAWMINr) / (SCALEMAX - SCALEMIN) + RAWMINr
    );
END_IF;
END_FUNCTION


(* PFw2 Machine Expert: SetBitDWord
   Generated reading view of src/pou/SetBitDWord.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

FUNCTION SetBitDWord : DWORD
VAR_INPUT
	BitNo : USINT;
    V : BOOL;
END_VAR
VAR_IN_OUT
	DWValue : DWORD;
END_VAR

(* Implementation *)
IF V THEN
    DWValue := DWValue OR SHL(DWORD#1, BitNo);
ELSE
    DWValue := DWValue AND NOT SHL(DWORD#1, BitNo);
END_IF;
SetBitDWord := DWValue;
END_FUNCTION


(* PFw2 Machine Expert: TQMS
   Generated reading view of src/pou/TQMS.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

PROGRAM TQMS
VAR
END_VAR

(* Implementation *)
SYS.PLCCFG.TQMS := SYS.PLCCFG.TQMS + 5;
END_PROGRAM


(* PFw2 Machine Expert: VARSTA_TO_HMI
   Generated reading view of src/pou/VARSTA_TO_HMI.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

FUNCTION VARSTA_TO_HMI : WORD
VAR_INPUT
	STA: VAR_STA;
END_VAR
VAR
END_VAR

(* Implementation *)
VARSTA_TO_HMI.0 := STA.V;		//0 - значення біту для булевого 
VARSTA_TO_HMI.1 := STA.FRC; 	//1 = 1 – значення форсоване
VARSTA_TO_HMI.2 := STA.DISAL; 	//2 =1 – Тривога виведена з експлуатації
VARSTA_TO_HMI.3 := STA.ENBL; 	//3 =1 – змінна задіяна
VARSTA_TO_HMI.4 := STA.ALBAD; 	//4 =1 - є помилка каналу
VARSTA_TO_HMI.5 := FALSE; 		//5 
VARSTA_TO_HMI.6 := FALSE; 		//6 
VARSTA_TO_HMI.7 := FALSE; 		//7 
VARSTA_TO_HMI.8 := FALSE; 		//8 
VARSTA_TO_HMI.9 := FALSE; 		//9 
VARSTA_TO_HMI.10:= FALSE;	 	//10 =1 команда виставити вказане значення при форсуванні
VARSTA_TO_HMI.11:= FALSE; 		//11 =1 команда MIN при форсуванні
VARSTA_TO_HMI.12:= FALSE;		//12 =1 команда MAX при форсуванні
VARSTA_TO_HMI.13:= FALSE;		//13 =1 команда форсування
VARSTA_TO_HMI.14:= FALSE;		//14 =1 команда дефорсування
VARSTA_TO_HMI.15:= FALSE; 		//15 -
END_FUNCTION


(* PFw2 Machine Expert: VAR_TO_EQSTAIO
   Generated reading view of src/pou/VAR_TO_EQSTAIO.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

FUNCTION VAR_TO_EQSTAIO : bool
VAR_INPUT
	N: USINT; //номер IO 
END_VAR
VAR
	BitNo : USINT;
END_VAR
VAR_IN_OUT
	VARSTA : VAR_STA;
	EQHMISTA: DWORD;
	EQCORE: MACHCORE; 
END_VAR

(* Implementation *)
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


(* PFw2 Machine Expert: WIFN
   Generated reading view of src/pou/WIFN.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

FUNCTION WIFN : BOOL
VAR_INPUT
	ID : UDINT :=0;
	CHBAD: BOOL;
	WI : WORD;
END_VAR
VAR_IN_OUT
	VARCFG : WIVAR;
	VARHMI: VARHMI;
END_VAR;
VAR
END_VAR

(* Implementation *)
VARCFG.V := WI;
VARHMI.V := UINT_TO_REAL(WORD_TO_UINT(VARCFG.V));

VARCFG.STA.V := VARCFG.V <> 0;
VARCFG.STA.SET := FALSE;
VARCFG.STA.ALBAD := CHBAD;
VARCFG.STA.SML := FALSE;

// latch ALBAD
IF (VARCFG.STA.ENBL AND VARCFG.STA.ALBAD AND SYS.PLCCFG.TQ >= 10) THEN
	VARCFG.STA.ALBADL := TRUE;
ELSIF NOT VARCFG.STA.ENBL OR VARCFG.STA.CMDACK THEN
	VARCFG.STA.ALBADL := FALSE;
END_IF;

VARCFG.STA.CMDACK := FALSE;

VARHMI.STA := VARSTA_TO_HMI(VARCFG.STA);

WIFN := TRUE;
END_FUNCTION


(* PFw2 Machine Expert: WQFN
   Generated reading view of src/pou/WQFN.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

FUNCTION WQFN : BOOL
VAR_INPUT
	ID : UDINT :=0;
	CHBAD: BOOL;
END_VAR
VAR_IN_OUT
	VARCFG : WQVAR;
	VARHMI: VARHMI;
END_VAR;
VAR_OUTPUT
	WQ : WORD;
END_VAR
VAR
	dSetValue : DINT;
    bSetFromHMI : BOOL;
END_VAR

(* Implementation *)
IF VARHMI.STA.13 THEN
    VARCFG.STA.FRC := TRUE;
END_IF;

IF VARHMI.STA.14 THEN
    VARCFG.STA.FRC := FALSE;
END_IF;

bSetFromHMI := FALSE;

IF VARCFG.STA.FRC THEN
    IF VARHMI.STA.10 THEN
        dSetValue := REAL_TO_DINT(VARHMI.V);

        IF dSetValue < 0 THEN
            dSetValue := 0;
        ELSIF dSetValue > 65535 THEN
            dSetValue := 65535;
        END_IF;

        VARCFG.V := UINT_TO_WORD(DINT_TO_UINT(dSetValue));
        bSetFromHMI := TRUE;
    END_IF;

    IF VARHMI.STA.11 THEN
        VARCFG.V := 0;
        bSetFromHMI := TRUE;
    END_IF;

    IF VARHMI.STA.12 THEN
        VARCFG.V := 16#FFFF;
        bSetFromHMI := TRUE;
    END_IF;
ELSIF NOT VARCFG.STA.ENBL THEN
    VARCFG.V := 0;
END_IF;

WQ := VARCFG.V;

VARCFG.STA.V := VARCFG.V <> 0;
VARCFG.STA.SET := bSetFromHMI;
VARCFG.STA.ALBAD := CHBAD;
VARCFG.STA.SML := FALSE;

//latch ALBAD
IF (VARCFG.STA.ENBL AND VARCFG.STA.ALBAD AND SYS.PLCCFG.TQ>=10) THEN 
	VARCFG.STA.ALBADL := TRUE;
ELSIF NOT VARCFG.STA.ENBL OR VARCFG.STA.CMDACK THEN
	VARCFG.STA.ALBADL := FALSE;
END_IF; 
VARCFG.STA.CMDACK := FALSE;

VARHMI.V := UINT_TO_REAL(WORD_TO_UINT(VARCFG.V));
VARHMI.STA := VARSTA_TO_HMI(VARCFG.STA);

WQFN := TRUE;
END_FUNCTION


(* PFw2 Machine Expert: SYS
   Generated reading view of src/gvl/SYS.xml; do not edit independently.
   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)

{attribute 'qualified_only'}
VAR_GLOBAL
	PLCCFG: PLC_CFG;
	PLCFN: PLCFN;
	VAR_STA_ZERO: VAR_STA;
	EQ_STA_ZERO: EQ_STA;
	EQ_CMD_ZERO: EQ_CMD;
	SMLON: BOOL;
END_VAR
