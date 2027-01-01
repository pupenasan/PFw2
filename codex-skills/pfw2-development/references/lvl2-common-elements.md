# Common LVL2 Program Elements

## Scope

This reference specifies the shared foundation: MACHCORE with EQ_STA/EQ_CMD/EQ_ALM, MachEngFN, EQCMD_TO_VAR, VAR_TO_EQSTAIO, EQALM_ACK, EQ_TO_PLCSTAT, EQ_BUF request handling and F_EQBUF_HASH. Optional helpers for particular equipment families are outside this inventory. These are reusable contracts, not a mandatory catalog of equipment types or exact platform names.

Human entry point: `cm/lvl2_uk.md`, with dedicated component descriptions and ST examples in `cm/machcore_uk.md`, `machengfn_uk.md`, `eqcmd_to_var_uk.md`, `var_to_eqstaio_uk.md`, `eqalm_ack_uk.md`, `eq_to_plcstat_uk.md`, `f_eqbuf_hash_uk.md` and `general/bufer.md`. Detailed plans are in `tests/lvl2_common_uk.md`; the existing EQ_TO_PLCSTAT plan is separate. These paths identify documentation, not private implementation dependencies. The contracts below are self-contained.

The examples derive from a checked implementation, with the approved obsolete fields removed. Treat syntax, exact array bounds, bit layouts and command values as the stated example interface; do not promote source defects or application-specific extensions to universal PFw requirements. Static checking is not compilation or runtime testing.

## MACHCORE and substructures

Current core fields: STA : EQ_STA, ALM : EQ_ALM, CMD : EQ_CMD, STEP1 : UINT, T_STEP1/T_PREV : UDINT and TRANS[0..7,0..7] : BOOL. MACHCORE.PRM/VAR_PRM is removed; keep equipment-type parameters in the type's own data. Runtime memory is per object, even if one FB handles many objects sequentially.

EQ_STA separates operating-state aliases, modes, readiness, blocking, simulation, forcing, disabled signals and type-specific information. Do not turn every declared alias into a requirement for every equipment type. P0 is the state-change pulse of MachEngFN. EQ_CMD contains requests whose source and lifetime are defined per type; declaration alone does not implement a command. EQ_ALM separates AL1 critical technology, AL2 warnings, AL3 service diagnostics from their cause bits. Alarm cause sets are type dependent. ID, persistent settings and private LVL1 memory are not automatically core fields.

## MachEngFN

- IN_OUT CORE : MACHCORE; return UINT is the **previous** STEP1, current STEP1 remains in CORE.
- Hardcoded maximum target is 7. Clear P0, save old STEP1, accumulate TQMS_now - T_PREV into T_STEP1, normalize STEP1>7 to 0.
- At STEP1=0 clear TRANS[1..7,1..7]; retain initial row 0. Scan targets 1..7 ascending, skip self, take at most one first TRUE transition. No target-0 transition through this loop.
- On transition set P0, zero T_STEP1 and set new STEP1. Cap T_STEP1 at 7FFFFFFF after addition and update T_PREV each call. The cap does not protect arbitrary intermediate overflow.
- Invalid old STEP1 is still returned as the saved previous value. Caller owns complete transition-condition updates and first-object-invocation initialization.
- This previous-call timestamp algorithm differs from the illustrative start-timestamp engine in [lvl2-core.md](lvl2-core.md). Do not mix their memory semantics or return values.

## EQCMD_TO_VAR

Inputs N : UINT, VMIN/VMAX : REAL. IN_OUT HMICMD : UINT, STA : VAR_STA, RVAL : REAL, DVAL : DINT, WVAL : WORD, C : MACHCORE. BOOL return is not assigned in the checked body. HMICMD/C are read; DVAL/WVAL are neither read nor written.

ACK is dispatched first: C.CMD.ACK sets STA.CMDACK before address and DUMMY checks. Then accept high byte 2100 and index nibble equal to N*10 hex. Regular one-based signal numbering fits 1..15; UINT N does not allow index 16 in this encoding. DUMMY returns before force actions.

Low-nibble actions: 1 (if FRC) sets STA.V TRUE, RVAL VMAX, SET TRUE; 2 sets FALSE/VMIN/SET; 3 toggles STA.V but uses numerical midpoint for RVAL; 5 toggles FRC, 6 sets it, 7 clears it. Other codes do nothing. The function does not clear HMICMD. Caller clears commands only after all recipients. Passing DVAL/WVAL does not implement DINT/WORD forcing. LVL1 handler support must be checked separately. Analog MIN/MAX use engineering units.

## VAR_TO_EQSTAIO

Input N : USINT; IN_OUT VARSTA : VAR_STA, EQHMISTA : DWORD, EQCORE : MACHCORE. BOOL result is not assigned. VARSTA is read only. For N>=1 let b=(N-1) MOD 8. Caller selects the word; the helper does not switch IOSTA words for N>8.

For real signals, bits b/b+8/b+16/b+24 are V/FRC/ALBADL/FALSE. Aggregate DSBL OR NOT ENBL, FRC OR signal FRC, AL3 OR ALBADL. For DUMMY, publish FALSE/FALSE/FALSE/TRUE and omit aggregate contributions. ENBL does **not** gate ALBADL directly in this helper. Account for LVL1 clearing and task order rather than assuming unused-signal filtering is guaranteed here.

