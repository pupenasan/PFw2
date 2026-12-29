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
