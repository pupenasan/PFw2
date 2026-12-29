[PFw2](../README.md) > [Procedural control](README_EN.md)

# Program entities for procedural control and routes

[English](program_entities_en.md) | [Українська](program_entities_uk.md)

> **Deferred.** Final agreement on [the scope of procedural, recipe and coordination control](README_EN.md) is pending.

This inventory shows the program mechanisms implementing a phase, action sequence, passive flow model and resource access. It covers the procedural and route parts of the checked PFw2 example; basic CM, signal objects and PLC services are in the [general inventory](../general/common_program_entities_EN.md).

**Verification status: 24 November 2026; export dated 12 November 2026.** “In use” means implementations and call sites exist in code, including cycle and simulation programs. This is static analysis, not evidence of execution on a physical PLC. Project rules are distinguished from actual code and general PFw rules.

## Entities, their data and handlers

Table 1. Main program entities and implementation counterparts.

| Entity | Data or container | Handlers and purpose | Status |
| --- | --- | --- | --- |
| Equipment phase instance | Separate `PROC_CFG`; instances collected in `PHCFG` | `PHFN_*`: technological prerequisites, actions, reactions and completion | In use; one function can serve multiple instances |
| Phase lifecycle | `STAPRC`, `CMDPRC`, `PRMPRC`, state and step in `PROC_CFG` | `PROC_MACH`: commands, transitions, status and timing | In use, with known deviations |
| External phase representation | `PROC_HMI`; instances in the corresponding part of `HMI` | Application logic fills technological data; the engine publishes common fields | In use |
| Phase parameters | Including `PRC_PARA4`: four `REAL` values | Used by the corresponding `PHFN_*` according to parameter meaning | In use; slot semantics depend on phase type |
| Phase-step transition | `STEP1/STEP2`, `T_STEP2`, phase modes and commands | `PROC_TRANS_A`: condition/manual-transition check and step change | In use |
| Startup or shutdown sequence | Phase step/time or other explicitly passed sequence memory | `SEQ_STRT_ROUTE_*`, `SEQ_STP_ROUTE_*` and specialized `SEQ_STRT_*`/`SEQ_STP_*` | In use; helper functions, not separate phases |
| Static material path | `PATH_CFG`, nested `PATH_STA`; instances `PATH1`, `PATH2` | `PATH_AGGR_INIT`, `PATH_AGGREQ_CORE`, application passage-state logic | In use as a passive model |
| Selected route | Also `PATH_CFG`; instances in `ROUTE` | `ROUTE_AGGR_INIT`, `ROUTE_AGGREQ_PATH`: component totals and route availability | In use; no separate `ROUTE_CFG` type in this representation |
| Allocate a path to a route | `OWNER_ID`, `ALLOC_T`, `ALLOCATED`, `CANALLOC` | `PATH_CAN_ALLOCATE`, `PATH_ALLOCATE`, `PATH_ALLOC_CTRL`, `ROUTE_ALLOC_PATH` | In use; the route owns the path |
| Flow-model timing memory | `STEP1/STEP2`, `T_STEP1/T_STEP2`, `T_PREV` in `PATH_CFG` | `PATH_TIME_UPDATE` | In use; distinct from the `PROC_MACH` timing mechanism |
| Compact path state | `DWORD`; instances in `PATHHMI` | `PATH_TO_HMI`: state packing | In use; a separate structured `PATH_HMI` type is unnecessary here |
| Phase-state packing | `STAPRC` → `PROC_HMI.STA` | `STAPRC_TO_DWORD` | In use; explicitly packs only bits `0…15` |
| Cyclic processing organization | Project call programs | `PROC_PLC1/2`, `PATH_PLC*`, `ROUTE_PLC*` | In use; organizational call containers, not new technological levels |
| Common route-implementation constants | `PATHCONST` | Contribution-exclusion masks, timing and other example constants | In use; not a separate procedural object |

A data structure, instance container and handler have different roles. For example, `PHCFG` is not a phase type, `PROC_MACH` does not perform the phase's technological work, and the name `PATH_CFG` does not make every field a retained setting.

`PHREQ_ASPIRATION` is application-specific. Its presence defines no framework entity; it is excluded from the component-description backlog below. Explain auxiliary-process coordination without making this function a PFw component.

## Common functions and interfaces

Table 2. Helpers for the passive model and path access.

