# LVL1 Variables

`LVL1` is not an independent HMI object. It is internal equipment infrastructure for signal processing and for isolating equipment logic from physical I/O implementation.

LVL1 functions can handle scaling, filtering, inversion, quality diagnostics, and debug publication. They must not contain technological alarms, recipe setpoints, project-specific extensions, or equipment/process logic.

## VARHMI and Debug Mapping

`VARS` processing functions such as `AIFN`, `DIFN`, `DQFN`, `AQFN`, `WIFN`, `WQFN`, and `DWIFN` use an `IN_OUT VARHMI` interface of one common `VARHMI` type.

`VARHMI` is not a direct SCADA/HMI contract for a variable. It is a compact mapping interface for IoT/debug display buffers such as `VPLCx.HMI[index]`. The generated index must be unique within the PLC and does not replace equipment `ID = HASH(ObjectName)`.

`DYNVARBUF`-style buffers show selected LVL1 variables by index for diagnostics.

## Ownership from LVL2

LVL2 may interact with LVL1 only through agreed external fields such as `STA.ENBL`, `STA.FRC`, `STA.SET`, `V`, `PRM`, or other explicitly defined command/configuration fields.

LVL2 must not use or modify private LVL1 runtime fields owned by LVL1 processing functions, such as `T_PREV`, `T_STEP1`, or `STEP1`. Use per-equipment runtime in `EQCFG.C`, `EQCFG.RT`, or an equivalent LVL2-owned structure.

## Enabled, Dummy, and Disabled

LVL1 functions should process variables fully for commissioning/debug even when the owning LVL2 object does not use them: value, scaling, filtering, quality, `ALBAD`, and `VARHMI` remain honest.

`STA.ENBL` means the owning LVL2 object uses the variable in technological logic. It must not automatically disable basic LVL1 processing.

The fact that a real LVL1 variable is used belongs to LVL2 configuration/parameters. LVL2 decides whether a disabled variable contributes to logic, `AL3`, blocking, and statistics.

Dummy/template variables are marked with `STA.DUMMY = TRUE`. `DUMMY` means this is not a real variable/channel. Do not encode real-variable enabled/disabled state through `DUMMY`.

In compact `IOSTA`, prefer transmitting `DUMMY` over `ENBL` if only one state fits. SCADA can derive full meaning from `DUMMY` plus LVL2 parameters.

## Outputs and Forcing

For output LVL1 variables not used by their owner LVL2 object, technological logic must not drive the physical output. Output functions should place the output in a safe value or allow change only through explicit forcing/debug mode.

Forcing is performed through the equipment (`LVL2`) interface, not through a separate independent LVL1 HMI interface.
