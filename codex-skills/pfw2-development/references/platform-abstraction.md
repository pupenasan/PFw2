# PLC Platform Abstraction Model

Status: working conceptual model dated 2026-11-23. It defines the HAL view, not a completed portability specification or permission to refactor code. Verify runtime behavior against the consuming project's current artifacts.

## Scope

The platform is the PLC running PFw, including its runtime and I/O subsystem. HAL exposes PLC capabilities as common PFw signals and services. Select an abstraction when a PFw consumer can use its defined meaning without knowing its platform implementation. Include software-generated services such as first-cycle indication, square waves and pulses; do not restrict selection to direct system API conversions.

HAL can be distributed across program entities. Do not classify all of TASKFN or LVL1 as HAL. VARS alone is storage, not the signal interface implementation.

## Task context and period independence

PFw2 models each task as a virtual PLC with its own scan and execution context. Virtual PLCs share the physical controller's resources. For example, each task can read the same system clock independently and store the reading in its own `TQMS`.

**PFw2 multitasking is currently a theoretical design only.** Running equipment in multiple tasks with separate `TASK_CFG` instances has not been tested in practice.

Each task owns its TASK_CFG and TASK_HMI. Keep equipment logic independent of task count. See [runtime-contract.md](runtime-contract.md) for cycle order, area snapshots and command routing.

In multitask mode, explicitly pass the current task's `TASK_CFG` instance as a parameter to every handler and helper that uses it. A handler updating shared task data, such as statistics, must write to that same instance. `VAR_IN_OUT` is one way to do this.

`TASK_CFG.ID : UINT` identifies the task context instance in the PFw2 contract. `TASK_CFG.ID = 0` identifies the main (default) task. All other tasks use IDs in the range `1…65535`. Task IDs are unique within each physical PLC. The inspected implementation does not yet include this field.

The task context covers first invocation, timing, cycle diagnostics, commands and aggregation.

Timing abstractions aim to express durations in physical units without a hardcoded task period or scan count. Consumers can calculate elapsed time as `TQMS_now - TQMS_previous_call`, or compare time since a recorded start against a duration. These patterns exist in several handlers. Do not invent a declared delta-time field: elapsed time is currently computed by consumers.

Period independence does not remove sampling or scheduling limits. A timeout is observed on a subsequent invocation; filter results can vary with sampling frequency even when elapsed time is used. A one-cycle pulse belongs to its task's pass. Another task can miss it, and a BOOL cannot encode multiple elapsed periods. Exact elapsed-time accounting must use a suitable time base; lossless event delivery requires a separate contract.

The current implementation still has pulse-counted counters and a fixed-increment auxiliary task producing TQMS. Do not claim universal independence from execution delays or missed invocations. Verify clock accuracy, elapsed-time units and previous-timestamp updates per consumer before asserting compliance.

Each TASKFN sets STA.SCN1 on its first invocation after initialization. Starting another task must not retrigger SCN1 elsewhere or reset the shared clock.

By default, `TQ` counts seconds since PLC startup and `TQM` accumulates PLC operating minutes. Each `TASK_CFG` instance exposes both PLC-wide counters. The first scan of an individual task does not reset the shared counters. Projects may use task-local counters instead.

### Time-base wraparound contract

TQ is also a wrapping UDINT counter, in seconds: `16#FFFF_FFFE -> 16#FFFF_FFFF -> 0 -> 1`. It wraps modulo 2^32 without saturation or a 16#7FFF_FFFF cap; one full period is about 136 years. Preserve the remainder of increments crossing the maximum. Consumers measuring intervals use modular differences in seconds, valid for elapsed times shorter than one full period with no arbitrary reset. Startup initialization is a separate lifecycle event. This accepted rule does not automatically change TQM. The checked Machine Expert example and earlier Control Expert draft still saturate TQ; classify that as an implementation deviation pending adaptation, not as the common contract or proof that wraparound has already been implemented/tested.

TQMS wraps modulo 2^32 as an unsigned 32-bit millisecond counter; preserve the remainder of an increment crossing the maximum. The period is approximately 49.71 days. Elapsed time is `(now - previous) mod 2^32`, valid when elapsed time is less than one full counter period and no arbitrary reset occurred. Do not compare raw timestamps to detect timeout completion across wrap.

