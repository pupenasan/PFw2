[CM LVL2](lvl2_en.md) > EQALM_ACK

# EQALM_ACK — equipment alarm acknowledgment

[English](eqalm_ack_en.md) | [Українська](eqalm_ack_uk.md)




## Purpose

In the simplified model, `16#2004` acknowledges alarms and resets latched alarm causes. Code `16#2005` is reserved for a separate reset if the project handles acknowledgement and reset independently.

`EQALM_ACK` clears the specified cause bits and forwards the acknowledgement request to subordinate LVL1 objects. Acknowledgement does not start equipment, change its mode or prove that a fault has cleared.

## Interface and result

The argument `EQCORE : MACHCORE` is passed as IN_OUT. The function clears a specific set of bits `ALM` and sets `CMD.ACK := TRUE`. BOOL-The result in the given body is not assigned; the confirmation should be evaluated by the state of the object and the route of the command.

`SPD`, `NSTRT`, `NSTP`, `USTP`, `LSAH`, `LSAL`, `LSA4`, `CURHH`, `ZSAH`, `ZSAL`, `SNSR`, `LSH`, `PSA`, `BPS`, `FLWBLCK`, `HAL`, `NOPN`, `NCLS`, `NATSRT`, `NATSTP`, `UATS`.

This is an explicit list, not a cleanup operation of the entire structure. The function does not clear `AL1/AL2/AL3`, does not change `STA.BLCK`, does not reset `CURH` and arbitrary individual structures of alarm type. Their behavior is defined by the equipment handler. A reason that continues to operate may be re-established by subsequent processing.

## Procedure for use

Unblocking is a separate action. `16#2007` requests local unblocking; the current broadcast group uses relative-mask bit 2 in `16#7010..16#7017` (`16#7014` for unblocking alone). Code `16#7007` in the example below belongs to the earlier implementation and is unsupported by the new contract. See the [command catalog](../general/CMD_EN.md) for combinations.

**Note.** In the simplified model, unblocking may also acknowledge alarms. Acknowledgement alone does not clear the block. In this example the unblock handler also calls `EQALM_ACK`.

When a composite CM LVL2, EM, Unit or Process Cell receives `16#2004` (acknowledge), `16#2007` (unblock) or `16#2005` (separate reset, if implemented), propagate the action to subordinate equipment under the group command rules. The project specifies recipients, propagation depth and execution conditions for each action. The example below shows one object handling an unblock request. Forwarding `ACK` to LVL1 illustrates only one step in command propagation.

```st
IF EQHMI.CMD = 16#2007 OR SYS.PLCCFG.CMDHMI = 16#7007 THEN
    EQALM_ACK(EQCORE := EQCFG.C);
    EQCFG.C.STA.BLCK := FALSE;
    // Тут же квітуються додаткові фіксовані тривоги цього типу.
END_IF

// Далі ACK передається всім потрібним LVL1 через EQCMD_TO_VAR.
// CMD.ACK очищується лише після останнього адресата.
```

The cleanup of BLCK in the example is done by the external branch, not EQALM_ACK. After the acknowledgment, the handler must reevaluate the current reasons for blocking and whether unblocking is permitted. A short memory reset should not imperceptibly turn into a permission to work under an active fault.

Request to LVL1 transfers [EQCMD_TO_VAR](eqcmd_to_var_en.md), and `CMDACK` is consumed by its handler. In the order "LVL1 → LVL2", the result can be visible in the next cycle. It is not possible to publish ACK as a guarantee of simultaneous clearing of all levels.

## Implementation example

It is used [MACHCORE and EQ_ALM](machcore_en.md). The list of type-specific alarms does not automatically expand when new fields are added to the structure.

```st
FUNCTION EQALM_ACK : BOOL
VAR_IN_OUT
    EQCORE : MACHCORE;
END_VAR

EQCORE.ALM.SPD := FALSE;
EQCORE.ALM.NSTRT := FALSE;
EQCORE.ALM.NSTP := FALSE;
EQCORE.ALM.USTP := FALSE;
EQCORE.ALM.LSAH := FALSE;
EQCORE.ALM.LSAL := FALSE;
EQCORE.ALM.LSA4 := FALSE;
EQCORE.ALM.CURHH := FALSE;
EQCORE.ALM.ZSAH := FALSE;
EQCORE.ALM.ZSAL:= FALSE;
EQCORE.ALM.SNSR:= FALSE;
EQCORE.ALM.LSH := FALSE;
EQCORE.ALM.PSA := FALSE;
EQCORE.ALM.BPS := FALSE;
EQCORE.ALM.FLWBLCK := FALSE;
EQCORE.ALM.HAL := FALSE;
EQCORE.ALM.NOPN := FALSE;
EQCORE.ALM.NCLS := FALSE;
EQCORE.ALM.NATSRT := FALSE;
EQCORE.ALM.NATSTP := FALSE;
EQCORE.ALM.UATS := FALSE;

EQCORE.CMD.ACK := TRUE;
END_FUNCTION
```

## Verification

[Acknowledgment inspection plan](../tests/lvl2_common_en.md#acknowledgment).
