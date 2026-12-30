# VLVA is a valve with analog control

[English](vlva_en.md) | [Українська](vlva_uk.md)




## Purpose and limits

`VLVA` is an example CM LVL2 of a valve with a positioner that receives an analog position command. The object selects a task by mode, constrains it, passes it to the output variable, and evaluates the available position assertions.

The physical positioning circuit is performed by the positioner. The example does not form a pair of discrete open/close motion commands. A mechanism with such commands and analog position measurement is another option of equipment and should not replace the VLVA.

The basis is the assignment of the old class VLVA; the current document describes an example for PFw2. The names below represent the data roles and not the confirmed composition of the finished software block. Common rules — [CM LVL2](lvl2_en.md), navigation — [examples LVL2](lvl2_examples_en.md).

## Signals and data

Table 1. Roles of signals VLVA

| Designation | Direction / LVL1 | Purpose |
| --- | --- | --- |
| CPOS | Output / AQVAR | Analog task of the positioner; required example output |
| POS | Input / AIVAR | Actual position if analog feedback is provided |
| SOPN | Input / DIVAR | The end position is open if the sensor is installed |
| SCLS | Input / DIVAR | The end position is closed if the sensor is installed |
| Additional permissions | Object inputs or data | Readiness, mode or failure of the positioner only if present in a specific interface |

In the example, tasks and positions are given in the range 0–100 %. The direction of the scale and the conversion to a physical signal are defined separately: 0 % in the technological scale does not mean zero channel current. A missing POS or terminator is not considered to be a target confirmation.

Object data contains [core](machcore_en.md), configuration of confirmations, manual and automatic task, accepted effective task, limits, evaluation parameters and custom timers. The saved job, the actual POS, and the CPOS output have different roles; forcing the source variable should not change the stored task inconspicuously.

## Modes, tasks and output

In automatic mode, the task source is the program, in manual mode, it is HMI. Local mode, if supported by the scheme, means no remote control authority. The contract separately specifies the influence of the remote analog output in this mode.

For example, a numerical task is checked for suitability and acceptable range; an incorrect value is rejected with diagnostics, the final value is limited by technological limits. It is necessary to show both the requested and received values, if they differ. Switching between manual and automatic modes does not automatically follow one task after another: shockless switching is a separate explicitly described possibility.

The behavior in case of blocking or loss of the necessary data is set for a specific valve: hold the last output or transmit the specified emergency task. The value and admissibility of the retention must be selected before entering the example into the work. Program task 0 % is not a universal emergency response of all valves. This part is a configuration boundary of the description, not an out-of-the-box feature without settings.

The acknowledgment and unblock commands do not change the task by themselves. The "open" and "close" commands, when added to HMI, only set the agreed limit values ​​of CPOS; they do not create separate discrete movement outputs.

## Assessment of condition

Operational states are defined by available confirmations in accordance with [general description of machines](../general/FSM_EN.md). Public signs of final positions and a sign of task achievement can coexist: they are different properties.

Table 2. Evaluation states VLVA with analog POS

| Condition | Condition and content |
| --- | --- |
| There is no reliable estimate | POS is not ready yet or is unreliable; achievement of the goal is not confirmed |
| The goal has been achieved | The eligible POS is in the achievement lane around the accepted task |
| Relocation is expected | The deviation exceeds the output band; the positioner has not yet confirmed the achievement of the target |

For example, the bands are set as absolute values in percentage points of the stroke: `D_IN >= 0`, `D_OUT > D_IN`. Entry into "goal achieved" occurs at `ABS(POS - SP) <= D_IN`; output — by `ABS(POS - SP) > D_OUT`. Between the bands, the previous state is maintained. After initialization or quality recovery, if the achievement condition is not met, a wait begins. This is a hysteresis estimate, not an external motion controller.

When changing the effective task, the error and endurance are re-estimated. A change beyond a separate agreed task change band is considered significant for restarting control; without it, noise or a continuous change of task can constantly reset the timer. Continuously changing trajectory tracking control requires a separate contract and does not follow from a single permutation timeout.

Without POS, the analog task achievement status is not confirmed. Endpoints can independently confirm their respective extreme positions. The absence of both limit switches in the intermediate position is normal. Simultaneous activity of incompatible endings provides a diagnosis; the contradiction between POS and the terminator is evaluated by the declared thresholds and delay.

