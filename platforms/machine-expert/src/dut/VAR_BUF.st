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
