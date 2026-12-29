# LVL1 Variables

In PFw terminology, a tag is the symbolic designation/identifier of an LVL1 technological variable, represented by TAGNAME. Distinguish the designation from the LVL1 object (type, value, quality and service data) and from a tag worksheet record (project description, designation, purpose, links and settings). A reserve LVL1 variable also has a tag before a technological role is assigned; keep it in the variable registry/service view without inventing equipment parentage. A tag is not a physical channel address. External SCADA/exchange usage may be broader and does not automatically identify separate PFw LVL1 objects.

For actual type names, field layouts, per-type algorithms and limitations of the checked Machine Expert example, read [lvl1-types.md](lvl1-types.md). Do not assume every handler implements forcing, simulation hold, output disablement, inversion or every declared field. Human documentation starts at `cm/lvl1_uk.md` in the PFw2 repository and covers roles, data, interfaces, algorithms and exchange.

`LVL1` is not an independent HMI object. It is internal equipment infrastructure for signal processing and for isolating equipment logic from physical I/O implementation.

LVL1 functions can handle scaling, filtering, inversion, quality diagnostics, and debug publication. They must not contain technological alarms, recipe setpoints, project-specific extensions, or equipment/process logic.

## VARHMI and Debug Mapping

`VARS` processing functions such as `AIFN`, `DIFN`, `DQFN`, `AQFN`, `WIFN`, `WQFN`, and `DWIFN` use an `IN_OUT VARHMI` interface of one common `VARHMI` type.

`VARHMI` is not a direct SCADA/HMI contract for a variable. It is a compact mapping interface for IoT/debug display buffers such as `VPLCx.HMI[index]`. The generated index must be unique within the PLC and does not replace equipment `ID = HASH(ObjectName)`.

`DYNVARBUF`-style buffers show selected LVL1 variables by index for diagnostics.

## Equipment consumers and access ownership

Equipment objects at any level may directly use CM LVL1 through its agreed external interface when a signal serves their own function: CM LVL2, EM, Unit and Work Center, including Process Cell. Do not require a synthetic CM LVL2 merely to forward a Unit measurement. A variable may belong directly to the relevant higher equipment object; shared reading does not create multiple belonging parents or duplicate instances. This replaces the former general LVL2-only restriction.

Each CM LVL1 variable with a technological role has exactly one equipment owner. Only the owner handles the variable at the equipment level. Other consumers may only read exposed fields and, when needed, send permitted commands through the agreed interface. When two CM LVL2 objects use one CM LVL1 variable, only its owner includes `STA.ALBADL` in its `ALM.AL3` group. The other CM LVL2 may use signal quality in its logic without counting the same fault again in `CNTBAD`.

Run the handler of each equipment instance, including CM LVL1, in exactly one task. Other tasks may read exposed fields and send permitted commands through the object's interface without running its handler again. The project developer decides whether to use the same variable in tasks with different polling periods. A faster task may read the same sample repeatedly, while a slower task may miss a brief signal change. The developer is responsible for assessing these effects and ensuring consistent value and quality readings.

When signal processing and technological evaluation belong to a subordinate CM LVL2, consume that CM's interface rather than taking over its function: a valve CM handles its limit switches, while a higher procedure consumes valve state. Sharing one variable is atypical. Agree on the implementation case by case. Allow several consumers to read agreed value and quality fields. Only the owner of a CM LVL1 output controls it and supplies its process setpoint `V`. Other consumers, including those in other tasks, may read exposed fields and send permitted commands but cannot set `V` themselves. Define permitted forcing and configuration sources and service intervention order.

Access only agreed external fields such as `V`, documented value/quality/status fields, and explicitly permitted commands/configuration. `STA.ENBL`, `STA.FRC` and `STA.SET` are not unrestricted consumer-write fields: use their owner/service contracts and the reduced layouts in [lvl1-types.md](lvl1-types.md). Do not restore obsolete unused parameter storage.

Private handler runtime, including `T_PREV`, `T_STEP1` and `STEP1`, is not an interface for any equipment level. Equipment algorithms must keep their own timing and state memory separate from LVL1 processing.

