# Статус файлів Control Expert

[English](artifacts_en.md) | [Українська](artifacts_uk.md)

Початкові файли відповідають попередньому параметризованому DFB `PLCFN`. Не імпортуйте їх поверх нового ядра. Збіг назви `PLC_HMI` не гарантує однакової структури. [План](plan_uk.md) описує нову реалізацію.

Таблиця 1. Артефакти попереднього прикладу та межі повторного використання

| Файл | Статус і призначення |
|---|---|
| [`PLC_ALM1.xdd`](src/ddt/PLC_ALM1.xdd) · [`PLC_CFG.xdd`](src/ddt/PLC_CFG.xdd) · [`PLC_HMI.xdd`](src/ddt/PLC_HMI.xdd) · [`PLC_STA.xdd`](src/ddt/PLC_STA.xdd) · [`PLS.xdd`](src/ddt/PLS.xdd) | Старі DDT. Звірити типи, вкладеність та розміри з TASK і AREA до повторного використання. |
| [`PLCFN.xdb`](src/dfb/PLCFN.xdb) · [`PFw2_Main.xst`](src/sections/PFw2_Main.xst) | Оболонка 0.01 і виклик у MAST. Імпорт і компіляцію підтверджено лише для старого інтерфейсу. |
| [`PFw2_Clock.xst`](src/sections/PFw2_Clock.xst) · [`PLCFN_FAST.xst`](import/PLCFN_FAST.xst) | Допоміжний годинник FAST. Перевірити період, похибку й переповнення з новим TASKFN. |
| [`PLCFN.xst`](import/PLCFN.xst) | Пакет 0.02 з алгоритмом. Перевірено XML. Збірку цієї версії не підтверджено. |
| [`PFw2.STA`](tests/plcfn_agent/PFw2.STA) | Архів проєкту в каталозі тестового агента. Перевірено цілісність ZIP. Версію програми й відповідність експортам звірити в окремій копії. |
| [`Control.st`](tests/plcfn_agent/Control.st) · [`Test_Command.st`](tests/plcfn_agent/Test_Command.st) · [`Publish.st`](tests/plcfn_agent/Publish.st) | ST-секції старого тестового агента. Перевіряють передавання команди. Прив’язки до нового ядра потребують адаптації. |
| [`build_import.py`](tests/plcfn_agent/build_import.py) · [`PLCFN_TEST_AGENT.xst`](tests/plcfn_agent/PLCFN_TEST_AGENT.xst) | Генератор і файл імпорту агента. Генератор перезаписує XST. Відповідність виправленій версії на стенді не підтверджено. |
| [`opcua_test.py`](tests/plcfn_agent/opcua_test.py) · [`opcua_config.example.json`](tests/plcfn_agent/opcua_config.example.json) · [`requirements.txt`](tests/plcfn_agent/requirements.txt) | Клієнт OPC UA, приклад конфігурації та залежності. Перевірити символи й типи перед підключенням. |
| [`test_opcua_client.py`](tests/plcfn_agent/test_opcua_client.py) | Автономні тести протоколу клієнта. Не виконують код ПЛК. |

Із каталогу `tests/plcfn_agent` виконати `python -B -m unittest test_opcua_client`. Окремий [протокол попереднього стенда](tests/plcfn_agent/validation_uk.md) підтверджує один прогін передавання команд із шістьма внутрішніми перевірками. Нові [сценарії](tests/acceptance_uk.md) очікують виконання.
