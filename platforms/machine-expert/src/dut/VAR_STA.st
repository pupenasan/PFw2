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
