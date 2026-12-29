# LVL1 Type Descriptions and Verified Implementation Basis

Use with [lvl1-vars.md](lvl1-vars.md). CM LVL1 types remain Control Modules without own ISA-88 procedural control. Equipment objects, including EM, Unit and Work Center, may consume their own signals directly through the agreed LVL1 interface. Preserve subordinate CM LVL2 responsibility and follow the ownership/service limits in [lvl1-vars.md](lvl1-vars.md). Process object handlers independently in the same task context; configure call order explicitly. Do not confuse role parentage with call nesting.

## Documentation and evidence scope

Each of the seven human type descriptions includes a complete ST implementation example: the reduced data structure and its handler. Shared VAR_STA/VARHMI types and VARSTA_TO_HMI, SCALEIN, SCALEOUT, A_FLTR examples are in cm/lvl1_uk.md. The code uses the verified Machine Expert ST form and task-service context; adapt platform syntax deliberately. Examples preserve the documented source-algorithm limitations rather than silently claiming fixes. Obsolete fields remain removed, and DWIFN omits their unused timing calculation. Unused implementation-local declarations are not introduced. Static documentation checks do not establish compiler acceptance or PLC runtime validation.

Human documentation in the PFw2 repository: `cm/lvl1_uk.md` and the seven `cm/{divar,dqvar,aivar,aqvar,wivar,wqvar,dwivar}_uk.md` documents. They cover roles, data, configuration, interfaces, processing, service exchange and examples, not only role hierarchy. This reference supplies the reusable facts without requiring access to that repository or a private implementation.

Describe PFw types, data, interfaces and behavior as the subject of component documentation. A checked Machine Expert PLCopen implementation supplies the verified technical basis, not the subject of every paragraph. Isolate platform details, unresolved limitations and deviations rather than repeatedly framing all content as an example. Declared fields and function interfaces are not proof of implemented behavior. Masterdata is a separate contract, not assumed reader knowledge. The human test plan is `tests/lvl1_uk.md`; its presence does not mean PLC tests have run.

## Actual types and interfaces

All seven handlers take `ID : UDINT`, `CHBAD : BOOL`, and `IN_OUT VARCFG` plus a common `VARHMI`. Generated calls supply an object-name hash as ID and a separately generated per-PLC publication index. Do not confuse these or claim that every handler uses ID internally. Do not rely on the BOOL function return as a success flag without inspecting its assignments.

Table 1. LVL1 types, handlers and reduced data layouts

| Type / handler | Value and physical input/output | Other fields in current PFw description |
| --- | --- | --- |
| DIVAR / DIFN | `V : BOOL`, input `DI : BOOL` | STA, T_FLTSP : UINT, T_PREV/T_STEP1 : UDINT |
| DQVAR / DQFN | `V : BOOL`, output `DQ : BOOL` | STA, T_PREV/T_STEP1 : UDINT |
| AIVAR / AIFN | `V : REAL`, input `AI : INT` | STA, LORAW/HIRAW : INT, LOENG/HIENG/T_FLTSP : REAL, T_PREV : UDINT |
| AQVAR / AQFN | `V : REAL`, output `AQ : INT` | STA, LORAW/HIRAW : INT, LOENG/HIENG : REAL, T_PREV/T_STEP1 : UDINT, STEP1 : UINT |
| WIVAR / WIFN | `V : WORD`, input `WI : WORD` | STA |
| WQVAR / WQFN | `V : WORD`, output `WQ : WORD` | STA |
| DWIVAR / DWIFN | `V : DINT`, input `DWI : DINT` | STA |

Actual output type names are DQVAR/AQVAR, not historical DOVAR/AOVAR. DWIVAR is signed DINT, not DWORD. Network channel prefixes do not alone create additional LVL1 types.

`STA : VAR_STA` contains V, FRC, DISAL, ENBL, DUMMY, ALBAD, ALBADL, CMDACK, VPREV, SML, SET (all BOOL). Their ownership/direction is not uniform: VPREV and timing memory are private; SET can be an input request or handler result depending on type. Do not store LVL2 memory in these fields.

The current PFw description omits obsolete unused bit-parameter storage from LVL1 and has no VAR_PRM or per-variable PRM. It also omits unused buffer flags and unused per-type timing/filter fields. The table above is the reduced layout, not a verbatim transcription of an older export. Existing implementation projects require explicit migration; do not claim their structures or memory layout have automatically changed.

Retain DISAL: ANALOG_ALARM reads NOT AIVAR.STA.DISAL in bValid, and VARSTA_TO_HMI publishes it in bit 2; no explicit writer was found in the checked code. Do not remove used fields by analogy with obsolete declarations.

