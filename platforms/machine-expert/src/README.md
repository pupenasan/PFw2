# Код і структури бібліотеки Machine Expert

[English](README_EN.md) | [Українська](README.md)

> **Межі прикладу.** Параметризований блок `PLCFN` належить до попередньої реалізації. Перевірки цього блока не підтверджують роботу [окремих TASKFN і PLCFN](../../../runtime/plcfn_uk.md) з областями AREA.

XML-фрагменти є редагованими джерелами. ST — похідні повні тексти для читання без IDE; декларації, коментарі й алгоритми збережено. Збірка формує також один файл [library.st](library.st).

Не імпортуйте ST-вигляди замість нативного XML. [Порядок збірки та імпорту](../library_uk.md).

## Структури й типи даних

Таблиця 1. Структури й типи даних

| Object | ST | XML |
| --- | --- | --- |
| `VAR_STA` | [VAR_STA.st](dut/VAR_STA.st) | [VAR_STA.xml](dut/VAR_STA.xml) |
| `AIVAR` | [AIVAR.st](dut/AIVAR.st) | [AIVAR.xml](dut/AIVAR.xml) |
| `ALM` | [ALM.st](dut/ALM.st) | [ALM.xml](dut/ALM.xml) |
| `ANALM` | [ANALM.st](dut/ANALM.st) | [ANALM.xml](dut/ANALM.xml) |
| `AQVAR` | [AQVAR.st](dut/AQVAR.st) | [AQVAR.xml](dut/AQVAR.xml) |
| `VAR_PRM` | [VAR_PRM.st](dut/VAR_PRM.st) | [VAR_PRM.xml](dut/VAR_PRM.xml) |
| `DIVAR` | [DIVAR.st](dut/DIVAR.st) | [DIVAR.xml](dut/DIVAR.xml) |
| `DQVAR` | [DQVAR.st](dut/DQVAR.st) | [DQVAR.xml](dut/DQVAR.xml) |
| `DWIVAR` | [DWIVAR.st](dut/DWIVAR.st) | [DWIVAR.xml](dut/DWIVAR.xml) |
| `EQ_ALM` | [EQ_ALM.st](dut/EQ_ALM.st) | [EQ_ALM.xml](dut/EQ_ALM.xml) |
| `EQ_BUF` | [EQ_BUF.st](dut/EQ_BUF.st) | [EQ_BUF.xml](dut/EQ_BUF.xml) |
| `EQ_CMD` | [EQ_CMD.st](dut/EQ_CMD.st) | [EQ_CMD.xml](dut/EQ_CMD.xml) |
| `EQ_STA` | [EQ_STA.st](dut/EQ_STA.st) | [EQ_STA.xml](dut/EQ_STA.xml) |
| `MACHCORE` | [MACHCORE.st](dut/MACHCORE.st) | [MACHCORE.xml](dut/MACHCORE.xml) |
| `PLC_ALM1` | [PLC_ALM1.st](dut/PLC_ALM1.st) | [PLC_ALM1.xml](dut/PLC_ALM1.xml) |
| `PLC_STA` | [PLC_STA.st](dut/PLC_STA.st) | [PLC_STA.xml](dut/PLC_STA.xml) |
| `PLS` | [PLS.st](dut/PLS.st) | [PLS.xml](dut/PLS.xml) |
| `PLC_CFG` | [PLC_CFG.st](dut/PLC_CFG.st) | [PLC_CFG.xml](dut/PLC_CFG.xml) |
| `PLC_HMI` | [PLC_HMI.st](dut/PLC_HMI.st) | [PLC_HMI.xml](dut/PLC_HMI.xml) |
| `VARHMI` | [VARHMI.st](dut/VARHMI.st) | [VARHMI.xml](dut/VARHMI.xml) |
| `VAR_BUF` | [VAR_BUF.st](dut/VAR_BUF.st) | [VAR_BUF.xml](dut/VAR_BUF.xml) |
| `WIVAR` | [WIVAR.st](dut/WIVAR.st) | [WIVAR.xml](dut/WIVAR.xml) |
| `WQVAR` | [WQVAR.st](dut/WQVAR.st) | [WQVAR.xml](dut/WQVAR.xml) |

## Програмні компоненти

Таблиця 2. Програмні компоненти