Boundary cases: `16#FFFF_FFFD -> 2` must yield 5 ms, and `16#FFFF_FFFD + 5` must yield 2. Check both the producer and duration consumers across wrap. These arithmetic examples have been checked outside the PLC; target-runtime execution remains a separate verification. Legacy procedures also exercise a clock near its maximum while checking the step-time accumulator.

PFw2 and legacy handlers assign differences to UDINT, but do not assume identical overflow behavior across targets. Intermediate evaluation width matters, particularly for subtraction used directly in a comparison without assignment to the intended-width result. Require the platform adapter to preserve the defined modular semantics. Counter reset and duration-accumulator saturation are separate issues.

### Time-base accuracy contract

TQMS is a common millisecond time base for durations. Its increment must correspond to elapsed time independently of the consumer's invocation period. Required accuracy is project-specific.

Refresh `TQMS` in each `TASK_CFG` instance at least once per scan of its task. The implementation determines the time source and refresh mechanism. Consecutive readings may be identical if the clock resolution is coarser than the task period.

Milliseconds specify units, not an obligatory update increment, resolution or guaranteed 1 ms accuracy. The producer is implementation-specific: the example adds 5 in a 5 ms helper task, but PFw2 does not require this mechanism. Check that source, update method and measured error satisfy project needs.

For long durations that do not require millisecond resolution, prefer a seconds counter such as TQ when its implementation meets the required long-interval accuracy. Verify it against an independent reference over a representative duration. Seconds alone do not improve accuracy, and dividing an inaccurate TQMS by 1000 does not remove drift. The example's TQ is pulse-counted and also needs verification. Choose the time base by resolution, range and measured error; do not imply that the seconds counter is inherently more accurate.

Require an implementation test recording signed error: `TQMS_increment_ms - reference_elapsed_ms`. Record observation duration, reference source, scheduling/load conditions, measured error and the project tolerance; repeat for relevant task periods and loads. Reference and sampling uncertainty must support the tolerance. Exclude or account for calendar-clock corrections.

Do not use only TQMS or its derived counters as the reference. A PLC calendar clock can expose accumulation errors, but a shared underlying clock does not independently establish absolute PLC clock accuracy. Legacy clock-comparison and pulse-counting procedures exist; do not claim an automated numerical deviation test is implemented or passed without evidence. This testing requirement adds no HAL field.

## Interface inventory

Names map the concept to an implementation representation; platform syntax and storage layout may differ.

Table 1. Common PLC abstractions and their interface representations

| Program entity | Common abstraction | Representation |
| --- | --- | --- |
| TASKFN + TASK_CFG | First execution cycle | STA.SCN1 |
| TASKFN + TASK_CFG | Calendar date and time | NOW, NOWns |
| TASKFN + TASK_CFG | Millisecond time base for intervals | TQMS |
| TASKFN + TASK_CFG | Elapsed-seconds counter | TQ |
| TASKFN + TASK_CFG | Operating-minutes counter | TQM |
| TASKFN + TASK_CFG | Periodic square waves | PLS.M1S, PLS.M2S |
| TASKFN + TASK_CFG | One-cycle periodic pulses | PLS.P100MS, P200MS, P500MS, P1S, P2S, P5S, P10S, P60S |
| TASKFN + TASK_CFG | Hour/day boundary pulses | PLS.NEWHR, PLS.NEWDAY |
| TASKFN + TASK_CFG | Current and maximum execution-cycle time | TSK_LTIME, TSK_MAXTIME |
| DIFN + DIVAR | Discrete input | V: BOOL |
| DQFN + DQVAR | Discrete output | V: BOOL |
| AIFN + AIVAR | Analog input in engineering units | V: REAL |
| AQFN + AQVAR | Analog output in engineering units | V: REAL |
| WIFN + WIVAR | 16-bit input word | V: WORD |
| WQFN + WQVAR | 16-bit output word | V: WORD |
| DWIFN + DWIVAR | Signed 32-bit integer input | V: DINT |
| LVL1 functions + variable structures | Signal invalidity | CHBAD input to STA.ALBAD |

Treat TQMS as part of TASKFN's functional services even when a separate program/task produces it. A square wave is a periodic level; a pulse lasts one execution cycle. Calendar time and interval timing are distinct services.

Each task generates `PLS` pulses locally using its own time base. Each pulse lasts one scan of that task. Periodic pulses from `P100MS` through `P60S` need not align across tasks. Synchronize `NEWHR` and `NEWDAY` across tasks using a common calendar. Each task signals the same hour or day boundary in its own scan within the first calendar minute. The exact trigger times may differ.

