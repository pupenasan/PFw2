# PLC Platform Abstraction Model

Status: working conceptual model dated 2026-11-23. It defines the HAL view, not a completed portability specification or permission to refactor code. Verify runtime behavior against the consuming project's current artifacts.

## Scope

The platform is the PLC running PFw, including its runtime and I/O subsystem. HAL exposes PLC capabilities as common PFw signals and services. Select an abstraction when a PFw consumer can use its defined meaning without knowing its platform implementation. Include software-generated services such as first-cycle indication, square waves and pulses; do not restrict selection to direct system API conversions.

HAL can be distributed across program entities. Do not classify all of PLCFN or LVL1 as HAL. VARS alone is storage, not the signal interface implementation.

## Task context and period independence

The described PLCFN services primarily target the main task. Other tasks can use the same context data structure with a separate instance per task. The servicing code may differ with task responsibilities; a common data representation does not require the same PLCFN FB implementation or PLC-wide functions in every task. This is the conceptual model, not a claim that current code already supports isolated task contexts.

Conceptually, PLCFN + PLC_CFG primarily services a task and its execution context: first invocation, timing, cycle diagnostics, commands and aggregation. The current implementation combines that role with PLC-wide responsibilities because the main equipment runs in one task. This is not evidence of implemented multi-task isolation.

Timing abstractions aim to express durations in physical units without a hardcoded task period or scan count. Consumers can calculate elapsed time as `TQMS_now - TQMS_previous_call`, or compare time since a recorded start against a duration. These patterns exist in several handlers. Do not invent a declared delta-time field: elapsed time is currently computed by consumers.

Period independence does not remove sampling or scheduling limits. A timeout is observed on a subsequent invocation; filter results can vary with sampling frequency even when elapsed time is used. A one-cycle pulse belongs to its task's pass. Another task can miss it, and a BOOL cannot encode multiple elapsed periods. Exact elapsed-time accounting must use a suitable time base; lossless event delivery requires a separate contract.

The current implementation still has pulse-counted counters and a fixed-increment auxiliary task producing TQMS. Do not claim universal independence from execution delays or missed invocations. Verify clock accuracy, elapsed-time units and previous-timestamp updates per consumer before asserting compliance.

Multiple task contexts require separate state, elimination of hardcoded shared SYS.PLCCFG dependencies and explicit ownership of shared time and PLC-wide aggregation. Starting one task must not reset a shared PLC clock. No TASKFN type or task decomposition is mandated by this conceptual clarification.

### Time-base wraparound contract

TQ is also a wrapping UDINT counter, in seconds: `16#FFFF_FFFE -> 16#FFFF_FFFF -> 0 -> 1`. It wraps modulo 2^32 without saturation or a 16#7FFF_FFFF cap; one full period is about 136 years. Preserve the remainder of increments crossing the maximum. Consumers measuring intervals use modular differences in seconds, valid for elapsed times shorter than one full period with no arbitrary reset. Startup initialization is a separate lifecycle event. This accepted rule does not automatically change TQM. The checked Machine Expert example and earlier Control Expert draft still saturate TQ; classify that as an implementation deviation pending adaptation, not as the common contract or proof that wraparound has already been implemented/tested.

TQMS wraps modulo 2^32 as an unsigned 32-bit millisecond counter; preserve the remainder of an increment crossing the maximum. The period is approximately 49.71 days. Elapsed time is `(now - previous) mod 2^32`, valid when elapsed time is less than one full counter period and no arbitrary reset occurred. Do not compare raw timestamps to detect timeout completion across wrap.

Boundary cases: `16#FFFF_FFFD -> 2` must yield 5 ms, and `16#FFFF_FFFD + 5` must yield 2. Check both the producer and duration consumers across wrap. These arithmetic examples have been checked outside the PLC; target-runtime execution remains a separate verification. Legacy procedures also exercise a clock near its maximum while checking the step-time accumulator.

PFw2 and legacy handlers assign differences to UDINT, but do not assume identical overflow behavior across targets. Intermediate evaluation width matters, particularly for subtraction used directly in a comparison without assignment to the intended-width result. Require the platform adapter to preserve the defined modular semantics. Counter reset and duration-accumulator saturation are separate issues.

### Time-base accuracy contract

TQMS is a common millisecond time base for durations. Its increment must correspond to elapsed time independently of the consumer's invocation period. Required accuracy is project-specific.

Milliseconds specify units, not an obligatory update increment, resolution or guaranteed 1 ms accuracy. The producer is implementation-specific: the example adds 5 in a 5 ms helper task, but PFw2 does not require this mechanism. Check that source, update method and measured error satisfy project needs.

For long durations that do not require millisecond resolution, prefer a seconds counter such as TQ when its implementation meets the required long-interval accuracy. Verify it against an independent reference over a representative duration. Seconds alone do not improve accuracy, and dividing an inaccurate TQMS by 1000 does not remove drift. The example's TQ is pulse-counted and also needs verification. Choose the time base by resolution, range and measured error; do not imply that the seconds counter is inherently more accurate.

Require an implementation test recording signed error: `TQMS_increment_ms - reference_elapsed_ms`. Record observation duration, reference source, scheduling/load conditions, measured error and the project tolerance; repeat for relevant task periods and loads. Reference and sampling uncertainty must support the tolerance. Exclude or account for calendar-clock corrections.

Do not use only TQMS or its derived counters as the reference. A PLC calendar clock can expose accumulation errors, but a shared underlying clock does not independently establish absolute PLC clock accuracy. Legacy clock-comparison and pulse-counting procedures exist; do not claim an automated numerical deviation test is implemented or passed without evidence. This testing requirement adds no HAL field.

## Interface inventory

Names map the concept to an implementation representation; platform syntax and storage layout may differ.

