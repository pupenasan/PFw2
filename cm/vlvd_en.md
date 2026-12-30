# VLVD is a valve with discrete control

[English](vlvd_en.md) | [Українська](vlvd_uk.md)




## Purpose and configurations

`VLVD` is an example of CM LVL2 for a valve or gate that switches between two end positions with discrete signals. The object takes the desired direction, forms outputs, monitors position achievement and provides the operator with status and diagnostics.

A single-output mechanism with return when power is removed and a mechanism with separate opening and closing outputs are considered. The number of outputs does not automatically mean pulsed or held control mode: it is set according to the hardware scheme. A supported configuration can have two, one, or no end sensors.

This is a description of a PFw2 example based on the old VLVD, not an announcement of a finished compatible unit. The signal names below indicate roles. Common rules — [CM LVL2](lvl2_en.md), navigation — [examples LVL2](lvl2_examples_en.md).

## Signals and proprietary data

Table 1. Roles of signals VLVD

| Designation | Direction / LVL1 | Purpose |
| --- | --- | --- |
| COPN | Output / DQVAR | Command to open or power a single-output mechanism |
| CCLS | Output / DQVAR | The command to close the two-way mechanism; absent in one-way |
| SOPN | Input / DIVAR | Confirm open position, if set |
| SCLS | Input / DIVAR | Confirm closed position, if set |
| Permissions and modes | Object inputs or data | Availability, local control and other conditions only if provided by the interface |

No need to invent a physical RDY if it doesn't exist. Object data contains [core](machcore_en.md), configuration of outputs and sensors, target position, time settings and own memory of movement and diagnostics. Missing signal is transmitted as agreed DUMMY; real idle signal preserves LVL1 processing and service visibility.

## Commands, modes and output formation

Meaningful commands — open, close, mode change, acknowledgment and authorized unblocking. Target switching can be an optional command; for an unknown position, its rule must be specified, and not derived randomly from the bits. HMI manual mode, automatic mode and local mode have different request owners.

For a basic example, simultaneous open and close commands are rejected with a conflict diagnosis. blocking has a higher priority than the move command. After removing blocking or returning from local control, a new movement requires a new received command.

In a dual-output configuration, the COPN and CCLS are mutually exclusive. A hardware pause is required to change the direction, if the circuit requires it; its duration is specified explicitly. Outputs are held or released after the target is reached according to the agreed control method. The very fact of two outputs does not allow us to assume the removal of both at the end.

For a single-output configuration, removing the COPN causes a physical return. Therefore, the command "stop traffic" is not a universally available action. Blocking behavior is defined by the pattern: power down, hold, or other intended effect. It must be described for the selected configuration; an intermediate program target does not guarantee a physical stop.

## State machine

The automaton evaluates the target, effective outputs and suitable confirmations. Its construction is subordinated [general description of machines](../general/FSM_EN.md).

Table 2. Operating States VLVD

| Condition | Contents and main transitions |
| --- | --- |
| Initialization / unknown position | Appropriate confirmations must be obtained; the absence of both limit switches does not in itself mean an accident |
| closed | A suitable SCLS confirms the position; the accepted opening starts the move |
| Opens | Discovery is in progress; SOPN confirms completion; a new valid target changes the direction according to the output rules |
| It's open | A suitable SOPN confirms the position; the accepted closure starts the movement |
| Closes | Closing is in progress; SCLS confirms completion |
| Intermediate position | There is no confirmed end position and no active movement, if such a situation is possible for the scheme |

Evaluation priority: invalid or conflicting data, then reliable goal achievement, then active direction, then intermediate position. For SOPN and SCLS at the same time, when such a combination is not permitted by design, both end states are not published as asserted; diagnosis is established. The basic example for missing a mandatory confirmation cancels the request, applies the specified output response, and publishes invalidity.

For one sensor, the opposite position is not considered confirmed just because of its absence. In the absence of sensors, the expected time of movement can be estimated, but the result is marked as estimated. The missing sensor timeout is not generated. For a locally controlled mechanism, the position change is evaluated separately from the remote command.

### Graph of the realized automaton

