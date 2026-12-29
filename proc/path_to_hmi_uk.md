[PFw2](../README_UA.md) > [Процедурне керування](README.md) > [Перелік сутностей](program_entities_uk.md)

# PATH_TO_HMI — зовнішній стан шляху

[English](path_to_hmi_en.md) | [Українська](path_to_hmi_uk.md)

> **Відкладено** [остаточне узгодження процедурного, рецептурного й координаційного керування](README.md).

## Призначення та використання

Пакувальник надає зовнішній системі компактне й явно означене представлення логічного стану шляху. Він відокремлює внутрішню структуру BOOL від мережевого слова.

Модель матеріального потоку відокремлена від активного алгоритму фази. Шлях збирає стани своєї частини схеми; маршрут поєднує потрібні шляхи. Ці об’єкти потрібні там, де є самостійний агрегований стан, вибір напряму або спільне використання, а не для кожної фізичної ділянки.

**Статус.** Опис наявного компонента; приклад перевірено статичним аналізом експорту від 12 листопада 2026 року.

## Дані та інтерфейс

Таблиця 1. Інтерфейс `PATH_TO_HMI`.

| Напрям | Аргумент | Тип |
| --- | --- | --- |
| IN_OUT | `PATH` | `PATH_CFG` |
| IN_OUT | `PATHHMI` | `DWORD` |

Номінальний результат: `BOOL`. Зміст і застосовність результату пояснено нижче; `IN_OUT` означає зміну переданих даних.

## Поведінка

Спочатку обнуляє DWORD, потім записує біти 0…20: RDY, RMTREADY, AUTO, STRTD, OPND, ALLOCATED, BLCK, AL1, AL2, AL3, EMPTY, NEEDTOCLEAN, CLEANING, ISCLEAN, B14, B15, STPD, CLSD, ESTABLISHED, SELECTED, ACTIVE.

## Правила застосування

Викликати після завершення формування станів. PATHHMI є DWORD, а не копією пам’яті PATH_STA. Окремий операторський faceplate PATH необов’язковий; маршрут зазвичай відображається в контексті фази.

## Приклад реалізації

Приклад відтворює відповідний механізм перевіреної основи Machine Expert. Коментарі скорочено, оформлення ST узгоджено; технологічні імена в адаптованих фрагментах умовні. Цей текст не є протоколом компіляції або виконання. Залежності на типи та сервіси мають бути надані застосунком.

```st
FUNCTION PATH_TO_HMI : BOOL
VAR_IN_OUT
    PATH : PATH_CFG;
    PATHHMI : DWORD;
END_VAR

PATHHMI := 0;

PATHHMI.0  := PATH.STA.RDY;
PATHHMI.1  := PATH.STA.RMTREADY;
PATHHMI.2  := PATH.STA.AUTO;
PATHHMI.3  := PATH.STA.STRTD;
PATHHMI.4  := PATH.STA.OPND;
PATHHMI.5  := PATH.STA.ALLOCATED;
PATHHMI.6  := PATH.STA.BLCK;
PATHHMI.7  := PATH.STA.AL1;
PATHHMI.8  := PATH.STA.AL2;
PATHHMI.9  := PATH.STA.AL3;
PATHHMI.10 := PATH.STA.EMPTY;
PATHHMI.11 := PATH.STA.NEEDTOCLEAN;
PATHHMI.12 := PATH.STA.CLEANING;
PATHHMI.13 := PATH.STA.ISCLEAN;
PATHHMI.14 := PATH.STA.B14;
PATHHMI.15 := PATH.STA.B15;

PATHHMI.16 := PATH.STA.STPD;
PATHHMI.17 := PATH.STA.CLSD;
PATHHMI.18 := PATH.STA.ESTABLISHED;
PATHHMI.19 := PATH.STA.SELECTED;
PATHHMI.20 := PATH.STA.ACTIVE;

PATH_TO_HMI := FALSE;
END_FUNCTION
```

## Особливості та межі

CANALLOC і OWNER_ID не входять у це слово; їх не можна читати з довільно обраного резервного біта. Біти 21…31 після виклику нульові. BOOL-результат у перевіреному коді завжди FALSE, він не є статусом успіху пакування.

[Модель взаємодії](control_model_uk.md), [перелік компонентів](program_entities_uk.md).

## Перевірки

Критерії та процедури для цього компонента наведено в [плані перевірок процедурних компонентів](../tests/procedural_components_uk.md). Інтеграційні сценарії — у [загальному плані](../tests/procedural_control_uk.md). Runtime-перевірки під час підготовки опису не виконувалися.
