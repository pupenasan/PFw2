# PLC statistics and common status flags

[English](plc_statistics_en.md) | [Українська](plc_statistics_uk.md)




## Purpose

The overall PLC state lets an operator or another program object see equipment totals without inspecting every mechanism: for example, whether any alarm exists, how many mechanisms are blocked and whether equipment remains in manual mode.

The framework collects current equipment states into counters and common bits. Operating-time indicators and cycle diagnostics are maintained separately. This document explains these data in `PLC_CFG` and `PLC_HMI` of the described PFw2 variant. Test-program internals and private FB memory are outside this inventory.

The [PLCFN description](plcfn_en.md) gives service-block call order and code. [EQ_TO_PLCSTAT](eq_to_plcstat_en.md) forms each object's contribution.

## Current totals and accumulated statistics

Not every counter accumulates events from startup.

Table 1. Current totals and accumulated statistics

| Data kind | Example | Meaning |
| --- | --- | --- |
| Current count | `CNTBLCK` | Objects blocked in the last complete pass |
| Aggregate flag | `STA_PERM.2` | Whether any object is blocked |
| Occurrence event | `NWALM` | A new activation of an alarm group was detected during the pass |
| Latched request | `BELLALM` | An audible-signalling request remains after a new alarm |
| Operating time | `TQ`, `TQM` | Operating duration, not equipment count |
| Time base | `TQMS` | Milliseconds used to measure intervals |

`CNTALM` is not the total number of alarms during a shift or since startup. Event logs, start counts, downtime and time spent in alarm require separate accounting. Current totals provide input flags but do not replace that accounting.

## Collection over a cycle

1. At pass start, `PLCFN` retains the previous pass result in `*_PERM` and HMI.
2. Working counters and accumulated flags are cleared.
3. Equipment handlers calculate states; `EQ_TO_PLCSTAT` adds each object's contribution once.
4. The next `PLCFN` call publishes the completed result.

Presence means “at least one”: if a count exceeds zero, its aggregate bit is `TRUE`. Rebuilding from zero accounts for alarm clearing and mode changes without subtracting from previous sums.

Working fields are incomplete during traversal. Display prepared `PLC_HMI` or `*_PERM`, not an arbitrary intermediate `CNT*` read. Here `_PERM` means a retained pass result, not automatic nonvolatile persistence.

## Equipment counters

All six working counters are `UINT`. Each active object adds one per pass.

Table 2. Equipment counters

| Counter | One-object contribution condition | Purpose |
| --- | --- | --- |
| `CNTALM` | `EQC.ALM.AL1 = TRUE` | Equipment with an active alarm-level group |
| `CNTWRN` | `EQC.ALM.AL2 = TRUE` | Equipment with an active warning group |
| `CNTBAD` | `EQC.ALM.AL3 = TRUE` | Equipment with an active invalidity group |
| `CNTFRC` | `EQC.STA.FRC = TRUE` | Equipment with a forcing flag |
| `CNTMAN` | `EQC.STA.MAN = TRUE` | Equipment in manual mode |
| `CNTBLCK` | `EQC.STA.BLCK = TRUE` | Blocked equipment |

For example, a mechanism with three individual alarms inside `AL1` adds only 1 to `CNTALM`. One mechanism can increment several counters simultaneously by being blocked, manual and in alarm. Therefore their sum is not the number of unique objects with deviations.

`CNTFRC` counts equipment with the aggregate flag, not individual forced signals. Likewise `CNTBLCK` counts blocked objects, not blocking causes. Count each object's contribution exactly once. The current code has no explicit sum saturation; verify `UINT` capacity and absence of overflow for the actual project inventory.

Each counter has a corresponding snapshot: `CNTALM_PERM`, `CNTWRN_PERM`, `CNTBAD_PERM`, `CNTFRC_PERM`, `CNTMAN_PERM`, `CNTBLCK_PERM`. Before clearing a working field, `PLCFN` copies it to its snapshot and the corresponding `PLC_HMI` field without `_PERM`. The working field becomes zero, while the published total remains available until the next update.

## Internal PLC_STA flags

`PLC_STA` contains structured service flags. Do not equate their names with physical bit positions in packed `STA_PERM`.

Table 3. Internal PLC_STA flags

| Field | Meaning | Update in the current PLCFN |
| --- | --- | --- |
| `DSBL` | At least one real LVL1 variable is excluded from technological equipment logic | Agreed OR of equipment flags, publication in STA_PERM.3 and subsequent clearing. Replaces legacy ALDIS; the checked example still requires adaptation |
| `SMLALL` | General simulation flag | Copied and cleared; the user program must provide its source and retention |
| `SCN1` | First pass of the service-block instance | Produced for one call during initial instance initialization; different restart cases require separate verification |

`SMLALL` is not a count of simulated objects. The current interface has no separate command-acknowledgment bit; clearing an incoming command means transfer, not execution by all equipment.

