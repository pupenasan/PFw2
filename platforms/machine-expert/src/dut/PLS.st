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