All states are presented in one chart. Short designations on the edges are deciphered in table 3. `Q` means the suitability of the involved endpoints and the absence of their impermissible simultaneous activity; `O` and `Z` are valid opening and closing confirmations. `D` is the actual direction after the blocks and the reverse pause.

Table 3. Full conditions for selecting the state EX_VLVD

| Designation | condition | Next state |
| --- | --- | --- |
| G0 | Not Q | 0: No valid estimate |
| G1 | Q and not O and Z | 1: Closed |
| G2 | Q and O | 2: open |
| G3 | Q and not O and not Z and RMT and D=1 | 3: Opening |
| G4 | Q and not O and not Z and RMT and D=2 | 4: Closing |
| G5 | Q and not O and not Z and (not RMT or D=0) | 5: intermediate position |

![Graph of states VLVD](media/lvl2/vlvd-states_EN.svg)

Figure 1. The single state graph VLVD

The dashed box shows states 1–4 and all transitions between them. The frame only groups these states, does not enter a new number. Arrows from the frame to 0 and 5 apply to each state within it. The back arrow G1–G4 leads to a specific state under the true condition of table 3. Thus, one graph shows all common transitions without duplication of eight identical edges. The initial state is 0. Dialing the same number again is not a new entry and does not reset the time.

The confirmed terminal has priority over the output direction: immediately after receiving the command, the previous terminal may still be active. The motion timer is driven by the control, not just the status number. During the reverse pause D=0; without final confirmation, an intermediate state is shown. In the absence of sensors, Q can be true, but O and Z remain false: it does not produce confirmed end positions.

## alarm, time and statistics

Main reasons: failed to open, failed to close, invalid sensor combination, unexpected position change and LVL1 service faults. Movement control begins at the actual start of the corresponding control; opening and closing settings are independent, in seconds. For basic description, the limit is `elapsed >= limit`. Control permission is defined separately; zero is not a hidden command to disable it.

A timeout does not create a confirmed position. Output response, latching, and recommandability are specified along with the cause. Disappearance of the cause and [ACK](eqalm_ack_en.md) must not hide an active fault or start a new movement. The duration of the cause and the time of the operational state can have different memory.

Accepted permutations, confirmed goal achievements and new alarm events can be counted. They have different conditions of increase; a long stay of a bit in TRUE is not a new event every cycle. Reset and non-volatility are described separately.

## HMI, parameters and simulation

HMI shows target, actual or estimated position with clear indication of origin, direction, active outputs, mode, blocking and causes. It is necessary to distinguish between an intermediate position, movement and loss of credibility. It is useful to show each ending, its quality, usage and forcing.

U [parametric exchange](../general/bufer_EN.md) only declared sensor/output configurations, travel times, and diagnostic presets are available. Changing the configuration while driving requires an explicit moment of application and resynchronization. Recording an arbitrary step of the automaton is not a common setting.

A separate simulator with a mirror interface simulates the movement of the COPN/CCLS and time. For a single-output circuit, it simulates the return when the power is removed. Limbs are formed from the simulated position; jamming, sensor failure, and invalid combination can be reproduced. The simulator does not read the private step of the main state machine as proof of movement.

## Status of implementation and verification

Below is a minimal VLVD program example with latched outputs; impulse option and full service exchange are not implemented by this code. The description does not carry the old ACT, HMI bit parameters and addresses. Connecting a specific handler requires checking its interface and behavior; the performance of the tests is not certified by this text. Scripts — [sample plan LVL2](../tests/lvl2_examples_en.md).


## An example of ST implementation

[The single source file is vlvd.st](../codex-skills/pfw2-development/references/lvl2-types/examples/vlvd.st). Common types and functions, call order and adapter to LVL1 are required before use: [preparation of examples](../examples/lvl2/README_EN.md). Below is the full text of the handler; this is a training implementation, compilation on the target platform is not yet done.

