[PFw2](../README_UA.md) > [Процедурне керування](README.md) > [Перелік сутностей](program_entities_uk.md)

# ROUTE_AGGREQ_PATH — внесок шляху до маршруту

[English](route_aggreq_path_en.md) | [Українська](route_aggreq_path_uk.md)

> **Відкладено** [остаточне узгодження процедурного, рецептурного й координаційного керування](README.md).

## Призначення та використання

Функція перетворює стани окремих частин потоку на підсумковий стан вибраного маршруту. Вона також відрізняє надання ресурсів цьому маршруту від зайнятості ними іншими користувачами.

Модель матеріального потоку відокремлена від активного алгоритму фази. Шлях збирає стани своєї частини схеми; маршрут поєднує потрібні шляхи. Ці об’єкти потрібні там, де є самостійний агрегований стан, вибір напряму або спільне використання, а не для кожної фізичної ділянки.

**Статус.** Опис наявного компонента; приклад перевірено статичним аналізом експорту від 12 листопада 2026 року.

## Дані та інтерфейс

Таблиця 1. Інтерфейс `ROUTE_AGGREQ_PATH`.

| Напрям | Аргумент | Тип |
| --- | --- | --- |
| IN_OUT | `ROUTE` | `PATH_CFG` |
| IN_OUT | `PATH` | `PATH_CFG` |

Номінальний результат: `UINT`. Зміст і застосовність результату пояснено нижче; `IN_OUT` означає зміну переданих даних.

## Поведінка

RDY/RMTREADY/AUTO/STPD/CLSD/EMPTY/ISCLEAN накопичуються AND. STRTD і OPND також вимагають ROUTE.ESTABLISHED. ALLOCATED вимагає PATH.ALLOCATED та OWNER_ID=ROUTE.ID. BLCK, AL1…AL3, NEEDTOCLEAN, CLEANING накопичуються OR; CANALLOC доповнюється PATH_CAN_ALLOCATE.

## Правила застосування

Передавати всі потрібні шляхи у погодженому складі. За розгалужень не змішувати альтернативні варіанти та одночасні вихідні потоки. Умова ESTABLISHED повинна бути актуальною до внеску; наступна зміна не перерахує вже накопичені ознаки.

## Приклад реалізації

Приклад відтворює відповідний механізм перевіреної основи Machine Expert. Коментарі скорочено, оформлення ST узгоджено; технологічні імена в адаптованих фрагментах умовні. Цей текст не є протоколом компіляції або виконання. Залежності на типи та сервіси мають бути надані застосунком.

```st
FUNCTION ROUTE_AGGREQ_PATH : UINT
VAR_IN_OUT
    ROUTE : PATH_CFG;
    PATH : PATH_CFG;
END_VAR

ROUTE.STA.RDY := ROUTE.STA.RDY AND PATH.STA.RDY;
ROUTE.STA.RMTREADY := ROUTE.STA.RMTREADY AND PATH.STA.RMTREADY;
ROUTE.STA.AUTO     := ROUTE.STA.AUTO     AND PATH.STA.AUTO;
ROUTE.STA.STRTD    := ROUTE.STA.STRTD    AND PATH.STA.STRTD AND ROUTE.STA.ESTABLISHED;
ROUTE.STA.STPD     := ROUTE.STA.STPD     AND PATH.STA.STPD;
ROUTE.STA.OPND     := ROUTE.STA.OPND     AND PATH.STA.OPND AND ROUTE.STA.ESTABLISHED;
ROUTE.STA.CLSD     := ROUTE.STA.CLSD     AND PATH.STA.CLSD;
ROUTE.STA.ALLOCATED := ROUTE.STA.ALLOCATED
    AND PATH.STA.ALLOCATED
    AND (PATH.OWNER_ID = ROUTE.ID);
ROUTE.STA.EMPTY    := ROUTE.STA.EMPTY    AND PATH.STA.EMPTY;
ROUTE.STA.ISCLEAN  := ROUTE.STA.ISCLEAN  AND PATH.STA.ISCLEAN;

ROUTE.STA.BLCK := ROUTE.STA.BLCK OR PATH.STA.BLCK;
ROUTE.STA.AL1  := ROUTE.STA.AL1  OR PATH.STA.AL1;
ROUTE.STA.AL2  := ROUTE.STA.AL2  OR PATH.STA.AL2;
ROUTE.STA.AL3  := ROUTE.STA.AL3  OR PATH.STA.AL3;

ROUTE.STA.NEEDTOCLEAN := ROUTE.STA.NEEDTOCLEAN OR PATH.STA.NEEDTOCLEAN;
ROUTE.STA.CLEANING    := ROUTE.STA.CLEANING    OR PATH.STA.CLEANING;

ROUTE.STA.CANALLOC :=
    ROUTE.STA.CANALLOC
    AND PATH_CAN_ALLOCATE(
        OWNER_ID := ROUTE.ID,
        PATH     := PATH
    );
ROUTE_AGGREQ_PATH := 0;
END_FUNCTION
```

## Особливості та межі

Функція не надає ресурс і не має атомарного блокування всіх шляхів. CANALLOC є оцінкою поточного стану. Саме ROUTE.ALLOCATED не є доказом запуску обладнання. Результат UINT дорівнює 0.

[Модель взаємодії](control_model_uk.md), [перелік компонентів](program_entities_uk.md).

## Перевірки

Критерії та процедури для цього компонента наведено в [плані перевірок процедурних компонентів](../tests/procedural_components_uk.md). Інтеграційні сценарії — у [загальному плані](../tests/procedural_control_uk.md). Runtime-перевірки під час підготовки опису не виконувалися.
