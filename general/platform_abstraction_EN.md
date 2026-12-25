# Abstraction model from the PFw platform

[English](platform_abstraction_EN.md) | [Українська](platform_abstraction_UA.md)




**Status: Working Concept Model as of November 23 2026.** Denotes the composition and purpose of the boundary HAL; is not a complete portability specification or requirement to rebuild code.

## Purpose

Related component descriptions: [CM LVL1 — signal processing and presentation](../cm/lvl1_en.md), in particular [input analog variable](../cm/aivar_en.md) and [output analog variable](../cm/aqvar_en.md). They share common rules and features of a specific implementation example at the I/O boundary.

PFw objects require I/O signals, time and program execution information. Different PLC provide them through different addresses, formats, libraries and system services. A model represents shared abstractions that are used by the framework regardless of the implementation method on a particular PLC.

The platform here is the PLC running the program, along with its runtime environment and the I/O subsystem. Field device profiles are another subject of abstraction.

**HAL is the boundary where PLC capabilities become shared signals and PFw services.** It can be shared between multiple software entities. It also includes services created by software: for example, meanders or the sign of the first cycle.

## The context of the task and independence from its period

`PLCFN + PLC_CFG` provides common services primarily to the main task and its execution context. For other tasks, separate instances of the same data structure with different service code are possible. The current implementation combines this role with general controller responsibilities; isolation of multiple tasks requires adaptation.

Time abstractions make it possible to measure durations in physical units without assuming a fixed task period. This does not eliminate the discreteness of the response and the possibility of skipping single-cycle pulses by another task.

A complete description of services, structures, rules of use and an example of implementation is concentrated in [document PLCFN](../runtime/plcfn_en.md). This review shows their place in the HAL model and does not represent a separate PLCFN specification.

For `PLS.NEWHR` and `PLS.NEWDAY`, the start of a period means a single-cycle event at any second of the first calendar minute of an hour or day, respectively. Precise triggering at zero second is not required. Combining `P60S` with an appropriate calendar condition is a sufficient implementation; its phase does not need to be specifically synchronized with the calendar boundary.

### Overflow of the time base

`TQMS` is the cyclic time base of `UDINT`; consumers should take into account the transition through the maximum. The modular difference contract, conditions for its correctness, limiting examples, and the testing procedure are given in [description PLCFN](../runtime/plcfn_en.md).

Fields `PLS.NEWMIN` and `PLS.NEWSHIFT` are stored for the optional calendar minute and production shift external handlers, respectively. PLCFN does not create, initialize, or reset them. Owners, event binding, change schedule, and life cycle are defined by separate blocks as needed; the presence of fields does not mean ready-made services or the necessity of such extensions.

**`TQ` is also the cycle counter of `UDINT`, in units of seconds.** After `16#FFFF_FFFF`, the next second increment is given by `0`; saturation at the maximum or limitation to `16#7FFF_FFFF` is not assumed by the general rule of PFw2. A full rotation is approximately 136 years. Interval consumers take into account the modular difference of `2^32`, rather than assuming unlimited value growth. This policy does not change the individually agreed startup initialization and does not automatically apply to `TQM`.

### Time base contract and accuracy check

The increment of the time base must correspond to the elapsed time; the required accuracy is defined by the requirements of the project. The numerical error is checked against an independent standard. The formula, measurement conditions and fixation of results are given in [PLCFN test procedures](../runtime/plcfn_en.md).

## PFw platform dependency limit

PFw objects are shown above; internally allocated LVL2 as consumers of interface LVL1, without revealing the internal structure of LVL2 objects. In the middle are program entities and the abstractions they provide; `PLCFN + PLC_CFG` represents the task context with the current overall controller responsibilities. Below is the PLC system and equipment. Arrows represent service provision and I/O directions, not call order.

```mermaid
flowchart BT
    PLC["PLC system and hardware<br/>I/O · clocks · runtime · system diagnostics"]
    subgraph HAL["HAL — common PLC abstractions"]
        direction LR
        PLCFN["PLCFN + PLC_CFG<br/><br/>First execution cycle<br/>Calendar date and time<br/>Millisecond time base<br/>Seconds and operating-minutes counters<br/>Periodic square waves<br/>Single-cycle time pulses<br/>Hour/day start pulses<br/>Current and maximum cycle time"]
        LVL1["LVL1: functions and variable structures<br/><br/>Discrete inputs and outputs<br/>Analog inputs and outputs in engineering units<br/>Input and output words<br/>Integer input values<br/>Signal invalidity indication"]
    end
    subgraph PFW["PFw objects"]
        OBJECTS["Objects consuming task services"]
        LVL2["LVL2"]
    end
    PLC --> PLCFN
    PLC <--> LVL1
    PLCFN --> OBJECTS
    PLCFN --> LVL2
    LVL1 <--> LVL2
```

