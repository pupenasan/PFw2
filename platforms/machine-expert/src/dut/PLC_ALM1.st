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