## Internal PLC_ALM1 flags

Every field is `BOOL`. Some accumulate over a pass; others are latched between passes.

Table 4. Internal PLC_ALM1 flags

| Field | Purpose | Formation and clearing |
| --- | --- | --- |
| `NWALM` | New activation of an alarm-level group | `EQ_TO_PLCSTAT` sets it on `AL1: FALSE → TRUE`; `PLCFN` copies and clears |
| `NWWRN` | New activation of a warning group | Likewise for `AL2` |
| `NWBAD` | New activation of an invalidity group | Likewise for `AL3` |
| `ALMNACK` | Unacknowledged alarms present | Copied and cleared by `PLCFN`; requires a separate contribution from alarm handlers |
| `WRNNACK` | Unacknowledged warnings present | Likewise; not generated by the shown `EQ_TO_PLCSTAT` |
| `BADNACK` | Unacknowledged invalidity alarms present | Likewise; not generated by the shown `EQ_TO_PLCSTAT` |
| `NWBLCK` | Declared new-blocking flag | Neither current `PLCFN` nor the shown `EQ_TO_PLCSTAT` processes it; not an implemented event |
| `EMCYSTP` | General emergency-stop indication | Supplied by project logic, copied and cleared |
| `PLCERR` | General PLC-error flag | Project-defined diagnostic source; `PLCFN` copies and clears |
| `CONHIERR` | Upper-level communication-error flag | Formed by the communication handler, copied and cleared |
| `BELLMAN` | Short horn request before manual start | Supplied by equipment control, copied and cleared |
| `BELLPROCSTRT` | Horn request before procedure start | Supplied by procedural logic, copied and cleared |
| `BELLON` | Audible signalling active | Supplied by an external signalling handler, copied and cleared |
| `BELLALM` | Latched signalling request for a new alarm | Set by `NWALM`, retained until the defined reset command |
| `BELLBAD` | Latched signalling request for new invalidity | Set by `NWBAD`, retained until the defined reset command |

`NWALM/NWWRN/NWBAD` indicate an equipment group's rising edge. An extra alarm bit inside an already active group creates no new group edge for this handler. These flags neither count events nor replace an individual-alarm log.

`BELLALM/BELLBAD` can remain active after the cause disappears until a reset command. The example uses `16#0001` or `16#7007`; equipment also uses the latter for broadcast unblocking. A retained request does not mean the siren is physically sounding. Its output is controlled separately.

## Packed state STA_PERM and PLC_HMI.STA

`STA_PERM` is a `DWORD` copied to `PLC_HMI.STA`. Table numbers are packed-word bit positions.

Table 5. Packed state STA_PERM and PLC_HMI.STA

| Bit | Value | Explanation |
| --- | --- | --- |
| 0, 1 | `FALSE` | Forced to zero in the current example |
| 2 | `CNTBLCK > 0` | At least one object is blocked |
| 3 | `STA.DSBL` | A real unused equipment signal exists; excluding its participation removes dependent alarms, not an individual alarm. The old example reads ALDIS here without a TRUE source |
| 4, 5 | Not assigned | No indication defined by this code |
| 6 | `FALSE` | Forced to zero |
| 7 | `CNTFRC > 0` | At least one object has forcing active |
| 8 | `STA.SMLALL` | General simulation if a source is provided |
| 9 | `CNTMAN > 0` | At least one object is in manual mode |
| 10–14 | `FALSE` | Forced to zero; `SCN1` is not transmitted in bit 12 |
| 15 | `FALSE` | Reserved, explicitly cleared in the example |
| 16–31 | Not assigned | No indication defined by this code |

Do not inherit reserved-bit meanings from the old framework. An unassigned field is not guaranteed zero merely because it was zero after initial startup.

## Packed alarms ALM1_PERM and PLC_HMI.ALM

`ALM1_PERM` is a `WORD` copied to `PLC_HMI.ALM`.

Table 6. Packed alarms ALM1_PERM and PLC_HMI.ALM

| Bit | Source | Purpose |
| --- | --- | --- |
| 0 | `CNTALM > 0` | Equipment with an alarm exists |
| 1 | `NWALM` | New alarm-group activation |
| 2 | `ALMNACK` | Unacknowledged alarms exist |
| 3 | `CNTWRN > 0` | Equipment with a warning exists |
| 4 | `NWWRN` | New warning-group activation |
| 5 | `WRNNACK` | Unacknowledged warnings exist |
| 6 | `CNTBAD > 0` | Equipment with invalidity exists |
| 7 | `NWBAD` | New invalidity-group activation |
| 8 | `BADNACK` | Unacknowledged invalidity alarms exist |
| 9 | `EMCYSTP` | General emergency stop |
| 10 | `BELLMAN` | Manual-start horn request |
| 11 | `BELLPROCSTRT` | Procedure-start horn request |
| 12 | `BELLON` | Audible signalling active according to its handler |
| 13 | `FALSE` | Forced to zero |
| 14 | `PLCERR` | PLC error according to its source |
| 15 | `CONHIERR` | Upper-level communication error |