Clear equipment aggregates once before its signal sweep; consume the completed aggregates afterwards. Other word bits remain untouched. Keep signal numbers consistent with commands, while acknowledging the differing command-index capacity. Dependency SetBitDWord changes exactly one in-range DWORD bit via OR/AND mask and returns the modified word.

## EQALM_ACK

In the simplified model, `16#2004` acknowledges alarms and resets latched alarm causes. Code `16#2005` is reserved for a separate reset if the project handles acknowledgement and reset independently. In this model, the unblock handler may also acknowledge alarms.

IN_OUT EQCORE : MACHCORE; BOOL result is not assigned. Clears exactly SPD, NSTRT, NSTP, USTP, LSAH, LSAL, LSA4, CURHH, ZSAH, ZSAL, SNSR, LSH, PSA, BPS, FLWBLCK, HAL, NOPN, NCLS, NATSRT, NATSTP, UATS, then sets CMD.ACK TRUE.

Does not clear group AL1/2/3, STA.BLCK, CURH or arbitrary type-specific alarm structures. Caller handles unblocking, additional latches and current-cause reevaluation. ACK is not START or a mode change. Deliver it with all intended EQCMD_TO_VAR calls before clearing; LVL1 may process it on its next invocation. Active faults can remain/reappear. Unblocking is a separate command. Acknowledgement alone does not clear the block. `16#2007` requests local unblocking. Current broadcast unblocking uses relative-mask bit 2 of `16#7010..16#7017`, with `16#7014` requesting that action alone; acknowledgment requires its own bit 1. Code `16#7007` belongs only to the earlier implementation and is unsupported by the current contract.

## EQ_TO_PLCSTAT

Use [alarms-and-blocking.md](alarms-and-blocking.md) and the human component description. Inputs are previous AL1/2/3 BOOL states and IN_OUT EQC : MACHCORE (read only). The implementation updates global SYS.PLCCFG, increments CNTALM/CNTWRN/CNTBAD for active groups and CNTFRC/CNTMAN/CNTBLCK for flags, and sets NWALM/NWWRN/NWBAD on group rising edges.

Call once per object per aggregation pass, after computing current groups. TASKFN snapshots/clears the common accumulators; this helper does not. Group counters count equipment, not bits. A new cause inside an already active group is not a new group rising edge. Separate task/AREA contexts require adaptation of the global target. Do not duplicate the existing component documentation or its test plan.

Accepted extension pending implementation: also OR EQC.STA.DSBL into the context's TASK_CFG.AREA[AREAID].ACC.DSBL. TASKFN publishes that aggregate at packed state bit 1 and clears it for the next sweep. DSBL indicates real LVL1 variables excluded from equipment logic, not individually disabled alarms; it replaces the legacy PLC ALDIS field. The checked helper body above does not yet perform this contribution. See alarms-and-blocking.md for participation semantics and the distinction from VAR_STA.DISAL.

## EQ_BUF and parameter handling

Example schema: ID/REQID : UDINT, CMD : UINT, PRM[0..1] : DWORD, R_PRM[0..31] : REAL, HASH/RESPID : UDINT. Buffer is transient shared transport, not client-owned configuration state. Type-specific slot meanings, units, valid ranges and application conditions are separate from identity and integrity.

READ: publish expected ID, advance version marker, set CMD=0, fill defined slots, hash, then RESPID=REQID last. Client accepts a local snapshot after expected ID, matching markers and matching hash; marker inequality detects changed version, not chronological freshness across wrap/restart.

WRITE: pending marker, expected ID, write command 0011 hex and correct hash are transport acceptance conditions; apply value/range/state checks too. Validate all REAL slots for hash conversion before calling the hash function. Transfer the same parameter indexes as READ; clear CMD and publish RESPID after application. Since CMD is hashed, clearing it can invalidate the old HASH. Do not treat write acknowledgement as a completed READ snapshot; read back applied values or define a separate acknowledgement contract. No detailed error-response format or concurrent-writer arbitration is implied.

The instructional EXAMPLE_EQBUF_PARAMS publishes one parameter word, zeroes unused slots on READ, guards the request-counter increment before addition and validates a conservative REAL domain before hashing on WRITE. Those are explicit example choices, not evidence that every source handler already validates these conditions. Parameters are not automatically persisted by a successful write.

## F_EQBUF_HASH and F_HASH_ADD_DWORD

Input BUF : EQ_BUF, return UDINT, no mutation. Seed 811C9DC5 hex; multiplier 01000193 hex. Add ID, REQID via F_HASH_ADD_DWORD; add CMD as XOR/multiply; add PRM[0], PRM[1] via the helper; for i=0..31 add REAL_TO_DINT(R_PRM[i]*1000.0) converted to UDINT via XOR/multiply. HASH and RESPID are excluded.

F_HASH_ADD_DWORD adds low 16 bits first and high 16 bits second, with one XOR/multiply per half. This is not a generic raw-byte REAL hash. Require compatible modulo-2^32 arithmetic, REAL precision and REAL_TO_DINT behavior in both PLC and client. Quantization admits collisions and may hide changes producing the same scaled DINT. Reject nonfinite/out-of-range values before conversion. Integrity is not authentication, parameter validation, atomic snapshot creation or writer arbitration.
