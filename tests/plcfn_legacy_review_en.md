# Review of first-version PACFramework PLCFN tests

[English](plcfn_legacy_review_en.md) | [Українська](plcfn_legacy_review_uk.md)

> **Historical method.** See the [TASKFN and PLCFN test plan](plcfn_en.md) for current responsibilities.

## Conclusion and review limits

The review dated 2026-11-25 covers old PLCFN descriptions, text exports and available project-archive contents for Unity Pro, MachineStruxure, TIA Portal and PLCnext. This reviews test materials; it does not rerun tests on those platforms.

The inspected text contains **no completed automatic test suitable for direct migration**. Useful procedures and automatic measurement code exist, but a person judges the values. Automatically stopping counters after an interval does not automatically verify their result.

Native Unity Pro archives contain a `TST_PLCFN` section name; the MachineStruxure project contains `TS_PLCFN` and test-code strings. Full bodies and actual integration of those sections were not recovered/checked. Do not conclude that all binary projects lack automatic tests. Acceptance requires text exports of test sections/data, including call order.

Under the author's instruction, no ready test code has been migrated. This document records contents, defects and discussion points. A [separate document](../platforms/control-expert/tests/plcfn_control_expert_en.md) develops the new Control Expert suite; current general criteria are in the [PLCFN plan](plcfn_en.md).

## Inspected sources

Links identify the corresponding old public-repository materials; conclusions came from the local copy. Historical “works” notes are neither new execution results nor proof of PFw2 compliance.

Table 1. Sources and test-code availability.