Figure 1. PFw platform dependency limit


Diagram schema highlights the functionality within the software entities. It does not transfer all functions of `PLCFN` or LVL1 to HAL and does not mean that HAL is already designed as a separate module.

## List of abstractions

Field names associate the model with the implementation in question. Another implementation may change the syntax and placement of data while maintaining the consistent content of the interface.

Table 1. List of abstractions

| Program entity | Shared abstraction | Representation |
| --- | --- | --- |
| `PLCFN` + `PLC_CFG` | The sign of the first execution cycle | `STA.SCN1` |
| `PLCFN` + `PLC_CFG` | Calendar date and time | `NOW`, `NOWns` |
| `PLCFN` + `PLC_CFG` | Millisecond time base for intervals | `TQMS` |
| `PLCFN` + `PLC_CFG` | A counter of seconds from the start of execution | `TQ` |
| `PLCFN` + `PLC_CFG` | Counter of working minutes | `TQM` |
| `PLCFN` + `PLC_CFG` | Periodic meanders | `PLS.M1S`, `PLS.M2S` |
| `PLCFN` + `PLC_CFG` | Single-cycle pulses of specified periods | `PLS.P100MS`, `P200MS`, `P500MS`, `P1S`, `P2S`, `P5S`, `P10S`, `P60S` |
| `PLCFN` + `PLC_CFG` | Pulses of the beginning of the hour and day | `PLS.NEWHR`, `PLS.NEWDAY` |
| `PLCFN` + `PLC_CFG` | Current and maximum cycle time | `TSK_LTIME`, `TSK_MAXTIME` |
| `DIFN` + `DIVAR` | Discrete input | `V: BOOL` |
| `DQFN` + `DQVAR` | Discrete output | `V: BOOL` |
| `AIFN` + `AIVAR` | Analog input in engineering units | `V: REAL` |
| `AQFN` + `AQVAR` | Analog output in engineering units | `V: REAL` |
| `WIFN` + `WIVAR` | Input 16-bit word | `V: WORD` |
| `WQFN` + `WQVAR` | Output 16-bit word | `V: WORD` |
| `DWIFN` + `DWIVAR` | Input 32-bit signed integer | `V: DINT` |
| LVL1 functions + variable structures | Unreliability of the signal | Entry `CHBAD`, common feature `STA.ALBAD` |

Meander is a periodic logical level; a pulse represents an event during one execution cycle. The calendar clock and the interval time base have different purposes.

`TQMS` functionally belongs to `PLCFN` services. A separate program or task for its formation is a way of implementation. The first cycle sign can also be generated programmatically, without the PLC system flag.

## Uses and limitations of the model

The LVL2 object reads the input value and invalid flag through LVL1 without knowing the module number, bit address or diagnostic code of PLC. In the technological logic, LVL1 is used only through LVL2; other PFw objects interact with equipment through LVL2 interfaces. For periodic action, the object uses a shared time pulse without choosing the platform's library timer. Service view LVL1 for debugging is not a direct process control.

```mermaid
flowchart LR
    PLATFORM["Specific PLC capability"] --> IMPLEMENTATION["Platform implementation"]
    IMPLEMENTATION --> SIGNAL["LVL1<br/>signal · quality"]
    subgraph PFW["PFw objects"]
        LVL2["LVL2"]
        CONSUMER["Other objects"]
        LVL2 <--> CONSUMER
    end
    SIGNAL <--> LVL2
    IMPLEMENTATION --> TIME["PLCFN<br/>task-context services"]
    TIME --> LVL2
    TIME --> CONSUMER
```

Figure 2. Uses and limitations of the model


Channel and signal mapping, format conversion, and diagnostic normalization are borderline implementation operations. The list of abstractions shows their results. Filtering, Aggregation, Forcing, and Simulation belong to the respective framework mechanisms and are not included here just because they are in LVL1 or `PLCFN`.

The shared `WORD` hides access to the word, but does not indicate the content of the field device bits. CiA402 and other profiles are not included in this model. The presence of `RETAIN/PERSISTENT` by itself also does not indicate a shared PFw save interface.

A complete portability specification needs to specify time formats, units and resolution, start and reset counters, overflows, missed intervals, and loop diagnostic content. The name of the field does not prove that the implementation conforms to the desired semantics. Actual behavior is determined by actual project artifacts.

Related descriptions: [models and software elements](models_working_EN.md), [PLCFN](../runtime/plcfn_en.md), [rules for agents](../codex-skills/pfw2-development/references/platform-abstraction.md).
