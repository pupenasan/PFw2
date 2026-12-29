# LVL2 program examples

[English](README_EN.md) | [Українська](README.md)

> **Example scope.** The parameterized `PLCFN` and global `SYS.PLCCFG` belong to the earlier implementation. Its tests do not validate [separate task and coordinator services](../../runtime/plcfn_en.md) with AREA.

For [DRV](../../cm/drv_en.md) used off-the-shelf `driveFB`, `drive_CFG`, `drive_HMI` and `driveSml` from verified exports. Executed operators have been carried over without changes.

[VLVD](../../cm/vlvd_en.md) and [VLVA](../../cm/vlva_en.md) while containing the new training implementations EX_VLVD/EX_VLVA. They should not be considered carried over from the finished project or runtime-tested. The driveFB benchmark does not validate their algorithms.

## Ready example DRV

The files are stored with the skill to remain available after its separate installation:

- [drive-types.st](../../codex-skills/pfw2-development/references/lvl2-types/examples/drive-types.st) — drive_CFG and drive_HMI types with initial export values.
- [driveFB.st](../../codex-skills/pfw2-development/references/lvl2-types/examples/driveFB.st) — declaration and full body of FB.
- [driveSml.st](../../codex-skills/pfw2-development/references/lvl2-types/examples/driveSml.st) — a ready simulator with a mirror interface.
- [drive-support.st](../../codex-skills/pfw2-development/references/lvl2-types/examples/drive-support.st) — MachEngFN, ReadyRmtCtrl, PRESTART_CTRL and EQ_ALM_MOTOR.

This is a text representation of individual POU and types, not a universal project import format. Use compatible existing shared types or [core image](../../codex-skills/pfw2-development/references/lvl2-types/examples/core.st) according to [current description](../../cm/machcore_en.md). Do not import duplicates; do not return the removed MACHCORE.PRM from the previous export. The structure of drive_CFG.PRM remains type-specific DWORD.

The handler also requires DIVAR/DQVAR, EQ_BUF, EQCMD_TO_VAR, VAR_TO_EQSTAIO, EQALM_ACK, F_EQBUF_HASH with support functions, and EQ_TO_PLCSTAT. Their contracts and examples are given in [CM LVL1](../../cm/lvl1_en.md), [common elements LVL2](../../cm/lvl2_en.md) and [buffer description](../../general/bufer_EN.md). They are not duplicated by new arbitrary algorithms.

The required context contains SYS.PLCCFG with time base, pulses, commands and aggregates; SYS.EQ_CMD_ZERO; HMI.EQBUF. It is served by a coordinated integration, specifically PLCFN. This example does not create a fictional context substitute or a ready-made new PLC project.

### Call fragment

```st
VAR
    DriveHandler : driveFB;
    DriveData : drive_CFG;
    DriveHmi : drive_HMI;
    RmtSignal : DIVAR;
    LocalRunSignal : DIVAR;
    IsolatorSignal : DIVAR;
    StartSignal : DQVAR;
    RunSignal : DIVAR;
    ReadySignal : DIVAR;
END_VAR

(* Після оброблення входів LVL1; до наступного оброблення виходу LVL1. *)
DriveHandler(
    ID := 1,
    EQCFG := DriveData,
    EQHMI := DriveHmi,
    RMT := RmtSignal,
    LRUN := LocalRunSignal,
    QYS := IsolatorSignal,
    CSTRT := StartSignal,
    RUN := RunSignal,
    RDY := ReadySignal
);
```

This is a call fragment with conditional ID, without binding to physical channels. Multiple objects require separate CFG/HMI and signals; one local FB can be called sequentially because the equipment history belongs to CFG. The order of inputs, LVL2, outputs, simulator and PLCFN must be aligned with the selected task.

The driveFB automaton reads CSTRT.STA.V to the new record CSTRT.V, so the state does not necessarily change in the command acceptance cycle. ACK is delivered to signals by the handler itself before clearing commands. HMI packaging, PRM read/write, and PLC statistics contribution are already included in the existing code; they do not need to be described as missing stubs. T_PRESTART_SP is not included in the buffer mapping.

driveSml just plays RUN.V=CSTRT.V without inertia or delay. Features of calculation order, local branch, AL3 and invalid recovery from 5–7 are described in [document DRV](../../cm/drv_en.md). These are preserved as observations about the source code, not as recommended behavior of the entire framework.

## Training examples of valves

For EX_VLVD/EX_VLVA use [types.st](../../codex-skills/pfw2-development/references/lvl2-types/examples/types.st), [common.st](../../codex-skills/pfw2-development/references/lvl2-types/examples/common.st), [vlvd.st](../../codex-skills/pfw2-development/references/lvl2-types/examples/vlvd.st) or [vlva.st](../../codex-skills/pfw2-development/references/lvl2-types/examples/vlva.st). These functions have a different interface: separate EX_*_DATA, EX_*_INPUT, INIT and DT_MS, direct EX_STATE and time saturation on 2 000 000 000. These mechanisms do not belong to the finished driveFB.

Their adapter takes snapshots of the inputs, verifies the finiteness of the REAL, passes the outputs to the LVL1, and delivers the ACK_TO_IO to further signal processing. Emulators packaged by HMI, buffer and non-volatile storage for them are not yet implemented. Limits, output responses, and missing capabilities are listed in individual type descriptions.

## Checks

Performed static comparison of migrated DRV with export. No new compilation and runtime tests have been performed. [Inspection plan](../../tests/lvl2_examples_en.md) separates the finished driveFB from the training valve handlers.
