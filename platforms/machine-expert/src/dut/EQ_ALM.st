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