`ALM2_PERM` is a separate `WORD`: bit 0 retains `BELLALM`, bit 1 `BELLBAD`. The current block does not assign bits 2–15. This word is absent from current `PLC_HMI` and is used by the external signalling handler. Do not confuse `ALM2` in `PLC_CFG` with `ALM2_PERM`: the former is `INT` and is not processed in the current body.

The `ALM2_PERM` snapshot is formed before the current call updates latched requests. Therefore the new `BELLALM/BELLBAD` state appears in that snapshot on the next call. See [PLCFN](plcfn_en.md) for overall operation order.

## Time indicators

Table 7. Time indicators

| Field | Type and units | Purpose and specifics |
| --- | --- | --- |
| `TQ` | `UDINT`, seconds | Operating time since execution started; the common rule wraps from `16#FFFF_FFFF` to `0` without saturation. The example resets on first scan and counts `P1S`; its old `16#7FFF_FFFF` cap deviates from the new rule |
| `TQM` | `UDINT`, minutes | Accumulated operating time; retention across starts requires appropriate memory configuration. The example counts `P60S` and caps at `16#7FFF_FFFF` |
| `TQMS` | `UDINT`, milliseconds | Time base for timestamp differences; wraps modulo `2^32`. Update method/increment are implementation-specific; one period is about 49.71 days |
| `TSK_LTIME` | `UINT`, milliseconds | Current task-cycle-time indicator. Check exact system-source semantics on the platform |
| `TSK_MAXTIME` | `UINT`, milliseconds | Maximum observed cycle-time value. The example resets it at startup and if its previous value exceeds 3000 |

These measure program execution or its service time base, not each mechanism's operating hours. For example, `TQ` increases while equipment is stopped if the PLC program runs. A mechanism needs separate accounting based on its running state.

Millisecond units do not guarantee 1 ms resolution or accuracy. For long intervals not requiring millisecond resolution, use a seconds counter with project-verified accuracy. Overflow, source selection and error measurement are described in [PLCFN and its testing guidance](plcfn_en.md).

`NOW` is calendar date/time, not accumulated operating time. PLCFN separately describes its format and use; do not infer them from the integer field type alone. `NOWns` is an additional time field with a known example limitation, not an independent statistics counter.

## PLS time bits

These belong to time services, not equipment totals. They are included to distinguish time events, state flags and statistical results.

Table 8. PLS time bits

| Field | Purpose |
| --- | --- |
| `P100MS` | Pulse with nominal period 100 ms |
| `P200MS` | Pulse with nominal period 200 ms |
| `P500MS` | Pulse with nominal period 500 ms |
| `P1S` | Pulse with nominal period 1 s |
| `P2S` | Pulse with nominal period 2 s |
| `P5S` | Pulse with nominal period 5 s |
| `P10S` | Pulse with nominal period 10 s |
| `P60S` | One pulse per minute; in the example it is not aligned with the calendar-minute start |
| `M1S` | Square wave with nominal period 1 s: 0.5 s at each level |
| `M2S` | Square wave with nominal period 2 s: 1 s at each level |
| `NEWHR` | Single-cycle pulse at any second of the first calendar minute of the hour; exact second zero is not required |
| `NEWDAY` | Single-cycle pulse at any second of the first calendar minute of the day; exact second zero is not required |
| `NEWMIN` | Field for an optional external calendar-event handler; PLCFN neither produces, initializes nor clears it. An external block defines its lifecycle if needed |
| `NEWSHIFT` | Field for an optional external production-shift handler; PLCFN neither produces, initializes nor clears it. An external block defines schedule and lifecycle |
| `b10`, `b11` | Reserved, not processed |

A pulse lasts one cycle of its task; a square wave holds a level over part of its period. Counting every active square-wave scan does not count seconds. Another task can miss a one-cycle pulse, and one bit cannot convey how many events occurred between calls.

## HMI use and verification

A general HMI component should show active/unacknowledged alarms, manual mode, forcing and blocking. Counters show equipment quantities; common bits show state presence; alarm lists and equipment navigation reveal causes. New events and signalling requests do not replace active state.

Test a known object set with expected totals. After traversal, check working contributions; after `PLCFN`, check snapshots, HMI and clearing. Separately check state clearing, alarm-group recurrence, retained-request latching and absence of duplicate aggregation. Detailed procedures are in [EQ_TO_PLCSTAT testing](../tests/eq_to_plcstat_en.md) and [PLCFN testing](../tests/plcfn_en.md).

The tables describe the implementation example with its unused command-confirmation field removed. Unused/unassigned bits do not automatically inherit old PACFramework meanings. Separate-task or `AREA` extensions require defined accumulator owners and result-combination rules.