| Function | Main arguments | Behavior |
| --- | --- | --- |
| `PATH_AGGR_INIT` | `PATH: PATH_CFG` | Services time and allocation lifetime; initializes AND/OR path-state accumulators |
| `PATH_AGGREQ_CORE` | `PATH`, `CORE: MACHCORE`, `EXCL: WORD` | Adds CM states to the aggregate; the mask excludes selected readiness, mode or running contributions |
| `ROUTE_AGGR_INIT` | `ROUTE: PATH_CFG` | Initializes route state and services its timing memory |
| `ROUTE_AGGREQ_PATH` | `ROUTE`, `PATH` | Adds path states; checks allocation specifically to this route and availability for acquisition |
| `PATH_CAN_ALLOCATE` | `OWNER_ID: UINT`, `PATH` | Returns availability for a nonzero owner if the path is free or already has that owner |
| `PATH_ALLOCATE` | `OWNER_ID: UINT`, `PATH` | For an allowed owner, assigns it and renews the timestamp; returns the result |
| `ROUTE_ALLOC_PATH` | `ROUTE`, `PATH` | For an active available route, calls allocation with `OWNER_ID=ROUTE.ID` |
| `PATH_ALLOC_CTRL` | `PATH` | Checks allocation lifetime; after expiry clears owner, commands, requests and steps |
| `PATH_TIME_UPDATE` | `CFG: PATH_CFG` | Updates two step durations from `TQMS`, with accumulation limiting |
| `PATH_TO_HMI` | `PATH`, `PATHHMI: DWORD` | Explicitly packs path flags into bits `0…20`; `CANALLOC` is excluded |

Call these functions in the agreed order: initialize the aggregate, add component contributions, apply application conditions and publish. Resource/phase processing order determines the cycle in which a phase sees allocation results. Updating time or checking allocation inside an aggregator does not make it an equipment-start command algorithm.

## Application phase types

The checked export contains phases for receiving, transport between bins and machines, transport to/from silos, precleaning and fine cleaning, spiral/indented-cylinder/gravity separation, optical sorting, batch and continuous processing, packing, waste removal and aspiration.

Specific route/equipment names do not define new common framework types. Reusing a `PHFN_*` for several instances requires separate memory and bindings; an individual application function can access unambiguously specified global objects. This inventory establishes no mandatory technological-phase catalog.

## Presence in the template and operational use

Table 3. Elements whose status differs from the working procedural mechanism.

| Element | What is established | Interpretation |
| --- | --- | --- |
| `PATH_CTRL` | A function body exists; no active direct calls were found in checked POU bodies, and the visible call is commented out | Residual alternative control method; do not introduce it as a mandatory layer |
| `SEQ_STRT_PATH_*`, `SEQ_STP_PATH_*` | The template contains a pair of individual-path sequencers with no active direct call sites | Existing helper implementations, not a confirmed operational startup path |
| `SEQ_TRANS_A` | Called by that pair; changes the supplied step, resets time and returns completion for target 1 | Separate from `PROC_TRANS_A`; its local calls do not prove the whole branch is used |
| `PROC_BUF` | Type declared | Not evidence of operational procedure parameter exchange |
| `PH_1` | A template algorithm calls the engine; no active direct callers of the function itself were found | Prototype, not an executable technological phase of the installation |
| `PHFN_UNLOAD` | A call site exists, but the ST body is empty | Scaffold; a call does not establish implemented unloading |

Not finding a direct caller does not authorize deleting a function, type or field. Separately assess task configuration, external exchange and possible other application versions.

## Rules recorded for the example

These applicable design rules do not make `PATH/ROUTE` mandatory throughout PFw or claim every part of the current code already complies.

1. The phase actively owns its technological algorithm. `PATH/ROUTE` aggregate state; a typical route sequencer commands CM without an additional active PATH command layer.
2. A `PATH` contains no alternative direction. Set boundaries at branches, merges, independently controlled material segments and technological machines where required. A boundary CM can contribute to two aggregates without duplicating the CM itself.
3. Flow direction and clearing needs determine startup/shutdown order. A sequencer step completes from specific equipment feedback; use overall aggregates for general supervision without circular waiting.
4. The allocated `PATH` owner is `ROUTE.ID`. Route-allocation confirmation checks owner equality for every constituent path. Allocation is renewed cyclically and has a lifetime.
5. By default, the phase sets divert-gate direction in `STARTING` after resource allocation; startup/shutdown/restart sequencers must not silently change direction. Handle loss of the established route through a separate phase reaction.
6. A bin or silo separates inbound and outbound work. Its outlet valve/feeder is a separate CM; describe special storage-equipment behavior in the corresponding phase.
7. A shared mechanism requires explicit allocation, direction, start, stop and release rules. Main-flow and recirculation rights may differ; do not assume a universal symmetric stop rule.
8. Do not create a mirror-only one-element ROUTE or one-off helper PATH without independent semantics merely to add a structural level. Reserve objects are excluded from technological calls and HMI until assigned a real purpose.
9. A ROUTE is normally an operating option inside the phase faceplate. `PATHHMI` does not require a separate operator object per path.
10. The phase name describes its process and boundaries: `PH_<PROCESS>_<FROM>_<TO>`; `X` may denote a selectable boundary. This is an example convention, not the final contract for all PFw names.

