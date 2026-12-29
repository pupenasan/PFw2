[PFw2](../README_UA.md) > [Процедурне керування](README.md) > [Перелік сутностей](program_entities_uk.md)

# ROUTE_AGGR_INIT — початок оброблення маршруту

[English](route_aggr_init_en.md) | [Українська](route_aggr_init_uk.md)

> **Відкладено** [остаточне узгодження процедурного, рецептурного й координаційного керування](README.md).

## Призначення та використання

Функція готує збирання підсумків конкретного варіанта маршруту перед додаванням його шляхів. Вона не обирає маршрут за оператора й не запускає транспорт.

Модель матеріального потоку відокремлена від активного алгоритму фази. Шлях збирає стани своєї частини схеми; маршрут поєднує потрібні шляхи. Ці об’єкти потрібні там, де є самостійний агрегований стан, вибір напряму або спільне використання, а не для кожної фізичної ділянки.

**Статус.** Опис наявного компонента; приклад перевірено статичним аналізом експорту від 12 листопада 2026 року.

## Дані та інтерфейс

Таблиця 1. Інтерфейс `ROUTE_AGGR_INIT`.

| Напрям | Аргумент | Тип |
| --- | --- | --- |
| IN_OUT | `ROUTE` | `PATH_CFG` |

Номінальний результат: `UINT`. Зміст і застосовність результату пояснено нижче; `IN_OUT` означає зміну переданих даних.

## Поведінка

Оновлює час, ставить TRUE для AND-ознак RDY/RMTREADY/AUTO/STRTD/STPD/OPND/CLSD/ALLOCATED/EMPTY/ISCLEAN/ESTABLISHED. Для OR-ознак BLCK/AL1…AL3/NEEDTOCLEAN/CLEANING встановлює FALSE. CANALLOC починається з ROUTE.ID<>0. SELECTED і ACTIVE зберігаються.

## Правила застосування

Викликати один раз на цикл перед внесками шляхів. Установити конкретну умову ESTABLISHED до тих внесків, де вона впливає на STRTD/OPND. Порожню композицію не приймати за підтверджений готовий маршрут.

## Приклад реалізації

Приклад відтворює відповідний механізм перевіреної основи Machine Expert. Коментарі скорочено, оформлення ST узгоджено; технологічні імена в адаптованих фрагментах умовні. Цей текст не є протоколом компіляції або виконання. Залежності на типи та сервіси мають бути надані застосунком.

```st
FUNCTION ROUTE_AGGR_INIT : UINT
VAR_IN_OUT
    ROUTE : PATH_CFG;
END_VAR

PATH_TIME_UPDATE(CFG := ROUTE);

ROUTE.STA.RDY         := TRUE;
ROUTE.STA.RMTREADY    := TRUE;
ROUTE.STA.AUTO        := TRUE;
ROUTE.STA.STRTD       := TRUE;
ROUTE.STA.STPD        := TRUE;
ROUTE.STA.OPND        := TRUE;
ROUTE.STA.CLSD        := TRUE;
ROUTE.STA.ALLOCATED   := TRUE;
ROUTE.STA.EMPTY       := TRUE;
ROUTE.STA.ISCLEAN     := TRUE;
ROUTE.STA.ESTABLISHED := TRUE;

ROUTE.STA.BLCK        := FALSE;
ROUTE.STA.AL1         := FALSE;
ROUTE.STA.AL2         := FALSE;
ROUTE.STA.AL3         := FALSE;
ROUTE.STA.NEEDTOCLEAN := FALSE;
ROUTE.STA.CLEANING    := FALSE;
ROUTE.STA.CANALLOC    := ROUTE.ID <> 0;

ROUTE_AGGR_INIT := 0;
END_FUNCTION
```

## Особливості та межі

На відміну від PATH_AGGR_INIT, цей обробник не викликає PATH_ALLOC_CTRL для самого ROUTE. Маршрут є власником шляхів; його ALLOCATED обчислюється зі складових. Результат UINT дорівнює 0.

[Модель взаємодії](control_model_uk.md), [перелік компонентів](program_entities_uk.md).

## Перевірки

Критерії та процедури для цього компонента наведено в [плані перевірок процедурних компонентів](../tests/procedural_components_uk.md). Інтеграційні сценарії — у [загальному плані](../tests/procedural_control_uk.md). Runtime-перевірки під час підготовки опису не виконувалися.