Table 1. Common PLC abstractions and their interface representations

| Program entity | Common abstraction | Representation |
| --- | --- | --- |
| PLCFN + PLC_CFG | First execution cycle | STA.SCN1 |
| PLCFN + PLC_CFG | Calendar date and time | NOW, NOWns |
| PLCFN + PLC_CFG | Millisecond time base for intervals | TQMS |
| PLCFN + PLC_CFG | Elapsed-seconds counter | TQ |
| PLCFN + PLC_CFG | Operating-minutes counter | TQM |
| PLCFN + PLC_CFG | Periodic square waves | PLS.M1S, PLS.M2S |
| PLCFN + PLC_CFG | One-cycle periodic pulses | PLS.P100MS, P200MS, P500MS, P1S, P2S, P5S, P10S, P60S |
| PLCFN + PLC_CFG | Hour/day boundary pulses | PLS.NEWHR, PLS.NEWDAY |
| PLCFN + PLC_CFG | Current and maximum execution-cycle time | TSK_LTIME, TSK_MAXTIME |
| DIFN + DIVAR | Discrete input | V: BOOL |
| DQFN + DQVAR | Discrete output | V: BOOL |
| AIFN + AIVAR | Analog input in engineering units | V: REAL |
| AQFN + AQVAR | Analog output in engineering units | V: REAL |
| WIFN + WIVAR | 16-bit input word | V: WORD |
| WQFN + WQVAR | 16-bit output word | V: WORD |
| DWIFN + DWIVAR | Signed 32-bit integer input | V: DINT |
| LVL1 functions + variable structures | Signal invalidity | CHBAD input to STA.ALBAD |

Treat TQMS as part of PLCFN's functional services even when a separate program/task produces it. A square wave is a periodic level; a pulse lasts one execution cycle. Calendar time and interval timing are distinct services.

Accepted NEWHR/NEWDAY timing: one task-cycle event at any second within the first calendar minute of the hour/day respectively. The 25th or 59th second is acceptable; exact HH:00:00 or 00:00:00 alignment is not required. Under normal calendar progression and task execution, produce one event per corresponding period. Combining P60S with minute=0 (NEWHR) or hour=0 and minute=0 (NEWDAY) is sufficient; P60S need not be aligned to calendar second zero, and storing previous hour/date/year solely to meet this contract is unnecessary. Exact-boundary requirements, if any, belong to a separate consumer requirement. Do not generalize the checked example's approximately 30-second phase into a mandatory phase.

PLS.NEWMIN is retained for an optional external calendar-event handler. PLCFN must leave it untouched: no assignment, initialization or clearing, including on first invocation or by resetting the whole PLS structure. An external block, if needed, owns event production/reset and specifies calendar alignment, startup and RTC-correction behavior. Declaration alone is not an implemented service and does not require an external handler in every application. Do not extend this ownership decision automatically to other PLS fields. Earlier Control Expert draft imports explicitly clear NEWMIN and therefore require adaptation; this rule does not claim those artifacts have already been corrected.

The same ownership rule is explicitly accepted for PLS.NEWSHIFT: PLCFN must not assign, initialize or clear it. An optional external production-shift handler owns its schedule, start-event conditions, initialization and clearing. No mandatory shift schedule or handler is introduced. The earlier Control Expert draft also clears NEWSHIFT and requires adaptation; implementation and runtime validation remain separate from this contract update.

## Diagram rules

Show PFw objects at the top, explicitly containing opaque LVL2 objects as the consumers of LVL1. Show program entities containing their abstraction lists in the middle, and PLC hardware/runtime at the bottom. Connect LVL1 only to LVL2 for technological use; other PFw objects use LVL2 interfaces. PLCFN services can serve LVL2 and other task-context consumers. Arrows indicate services or I/O flow, not execution order. Do not expose LVL2 internals or add processing-operation boxes to the abstraction inventory. Diagnostic/debug access to LVL1 is a separate service mechanism.

```mermaid
flowchart BT
    PLC["PLC hardware and runtime<br/>I/O · clocks · execution diagnostics"]
    subgraph HAL["HAL — common PLC abstractions"]
        PLCFN["PLCFN + PLC_CFG<br/>First cycle · calendar time · millisecond time base<br/>Seconds/minutes counters · square waves · periodic pulses<br/>Hour/day pulses · current/maximum cycle time"]
        LVL1["LVL1 functions + variable structures<br/>Discrete and analog I/O · word I/O · integer input<br/>Signal invalidity"]
    end
    subgraph PFW["PFw objects"]
        OBJECTS["Task-service consumers"]
        LVL2["LVL2"]
    end
    PLC --> PLCFN
    PLC <--> LVL1
    PLCFN --> OBJECTS
    PLCFN --> LVL2
    LVL1 <--> LVL2
```

Figure 1. PLC platform services and their PFw consumers

## Exclusions and verification

- Channel mapping, format conversion and diagnostic normalization are implementation operations. List their interface results, not the operations as additional abstractions.
- Filtering, aggregation, forcing and simulation are framework mechanisms; their presence inside PLCFN/LVL1 does not place them in this inventory.
- Field-device profiles, including CiA402, concern another boundary. WORD access does not normalize device-specific bit semantics.
- RETAIN/PERSISTENT declarations alone do not establish a common PFw persistence interface.
- Before asserting portability, verify time formats, units, resolution, counter initialization/reset/overflow, missed intervals and the runtime meaning of cycle diagnostics. Field names alone are not evidence of correct behavior.
- Do not infer a fully isolated HAL, additional channel-object layers, task decomposition or a refactoring mandate from this diagram.

The human-readable companion is `general/platform_abstraction_UA.md` in the documentation repository. This reference is self-contained and requires no private project or external repository. Keep both representations aligned on scope, inventory and conceptual status.