The project rules retain the name `PATHFN` for resource release. The checked code actually uses `PATH_ALLOC_CTRL`, called by `PATH_AGGR_INIT`. The separation startup sequencer also contains direction commands although rule 5 assigns that responsibility to the phase. Preserve these discrepancies explicitly; an incidental code fragment does not justify changing the general rule.

## Separate descriptions and verification

**Status: separate descriptions of all 30 items were completed on 24 November 2026.** The links below cover purpose, data, interfaces, behavior and implementation examples. Related types are described together, with each explained separately. This establishes documentation readiness on the checked basis, not completed code corrections or runtime tests.

Table 4. Separate descriptions of program entities.

| Item | Subject of its separate description |
| --- | --- |
| [Equipment phase and `PHFN_*`](phase_en.md) | Type construction, instances, lifecycle, technological logic and interfaces |
| [`PROC_CFG`](proc_cfg_en.md) | Complete internal data layout, write owners and update rules |
| [`STAPRC`](staprc_en.md) | State, mode, enablement, diagnostic and state-group flags |
| [`CMDPRC`](cmdprc_en.md) | Commands, completion conditions, consumption and clearing |
| [`PRMPRC`](prmprc_en.md) | Parameter flags and applicability limits |
| [`PROC_MACH`](proc_mach_en.md) | Engine contract, transitions, priorities and timing; code deviations separately |
| [`PROC_HMI`](proc_hmi_en.md) | Phase commands/external state, packing and publication timing |
| [`PRC_PARA4`](prc_para4_en.md) | Parameter carrier, applicability and slot meanings |
| [`PROC_TRANS_A`](proc_trans_a_en.md) | Mode-dependent phase transitions, condition, target and data changes |
| [`SEQ_STRT_ROUTE_*`, `SEQ_STP_ROUTE_*`, specialized `SEQ_STRT_*`/`SEQ_STP_*`](sequencers_en.md) | Sequencer construction and its relation to the phase and CM |
| [`SEQ_TRANS_A`](seq_trans_a_en.md) | Simple transition contract; current use separately |
| [`PATH_CFG`](path_cfg_en.md) | Path/route data, resource and timing fields |
| [`PATH_STA`](path_sta_en.md) | Individual-state semantics and how states are formed |
| [`PATH_CMD`, `PATH_REQ`](path_commands_en.md) | Existing command structures, actual use and historical status |
| [`PATH_AGGR_INIT`](path_aggr_init_en.md) | Start of aggregation pass and related services |
| [`PATH_AGGREQ_CORE`](path_aggreq_core_en.md) | CM contribution, exclusion masks and accumulation rules |
| [`ROUTE_AGGR_INIT`](route_aggr_init_en.md) | Initial route aggregate values |
| [`ROUTE_AGGREQ_PATH`](route_aggreq_path_en.md) | Path contribution, ownership and aggregate states |
| [`PATH_CAN_ALLOCATE`](path_can_allocate_en.md) | Allocation-availability check |
| [`PATH_ALLOCATE`](path_allocate_en.md) | Resource allocation and renewal |
| [`PATH_ALLOC_CTRL`](path_alloc_ctrl_en.md) | Allocation lifetime, expiry and data clearing |
| [`ROUTE_ALLOC_PATH`](route_alloc_path_en.md) | Owner-route relationship to the path |
| [`PATH_TIME_UPDATE`](path_time_update_en.md) | Time base, accumulation, reset and boundary cases |
| [`PATH_TO_HMI`, representation `PATHHMI`](path_to_hmi_en.md) | External path state and exact packing |
| [`STAPRC_TO_DWORD`](staprc_to_dword_en.md) | Phase-state packing and limits of transmitted flags |
| [Containers `PHCFG`, `HMI`, `PATH1/2`, `ROUTE`](containers_en.md) | Instance storage/isolation; project names as examples |
| [Programs `PROC_PLC*`, `PATH_PLC*`, `ROUTE_PLC*`](cycle_programs_en.md) | Call organization, dependencies and cycle order |
| [`PATHCONST`](pathconst_en.md) | Constants and their relationship to handlers |
| [`PATH_CTRL`, residual PATH sequencers](path_ctrl_legacy_en.md) | Historical control method and its usage status |
| [`PROC_BUF`, `PH_1`, `PHFN_UNLOAD`](procedural_legacy_en.md) | Separate description of presence, purpose and incompleteness; not acceptance of scaffolds as ready components |

Each description starts with purpose/use and then explains data, interface, behavior and examples. Detailed criteria/procedures remain in `tests/`, linked from the component document. An inventory entry neither makes the component mandatory for every PFw application nor authorizes code changes.

The [control model](control_model_en.md) explains entity interaction; the [equipment procedural-element description](procedure_en.md) covers common phase data and behavior. [Implementation specifics](implementation_en.md) isolate code deviations. Detailed scenarios remain in the [verification plan](../tests/procedural_control_en.md).

The [consolidated flow-control rules](flow_rules_en.md) explain path boundaries, routes, allocation, directions, shared use and HMI, with links to components.