## Common quality and debug behavior

In the previous example all seven set ALBAD from CHBAD even in simulation. Apply the [simulation contract](lvl1-vars.md) when adapting them; do not invent automatic analog range diagnostics. The equipment owner handles technological alarms and their consequences. ALBADL is set when ENBL AND ALBAD AND TQ >= 10. Only the ELSIF branch clears it for NOT ENBL or CMDACK, so an active set condition wins over acknowledgement. CMDACK is cleared after handling. The startup time threshold is example-specific.

VARHMI has V : REAL, STA : WORD, VPRC : UINT. VARSTA_TO_HMI publishes only bits 0..4 = V/FRC/DISAL/ENBL/ALBAD; bits 5..15 are FALSE. DUMMY, SML and ALBADL are not exposed by this mapping. Do not claim fields are published solely because they exist internally.

Supported handlers consume service command bits 10 (set), 11 (MIN), 12 (MAX), 13 (force), 14 (unforce); writing the packed status clears these command bits. Unforce follows force and wins when both are present. Command support varies by type. Service/debug transport does not turn LVL1 into an independent operator HMI object. The project chooses where to offer forcing controls, for example on an LVL2 faceplate.

Only AQFN updates VPRC. DIFN/DQFN publish BOOL as 0/1; WIFN/WQFN publish the unsigned word as REAL. DWIFN's REAL debug path cannot exactly represent all DINT values (for a 32-bit REAL, consecutive integer precision is limited to magnitude 2^24). Keep exact integer exchange separate when required.

## Per-type algorithm and limitations

- DIFN: first scan initializes T_PREV/T_STEP1 and sets ENBL. Normal DI transitions reset stable-time memory; accept DI when T_STEP1 >= UINT_TO_UDINT(T_FLTSP * 100). T_FLTSP is in 0.1 s in this example. Multiplication precedes widening, so verify intermediate overflow for large settings. Force uses STA.SET/STA.V or held VPREV, with MIN/MAX 0/1. FRC wins over SML; SML bypasses physical sampling. End clears SML/SET and updates time. No inversion in this algorithm.
- DQFN: first scan initializes timing and sets ENBL. Normal output is DQ := V; force uses SET/STA.V or held VPREV, MIN/MAX 0/1. **No NOT ENBL output gate and no SML isolation branch.** General unused-output safety needs integration/adaptation; ENBL alone does not switch this output off. Time fields remain handler memory.
- AIFN: maps raw INT linearly to engineering REAL, then calls A_FLTR unless forced/simulated. No clamp or range-fault detection. Near-zero engineering span is replaced with 0..100; raw absolute span <1000 is replaced with 0..20000. Force accepts service V or LOENG/HIENG; SML bypasses sampling. STA.V means >5% of engineering span; VPRC is not written. **T_PREV is initialized but not updated at end.** A_FLTR uses previous + dT/(T_FLTSP*0.001+dT)*(input-previous), or direct input for nonpositive T_FLTSP. With dT from a millisecond clock, units and actual time response require validation. Do not claim a verified cycle-independent filter constant.
- AQFN: same scale repairs; limits V to numerical engineering bounds and SCALEOUT maps to INT. Force has priority; otherwise NOT ENBL sets V := LOENG (not necessarily numerical minimum for reverse scales). No filtering/rate limiting. No SML isolation branch. Publishes VPRC clamped to 0..100 and STA.V for >5%. Time updates each call, but negative raw values are stored in unsigned STEP1 as zero, limiting change-time tracking.
- WIFN in the previous implementation only: always V := WI; publishes V<>0 and quality. **No force/service-set command handling or simulation hold**, despite common flags. SET/SML are cleared. No filter, scaling or byte reordering.
- WQFN: normal WQ := V; NOT ENBL sets zero unless forced. Force accepts service V via REAL_TO_DINT then clamps to 0..65535, MIN=0, MAX=FFFF; MAX is applied last if concurrent. Clamp after conversion does not protect conversion of invalid/extreme REAL inputs. No SML output isolation. Zero/FFFF are numeric values, not universal safe commands for arbitrary device profiles.
- DWIFN: normal V := DWI, force service SET converts REAL_TO_DINT, no MIN/MAX; SML bypasses sampling when not forced. Clears SML and sets SET result. STA.V is not assigned; do not assume V<>0. No timing memory or unused delta-time calculation in the reduced description. No scaling/filter/register assembly.

Do not silently fix implementation defects through documentation. Preserve the general contract, state example limitations explicitly, and adapt code only under the consuming project's authorization.
