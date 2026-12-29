[PFw2](../README_UA.md) > [Процедурне керування](README.md) > [Перелік сутностей](program_entities_uk.md)

# PROC_TRANS_A — перехід кроку фази

[English](proc_trans_a_en.md) | [Українська](proc_trans_a_uk.md)

> **Відкладено** [остаточне узгодження процедурного, рецептурного й координаційного керування](README.md).

## Призначення та використання

Обробник узгоджує технологічну умову переходу з режимом ручного просування, змінює крок і готує завершення алгоритму стану для PROC_MACH.

Апаратурний етап має відокремлені внутрішню пам’ять, зовнішнє представлення й прикладні параметри. Рецептурний або операторський запит запускає роботу, а фактичні стани обладнання підтверджують її результат. Числове представлення та поля навчального Batch-інтерфейсу CMD/STA/MODE не тотожні цьому контракту.

**Статус.** Опис наявного компонента; приклад перевірено статичним аналізом експорту від 12 листопада 2026 року.

## Дані та інтерфейс

Таблиця 1. Інтерфейс `PROC_TRANS_A`.

| Напрям | Аргумент | Тип |
| --- | --- | --- |
| Вхід | `COND` | `BOOL` |
| Вхід | `TOSTEP` | `UINT` |
| Вихід | `CMDNEXT` | `BOOL` |
| IN_OUT | `CFG` | `PROC_CFG` |
| IN_OUT | `HMI` | `PROC_HMI` |

Номінальний результат: `UINT`. Зміст і застосовність результату пояснено нижче; `IN_OUT` означає зміну переданих даних.

## Поведінка

AUTO використовує COND, MAN — HMI NEXT, SEMI — COND OR NEXT. CMDNEXT є виходом VAR_OUTPUT. При спрацюванні TOSTEP=1 формуються ознаки завершення поточного підтриманого стану, TOSTEP>1 записує STEP2 і STEP1=TOSTEP/1000. Час кроку скидається; доступність NEXT вимикається, OK/CANCEL очищуються.

## Правила застосування

Викликати в технологічному кроці до PROC_MACH. Не ототожнювати SEMI з режимом рецептурного PFC або логікою COND AND NEXT. При одночасних MAN і SEMI перемагає гілка MAN. Захисні обмеження CM мають зберігати власну дію.

## Приклад реалізації

Приклад відтворює відповідний механізм перевіреної основи Machine Expert. Коментарі скорочено, оформлення ST узгоджено; технологічні імена в адаптованих фрагментах умовні. Цей текст не є протоколом компіляції або виконання. Залежності на типи та сервіси мають бути надані застосунком.

```st
FUNCTION PROC_TRANS_A : UINT
VAR_INPUT
    COND : BOOL;
    TOSTEP : UINT;
END_VAR
VAR_OUTPUT
    CMDNEXT : BOOL;
END_VAR
VAR_IN_OUT
    CFG : PROC_CFG;
    HMI : PROC_HMI;
END_VAR

CFG.STA.ENCMD_NEXT:=FALSE;
IF CFG.STA.MAN THEN
   CMDNEXT:= HMI.CMD = 16#200;
ELSIF CFG.STA.SEMI THEN
   CMDNEXT:= COND OR HMI.CMD = 16#200;
else
   CMDNEXT:= COND;
end_if

CFG.STA.ENCMD_NEXT:=CFG.STA.MAN OR CFG.STA.SEMI;
CFG.STA.ENCMD_OK := FALSE;
CFG.STA.ENCMD_CANCEL := FALSE;
if CMDNEXT then
   if TOSTEP=1 then
    CFG.CMD.PAUSING_CMPLT := CFG.STA.PAUSING;
    CFG.CMD.RUNING_CMPLT := CFG.STA.RUNNING;
    CFG.CMD.STARTING_CMPLT := CFG.STA.STARTING;
    CFG.CMD.COMPLETING_CMPLT := CFG.STA.COMPLETING;
    CFG.CMD.RESTARTING_CMPLT := CFG.STA.RESTARTING;
    CFG.CMD.HOLDING_CMPLT := CFG.STA.HOLDING;
    CFG.CMD.STOPPING_CMPLT := CFG.STA.STOPPING;
    CFG.CMD.ABORTING_CMPLT := CFG.STA.ABORTING;
   ELSIF TOSTEP>0 THEN
    CFG.STEP2 := TOSTEP;
    CFG.STEP1 := TOSTEP/1000;
   end_if
   CFG.T_STEP2 := 0;
   CFG.STA.ENCMD_NEXT := FALSE;
end_if

HMI.STA:=STAPRC_TO_DWORD (CFG.STA);
END_FUNCTION
```

## Особливості та межі

Номінальний результат UINT у перевіреному тілі не присвоюється; факт переходу читати з CMDNEXT або даних, а не з результату функції. Попередній опис CMDNEXT як входу виправлено. При TOSTEP=0 команда може скинути час без зміни кроку. Ознаки STA оновляться рушієм пізніше; два виклики можуть побачити одну HMI-команду.

[Модель взаємодії](control_model_uk.md), [перелік компонентів](program_entities_uk.md).

## Перевірки

Критерії та процедури для цього компонента наведено в [плані перевірок процедурних компонентів](../tests/procedural_components_uk.md). Інтеграційні сценарії — у [загальному плані](../tests/procedural_control_uk.md). Runtime-перевірки під час підготовки опису не виконувалися.