### Graph of the realized automaton

In the minimum code `Q = USE_POS AND POS_Q AND CONFIG_OK`, `e = ABS(POS - CPOS)`. The error is calculated from the actually issued analog task, in particular the emergency CPOS.

Table 3. Conditions for transitions EX_VLVA

| Designation | condition | Application |
| --- | --- | --- |
| G0 | Not Q | From any confirmed state to 0 |
| G1 | Q and e <= D_IN | From 0 or 2 to state 1 |
| G2 | Q and e > D_IN | From 0 to state 2 |
| G3 | Q and e > D_OUT | From 1 to state 2 |

![Graph of states VLVA](media/lvl2/vlva-states_EN.svg)

Figure 1. VLVA position estimation with hysteresis

The initial state is 0. In the absence of an allowed transition, the current state is preserved. At the border D_OUT, the status "goal reached" is still maintained; output occurs only with a larger error. After the quality is restored, the evaluation starts with the state 0. Mode and blocking affect the issued task and are not additional states of this graph.

## alarm, time and statistics

In the old VLVA description, technological alarms were not provided. This is a historical limit that does not invalidate the service diagnosis of PFw2. For this example, the bad quality of the enabled signals, the rejected task and the incorrect configuration must be explained.

Task not reached control, no change POS, and conflicting confirmations are possible extensions. They should not be presented as already implemented capabilities of the old VLVA or the ready-made PFw2 block. If introduced, resolution, data validity, thresholds, exposures, locking and output effects are required. For a single permutation timeout, the start is a significant task change is accepted; units — seconds, limit — `elapsed >= limit`. Loss of quality interrupts a suitable observation.

The number of permutations is counted by accepted significant task changes, not by each REAL change. The change band and initial value rule are set explicitly. The number of confirmed goal achievements is another metric. Resetting and saving statistics requires a separate contract.

## HMI and parameter exchange

HMI shows manual/automatic and accepted task, actual POS or apparent no measurement, error, quality, mode, blocking, terminations and diagnostic reasons. A task cannot be shown as an actual position without a visible explanation of the calculated origin.

Through [buffer](../general/bufer_EN.md) it is possible to transfer the configuration of confirmations, task limits, evaluation bands, and allowed diagnostic setpoints. The units, the order of the borders and the ratio of the bands are checked. The moment of application during movement is defined clearly. Status, timers, and the actual POS are not normal recordable settings.

## Simulation and implementation status

A separate simulator with a mirror interface approximates the simulated POS to the actual analog output of the CPOS at a specified speed or full-stroke time. Limit switches are formed according to the modeled position. Stuttering, loss of quality, and missing confirmations can be reproduced. The simulator does not take the desired pitch of the main state machine as the actual position.

Below is a minimal program example of VLVA with analog POS, without terminators and technological alarms; description does not certify runtime checks. Old ACT, PRM fields, codes and bit addresses are not automatically transferred. The discrete positioner pattern from COPN/CCLS is not an implementation of this example. Scripts — [sample plan LVL2](../tests/lvl2_examples_en.md).


## An example of ST implementation

[The single source file is vlva.st](../codex-skills/pfw2-development/references/lvl2-types/examples/vlva.st). Common types and functions, call order and adapter to LVL1 are required before use: [preparation of examples](../examples/lvl2/README_EN.md). Below is the full text of the handler; this is a training implementation, compilation on the target platform is not yet done.

