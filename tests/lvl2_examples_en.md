# DRV, VLVD and VLVA example verification

[English](lvl2_examples_en.md) | [Українська](lvl2_examples_uk.md)




## Conditions and status

This plan covers [DRV](../cm/drv_en.md), [VLVD](../cm/vlvd_en.md) and [VLVA](../cm/vlva_en.md); it is not an executed-test report. The materials contain the [existing driveFB and educational valve handlers](../examples/lvl2/README_EN.md). Before running, select the implementation, check its interface against its description and record version, platform, task period, configurations and initial values.

Prepare controlled LVL1 signals and time base, with observation of outputs, requests, states, timers, quality, alarms, HMI and buffer. Run in an agreed test environment. Restore initial data for independent repetitions; execute cancellation/recovery sequences without intermediate resets.

## Existing driveFB

Table 1. Existing DRV scenarios

| Actions | Criterion |
| --- | --- |
| Enumerate four bCSTRT/bRUN combinations for each state 0–4 | Exactly ten specified edges; retain state without a true guard; no added 2→4, 1→3, 3→4, 4→3 |
| Start in state 0 with RUN=0 and RUN=1 regardless of CSTRT | Enter 1 or 2 respectively; MachEngFN clears working rows and returns the previous number |
| Remove RUN in state 2 with active bCSTRT | Machine initially stays in 2; EQ_ALM_MOTOR sets USTP; no expected transition to 4 |
| Reproduce no-outgoing-edge combinations in 3 and 4 | State retained; no transitions invented from a C/R target classifier |
| Check manual prestart, STOP during delay and automatic START | Manual delay and one-cycle BELLMAN; cancellation on STOP/not-ready; AUTO without prestart |
| Reach T_STEP1=2000 and 2001 ms in the corresponding state | No timeout at 2000; timeout at 2001 with the required feedback condition |
| Change MAN through HMI while requesting start | Record differing phases of bAuto/bMan and updated STA.MAN; do not conceal the deviation |
| Introduce new AL3; assert LRUN with NOT bRMT and cmdStop/BLCK simultaneously | Record actual AL3 latency/local-branch priority, not a universal STOP rule |
| Compare CSTRT.V with CSTRT.STA.V before/after output LVL1 | Establish actual automaton-evaluation latency, not an invented immediate response |
| Check dummy exceptions and invalid installed feedback | Normalized Booleans/diagnostics match source behavior; no added universal Q gate |
| ACK with active cause; PRM READ/WRITE; P1S and state-2 entry | ACK reaches signals before clearing; active cause reasserts; buffer transfers only PRM; MTHR counts seconds, STRSCNT counts entries into 2 |
| Call driveSml with CSTRT=0/1 | RUN.V=CSTRT.V without added delay; do not use the unassigned BOOL result |

Specifics scenarios must record actual behavior and separately conclude whether it meets the intended contract. They do not make discovered deviations recommendations.

## VLVD

Table 2. VLVD scenarios

| Actions | Criterion |
| --- | --- |
| Open/close in single- and dual-output configurations | Outputs match the agreed circuit; dual outputs are mutually exclusive |
| Reverse during travel; request OPEN/CLOSE simultaneously | Required reversal pause; conflicting commands rejected and visible |
| De-energize a single-output actuator; block movement | Reaction matches physical return/agreed policy; no false promise of stopping |
| Start with both end switches inactive, then activate both | Initial intermediate position is not automatically an alarm; incompatible feedback is diagnosed |
| Test two, one and no sensors; lose required feedback quality | Calculated state not displayed as measured; absent sensor has no timeout; contract-defined quality reaction |
| Jam the model before/at the timeout boundary; remove cause, acknowledge and retry | Timeout does not fabricate an end position; latching, outputs and a fresh command follow the description |

## VLVA

Table 3. VLVA scenarios

| Actions | Criterion |
| --- | --- |
| Change analog setpoint, including limits/invalid values | CPOS is an analog output in the agreed scale, not COPN/CCLS commands |
| Switch manual/auto; activate local control/blocking | Source and accepted setpoint visible; chosen hold/fault reaction implemented; no assumed bumpless transfer |
| Move error to D_IN, between bands, to D_OUT and above D_OUT | Reached at <= D_IN; leave reached only at > D_OUT; retain memory between bands |
| Restore quality between bands; repeat without POS and with end switches | Defined initial assessment; without POS no confirmation of an analog target |
| Apply setpoint noise below significance band, then a significant change | Reposition count/control restart do not trigger on every small REAL change |
| Test optional alarms only if implemented | Explicit enable, timing, quality and effect; absent functions are not claimed implemented |

## Common checks and report

For each type, process two objects sequentially with one handler and check isolated memory, HMI consistency on transitions and ACK delivery to all required signals. Read/write permitted parameters, reject invalid values and apply changes at the agreed time. The simulator must derive feedback, including failures, from actual outputs rather than the main machine's private step.

Related plans: [state machines](equipment_state_machine_en.md), [CM LVL2](lvl2_en.md), [common elements](lvl2_common_en.md). Record version, configuration, timed sequence, expected/actual values and deviations. Documentation does not replace runtime verification.

## Minimal ST-handler limits

First check selected POU/type compilation on the target platform. For driveFB use its actual dependencies/context; EX_VLVD/EX_VLVA need their separate adapter. Do not expect omitted valve features: pulse outputs or calculated arrival in VLVD; end switches or technological timeouts in VLVA. Test those only after extending their code.

For educational valve handlers, separately check the first interval after output change (it must exclude the entire preceding stationary cycle), EX_ADD saturation, EX_VLVA hysteresis at both boundaries, EX_VLVD reversal pause, ACK_TO_IO after command clearing and no repeated entry when selecting the same state again. Verify that graph and actual NEXT selection agree for every permitted condition combination.