```st
FUNCTION EX_VLVD : BOOL
VAR_IN_OUT E : EX_VLVD_DATA; END_VAR
VAR_INPUT I : EX_VLVD_INPUT; DT_MS : UDINT; INIT : BOOL; END_VAR
VAR
    Open : BOOL;
    Close : BOOL;
    SensorsQ : BOOL;
    Opened : BOOL;
    Closed : BOOL;
    Blocked : BOOL;
    Want : UINT;
    PreviousDirection : UINT;
    Next : UINT;
    Changed : BOOL;
    TimerDT : UDINT;
END_VAR
IF INIT THEN
    E.C.STEP1 := 0;
    E.C.T_STEP1 := 0;
    E.C.STA.MAN := TRUE;
    E.TARGET := 0;
    E.DIRECTION := 0;
    E.LAST_DIRECTION := 0;
    E.REVERSE_ELAPSED := 0;
    E.OPEN_ELAPSED := 0;
    E.CLOSE_ELAPSED := 0;
    E.COPN := FALSE;
    E.CCLS := FALSE;
    E.PREV_REMOTE := I.MODE.RMT;
    E.PREV_MAN := TRUE;
    E.C.ALM.NOPN := FALSE;
    E.C.ALM.NCLS := FALSE;
END_IF;
TimerDT := DT_MS;
IF INIT THEN TimerDT := 0; END_IF;
E.ACK_TO_IO := I.MODE.ACK OR E.C.CMD.ACK;
IF E.C.CMD.TOMAN THEN E.C.STA.MAN := TRUE;
ELSIF E.C.CMD.TOAUTO THEN E.C.STA.MAN := FALSE; END_IF;
E.C.STA.RMT := I.MODE.RMT;
SensorsQ := ((NOT E.USE_SOPN) OR I.SOPN.Q) AND
            ((NOT E.USE_SCLS) OR I.SCLS.Q);
Opened := E.USE_SOPN AND I.SOPN.Q AND I.SOPN.V;
Closed := E.USE_SCLS AND I.SCLS.Q AND I.SCLS.V;
E.C.ALM.SNSR := Opened AND Closed;
E.C.ALM.AL3 := NOT SensorsQ;
E.VALID := SensorsQ AND NOT E.C.ALM.SNSR;
IF E.ACK_TO_IO THEN E.C.ALM.NOPN := FALSE; E.C.ALM.NCLS := FALSE; END_IF;
IF E.C.STA.MAN THEN Open := E.C.CMD.OPEN; Close := E.C.CMD.CLOSE;
ELSE Open := I.AUTO_OPEN; Close := I.AUTO_CLOSE; END_IF;
E.CONFLICT := Open AND Close;
IF (E.PREV_REMOTE <> I.MODE.RMT) OR (E.PREV_MAN <> E.C.STA.MAN) THEN
    E.TARGET := 0;
    Open := FALSE;
    Close := FALSE;
END_IF;
Blocked := I.MODE.BLOCK OR NOT E.VALID OR E.C.ALM.NOPN OR E.C.ALM.NCLS;
IF Blocked OR NOT I.MODE.RMT THEN E.TARGET := 0;
ELSIF NOT E.CONFLICT THEN
    IF Open THEN E.TARGET := 1;
    ELSIF Close THEN E.TARGET := 2; END_IF;
END_IF;
Want := E.TARGET;
IF E.TWO_OUTPUTS AND NOT E.HOLD_AT_END THEN
    IF ((Want = 1) AND Opened) OR ((Want = 2) AND Closed) THEN Want := 0; END_IF;
END_IF;
PreviousDirection := E.DIRECTION;
IF E.TWO_OUTPUTS THEN
    IF (Want <> 0) AND (E.LAST_DIRECTION <> 0) AND (Want <> E.LAST_DIRECTION) THEN
        IF PreviousDirection <> 0 THEN
            E.REVERSE_ELAPSED := 0;
            E.DIRECTION := 0;
        ELSE
            E.REVERSE_ELAPSED := EX_ADD(A := E.REVERSE_ELAPSED, B := TimerDT);
            IF E.REVERSE_ELAPSED >= E.REVERSE_MS THEN E.DIRECTION := Want;
            ELSE E.DIRECTION := 0; END_IF;
        END_IF;
    ELSE E.DIRECTION := Want;
    END_IF;
    E.COPN := E.DIRECTION = 1;
    E.CCLS := E.DIRECTION = 2;
ELSE
    (* Explicit spring-return policy: no independent CLOSE output. *)
    IF Blocked OR NOT I.MODE.RMT OR (E.TARGET = 0) THEN E.COPN := E.BLOCK_OPEN;
    ELSE E.COPN := E.TARGET = 1; END_IF;
    E.CCLS := FALSE;
    IF E.COPN THEN E.DIRECTION := 1; ELSE E.DIRECTION := 2; END_IF;
END_IF;
IF E.DIRECTION <> 0 THEN E.LAST_DIRECTION := E.DIRECTION; END_IF;

IF NOT Blocked AND I.MODE.RMT AND (E.DIRECTION = 1) AND E.USE_SOPN AND NOT Opened THEN
    IF PreviousDirection = 1 THEN E.OPEN_ELAPSED := EX_ADD(A := E.OPEN_ELAPSED, B := TimerDT);
    ELSE E.OPEN_ELAPSED := 0; END_IF;
ELSE E.OPEN_ELAPSED := 0; END_IF;
IF NOT Blocked AND I.MODE.RMT AND (E.DIRECTION = 2) AND E.USE_SCLS AND NOT Closed THEN
    IF PreviousDirection = 2 THEN E.CLOSE_ELAPSED := EX_ADD(A := E.CLOSE_ELAPSED, B := TimerDT);
    ELSE E.CLOSE_ELAPSED := 0; END_IF;
ELSE E.CLOSE_ELAPSED := 0; END_IF;
IF NOT Blocked AND I.MODE.RMT AND (E.DIRECTION = 1) AND E.USE_SOPN AND
   NOT Opened AND (E.OPEN_ELAPSED >= E.OPEN_MS) THEN E.C.ALM.NOPN := TRUE; END_IF;
IF NOT Blocked AND I.MODE.RMT AND (E.DIRECTION = 2) AND E.USE_SCLS AND
   NOT Closed AND (E.CLOSE_ELAPSED >= E.CLOSE_MS) THEN E.C.ALM.NCLS := TRUE; END_IF;
E.C.ALM.AL1 := E.C.ALM.NOPN OR E.C.ALM.NCLS OR E.C.ALM.SNSR;
E.C.ALM.AL2 := E.CONFLICT;
E.C.STA.BLCK := I.MODE.BLOCK OR E.C.ALM.AL1 OR E.C.ALM.AL3;
IF E.C.STA.BLCK THEN
    E.TARGET := 0;
    E.CCLS := FALSE;
    IF E.TWO_OUTPUTS THEN E.COPN := FALSE; E.DIRECTION := 0;
    ELSE
        E.COPN := E.BLOCK_OPEN;
        IF E.COPN THEN E.DIRECTION := 1; ELSE E.DIRECTION := 2; END_IF;
    END_IF;
END_IF;
(* 0 unknown/invalid; 1 closed; 2 opened; 3 opening; 4 closing; 5 intermediate. *)
IF NOT E.VALID THEN Next := 0;
ELSIF Opened THEN Next := 2;
ELSIF Closed THEN Next := 1;
ELSIF I.MODE.RMT AND (E.DIRECTION = 1) THEN Next := 3;
ELSIF I.MODE.RMT AND (E.DIRECTION = 2) THEN Next := 4;
ELSE Next := 5; END_IF;
Changed := EX_STATE(C := E.C, NEXT := Next, DT_MS := TimerDT);
E.C.STA.OPND := E.VALID AND Opened;
E.C.STA.CLSD := E.VALID AND Closed;
E.C.STA.OPNING := Next = 3;
E.C.STA.CLSING := Next = 4;
E.C.STA.RDY := E.VALID;
E.C.STA.RMTREADY := I.MODE.RMT AND NOT E.C.STA.BLCK;
E.PREV_REMOTE := I.MODE.RMT;
E.PREV_MAN := E.C.STA.MAN;
E.C.CMD.OPEN := FALSE;
E.C.CMD.CLOSE := FALSE;
E.C.CMD.TOMAN := FALSE;
E.C.CMD.TOAUTO := FALSE;
E.C.CMD.ACK := FALSE;
EX_VLVD := E.VALID;
END_FUNCTION
```
