[PFw2 testing](README_EN.md) > [Common LVL2 elements](../cm/lvl2_en.md)

# Common LVL2 program-element verification

[English](lvl2_common_en.md) | [Українська](lvl2_common_uk.md)




## Conditions and recording

This is a plan, not an execution report. Use agreed type/function versions, separate object data, a controlled time base, defined call order and observation of modified fields. Repeat from recorded initial conditions. Compile the relevant POUs/dependencies before platform execution; static text comparison is not compilation.

Record platform, version, initial data, actions, per-call results, expected latency and deviations. Distinguish the PFw contract, the algorithm's specifics and integration. Private results remain outside public files.

## Common core

Document: [MACHCORE, EQ_STA, EQ_CMD, EQ_ALM](../cm/machcore_en.md).

Table 1. Common core

| Action | Criterion |
| --- | --- |
| Process two cores sequentially with one handler, changing only the first | The second inherits no time, state, command or alarm from the first |
| Combine stopped state, MAN and BLCK | Flags retain distinct meanings; external state does not substitute an alarm group for blocking |
| Compare structures and dependent interfaces | Current layout excludes removed MACHCORE.PRM; equipment-specific parameters remain separate |
| Restart or activate an object later | Timing memory and initial state follow the object lifecycle |

## State engine

Document: [MachEngFN](../cm/machengfn_en.md).

Table 2. State engine

| Action | Algorithm criterion |
| --- | --- |
| Enable one transition | Result is previous state, STEP1 is new state, P0 = TRUE, T_STEP1 = 0 |
| Next call without a transition | State retained, P0 = FALSE, duration increases by actual elapsed time |
| Enable several transitions and a self-transition | First different target in ascending 1…7 is selected; only one transition |
| Supply state 0 and a populated matrix | The 1…7 × 1…7 part is cleared; initialization row participates in selection |
| Supply an invalid state, timing limit and time-base wrap | Behavior follows the documented algorithm/platform arithmetic; overflow before limiting is not concealed as successful saturation |

## Signal commands

Document: [EQCMD_TO_VAR](../cm/eqcmd_to_var_en.md).

Table 3. Signal commands

| Action | Criterion |
| --- | --- |
| Set core ACK without a targeted HMI command | CMDACK reaches every called signal before ACK clearing |
| Supply correct/foreign number and prefix | Only the intended signal performs addressed changes |
| Check codes 1/2/3 with and without FRC | Numeric/Boolean changes require FRC; code 3 selects numeric midscale |
| Check 5/6/7, dummy, unsupported code and number 16 | Modes/encoding limits match the description; no hidden addressing of another signal |
| Pass DVAL/WVAL and HMICMD | The function does not modify them; an unassigned BOOL result is not used as ACK |

## Signal representation

Document: [VAR_TO_EQSTAIO](../cm/var_to_eqstaio_en.md).

Separately verify use enablement: begin with inactive dependent alarms and a real ENBL=FALSE signal; then apply value/quality conditions that would cause a technological alarm if enabled. The excluded signal must cause no dependent alarm/blocking, while retaining basic LVL1 processing and setting equipment DSBL. An independent cause from another enabled signal remains effective. Do not substitute DUMMY or blanket alarm-group clearing for signal exclusion. Check the helper's existing unconditional ALBADL contribution together with signal/equipment handlers; do not assume it already complies with the new rule.

Table 4. Signal representation

| Action | Criterion |
| --- | --- |
| Change one real-signal flag at a time | Corresponding value/FRC/ALBADL/dummy bit changes; other positions remain |
| Pass a dummy | Value, FRC and ALBADL cleared at that position; dummy set; no aggregate contribution |
| Process several real signals | OR contributions persist through the pass; clear once before it |
| Process N = 8 and N = 9 with different words | Correct position selected; caller ensures correct word binding |
| Pass an unused signal with old ALBADL | Record actual function contribution and LVL1 clearing latency; do not assume general filtering |

## Acknowledgment

Document: [EQALM_ACK](../cm/eqalm_ack_en.md).

Table 5. Acknowledgment

| Action | Criterion |
| --- | --- |
| Set all specified causes and acknowledge | Exactly the documented list clears; CMD.ACK = TRUE |
| Set BLCK, CURH, AL1/2/3 and an extra type alarm before the call | Do not claim the function universally clears these |
| Deliver ACK through every EQCMD_TO_VAR and call LVL1 | Task order is respected; active faults remain visible |
| Apply targeted and broadcast acknowledgment | Mode/start do not change automatically; the type handles extra alarms |

## Parameter exchange

Document: [EQ_BUF and parameter handling](../general/bufer_EN.md).

Table 6. Parameter exchange

| Action | Criterion |
| --- | --- |
| Read parameters of two objects in turn | ID, slots and checksum match the target; example unused slots carry no stale data |
| Prepare writes with correct/incorrect ID, CMD, REQID, HASH | Contract-defined acceptance; a completed request is not reapplied as new |
| Supply an invalid parameter and an invalid numeric slot | Validate parameter semantics and hash-conversion domain separately; do not convert an invalid number |
| Complete WRITE by clearing CMD | RESP marker means contract-defined completion; changed CMD does not make old HASH a valid READ snapshot |
| Read after WRITE, then repeat across restart/marker wrap | Applied state is observable; marker difference does not guarantee chronological freshness |
| Simulate two clients and a partial write | Checksum is not claimed to provide arbitration or atomic exchange |

## Checksum

Document: [F_EQBUF_HASH](../cm/f_eqbuf_hash_en.md).

Table 7. Checksum

| Action | Criterion |
| --- | --- |
| Calculate identical PLC/client data | Order, 32-bit arithmetic, DWORD halves and REAL conversions match |
| Change ID, REQID, CMD and every slot individually | Verify inclusion of each field; do not assume collision freedom |
| Change only HASH or RESPID | Result is independent of those two fields |
| Apply positive/negative fractions near rounding/range limits | Record the actual platform rule, not arbitrary client rounding |
| Apply two REAL values mapping to the same scaled DINT | Equal results demonstrate quantization limits, not detection of every numeric change |

## Equipment aggregation

Use the existing [EQ_TO_PLCSTAT plan](eq_to_plcstat_en.md); do not duplicate its procedures here. Also check LVL2-handler integration using the [general LVL2 plan](lvl2_en.md).
