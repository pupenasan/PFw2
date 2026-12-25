[PFw2](../README_UA.md) > [Процедурне керування](README.md) > [Перелік сутностей](program_entities_uk.md)

# STAPRC_TO_DWORD — пакування стану фази

[English](staprc_to_dword_en.md) | [Українська](staprc_to_dword_uk.md)



## Призначення та використання

Функція задає відповідність внутрішніх ознак фази бітам зовнішнього слова. Явне пакування робить інтерфейс незалежним від фізичного розміщення BOOL у структурі.

Апаратурний етап має відокремлені внутрішню пам’ять, зовнішнє представлення й прикладні параметри. Рецептурний або операторський запит запускає роботу, а фактичні стани обладнання підтверджують її результат. Числове представлення та поля навчального Batch-інтерфейсу CMD/STA/MODE не тотожні цьому контракту.

**Статус.** Опис наявного компонента; приклад перевірено статичним аналізом експорту від 12 листопада 2026 року.

## Дані та інтерфейс

Таблиця 1. Інтерфейс `STAPRC_TO_DWORD`.

| Напрям | Аргумент | Тип |
| --- | --- | --- |
| Вхід | `STA` | `STAPRC` |

Номінальний результат: `DWORD`. Зміст і застосовність результату пояснено нижче; `IN_OUT` означає зміну переданих даних.

## Поведінка

Біти 0…7 — ENCMD_START/PAUSE/RESET/HOLD/STOP/CANCEL/NEXT/OK; 8…10 — TMAXERR/TMINERR/ALM; 11…15 — SEMI/INBUF/MAN/ENBL/CMD_BUF. Повертається DWORD.

## Правила застосування

Використовувати для формування PROC_HMI.STA. Життєвий цикл зовнішній споживач читає з STEP1; внутрішні RUNNING, IDLE, WRK та інші ознаки не мають у цьому тілі привласнених старших бітів.

## Приклад реалізації

Приклад відтворює відповідний механізм перевіреної основи Machine Expert. Коментарі скорочено, оформлення ST узгоджено; технологічні імена в адаптованих фрагментах умовні. Цей текст не є протоколом компіляції або виконання. Залежності на типи та сервіси мають бути надані застосунком.

```st
FUNCTION STAPRC_TO_DWORD : DWORD
VAR_INPUT
    STA : STAPRC;
END_VAR

STAPRC_TO_DWORD.0:= STA.ENCMD_START;
STAPRC_TO_DWORD.1:= STA.ENCMD_PAUSE;
STAPRC_TO_DWORD.2:= STA.ENCMD_RESET;
STAPRC_TO_DWORD.3:= STA.ENCMD_HOLD;
STAPRC_TO_DWORD.4:= STA.ENCMD_STOP;
STAPRC_TO_DWORD.5:= STA.ENCMD_CANCEL;
STAPRC_TO_DWORD.6:= STA.ENCMD_NEXT;
STAPRC_TO_DWORD.7:= STA.ENCMD_OK;

STAPRC_TO_DWORD.8:= STA.TMAXERR;
STAPRC_TO_DWORD.9:= STA.TMINERR;
STAPRC_TO_DWORD.10:= STA.ALM;
STAPRC_TO_DWORD.11:= STA.SEMI;
STAPRC_TO_DWORD.12:= STA.INBUF;
STAPRC_TO_DWORD.13:= STA.MAN;
STAPRC_TO_DWORD.14:= STA.ENBL;
STAPRC_TO_DWORD.15:= STA.CMD_BUF;
END_FUNCTION
```

## Особливості та межі

Тіло явно не ініціалізує все слово перед частковими записами. Не задавати семантику старших бітів і не обіцяти їхнього обнулення без перевірки runtime. Цим воно відрізняється від PATH_TO_HMI, який починає з нуля.

[Модель взаємодії](control_model_uk.md), [перелік компонентів](program_entities_uk.md).

## Перевірки

Критерії та процедури для цього компонента наведено в [плані перевірок процедурних компонентів](../tests/procedural_components_uk.md). Інтеграційні сценарії — у [загальному плані](../tests/procedural_control_uk.md). Runtime-перевірки під час підготовки опису не виконувалися.