```st
FUNCTION EX_VLVA : BOOL
VAR_IN_OUT E : EX_VLVA_DATA; END_VAR
VAR_INPUT I : EX_VLVA_INPUT; DT_MS : UDINT; INIT : BOOL; END_VAR
VAR
    Requested : REAL;
    RequestQ : BOOL;
    Error : REAL;
    Next : UINT;
    Changed : BOOL;
    ApplyOutput : BOOL;
    TimerDT : UDINT;
END_VAR
E.CONFIG_OK := (E.SP_MIN >= 0.0) AND (E.SP_MAX <= 100.0) AND
    (E.SP_MIN <= E.SP_MAX) AND (E.D_IN >= 0.0) AND (E.D_OUT > E.D_IN) AND
    (E.CHANGE_BAND > 0.0) AND (E.FAULT_SP >= E.SP_MIN) AND (E.FAULT_SP <= E.SP_MAX);
IF INIT THEN
    E.C.STEP1 := 0;
    E.C.T_STEP1 := 0;
    E.C.STA.MAN := TRUE;
    (* A valid configuration is required before enabling the physical output. *)
    IF E.CONFIG_OK THEN E.CPOS := E.FAULT_SP; E.SP := E.FAULT_SP; END_IF;
    E.COUNT_BASE := E.SP;
    E.SIGNIFICANT_CHANGES := 0;
END_IF;
TimerDT := DT_MS;
IF INIT THEN TimerDT := 0; END_IF;
E.ACK_TO_IO := I.MODE.ACK OR E.C.CMD.ACK;
IF E.C.CMD.TOMAN THEN E.C.STA.MAN := TRUE;
ELSIF E.C.CMD.TOAUTO THEN E.C.STA.MAN := FALSE; END_IF;
E.C.STA.RMT := I.MODE.RMT;
IF E.C.STA.MAN THEN Requested := I.MAN_SP; RequestQ := I.MAN_SP_Q;
ELSE Requested := I.AUTO_SP; RequestQ := I.AUTO_SP_Q; END_IF;
(* RequestQ must include finite-number validation by the platform adapter. *)
E.REJECTED := NOT RequestQ;
E.VALID := E.USE_POS AND I.POS_Q;
E.C.ALM.AL3 := NOT E.CONFIG_OK OR E.REJECTED OR (E.USE_POS AND NOT I.POS_Q);
E.C.ALM.AL1 := FALSE; (* no technological alarm checks in this base example *)
E.C.ALM.AL2 := FALSE;
E.C.STA.BLCK := I.MODE.BLOCK OR E.C.ALM.AL3;
E.C.STA.RDY := E.CONFIG_OK AND NOT E.C.ALM.AL3;
E.C.STA.RMTREADY := I.MODE.RMT AND E.C.STA.RDY AND NOT I.MODE.BLOCK;
ApplyOutput := E.C.STA.RMTREADY;
IF ApplyOutput THEN
    IF Requested < E.SP_MIN THEN Requested := E.SP_MIN; END_IF;
    IF Requested > E.SP_MAX THEN Requested := E.SP_MAX; END_IF;
    E.SP := Requested;
    E.CPOS := Requested;
ELSIF E.CONFIG_OK AND I.MODE.RMT AND NOT E.HOLD_ON_BLOCK THEN
    E.CPOS := E.FAULT_SP;
END_IF;
(* Local mode always holds the remote output in this particular example. *)
IF NOT INIT AND ApplyOutput AND (ABS(E.SP - E.COUNT_BASE) > E.CHANGE_BAND) THEN
    E.SIGNIFICANT_CHANGES := EX_ADD(A := E.SIGNIFICANT_CHANGES, B := 1);
    E.COUNT_BASE := E.SP;
ELSIF INIT THEN E.COUNT_BASE := E.SP; END_IF;
(* Evaluate against actual issued CPOS, including a fault setpoint. *)
Next := E.C.STEP1;
IF NOT E.VALID OR NOT E.CONFIG_OK THEN
    Next := 0;
ELSE
    Error := ABS(I.POS - E.CPOS);
    IF E.C.STEP1 = 1 THEN
        IF Error > E.D_OUT THEN Next := 2; END_IF;
    ELSE
        IF Error <= E.D_IN THEN Next := 1; ELSE Next := 2; END_IF;
    END_IF;
END_IF;
Changed := EX_STATE(C := E.C, NEXT := Next, DT_MS := TimerDT);
(* 0 no valid estimate; 1 target reached; 2 awaiting position. *)
E.C.STA.MVNGTO := Next = 2;
(* No end switches are wired in this minimal implementation. *)
E.C.STA.OPND := FALSE;
E.C.STA.CLSD := FALSE;
E.C.CMD.TOMAN := FALSE;
E.C.CMD.TOAUTO := FALSE;
E.C.CMD.ACK := FALSE;
EX_VLVA := E.CONFIG_OK;
END_FUNCTION
```
