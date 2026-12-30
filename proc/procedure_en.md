[PFw2](../README.md) > [Procedural control](README_EN.md)

# Equipment procedural elements

[English](procedure_en.md) | [Українська](procedure_uk.md)

> [Equipment procedural control contract](README_EN.md). Recipe control and routing are deferred.

An equipment procedural element performs a complete technological action using equipment. Its lifecycle must be equally clear to the operator, coordination program and algorithm: a start command begins preparation, process conditions govern execution, and completion or deviation moves the element into the corresponding state.

PFw represents this mechanism with `PROC_CFG` data, the `PROC_HMI` external interface, the `PROC_MACH` engine and the `PROC_TRANS_A` transition helper. The application handler adds technological actions. The description below is grounded in checked code; platform limitations are described [separately](implementation_en.md).

## States and their purposes

The normal lifecycle path is shown in Figure 1. A corresponding `*_CMPLT` flag tells the engine that a state's algorithm has completed. This completes the state's work, not necessarily the entire procedural element.

```mermaid
stateDiagram-v2
    IDLE --> STARTING: START when permitted
    STARTING --> RUNNING: preparation completed
    RUNNING --> COMPLETING: normal completion condition
    COMPLETING --> COMPLETE: completion actions performed
    COMPLETE --> IDLE: RESET
```

Figure 1. Normal lifecycle of a procedural element.

Table 1. Procedural-element states and their numeric representation.

| `STEP1` | State | Purpose |
| --- | --- | --- |
| 1 | `IDLE` — idle | Await start; monitor prerequisites where needed |
| 13 | `STARTING` — starting | Preparation, resource acquisition and equipment startup |
| 2 | `RUNNING` — running | Main technological work |
| 14 | `COMPLETING` — completing | Normal completion actions |
| 8 | `COMPLETE` — complete | Retain normal completion result until reset |
| 3 | `PAUSING` — pausing | Actions to enter the intended pause |
| 4 | `PAUSED` — paused | Waiting or technological logic during pause |
| 5 | `HOLDING` — entering hold | Bring the process into its intended held condition |
| 6 | `HELD` — held | Maintain hold until a continuation command |
| 7 | `RESTARTING` — restarting | Prepare to resume execution after hold |
| 9 | `STOPPING` — stopping | Controlled-stop algorithm |
| 10 | `STOPPED` — stopped | Retain stop result until reset |
| 11 | `ABORTING` — aborting | End execution through a separately defined algorithm |
| 12 | `ABORTED` — aborted | Retain abort result until reset |

Value `0` is initialization. Table 1 represents this mechanism, not universal state numbers for every CM.

Pause temporarily suspends work; hold has a separate algorithm to preserve the process and prepare continuation. The phase author describes their specific technological distinction. The legacy engine supports `PAUSE → PAUSING → PAUSED`, `RESUME → RUNNING`, `HOLD → HOLDING → HELD`, `RESTART → RESTARTING → RUNNING`. It does not automatically restore the previous step.

Normal termination uses completion through `COMPLETING`, while `STOP` invokes a separate stop algorithm through `STOPPING`. `ABORT` has its own purpose and does not confirm equipment stopping. Figure 1 shows the normal path. The [PROC_MACH description](proc_mach_en.md) distinguishes command priorities from the transitions in the example.

`WRK` groups `STARTING`, `RUNNING`, `COMPLETING`, `RESTARTING`. `NOTWRK` groups `IDLE`, `COMPLETE`, `STOPPED`, `ABORTED`. They are not complements: pause, hold and transitional stopping states belong to neither. Do not substitute `WRK` for `NOT NOTWRK`.

## Steps and time

`STEP1` defines lifecycle state and `STEP2` the technological algorithm position. State steps occupy `STEP1 × 1000 … STEP1 × 1000 + 999`: for example, `13000…13999` for preparation and `2000…2999` for execution. The range start is convenient for entry/initialization. Application logic defines individual steps.

`T_STEP2` gives current-step duration in milliseconds. Reset it on step changes; it is zero in idle. `T_STEP1` gives accumulated execution time in `RUNNING`, not time since procedure startup or a universal state timer. The current engine resets it in `IDLE` and `HELD` and does not accumulate it outside `RUNNING`. Accuracy and publication order are in the [implementation specifics](implementation_en.md).

`TMIN` and `TMAX` set execution-time limits in milliseconds. `PRM.AMINENBL` and `PRM.AMAXENBL` enable their checks. The existing engine latches `TMINERR` during normal exit from `STARTING`/`RUNNING` toward completion when `T_STEP1` is too small; it latches `TMAXERR` in `RUNNING` when `T_STEP1 >= TMAX`. Only the earlier example resets these flags in `IDLE`. The contract uses [alarm acknowledgment](proc_mach_en.md) via `16#2004`. They do not automatically cause `STOP` or `HOLD`; the application defines the reaction.