| Object | ST | XML |
| --- | --- | --- |
| `AIFN` | [AIFN.st](pou/AIFN.st) | [AIFN.xml](pou/AIFN.xml) |
| `ANALOG_ALARM` | [ANALOG_ALARM.st](pou/ANALOG_ALARM.st) | [ANALOG_ALARM.xml](pou/ANALOG_ALARM.xml) |
| `ANVAR_FORCE_FROM_HMI` | [ANVAR_FORCE_FROM_HMI.st](pou/ANVAR_FORCE_FROM_HMI.st) | [ANVAR_FORCE_FROM_HMI.xml](pou/ANVAR_FORCE_FROM_HMI.xml) |
| `AQFN` | [AQFN.st](pou/AQFN.st) | [AQFN.xml](pou/AQFN.xml) |
| `A_FLTR` | [A_FLTR.st](pou/A_FLTR.st) | [A_FLTR.xml](pou/A_FLTR.xml) |
| `DIFN` | [DIFN.st](pou/DIFN.st) | [DIFN.xml](pou/DIFN.xml) |
| `DQFN` | [DQFN.st](pou/DQFN.st) | [DQFN.xml](pou/DQFN.xml) |
| `DWIFN` | [DWIFN.st](pou/DWIFN.st) | [DWIFN.xml](pou/DWIFN.xml) |
| `EQALM_ACK` | [EQALM_ACK.st](pou/EQALM_ACK.st) | [EQALM_ACK.xml](pou/EQALM_ACK.xml) |
| `EQCMD_TO_VAR` | [EQCMD_TO_VAR.st](pou/EQCMD_TO_VAR.st) | [EQCMD_TO_VAR.xml](pou/EQCMD_TO_VAR.xml) |
| `EQ_TO_PLCSTAT` | [EQ_TO_PLCSTAT.st](pou/EQ_TO_PLCSTAT.st) | [EQ_TO_PLCSTAT.xml](pou/EQ_TO_PLCSTAT.xml) |
| `F_EQBUF_HASH` | [F_EQBUF_HASH.st](pou/F_EQBUF_HASH.st) | [F_EQBUF_HASH.xml](pou/F_EQBUF_HASH.xml) |
| `F_HASH_ADD_DWORD` | [F_HASH_ADD_DWORD.st](pou/F_HASH_ADD_DWORD.st) | [F_HASH_ADD_DWORD.xml](pou/F_HASH_ADD_DWORD.xml) |
| `MachEngFN` | [MachEngFN.st](pou/MachEngFN.st) | [MachEngFN.xml](pou/MachEngFN.xml) |
| `PLCFN` | [PLCFN.st](pou/PLCFN.st) | [PLCFN.xml](pou/PLCFN.xml) |
| `SCALEIN` | [SCALEIN.st](pou/SCALEIN.st) | [SCALEIN.xml](pou/SCALEIN.xml) |
| `SCALEOUT` | [SCALEOUT.st](pou/SCALEOUT.st) | [SCALEOUT.xml](pou/SCALEOUT.xml) |
| `SetBitDWord` | [SetBitDWord.st](pou/SetBitDWord.st) | [SetBitDWord.xml](pou/SetBitDWord.xml) |
| `TQMS` | [TQMS.st](pou/TQMS.st) | [TQMS.xml](pou/TQMS.xml) |
| `VARSTA_TO_HMI` | [VARSTA_TO_HMI.st](pou/VARSTA_TO_HMI.st) | [VARSTA_TO_HMI.xml](pou/VARSTA_TO_HMI.xml) |
| `VAR_TO_EQSTAIO` | [VAR_TO_EQSTAIO.st](pou/VAR_TO_EQSTAIO.st) | [VAR_TO_EQSTAIO.xml](pou/VAR_TO_EQSTAIO.xml) |
| `WIFN` | [WIFN.st](pou/WIFN.st) | [WIFN.xml](pou/WIFN.xml) |
| `WQFN` | [WQFN.st](pou/WQFN.st) | [WQFN.xml](pou/WQFN.xml) |

## Глобальний контекст

Таблиця 3. Глобальний контекст

| Object | ST | XML |
| --- | --- | --- |
| `SYS` | [SYS.st](gvl/SYS.st) | [SYS.xml](gvl/SYS.xml) |

