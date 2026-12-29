[PFw2 testing](README_EN.md) > [CM LVL1](../cm/lvl1_en.md)

# CM LVL1 verification

[English](lvl1_en.md) | [Українська](lvl1_uk.md)

## Purpose and conditions

Complete code examples appear in the type documents' “Implementation example” sections; [common dependencies](../cm/lvl1_en.md#common-elements-of-implementation-examples) are presented once. Before a platform run, create the corresponding types and POUs and connect the time-service context. Static comparison with field tables and source algorithms does not replace compilation and execution checks.

Check value transfer, quality, processing mode and LVL2 interaction. Distinguish common-contract requirements from actual Machine Expert example behavior. Do not count a known example deviation as successful contract compliance.

The run requires matching-version handlers, separate data instances, controlled value/quality sources, time-service context, agreed task call order and a service interface. Output control on a simulator or bench must suit its purpose. Before repeating, restore initial parameters, commands and instance states, retaining the previous result separately.

The following is a plan. It does not certify execution on a PLC or simulator.

## Common contract

Compare data layouts with current type tables in the [LVL1 documentation](../cm/lvl1_en.md). Reduced structure descriptions do not establish migration of an earlier PLC project: determine its structure revision and check dependent interfaces and data layout before implementation testing. Do not restore obsolete unused fields merely to match an old export mechanically.

Table 1. Common contract

| Action | Expected result |
| --- | --- |
| Repeat with `SML = FALSE`, `FRC = FALSE` and opposite `CHBAD` values | From identical initial conditions, only quality changes. Check the response of the consuming equipment separately. |
| Change a real input with `ENBL = FALSE` | Basic processing and service display continue; LVL2 decides its equipment effect |
| Disable output use without forcing | Technological control does not reach the physical output; verify the agreed safe value |
| Alternate two instances of one type | Values, modes and private memory do not leak between instances |
| Send a command through LVL2, then execute the handler | Command value and consumption timing follow the agreed task order |
| Check a real unused signal and a dummy | The cases remain distinct; ENBL alone does not define role belonging |
| Compare internal state and service publication | Only declared fields and units are exposed; private fields are not assumed transmitted |

### Simulation and forcing

Set `WI = 16#00FF`, preload `VARCFG.V` with `16#A500` and assert `STA.SML`. After `WIFN` expect `VARCFG.V = 16#A500` and a cleared `STA.SML`. On the next call without simulation expect `VARCFG.V = 16#00FF`. The earlier code fails this check.

Force `WIVAR` and test `SET` with −1, 4660 and 65536. Expect `16#0000`, `16#1234` and `16#FFFF` respectively. Test `MIN` and `MAX` separately and together with `SET`. With all active, expect `16#FFFF` and `STA.SET = TRUE`. Change `WI` and supply another simulated word without a command. Expect the forced word and `STA.SET = FALSE`. Release forcing and verify simulation and normal sampling.

For each input and output type, test both combinations where `CHBAD` and `STA.ALBAD` differ. Set `STA.SML` and write `STA.ALBAD` before the call. Check that quality is preserved and `STA.SML` clears. Reassert only `STA.SML` and verify quality still holds. Without simulation expect `STA.ALBAD = CHBAD`. Confirm that output handlers still pass the computed value.

## Type-specific algorithms

Table 2. Type-specific algorithms

| Type | Actions and criteria |
| --- | --- |
| [DIVAR](../cm/divar_en.md) | Apply a short pulse and stable level in both directions. Compare delay with setpoint, call period and time base. Check zero and large settings, including multiplication before type widening. Check 0/1 forcing and repeated SML setting by the simulator. |
| [DQVAR](../cm/dqvar_en.md) | Verify 0/1 transfer, forcing and return of control to the owner. Separately record that the checked DQFN neither gates DQ with NOT ENBL nor isolates it with SML; verify the agreed mechanism that meets the common contract. |
| [AIVAR](../cm/aivar_en.md) | Compare scale endpoints/midpoint, out-of-range values, reverse and degenerate scales. Apply a step at several task periods and measure actual filter response; check T_PREV updates and coefficient units. Verify forcing, simulation and absence of automatic range diagnostics. |
| [AQVAR](../cm/aqvar_en.md) | Verify raw output code, rounding, limits, LOENG under NOT ENBL, reverse scale, MIN/MAX forcing and VPRC. For negative raw codes, check STEP1/T_STEP1 limitations; do not use these as an external technological timer. |
| [WIVAR](../cm/wivar_en.md) | Check zero, individual bits, all bits, forcing priority and simulation hold. Record differences in the earlier handler. |
| [WQVAR](../cm/wqvar_en.md) | Check word transfer, zero under NOT ENBL, SET/MIN/MAX forcing, simultaneous commands and valid numeric-input limits. Reconcile 0/FFFF meanings with the device profile. |
| [DWIVAR](../cm/dwivar_en.md) | Test negative/positive values and DINT boundaries. Compare internal DINT with REAL publication near 2²⁴. Check SET, SML and unsupported MIN/MAX; do not treat STA.V as a result of this handler. |

## Example quality, commands and timing boundaries

Check `ALBADL` before and after the startup `TQ` threshold, acknowledgment with active/removed causes and reset with `NOT ENBL`. Example criterion: the active set condition takes priority over the reset branch, and `CMDACK` is consumed in the call.

For supported service commands, verify one-time consumption and clearing command bits after state publication. When forcing and unforcing are requested simultaneously, unforcing comes last in the checked order. Establish which handlers write `VPRC` so old buffer contents are not mistaken for a new result.

For timing handlers, verify first scan, time-base wraparound and a long servicing gap against the [TASKFN time contract](../runtime/plcfn_en.md). Checks of particular accumulators do not replace time-base verification.

## Recording results

Record code version, platform, call order/period, initial conditions, applied values, actual outputs, measured delays and deviations. Distinguish contract, implementation-example and integration checks. Do not hide known limitations behind a blanket “the type works” conclusion. Private protocols remain outside public files.
