# Output components of Control Expert

[English](README_EN.md) | [Українська](README.md)

> **Example scope.** The parameterized `PLCFN` and global `SYS.PLCCFG` belong to the earlier implementation. Its tests do not validate [separate task and coordinator services](../../../runtime/plcfn_en.md) with AREA.

## Current state

**Update:** Prepared source files of version 0.02 with PLCFN algorithm, time base snapshot in MAST and FAST section of 5 ms. [Manual import set and its limitations](../import/README_EN.md). This version has not yet been imported by the agent into the working project and has not been compiled. A preliminary inspection of the 0.01 shell is recorded below.

From 2026-11-25, a shell DFB `PLCFN` is created with two parameters IN_OUT: `PLC : PLC_CFG`, `PLCHMI : PLC_HMI`. The service algorithm has not yet been implemented. Added its instance `PFW_PLCFN` and call to `MAST → PFw2_Main`.

Data types migrated from current [description PLCFN](../../../runtime/plcfn_en.md): `PLC_STA`, `PLC_ALM1`, `PLS`, `PLC_CFG`, `PLC_HMI`. Their presence does not mean that all fields are processed.

## Import

Order of dependencies:

1. `ddt/PLC_STA.xdd`, `ddt/PLC_ALM1.xdd`, `ddt/PLS.xdd`.
2. `ddt/PLC_CFG.xdd`, `ddt/PLC_HMI.xdd`.
3. `dfb/PLCFN.xdb`.
4. `sections/PFw2_Main.xst` is a demo integration that stands for `PLC`, `PLCHMI`, `PFW_PLCFN`. To the project with entities of the same name, import only after checking their composition; do not overwrite third-party code.

On Control Expert 16.4 / M580 checked import, instance availability, full compilation (0 errors, 0 warnings) and save. Details — [the protocol](../tests/control_expert_environment_en.md). There are no PLCFN runtime checks yet; the shell was not transferred to the simulator.