The accepted access principle is not proof of complete higher-level runtime support. Current documented examples mainly implement ENBL participation, forcing, diagnostics and aggregation through LVL2. Define ownership and adapt/verify those services for other owners or multiple consumers; do not let independent consumers toggle the same ENBL flag for their own local participation. No new fields, universal EM/Unit handler or completed service adaptation is introduced here. Interpret the LVL2 ownership descriptions below as the checked implementation pattern, not a renewed architectural restriction.

## Enabled, Dummy, and Disabled

Shared-channel policy: several distinct LVL1 variables may read the same input channel, with independent processing settings. Each physical output has one writer. Count unique channel bindings separately from variables, expose sharing and validate shared channel metadata. Budget accounting belongs to devs; tag row count alone does not give device capacity or free-channel count. Several variables on one channel differs from multiple equipment consumers of a single LVL1 variable; the latter's additional-use masterdata representation remains open.

There is no requirement for tag to cover every available channel. Do not propose creating reserve variables for the whole I/O inventory as an optional budgeting method. Budget/free-channel accounting belongs to devs. A free channel is available with no variable binding in tag, including reserve bindings; EQNAME, runtime values and ENBL do not determine freedom. Multiple input bindings count once. Capacity source and formulas remain open. Before code formation validate the required bindings, not the presence of tags for all unused channels. A free hardware channel does not need an LVL1 instance merely to appear in the budget. See masterdata.md and the human masterdata/tag_uk.md.

LVL1 functions should process variables fully for commissioning/debug even when the owning LVL2 object does not use them: value, scaling, filtering, quality, `ALBAD`, and `VARHMI` remain honest.

`STA.ENBL` means the owning LVL2 object uses the variable in technological logic. It must not automatically disable basic LVL1 processing.

Disabling means removing the real LVL1 variable's participation in equipment logic, not disabling an individual alarm. Its value/quality must not contribute dependent technological alarms or blocking; independent causes remain valid and raw LVL1 processing/diagnostics continue. Real NOT ENBL signals contribute equipment C.STA.DSBL; dummy signals do not. Aggregate this state into TASK_CFG.AREA[AREAID].STA.DSBL, replacing the legacy ALDIS concept/name at PLC level. This decision does not remove or rename the separately used VAR_STA.DISAL field.

The owner sets STA.ENBL for the entire LVL1 instance. When FALSE, every consumer including the owner must exclude its value and quality from process logic. Enforce this in project-specific application code, without adding a library access gate or per-consumer ENBL flags. Preserve basic processing and service diagnostics.

Dummy/template variables are marked with `STA.DUMMY = TRUE`. `DUMMY` means this is not a real variable/channel. Do not encode real-variable enabled/disabled state through `DUMMY`.

In compact `IOSTA`, prefer transmitting `DUMMY` over `ENBL` if only one state fits. SCADA can derive full meaning from `DUMMY` plus LVL2 parameters.

## Simulation and quality

SMLALL is PLC-wide. In every LVL1 handler, skip ALBAD := CHBAD while STA.SML is set so the simulator can set ALBAD directly. Otherwise update quality from CHBAD. Forcing alone does not change quality. Bad quality alone does not replace the value. Consumers decide how to react.

For inputs, forcing takes precedence over simulated values, which take precedence over raw sampling. Apply this to WIFN as well. Outputs continue to publish the computed command via VAR_OUTPUT. Simulation does not isolate physical outputs. Treat the checked WIFN and unconditional quality assignment in [LVL1 examples](lvl1-types.md) as deviations.

## Outputs and Forcing

For output LVL1 variables not used by their owner LVL2 object, technological logic must not drive the physical output. Output functions should place the output in a safe value or allow change only through explicit forcing/debug mode.

Recommend placing forcing controls wherever operators need them. The project selects the interfaces and command routing. The LVL2 faceplate is one example. Keep permitted command sources distinct from the placement of controls.


## Channel binding and input sharing

Current PFw establishes channel bindings during application preparation and does not provide dynamic runtime channel mapping/rebinding. Forcing a variable value does not change its channel binding. Input channels are non-exclusive resources: several distinct LVL1 variables can read one input without exclusive acquisition by a single consumer (ISA-88 resource-use terminology). They may have different processing settings and roles; the hardware point still counts once. Each physical output has one writer. Human explanation: cm/lvl1_uk.md, channel-binding section; project-data details: masterdata/tag_uk.md.
