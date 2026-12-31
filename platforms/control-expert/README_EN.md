# PFw2 for EcoStruxure Control Expert

[English](README_EN.md) | [Українська](README.md)

> **Example scope.** The parameterized `PLCFN` and global `SYS.PLCCFG` belong to the earlier implementation. Its tests do not validate [separate task and coordinator services](../../runtime/plcfn_en.md) with AREA.

## Purpose and status

This catalog will develop a set of PFw2 library components for Control Expert and an example of their application on an installation with T1/T2 tanks and D1/D2 dispensers.

**Start here** → [Plan and first assignment](plan_en.md) · [Platform decisions](implementation_en.md) · [Artifact status](artifacts_en.md) · [T1/T2](demo_en.md) · [Acceptance](tests/acceptance_en.md)

## The planned structure of the base library

Sequence of implementation and checks — [work plan](plan_en.md). The name of the Control Expert working project is `PFw2`; the editor on VM must be visible to the author.

Representation of data and handlers, time services, execution order and library format — [platform solutions](implementation_en.md).

1. Task and PLC services. `TASKFN` serves `TASK_CFG` and `TASK_HMI`. The `PLCFN` coordinator exchanges data with external `PLC_HMI`. Start with one `AREA[0]`.
2. Common components of LVL1: `VAR_STA`, `VARHMI`, `VARSTA_TO_HMI`, `SCALEIN`, `SCALEOUT`, `A_FLTR`.
3. LVL1 types and handlers: `DIVAR/DIFN`, `DQVAR/DQFN`, `AIVAR/AIFN`, `AQVAR/AQFN`, `WIVAR/WIFN`, `WQVAR/WQFN`, `DWIVAR/DWIFN`.
4. LVL2 Common Core: `EQ_STA`, `EQ_CMD`, `EQ_ALM`, `MACHCORE`, `MachEngFN`.
5. Interaction and Aggregation: `EQCMD_TO_VAR`, `VAR_TO_EQSTAIO`, `EQALM_ACK`, `EQ_TO_PLCSTAT` and required auxiliary bit operations.
6. parameter exchange: `EQ_BUF`, `F_HASH_ADD_DWORD`, `F_EQBUF_HASH`, common parts of request processing and read/write pattern of equipment type parameters.
7. Signal Service Review: Selection and Publication `VARHMI`; the specific mechanism and necessity of `DYNVARREC/DYNVARREQUEST` still need to be agreed.
8. Integration Pattern: Instances, Initialization, Execution Order, I/O Static Binding, Quality Passing, and an example of the named Device interface type.

This is the working composition of a specific platform set, not the final definition of the mandatory core of all PFw2 implementations. Basic descriptions: [TASKFN / PLCFN](../../runtime/plcfn_en.md), [LVL1](../../cm/lvl1_en.md), [LVL2](../../cm/lvl2_en.md), [parameter exchange](../../general/bufer_EN.md), [Device](../../general/device_model_EN.md).

## Simple mechanisms LVL2 for example

At the request of the author, three types based on the old Unity Pro demo project should be included in the set:

- **Discrete "open/close" valve.** Historical landmark — `VLVD1` / `VLVDFN`; examples are intake and drain valves. Provide variants with two limit switches and with no position signal through an agreed dummy mechanism.
- **Control valve.** Historical landmark — `VLVA1` / `VLVAFN`; example — a tank heating valve with the task of opening 0...100 %.
- **Agitator drive with discrete start and analog speed assignment.** Historical reference — `DRVS1` / `DRVFN`; example — mixers T1/T2 with reverse operation signal.

These types are examples in the Control Expert library, not the universal mandatory catalog LVL2. Old names are given for reference purposes; new names and exact composition of interfaces need to be agreed. Each type needs its own CFG/HMI data, a handler, a description of parameters and alarms, and an example of connecting to LVL1 and general services.

Historical sources: [manual deployment](https://github.com/pupenasan/PACFramework/blob/master/platforms/unitypro/deployex2.md), [automated deployment](https://github.com/pupenasan/PACFramework/blob/master/platforms/unitypro/deployex1.md), [installation description](https://github.com/pupenasan/PACFramework/blob/master/platforms/unitypro/simul_descr.md). Use the technological purpose and scenarios of the old example; code and contracts to adapt to PFw2. Old LVL0, dynamic mapping and universal CLSID cannot be transferred.

## The result of development

The previous [test agent](tests/plcfn_agent/README_EN.md) targets the old block. See the [acceptance plan](tests/acceptance_en.md) for the new contract.

Prepare an imported library kit, a minimal test project, and manual and automated deployment instructions. Keep concrete plans, procedures, test code and results in [Control Expert tests](tests/README_EN.md), with shared criteria in [tests](../../tests/README_EN.md); leave navigation here. Confirm readiness with actual checks for the selected Control Expert version and target PLC/emulator.