| Source | Findings | Conclusion limits |
| --- | --- | --- |
| [Common description](https://github.com/pupenasan/PACFramework/blob/master/cm/2_plcfn.md), [English edition](https://github.com/pupenasan/PACFramework/blob/master/cm/2_plcfn_EN.md) | List of 10 tests, manual procedures and counter fragments | No complete automatic verdict or execution report |
| [Unity Pro: PLCFN](https://github.com/pupenasan/PACFramework/blob/master/platforms/unitypro/PLCFN.md) | Platform description of the same checks | No complete suite in the inspected text exports |
| [Unity Pro: archives](https://github.com/pupenasan/PACFramework/tree/master/platforms/unitypro) | `pacexample_tests.sta` and `pacexample_tests.auto.sta`, inside `Station.apx`, contain the section name `TST_PLCFN` | Binary body not assessed; `.auto.sta` suffix does not establish automatic testing |
| [MachineStruxure: PLC](https://github.com/pupenasan/PACFramework/blob/master/platforms/machinestruxure/PLC.md) | `TS_PLCFN`, `TEST` container, counting code; entries dated 11 February 2021 for tests 1–6, 9, 10 | No table results for 7–8; shift testing separately marked not performed |
| [MachineStruxure: project](https://github.com/pupenasan/PACFramework/tree/master/platforms/machinestruxure) | `PacFramwork.project`: string table contains function name, test counters, code lines and `//TS_PLCFN();` | A string table establishes neither execution order, freshness of each line nor call activity; XML export lacks complete TS_PLCFN |
| [TIA Portal: PLC](https://github.com/pupenasan/PACFramework/blob/master/platforms/tiaportal/PLC.md) | `TS_PLCFN`, `TESTDB`, fragments; entries dated 30 January 2021 | Simulator RTC offset of one hour and 100/200 ms counter deviations recorded: not unconditional PASS. No results for 7–8 |
| [TIA Portal: files](https://github.com/pupenasan/PACFramework/tree/master/platforms/tiaportal) | Text PLCFN/PLCFN1 implementations; native projects separately in `tiaprojects` | No separate complete TS_PLCFN text export with test data found; native projects not run |
| [PLCnext](https://github.com/pupenasan/PACFramework/tree/master/platforms/plcnext) | Contents of `simul_base.pcwex` inspected, including ST and variables | No PLCFN/TS_PLCFN/TST_PLSON mentions found in the archive; not a PLCFN test suite |
| Other platform directories | Directory structure and text mentions inspected; Citect concerns SCADA | No additional text suite of automatic PLCFN tests found |

## Completeness of the legacy inventory

“Instrumented” means the program collects measurements while a person starts the procedure and assesses values. This differs from a test that asserts expectations and retains its own verdict.

Table 2. All 10 legacy checks and migration decisions.

| No. | Check | Existing method | PFw2 relevance and decision |
| --- | --- | --- | --- |
| 1 | First scan | Pass/SCN1 counters, manual inspection | Needed. Retain the idea; discuss fresh instance, rerun, terminal assertion/report. CE_PLCFN_01/02 |
| 2 | Calendar time | Manual BCD-field comparison | Needed. Add packing/date-boundary checks and independent reference. CE_PLCFN_03 |
| 3 | TQ/TQM | Run/restart, manual retention/accuracy checks | Needed after restart/retention clarification. Add TQ wraparound. CE_PLCFN_02/04/14 |
| 4 | Periodic pulses | Counters, TQ-controlled window stop, manual table comparison | Needed, but code/criteria need correction. CE_PLCFN_06/14 |
| 5 | Square waves | Visual observation | Automatic period/high-low duration checks needed; discuss manual procedure. CE_PLCFN_06 |
| 6 | Hour/day start | Manual RTC adjustment and event counters | Needed. Old “once in the first minute” expectation applies; discuss RTC preparation/automatic verdict. CE_PLCFN_07 |
| 7 | Aggregate publication/clearing | General manual procedure | Needed with explicit fields and contribution order. CE_PLCFN_08/09/18 |
| 8 | Shift schedule/start | Manual SHIFT/SHIFTPARA check | Do not migrate as internal PLCFN scheduling: external handler produces NEWSHIFT. CE_PLCFN_17 checks noninterference |
| 9 | Task time | Manual diagnostic comparison | Needed after correcting indicator names/units. CE_PLCFN_13 |
| 10 | Single-pass command | Nonzero CMD counter, manually supplied command | Adapt to CMD/CMDHMI and check the consumer. CE_PLCFN_11 |

The old list covers main services but is not a complete PFw2 acceptance suite. It lacks sufficient separate checks of TQ/TQMS wraparound, shared-clock ownership, independent timing error, new alarm groups/sound latches, NEWMIN/NEWSHIFT noninterference, DSBL, test reruns and instance isolation. Some are new PFw2 requirements; their absence is not a defect in the old contract.

## Defects and limitations

1. **The TQ under test controls the pulse-measurement window.** Correlated P1S/TQ errors can hide a frequency defect. If TQ stops, the test never finishes. Use an independent reference and duration bound.

2. **The “121 s” table gives no unambiguous criterion.** It lists 1210 pulses at 100 ms, 605 at 200 ms, but 240 at 500 ms and 120–121 at 1 s. An exact 121 s window nominally gives 242 at 500 ms. However, integer TQ ends the window and initial phase is unspecified, so actual duration can differ. The issue is an undefined window, phase and tolerance, not just one table value. “The value may differ” is not an automatic expectation.

3. **Counting TRUE does not distinguish frequency from width.** A two-pass pulse increments twice; a missed event can compensate an extra count. Separately check one-pass width, intervals, extra and missed events. Explicitly initialize test data and handle timing-counter overflow.

4. **Undercount does not prove one cause.** The old “cycle longer than 2 intervals” explanation is insufficient diagnosis. Signal shape, phase, missed execution, time source and simulator behavior all matter. Record conditions and error.

5. **Visual square-wave inspection cannot support a numeric conclusion.** Slow HMI refresh can miss transitions. Measure both levels and the period; do not inherit a local-HMI-only restriction as a contract limit.

6. **“Clear all bits and counters” is too broad.** PFw2 clears agreed accumulators after publication; latches, time fields and external NEWMIN/NEWSHIFT follow other rules. Name each field and inspect snapshots before/after clearing.

7. **Task execution time and interval between calls are conflated.** RTC differences include periodic-task waiting and are not execution duration. “Minimum and maximum” also mismatches the implementation's current/maximum pair. Agree exact indicators, units and maximum lifecycle.

8. **Command delivery needs a path check.** Counting old nonzero CMD alone proves neither correct-consumer delivery nor execution. Distinguish incoming command, published CMDHMI, consumption and agreed-code effect. Merely preserving a field name is insufficient migration.

9. **Fragments cannot be mechanically combined.** TIA Portal tests 1, 4 and 6 each call PLCFN1 separately. Inserting them sequentially creates several calls per pass, changing pulses, commands and clearing. This is a migration risk, not a proven defect of the actual native project.

10. **Reruns and test-counter overflow are unspecified.** Old procedures suggest manual reset “as needed.” MachineStruxure's string table declares pass counters INT: continuous increments reach the upper limit after 32767 passes. New bounded tests need defined start/end, retained result and sufficient types. Restarting a test handler does not make PLCFN fresh.

## What is retained as a basis and what needs discussion

Retain the ten legacy objectives, SCN1 counting with pass number, PLC-side pulse collection and separate test-data container as discussion inputs. These are useful building blocks, not an accepted ready automatic suite.

All manual procedures and fragments with the listed defects remain for discussion. Do not move internal shift scheduling into PLCFN or accept historical TIA RTC/pulse deviations as normal. Binary test sections retain “export required for assessment” status.

Before migrating a particular automatic test, obtain complete code/data, call order, initial conditions, asserted expectations and result-recording method. Distinguish adaptation to PFw2 from literal copying. Record code preparation, compilation and successful execution separately.
