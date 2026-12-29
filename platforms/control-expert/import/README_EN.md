# Import PLCFN into Control Expert

[English](README_EN.md) | [Українська](README.md)

> **Example scope.** The parameterized `PLCFN` and global `SYS.PLCCFG` belong to the earlier implementation. Its tests do not validate [separate task and coordinator services](../../../runtime/plcfn_en.md) with AREA.

- [PLCFN.xst](PLCFN.xst) — five DDT, DFB `PLCFN` version 0.02 with algorithm, `PLC`, `PLCHMI`, instance `PFW_PLCFN`, counter `PFW_CLOCK_MS` and section `PFw2_Main` in MAST.
- [PLCFN_FAST.xst](PLCFN_FAST.xst) — section `PFw2_Clock` for FAST with a time base increment of 5 ms and a clear cyclic overflow UDINT.

**Status from 2026-11-25:** generated for manual import using the code provided to the author in chat. The correctness of XML, the presence of dependencies and references to the PLC_CFG fields has been checked. Compilation and runtime checks of version 0.02 have not yet been performed. The previous successful compilation of the 0.01 shell is not a test of this algorithm. On VM, the agent did not import these files.

## Procedure for use

Before replacing, save a copy of the working project. The main file replaces the types and section `PFw2_Main` of the same name; if you have already added your own code to it, save it and merge it manually. Both files contain the declaration of the same global variable `PFW_CLOCK_MS`, rather than two separate counters.

1. Import `PLCFN.xst` into `MAST → Logic`. To replace the previous shell, accept the replacement of its types and sections.
2. Create or check task FAST with period **5ms**. The section file itself does not set the task period.
3. Import `PLCFN_FAST.xst` into `FAST → Logic`.
4. Check that there is no other code that modifies `PFW_CLOCK_MS` and that `PLCFN` is called once per pass of MAST.
5. Run a full build and check the compiler messages. Handover and functional tests are a separate phase.

## Limits of the first algorithm

**Later agreed contract DSBL:** DSBL should be used instead of PLC_STA.ALDIS - presence of real LVL1 signal, disconnected from equipment logic, so that it does not generate dependent alarms. The aggregation handler collects OR DSBL equipment, PLCFN publishes the summary in the 3 bit, and clears the storage. The source DDT/DFB and these import files still contain ALDIS and require separate adaptation; this entry does not change the code.

**Later agreed upon simplification:** For NEWHR/NEWDAY, one pulse at any second of the first minute of the hour/day is sufficient. A combination of P60S with conditions of zero calendar minutes or hours and minutes, respectively, is accepted; tracking PrevHour/PrevDay/PrevYear is not required for this. The following behavior for changing fields describes the previous import code, which is not changed by this edit.

**Known deviation of this draft:** `PLC.PLS.NEWMIN := FALSE` and `PLC.PLS.NEWSHIFT := FALSE` assignments do not match the later agreed general contract. PLCFN should leave these fields to external handlers and not change them at all. The requirement is recorded here; import files are not changed by this edit.

The timers and counters of this draft are generated from the difference of the TQMS snapshots. If several intervals are skipped, the flag means the presence of at least one intersection; it does not report the number of missed events. TQ/TQM count the number of completed intervals and have 2147483647 saturation. The saturation of TQ does not correspond to the later agreed [to the general rule of cyclic overflow](../../../runtime/plcfn_en.md); the import code still needs adaptation. This editorial change does not update the algorithm in the import file.

The calendar adapter has a resolution of 1 s, NOWns=0. NEWHR/NEWDAY react to the change of calendar fields, including the correction of RTC, and are not generated on the first call. NEWMIN, NEWSHIFT, b10/b11 are not formed. TSK_MAXTIME is read from the system maximum of MAST. The order of receiving commands and sound requests is preserved from the described example: the sound logic sees the command of the previous call, the new CMDHMI is available to consumers after the block.

These are properties of the first adaptation, not a change to the general PFw2 contract. Accuracy of the FAST counter, restarts, overflows and other scenarios require [of checks PLCFN](../../../tests/plcfn_en.md).