## Data and interfaces

Table 2. Purpose of procedural-element data.

| Representation | Contents and use |
| --- | --- |
| `PROC_CFG` | Internal instance memory: structured `STA`, `CMD`, `PRM`, `STEP1/STEP2`, `T_STEP1/T_STEP2`, `T_DELAY`, `TMIN/TMAX`, `T_PREV`, `ROUTE_NMB` |
| `STAPRC` | Command availability, timing diagnostics, modes, enablement, individual states and `WRK/NOTWRK` groups |
| `CMDPRC` | `ABORT/HOLD/PAUSE/RESET/RESTART/RESUME/START/STOP`, `ACK` commands, `CMPLT`, `ENBL`, state-algorithm completion flags and `HL_RUNNING_CMPLT` request |
| `PRMPRC` | Timing-diagnostic enables and reserved positions; listing reserves defines no additional behavior |
| `PROC_HMI` | Compact exchange: `STA: DWORD`, `CMD: UINT`, `PRM: WORD`, `STEP1/STEP2: UINT`, `T_STEP1/T_STEP2: UDINT`, `IO[0..9]: REAL` |
| Application parameters | Technological-work parameters; the checked example also uses `PRC_PARA4` containing four `REAL` values |

`PROC_CFG` holds runtime state, commands and service timing alongside settings. Passing it through `IN_OUT` does not make every field configuration or persistent parameters. `ROUTE_NMB` belongs to route selection, not mandatory content of every procedure. Reserved fields and `PROC_BUF` are specific to the earlier implementation.

