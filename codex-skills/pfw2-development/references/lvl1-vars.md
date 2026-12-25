# LVL1 Variables

In PFw terminology, a tag is the symbolic designation/identifier of an LVL1 technological variable, represented by TAGNAME. Distinguish the designation from the LVL1 object (type, value, quality and service data) and from a tag worksheet record (project description, designation, purpose, links and settings). A reserve LVL1 variable also has a tag before a technological role is assigned; keep it in the variable registry/service view without inventing equipment parentage. A tag is not a physical channel address. External SCADA/exchange usage may be broader and does not automatically identify separate PFw LVL1 objects.

For actual type names, field layouts, per-type algorithms and limitations of the checked Machine Expert example, read [lvl1-types.md](lvl1-types.md). Do not assume every handler implements forcing, simulation hold, output disablement, inversion or every declared field. Human documentation starts at `cm/lvl1_uk.md` in the PFw2 repository and covers roles, data, interfaces, algorithms and exchange.

`LVL1` is not an independent HMI object. It is internal equipment infrastructure for signal processing and for isolating equipment logic from physical I/O implementation.

LVL1 functions can handle scaling, filtering, inversion, quality diagnostics, and debug publication. They must not contain technological alarms, recipe setpoints, project-specific extensions, or equipment/process logic.

## VARHMI and Debug Mapping

`VARS` processing functions such as `AIFN`, `DIFN`, `DQFN`, `AQFN`, `WIFN`, `WQFN`, and `DWIFN` use an `IN_OUT VARHMI` interface of one common `VARHMI` type.

`VARHMI` is not a direct SCADA/HMI contract for a variable. It is a compact mapping interface for IoT/debug display buffers such as `VPLCx.HMI[index]`. The generated index must be unique within the PLC and does not replace equipment `ID = HASH(ObjectName)`.

`DYNVARBUF`-style buffers show selected LVL1 variables by index for diagnostics.

## Ownership from LVL2

For technological logic, LVL1 variables are used only by LVL2; other PFw objects interact through LVL2 interfaces. This does not prohibit LVL1 processing, generated I/O calls or diagnostic/debug publication. Role-model placement is distinct from this program-interaction rule.

LVL2 may interact with LVL1 only through agreed external fields such as `STA.ENBL`, `STA.FRC`, `STA.SET`, `V`, or other explicitly defined command/configuration fields. Use the reduced field layouts in [lvl1-types.md](lvl1-types.md); do not restore obsolete unused parameter storage from old exports.

LVL2 must not use or modify private LVL1 runtime fields owned by LVL1 processing functions, such as `T_PREV`, `T_STEP1`, or `STEP1`. Use per-equipment runtime in `EQCFG.C`, `EQCFG.RT`, or an equivalent LVL2-owned structure.

## Enabled, Dummy, and Disabled

Shared-channel policy: several distinct LVL1 variables may read the same input channel, with independent processing settings. A physical output has one writer by default; multiple requests require explicit arbitration, not last-write behavior. Count unique channel bindings separately from variables, expose sharing and validate shared channel metadata. Budget accounting belongs to devs; tag row count alone does not give device capacity or free-channel count. Several variables on one channel differs from multiple equipment consumers of a single LVL1 variable; the latter's additional-use masterdata representation remains open.

There is no requirement for tag to cover every available channel. Do not propose creating reserve variables for the whole I/O inventory as an optional budgeting method. Budget/free-channel accounting belongs to devs. A free channel is available with no variable binding in tag, including reserve bindings; EQNAME, runtime values and ENBL do not determine freedom. Multiple input bindings count once. Capacity source and formulas remain open. Before code formation validate the required bindings, not the presence of tags for all unused channels. A free hardware channel does not need an LVL1 instance merely to appear in the budget. See masterdata.md and the human masterdata/tag_uk.md.

LVL1 functions should process variables fully for commissioning/debug even when the owning LVL2 object does not use them: value, scaling, filtering, quality, `ALBAD`, and `VARHMI` remain honest.

`STA.ENBL` means the owning LVL2 object uses the variable in technological logic. It must not automatically disable basic LVL1 processing.

Disabling means removing the real LVL1 variable's participation in equipment logic, not disabling an individual alarm. Its value/quality must not contribute dependent technological alarms or blocking; independent causes remain valid and raw LVL1 processing/diagnostics continue. Real NOT ENBL signals contribute equipment C.STA.DSBL; dummy signals do not. Aggregate this state into PLC.STA.DSBL, replacing the legacy ALDIS concept/name at PLC level. This decision does not remove or rename the separately used VAR_STA.DISAL field.

The fact that a real LVL1 variable is used belongs to LVL2 configuration/parameters. LVL2 decides whether a disabled variable contributes to logic, `AL3`, blocking, and statistics.

Dummy/template variables are marked with `STA.DUMMY = TRUE`. `DUMMY` means this is not a real variable/channel. Do not encode real-variable enabled/disabled state through `DUMMY`.

In compact `IOSTA`, prefer transmitting `DUMMY` over `ENBL` if only one state fits. SCADA can derive full meaning from `DUMMY` plus LVL2 parameters.

## Outputs and Forcing

For output LVL1 variables not used by their owner LVL2 object, technological logic must not drive the physical output. Output functions should place the output in a safe value or allow change only through explicit forcing/debug mode.

Forcing is performed through the equipment (`LVL2`) interface, not through a separate independent LVL1 HMI interface.


## Channel binding and input sharing

Current PFw establishes channel bindings during application preparation and does not provide dynamic runtime channel mapping/rebinding. Forcing a variable value does not change its channel binding. Input channels are non-exclusive resources: several distinct LVL1 variables can read one input without exclusive acquisition by a single consumer (ISA-88 resource-use terminology). They may have different processing settings and roles; the hardware point still counts once. This input-sharing rule does not permit independent output writers: use one physical-output writer or explicit arbitration producing one result. Human explanation: cm/lvl1_uk.md, channel-binding section; project-data details: masterdata/tag_uk.md.
