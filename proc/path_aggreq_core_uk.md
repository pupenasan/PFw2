[PFw2](../README_UA.md) > [Процедурне керування](README.md) > [Перелік сутностей](program_entities_uk.md)

# PATH_AGGREQ_CORE — внесок CM до стану шляху

[English](path_aggreq_core_en.md) | [Українська](path_aggreq_core_uk.md)

> **Відкладено** [остаточне узгодження процедурного, рецептурного й координаційного керування](README.md).

## Призначення та використання

Функція додає фактичний стан одного CM до незалежного агрегату шляху. Це дозволяє перевіряти весь транспортний тракт і водночас зберегти власну логіку кожного механізму.

Модель матеріального потоку відокремлена від активного алгоритму фази. Шлях збирає стани своєї частини схеми; маршрут поєднує потрібні шляхи. Ці об’єкти потрібні там, де є самостійний агрегований стан, вибір напряму або спільне використання, а не для кожної фізичної ділянки.

**Статус.** Опис наявного компонента; приклад перевірено статичним аналізом експорту від 12 листопада 2026 року.

## Дані та інтерфейс

Таблиця 1. Інтерфейс `PATH_AGGREQ_CORE`.

| Напрям | Аргумент | Тип |
| --- | --- | --- |
| Вхід | `EXCL` | `WORD` |
| IN_OUT | `PATH` | `PATH_CFG` |
| IN_OUT | `CORE` | `MACHCORE` |

Номінальний результат: `UINT`. Зміст і застосовність результату пояснено нижче; `IN_OUT` означає зміну переданих даних.

## Поведінка

RDY накопичується AND, BLCK та AL1…AL3 — OR. Якщо відповідний біт EXCL не встановлений, додаються RMTREADY, AUTO через RMT AND NOT MAN, STRTD та STPD. EXCL.0 виключає RMTREADY, .1 — AUTO, .2 — одночасно STRTD і STPD.

## Правила застосування

Для кожного CM обґрунтувати внески за його технологічною роллю. Маска EXCL_ALL=7 виключає лише три названі групи, а не RDY, BLCK або ALM. Граничний механізм можна додати до двох агрегатів без дублювання самого CM.

## Приклад реалізації

Приклад відтворює відповідний механізм перевіреної основи Machine Expert. Коментарі скорочено, оформлення ST узгоджено; технологічні імена в адаптованих фрагментах умовні. Цей текст не є протоколом компіляції або виконання. Залежності на типи та сервіси мають бути надані застосунком.

```st
FUNCTION PATH_AGGREQ_CORE : UINT
VAR_INPUT
    EXCL : WORD := 0;
END_VAR
VAR_IN_OUT
    PATH : PATH_CFG;
    CORE : MACHCORE;
END_VAR

PATH.STA.RDY :=
    PATH.STA.RDY
    AND CORE.STA.RDY;

PATH.STA.BLCK :=
    PATH.STA.BLCK
    OR CORE.STA.BLCK;

PATH.STA.AL1 :=
    PATH.STA.AL1
    OR CORE.ALM.AL1;

PATH.STA.AL2 :=
    PATH.STA.AL2
    OR CORE.ALM.AL2;

PATH.STA.AL3 :=
    PATH.STA.AL3
    OR CORE.ALM.AL3;

IF NOT EXCL.0 THEN
    PATH.STA.RMTREADY  :=
        PATH.STA.RMTREADY
        AND CORE.STA.RMTREADY;
END_IF

IF NOT EXCL.1 THEN
    PATH.STA.AUTO :=
        PATH.STA.AUTO
        AND CORE.STA.RMT
        AND NOT CORE.STA.MAN;
END_IF

IF NOT EXCL.2 THEN
    PATH.STA.STRTD :=
        PATH.STA.STRTD
        AND CORE.STA.STRTD;

    PATH.STA.STPD :=
        PATH.STA.STPD
        AND CORE.STA.STPD;
END_IF

PATH_AGGREQ_CORE := 0;
END_FUNCTION
```

## Особливості та межі

Не обчислює OPND/CLSD і не визначає, хто може керувати CM. Результат UINT у прикладі 0; потрібні дані змінюються через IN_OUT. Критерій RDY не слід замінювати загальним NOT ALM.

[Модель взаємодії](control_model_uk.md), [перелік компонентів](program_entities_uk.md).

## Перевірки

Критерії та процедури для цього компонента наведено в [плані перевірок процедурних компонентів](../tests/procedural_components_uk.md). Інтеграційні сценарії — у [загальному плані](../tests/procedural_control_uk.md). Runtime-перевірки під час підготовки опису не виконувалися.