By default, `PROC_CFG` omits `ID` and `CLSID`. See the [historical note on PROC_CFG](proc_cfg_en.md#implementation-example) for an optional extension for batch applications.

Describe every used `IO[i]` and `PARA*` for its phase type: name, units, exchange direction, range, update rules and application time. These are not physical I/O channels. Slots have no universal meaning across all phases.

Do not equate internal `STAPRC` flags with all `PROC_HMI.STA` bits. The existing packer sends only `0…15`; external clients read lifecycle state from `STEP1`.

Table 3. Low-bit packing of `PROC_HMI.STA`.

| Bits | Meaning |
| --- | --- |
| 0…4 | `ENCMD_START`, `ENCMD_PAUSE`, `ENCMD_RESET`, `ENCMD_HOLD`, `ENCMD_STOP` |
| 5…7 | `ENCMD_CANCEL`, `ENCMD_NEXT`, `ENCMD_OK` |
| 8…10 | `TMAXERR`, `TMINERR`, `ALM` |
| 11…15 | `SEMI`, `INBUF`, `MAN`, `ENBL`, `CMD_BUF` |

A packed buffer bit does not establish operational configuration exchange. Current `PROC_MACH` forms `ALM` only from two timing errors; additional technological diagnostics need a separately agreed representation.

## Commands

The element has a program-command interface in `CFG.CMD` and a numeric HMI command. The engine combines them, resets pulse commands/completion flags after processing and clears `HMI.CMD`. Deliver a command before it is cleared. A held program request regenerated each cycle can act repeatedly; account for this in coordination.

Table 4. Procedural element HMI commands under the PFw2 contract.

| Code | Purpose |
| --- | --- |
| 1 | `START`; also terminal-state reset, pause resume or hold continuation depending on state |
| 2, 3 | `RESUME`, `PAUSE` |
| 4, 5, 6 | `RESET`, `RESTART`, `HOLD` |
| 7, 8 | `STOP`, `ABORT` |
| 9 | Normal completion request `CMPLT`. Allowed by default in `RUNNING`, `PAUSED` and `HELD`. Additional effects of code 9 in the [example](proc_mach_en.md) depend on the state. |
| `16#0102` | Automatic: `MAN=FALSE`, `SEMI=FALSE` |
| `16#0103` | Manual: `MAN=TRUE`, `SEMI=FALSE` |
| `16#0104` | Toggle `MAN`, clearing `SEMI` |
| `16#0105` | Semiautomatic: `MAN=FALSE`, `SEMI=TRUE` |
| `16#2004` | Acknowledge the element’s own alarms under the [CMDPRC contract](cmdprc_en.md)  (not implemented in the earlier example) |
| `16#0200` | `NEXT`, handled by the step transition before the engine clears the command |

The `ENCMD_*` flags must reflect the transitions allowed from the current state for the actions assigned to the HMI buttons. For a multifunction button, check the action it performs in that state.

For both program and HMI commands, `START` from `IDLE`, `RESUME` from `PAUSED` and `RESTART` from `HELD` require `CMD.ENBL = TRUE`. In `COMPLETE`, `STOPPED` and `ABORTED`, `RESET` is independent of `CMD.ENBL`. Apply the same rule to `STA.ENCMD_START` based on the current action of HMI button code 1. In `RUNNING`, both program and HMI commands can request `PAUSE` regardless of `CMD.ENBL`. Loss of permission alone does not initiate a pause.

When enabled, the standard HMI button (code 1) selects one action by state. It requests START in IDLE, RESUME in PAUSED, RESTART in HELD and RESET to IDLE in COMPLETE, STOPPED or ABORTED. Starting after a reset requires another command. Program requests for START, RESUME, RESTART and RESET remain separate.

**Note.** By default, a delay in COMPLETE triggers an automatic RESET to IDLE. The project defines the delay. If a consumer such as a batch engine must confirm receipt of the result, disable timed reset and wait for RESET after confirmation. The delay does not limit the actions in COMPLETING. STOPPED and ABORTED require RESET. In these states HMI button code 1 requests RESET only.

By default, `CMPLT` can trigger a transition to `COMPLETING` only from `RUNNING`, `PAUSED` and `HELD`. In `PAUSED` and `HELD`, completion requires no prior `RESUME` or `RESTART`.

The `PROC_MACH` example also allows this transition from `STARTING`, `PAUSING`, `HOLDING` and `RESTARTING`. This can interrupt the current state algorithm, so the developer explicitly defines any such exceptions in the project.

By default, accept `START` only in `IDLE`. In `COMPLETING` and `STOPPING`, it does not interrupt completion or stopping. The developer may explicitly define project-specific exceptions for these two states.

Discard any `START` received in `COMPLETE`, even if the delay expires during the same call. A new `START` is required after the transition to `IDLE`.

Technological logic handles route-selection codes and other application commands before `PROC_MACH`. Old buffer read/write, `OK/CANCEL` or arbitrary step-jump comments do not establish processing of those commands.

## `PROC_TRANS_A` transitions

[Direct transitions through PROC_TRANS_A](proc_trans_a_en.md#why-direct-transitions-are-supported) are a standard way to add a state transition or select an entry point within a state.

The handler receives condition `COND`, target `TOSTEP` and `CFG/HMI` data. The current rule is:

- `AUTO` (`NOT MAN AND NOT SEMI`) — trigger on `COND`;
- `MAN` — trigger only on HMI `NEXT`;
- `SEMI` — trigger on `COND OR NEXT`.

This is actual semantics, not operator confirmation through `COND AND NEXT`. Implement that alternative or protection against bypassing a condition explicitly if needed. With both `MAN` and `SEMI` set, current code checks `MAN` first.

For `TOSTEP=1`, the handler sets the completion flag of the corresponding current transitional/working state. This is not a transition to an idle step. For `TOSTEP>1`, it writes `STEP2=TOSTEP` and `STEP1=TOSTEP/1000`, so it can change state too. Application logic owns target validity. A trigger with `TOSTEP=0` leaves the target unchanged but resets step time; do not use this as an ordinary transition.

Under the PFw2 contract, `PROC_TRANS_A` treats an operator response to a message (`OK` or `CANCEL`) as a normal transition condition (`COND`). Application logic specifies which response satisfies each transition. The example does not yet implement response handling.

In the example, the handler controls `NEXT` availability, disables `OK/CANCEL` and resets step time when triggered. Current `CMDNEXT` is a `VAR_OUTPUT` indicating the mode-dependent trigger. The nominal `UINT` result is unassigned in the body; do not use it as a transition flag.

## Processing order

The application handler calculates prerequisites and equipment states, executes the current state/step logic, forms CM commands/completion flags and finally calls `PROC_MACH`. The engine consumes commands, performs transitions, updates status, publishes common HMI data and services timing fields.

Call `PROC_TRANS_A` in the required step before the engine. After a direct `STEP1` change, some state flags update only in `PROC_MACH`; subsequent logic in the same call must respect this order. In `MAN` and `SEMI` the first handler accepting `NEXT` clears that command only. The earlier example defers clearing it until `PROC_MACH`.

When `PROC_TRANS_A` uses an `OK` or `CANCEL` response for a transition, it immediately clears `HMI.CMD` so the next step cannot reuse that response. The handler leaves unused responses unchanged.

Cyclic invocation applies to the element handler as a whole. Stopping calls when it is “not working” stops command, HMI and timing service. Calling lower procedures from an upper procedure only while active also violates this principle.

## Verification

See the [verification plan](../tests/procedural_control_en.md). Known deviations are in the [implementation description](implementation_en.md); verify and adapt code before using it as an agreed component.
