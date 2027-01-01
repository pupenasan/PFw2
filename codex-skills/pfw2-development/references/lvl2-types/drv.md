# DRV example — existing driveFB

## Source and status

Use the existing discrete-start `driveFB` as the DRV example. The human description is `cm/drv_uk.md`. [driveFB.st](examples/driveFB.st), [drive-types.st](examples/drive-types.st), [driveSml.st](examples/driveSml.st), and [drive-support.st](examples/drive-support.st) are extracted from a checked native export. Executable statements are unchanged. Comments omit private-document URLs and link to the maintained type description instead of the retired command document. Declarations are reconstructed from the structured XML interface, including initial values. This is static source verification, not a new compile or controller/runtime test.

Do not replace this source's sparse operational transition list with a universal C/R classifier or add quality-gated state retention, analog speed command, separate timeout accumulators, mode/restart policies or saturation as claims about driveFB. The operational graph contains only initialization and the four operational states; modes, prestart, blocking and alarms are not additional nodes. Other authored valve examples retain their explicitly illustrative status; checking this drive does not validate them.

## Interface and signal normalization

`FUNCTION_BLOCK driveFB` takes `ID : UDINT` and VAR_IN_OUT `EQCFG : drive_CFG`, `EQHMI : drive_HMI`, RMT/LRUN/QYS/RUN/RDY as DIVAR and CSTRT as DQVAR. There is no analog speed command/measurement in this FB. driveAtvFB and driveAtsFB have the same checked core transition assignments, but their extra functionality is outside this example.

Per-object data is EQCFG, not local FB history. drive_CFG contains ID, C:MACHCORE, CULTURE_ID, MTHR, STRSCNT, PRM:DWORD, T_PRESTART, T_PRESTART_SP (default 5000 ms). drive_HMI contains ID, STA, IOSTA1, CMD and CULTUREID. Type-specific PRM is not the obsolete MACHCORE.PRM.

RDY/RUN/QYS/RMT/CSTRT are enabled every call; LRUN enabled is NOT PRM.3. Normalized booleans use ENBL AND STA.V AND NOT ALBAD. Dummy RDY/QYS/RMT grant their respective normalized permit. If RDY, RUN and CSTRT are all dummy, bRUN and bCSTRT are assigned bQYS. Do not generalize these exceptions to all missing feedback.

The automaton reads `bCSTRT` from `CSTRT.STA.V`, not the newly written CSTRT.V. There is no global quality gate retaining the step on bad feedback. Bad included feedback makes its normalized boolean false; AL3 is assembled separately.

## Exact state machine

States: 0 initialization; 1 stopped/STPD; 2 started/STRTD; 3 stopping/STPING; 4 starting/STRTING. Let C=bCSTRT, R=bRUN. The complete working transition list is:

- 0->1: NOT R; 0->2: R.
- 1->2: C AND R; 1->4: C AND NOT R.
- 2->1: NOT C AND NOT R; 2->3: NOT C AND R.
- 3->1: NOT C AND NOT R; 3->2: C AND R.
- 4->1: NOT C AND NOT R; 4->2: C AND R.

No true outgoing guard means retain current state. Do not add 2->4, 1->3, 3->4 or 4->3. In particular C AND NOT R in state 2 is diagnosed by USTP while the step initially stays 2. The human graph has exactly these ten directed edges (two initial, eight working), not a complete graph of all four working states.

MachEngFN executes at most one transition to targets 1..7 in ascending order, resets state duration on transition, returns the previous step, and updates T_PREV. In step 0 it clears rows 1..7 of TRANS. The caller refills its guards every call and publishes operation bits from the new step. Source assignments TRANS[5,0]..[7,0] do not recover those steps because target 0 is not scanned. Preserve this discrepancy as a source limitation, not a working recovery rule.

## Commands, control and timing