Accepted NEWHR/NEWDAY timing: one task-cycle event at any second within the first calendar minute of the hour/day respectively. The 25th or 59th second is acceptable; exact HH:00:00 or 00:00:00 alignment is not required. Under normal calendar progression and task execution, produce one event per corresponding period. Combining P60S with minute=0 (NEWHR) or hour=0 and minute=0 (NEWDAY) is sufficient; P60S need not be aligned to calendar second zero, and storing previous hour/date/year solely to meet this contract is unnecessary. Exact-boundary requirements, if any, belong to a separate consumer requirement. Do not generalize the checked example's approximately 30-second phase into a mandatory phase.

PLS.NEWMIN is retained for an optional external calendar-event handler. TASKFN must leave it untouched: no assignment, initialization or clearing, including on first invocation or by resetting the whole PLS structure. An external block, if needed, owns event production/reset and specifies calendar alignment, startup and RTC-correction behavior. Declaration alone is not an implemented service and does not require an external handler in every application. Do not extend this ownership decision automatically to other PLS fields. Earlier Control Expert draft imports explicitly clear NEWMIN and therefore require adaptation; this rule does not claim those artifacts have already been corrected.

The same ownership rule is explicitly accepted for PLS.NEWSHIFT: TASKFN must not assign, initialize or clear it. An optional external production-shift handler owns its schedule, start-event conditions, initialization and clearing. No mandatory shift schedule or handler is introduced. The earlier Control Expert draft also clears NEWSHIFT and requires adaptation; implementation and runtime validation remain separate from this contract update.

## Diagram rules

Show PFw equipment consumers at the top, abstraction functions within program entities in the middle, and PLC hardware/runtime at the bottom. LVL1 may connect directly to CM LVL2, EM, Unit and Work Center/Process Cell for their own signals. Preserve subordinate CM responsibility by using its interface for signals it handles. A direct edge permits agreed access, not unrestricted writing; apply ownership and private-runtime rules in [lvl1-vars.md](lvl1-vars.md), including pending ENBL/forcing/diagnostic/aggregation adaptations. TASKFN services can serve equipment and other task-context consumers. Arrows indicate services or I/O flow, not execution order. Do not expose equipment internals or add processing-operation boxes to the abstraction inventory. Diagnostic/debug access remains a separate service mechanism.

```mermaid
flowchart BT
    PLC["PLC hardware and runtime<br/>I/O · clocks · execution diagnostics"]
    subgraph HAL["HAL — common PLC abstractions"]
        TASKFN["TASKFN + TASK_CFG<br/>First cycle · calendar time · millisecond time base<br/>Seconds/minutes counters · square waves · periodic pulses<br/>Hour/day pulses · current/maximum cycle time"]
        LVL1["LVL1 functions + variable structures<br/>Discrete and analog I/O · word I/O · integer input<br/>Signal invalidity"]
    end
    subgraph PFW["PFw objects"]
        OBJECTS["EM · Unit · Work Center"]
        LVL2["LVL2"]
    end
    PLC --> TASKFN
    PLC <--> LVL1
    TASKFN --> OBJECTS
    TASKFN --> LVL2
    LVL1 <--> LVL2
    LVL1 <-->|"Own signals"| OBJECTS
```

Figure 1. PLC platform services and their PFw consumers

## Exclusions and verification

- Channel mapping, format conversion and diagnostic normalization are implementation operations. List their interface results, not the operations as additional abstractions.
- Filtering, aggregation, forcing and simulation are framework mechanisms; their presence inside TASKFN/LVL1 does not place them in this inventory.
- Field-device profiles, including CiA402, concern another boundary. WORD access does not normalize device-specific bit semantics.
- RETAIN/PERSISTENT declarations alone do not establish a common PFw persistence interface.
- Before asserting portability, verify time formats, units, resolution, counter initialization/reset/overflow, missed intervals and the runtime meaning of cycle diagnostics. Field names alone are not evidence of correct behavior.
- Do not infer a fully isolated HAL, additional channel-object layers, task decomposition or a refactoring mandate from this diagram.

The human-readable companion is `general/platform_abstraction_UA.md` in the documentation repository. This reference is self-contained and requires no private project or external repository. Keep both representations aligned on scope, inventory and conceptual status.
