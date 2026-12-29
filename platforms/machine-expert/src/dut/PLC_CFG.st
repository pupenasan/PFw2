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