Automatic START/STOP come from core commands. Manual HMI codes are 2011/2012 hex. Codes 2031/2032/2033 hex select MAN/AUTO/toggle. PRESTART_CTRL passes automatic start directly; manual start creates PRESTART, requests one-cycle BELLMAN, then emits start after T_PRESTART_SP. Stop/block/not-ready cancel the delay. PRESTART is not a main STEP1 state.

The output holds its last value when neither assignment branch runs. First branch sets CSTRT.V TRUE for `(cmdStart AND RMTREADY AND NOT cmdStop) OR (bLRUN AND NOT bRMT)`. Else branch clears it for `cmdStop OR (NOT RMTREADY AND NOT bLRUN)`. This is no state-bit self-latch. However local-run first-branch priority can assert the output even with cmdStop/BLCK; do not claim unconditional stop priority or silently fix it in the copied example.

ReadyRmtCtrl combines RDY/QYS/RMT, treating dummy or disabled signals as permitting. Mode helper booleans bAuto/bMan are captured before HMI changes MAN, while PRESTART_CTRL sees the updated MAN. AL3-dependent blocking uses the previous aggregate; current AL3 is rebuilt later. The FSM runs before commands/new output; assess latency against actual LVL1 invocation order. Do not turn these observed sequencing details into universal PFw2 requirements.

EQ_ALM_MOTOR latches NSTRT at STRTING and T_STEP1>2000 ms without RUN; NSTP at STPD/STPING and T_STEP1>2000 ms with RUN; USTP at STRTD with C and NOT R; FLWBLCK at starting/started with the matching command. SPD uses >5000 ms but bSPDC=TRUE here; bLSA=FALSE disables that supplied cause. The boundary is >, not >=. There are no separate mismatch timers in this source. AL1 ORs these causes; AL2 is set false. In the earlier source, EQALM_ACK handles unblock HMI 2007 hex or global 7007 hex; active conditions may immediately reassert. The current broadcast contract instead uses independent acknowledgment/unblocking bits 1/2 of 7010..7017 hex; do not implement support for the historical global 7007 code.

MTHR increments on P1S while STRTD and is in seconds despite the name. STRSCNT increments on actual entry into step 2, not on START requests. No saturation/persistence/reset policy should be invented from those increments.

## HMI, parameters, simulator and dependencies

IO numbers are RDY=1, RUN=2, QYS=3, RMT=4, LRUN=5, CSTRT=7. ACK reaches signals through EQCMD_TO_VAR before commands are cleared. HMI bits are explicitly assigned in the source. Read buffer command 0010 hex maps only PRM to PRM[0]; write 0011 hex checks ID, request/response and hash. T_PRESTART_SP is not mapped. Clearing CMD after validated WRITE does not automatically preserve the former hash.

driveSml mirrors the interface, sets signal SML flags, sets RDY/QYS/RMT true, LRUN false and RUN.V=CSTRT.V. It has no delay/inertia/failure model and does not assign its BOOL return. Do not use that result as success.

The included support file provides MachEngFN, ReadyRmtCtrl, PRESTART_CTRL and EQ_ALM_MOTOR exactly. Integration also requires the current common types, EQ_BUF, EQCMD_TO_VAR, VAR_TO_EQSTAIO, EQALM_ACK, F_EQBUF_HASH with their helpers, EQ_TO_PLCSTAT, LVL1 handlers, and initialized SYS.PLCCFG, SYS.EQ_CMD_ZERO and HMI.EQBUF context. No fabricated stand-alone replacement for that context is supplied. Use existing compatible framework definitions; source export can still contain retired common fields that do not belong back in the PFw2 contract. Read [../lvl2-common-elements.md](../lvl2-common-elements.md) and [../buffer-and-persistent.md](../buffer-and-persistent.md).

Detailed scenarios are in `tests/lvl2_examples_uk.md`. Check all transition guards and holds, exact timeout boundaries, local priority, mode-change phase, AL3 latency, prestart and simulator limits. Document source discrepancies without editing the external source project or representing unexecuted runtime tests as passed.
