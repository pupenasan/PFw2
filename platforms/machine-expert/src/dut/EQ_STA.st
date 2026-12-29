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
