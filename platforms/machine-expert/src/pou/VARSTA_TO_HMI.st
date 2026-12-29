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
