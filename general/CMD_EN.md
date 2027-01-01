# Commands

[English](CMD_EN.md) | [Українська](CMD.md)

SCADA/HMI normally writes `CMD` once. The consumer clears the field on acceptance. Other clients may overwrite a pending command. Check the target `STA` for the result. It cannot identify which client issued a command. PFw2 provides no built-in client arbitration.

## 16#0xxx universal commands
- 16#0010: read configuration
- 16#0011: Write configuration
- 16#0012: write the default value

## Commands for process variables

[EQCMD_TO_VAR](../cm/eqcmd_to_var_en.md) addresses a specific signal through its owner using `16#21xx`. Direct service-buffer commands depend on the [LVL1 handler](../cm/lvl1_en.md).

## 16#2000 - CM LVL2

In the simplified model, `16#2004` acknowledges alarms and resets latched alarm causes. Code `16#2005` is reserved for a separate reset if the project handles acknowledgement and reset independently.

**Note.** In the simplified model, unblocking may also acknowledge alarms. Acknowledgement alone does not clear the block.

When a composite CM LVL2, EM, Unit or Process Cell receives `16#2004` (acknowledge), `16#2007` (unblock) or `16#2005` (separate reset, if implemented), propagate the action to subordinate equipment under the [group command rules](equipment_hierarchy_EN.md#equipment-group-commands). The project specifies recipients, propagation depth and execution conditions for each action.

- 16#2001: open
- 16#2002: close
- 16#2003: toggle
- 16#2004: acknowledge alarms
- 16#2005: reserved for a separate alarm reset
- 16#2006: block
- 16#2007: unblock
- 16#2008: stop autotuning
- 16#2009: start autotuning
- 16#200A: enable protection algorithm
- 16#200B: Control permission
- 16#200C: permission to control when there is pressure in the system
- 16#200D: start calibration of speed sensor
- E..10 - free
- 16#2011: start
- 16#2012: stop
- 16#2013: enable reverse
- 14-20 - free
- 16#2021: more
- 16#2022: less
- 23-30 - free
- 16#2031: enable manual mode
- 16#2032: enable automatic mode
- 16#2033: switch manual/automatic
- 16#2034: enable local mode
- 16#2035: disable local mode
- 16#2036: take out of service
- 16#2037: put into operation
- 38..40 - free
- 16#2041: reset the alarm counter
- 16#2042: reset the trigger/movement counter
- 16#2043: reset the trigger/movement counter
- 16#2044: reset the trigger/movement counter 

### 16#21xx - commands for VARS
- 16#211x - Commands for the first variable
- 16#212x - Commands for the second variable
...
Examples for the first variable
- 16#2111: set to 1/MAX (when forcing)
- 16#2112: set to 0/MIN (when forcing)
- 16#2113: toggle a discrete signal or set a numeric value to 50% (when forcing)
- 16#2115: switch forcing
- 16#2116: enable forcing
- 16#2117: disable forcing

## Allocation commands

`ALLOCATE` grants exclusive access and `RELEASE` relinquishes it. Deliver the request IDs and counter together with the command under the [equipment contract](equipment_hierarchy_EN.md). Numeric codes for these two commands are pending.

- `16#3003` — [`FORCERELEASE`](equipment_hierarchy_EN.md#loss-of-the-allocation-holder-and-forced-release), a service command to release an exclusive-use resource without matching the allocation IDs. It is allowed only when `STA.PRCACT = FALSE`.

## 16#7000 — Broadcast commands

The field selects the scope. `PLC_HMI.CMD` addresses the controller. `PLC_HMI.AREA[i].CMD` addresses only area `i`, including area 0. `PLCFN` copies a nonzero code once to the matching `TASK_HMI.CMD` or `TASK_HMI.AREA[i].CMD` and clears the source. A zero source leaves a pending local command intact.

`TASKFN` takes the local codes into `TASK_CFG.CMDHMI` and `TASK_CFG.AREA[i].CMDHMI` for one pass and clears the local inputs. Each recipient checks both fields. Execute identical actions once and process both independent actions when they differ. If no further command arrives, the next pass sees zero. Area delivery does not trigger hierarchical propagation. Projects define group recipients separately.

An incoming write can overwrite a pending command. Clearing a field indicates transfer only. Check the resulting state through `STA` before considering a retry.

For a group command, use the interface of a composite CM LVL2, EM, Unit or Process Cell. Only [subordinate objects](equipment_hierarchy_EN.md#equipment-group-commands) designated for the action are recipients in that case.

- `16#7001` — clear forcing for all recipients.

In the current `16#7010..16#7017` group, acknowledgment, silencing and unblocking are independent actions. Set the corresponding bits to combine them; active blocking conditions continue to be evaluated.

Select combinations through the code: `16#7012` acknowledges without silencing, while `16#7013` acknowledges and silences. There is no implicit dependency between these actions.

The codes come from the PLC command list. [PLCFN, section 6.1](../runtime/plcfn_en.md) describes the processing confirmed by inspection. Group delivery has not been verified.

**Note.** The AREA design has not yet been tested.

### CMDHMI independent-action group

The agreed group `CMDHMI = BASE + ACTIONS` has three relative-mask bits: bit 0 silences the siren, bit 1 acknowledges alarms and bit 2 unblocks equipment. Eight masks cover every combination of these independent actions; removing forcing is outside this group. Decode task-wide and area commands separately before combining their action masks. The agreed offset is `BASE = 16#7010`, with the eight codes listed below. The group still requires implementation and validation. Earlier `16#0001` and `16#7007` are removed from the current contract and remain only in historical examples, without support or aliases in new handlers. See the [TASKFN, AREAFN and PLCFN contract](../runtime/plcfn_en.md#64-cmdhmi-groups-with-independent-actions) for details.

- `16#7010` — Zero mask: no actions from this group.
- `16#7011` — Silence without acknowledgment or unblocking.
- `16#7012` — Acknowledge alarms without silencing or unblocking.
- `16#7013` — Silence and acknowledge alarms.
- `16#7014` — Unblock without silencing or acknowledgment.
- `16#7015` — Silence and unblock.
- `16#7016` — Acknowledge alarms and unblock.
- `16#7017` — Silence, acknowledge alarms and unblock.

### Multitasking considerations

**Status.** Multitasking is an untested design limited to cyclic and periodic tasks.

Each task acts as a virtual PLC sharing physical resources. Give it its own `TASK_CFG`, `TASK_HMI` and `TASKFN`. `TASK_CFG.ID : UINT` is unique within the physical PLC. Zero identifies the default task and grants no coordination privileges. Other IDs range from 1 to 65535. Context service code may differ across tasks. Explicitly pass the owning task's context to every handler and helper using it, for example via `VAR_IN_OUT`. Avoid hard-coded references to `SYS.PLCCFG`. Each equipment instance, including CM LVL1, runs in exactly one task.

Each task has its own `STA.SCN1`, `PLS` and execution diagnostics. Shared values such as `NOW`, `TQ`, `TQM`, `TQMS` and `STA.SMLALL` may be copied into task contexts. Refresh `TQMS` at least once per invocation. Starting a task must not reset the common time base or retrigger another task's first scan.

Run `PLCFN` only once per scan of the slowest task with a guaranteed recurrence interval that meets HMI refresh and command latency requirements. Call it before that task's `TASKFN`. Generate or write the coordinator for the configured tasks and areas, using direct access to their named HMI structures. Local task interfaces normally remain internal. Task scheduling alone cannot guarantee delivery of short events. Handling stopped tasks or checking snapshot freshness is project-specific.

For each nonzero controller or area command, `PLCFN` writes the code once into every task's matching local HMI field, regardless of previous contents, and clears the external field. A zero external field leaves the local fields unchanged. Each `TASKFN` consumes its own copy. Synchronize reading and clearing in the project to avoid losing a concurrent write. If a slow task misses a superseded command, the operator or peer application can check `STA` and retry when permitted. The contract provides no client arbitration or guaranteed delivery.
