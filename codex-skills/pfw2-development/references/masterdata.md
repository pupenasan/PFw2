# Masterdata representation

Masterdata may contain fields referencing external physical assets; other implementation-related entities may do so as well. See [physical-assets.md](physical-assets.md). This does not make asset management part of PFw2 or introduce mandatory columns, an assets table, a protocol, or PLC/HMI fields. The project chooses the representation, authoritative asset source and association lifecycle. Distinguish a role or configuration position from the physical instance occupying it.

## Scope and source of truth

Masterdata represents project definitions for equipment, signals, physical devices and procedural elements, their types and relationships. It accumulates during analysis, decomposition and interface design. Generation is an optional tool, not a mandatory framework mechanism. Spreadsheet formulas do not define the semantic contract of a field.

The human-readable contract is `masterdata/README.md` in the PFw2 documentation repository; equipment-type fields are described in `masterdata/eqtype_uk.md`. The contract is being developed incrementally. Do not infer finalized columns from existing exports, implementation CFG structures or example worksheets.

## Current agreed table inventory

The base field set and documented binding/budget rules for eqtype, eq, eqio, devtp, devs and tag have been agreed. Phase-sheet fields (phtype/ph/phio) are deferred; do not present the earlier proposed phase-field set as approved. Universal hierarchy/shared-use columns remain unspecified.

The first tank/doser demonstration dataset is documented in examples/masterdata/README.md, with an initial data/formula snapshot in examples/masterdata/data.json. It includes an audit of rule sufficiency and project-specific choices: hierarchy/use links on an auxiliary worksheet, provisional signal interfaces and a hardware prototype derived from the old educational example. These choices are not universal schema extensions or verified PLC implementation. The current simulator does not cover the two mixer speed-setpoint outputs. Follow the example's readiness limits and reconcile later cloud edits with the snapshot.

The tag, devs and eq worksheets may each include an optional field for development and commissioning marks, such as pending checks, completed checks or open remarks. The project developer chooses its name, format and values; no universal column name is prescribed. These are work-progress annotations, not runtime object status or signal quality, and do not expand the mandatory field set. This rule does not finalize other pending source-example columns.

In this contract, a tag is the symbolic designation/identifier of an LVL1 technological variable (TAGNAME), not the object itself. The tag worksheet record contains that variable's project description, designation, purpose, links and settings. Reserve LVL1 variables also have tags before a technological role is assigned. Distinguish this designation from an eqio type-interface role, a hardware address, and broader external SCADA/exchange usage. Human explanation: cm/lvl1_uk.md and masterdata/README.md. The tag field contract remains under discussion.

Masterdata is extensible: agreed mandatory fields define a minimum, not a closed column schema. Projects may add fields for engineering, commissioning, operation, integration and documentation. Explain meaning, applicability, format, units/source where relevant, and manual versus derived status. Do not change existing semantics or links, promote a project-specific field into a core requirement, or confuse tool-specific input needs with framework requirements. Changes to the shared contract still require agreement.

Use the project's selected implementation masterdata as the baseline for every table's field names and meanings. Inspect actual columns before proposing fields. Presence in the example does not imply mandatory status; additions, renames and semantic changes require separate agreement. Keep the private source location in local authoring context, not this public skill.

- Equipment and signals: `eqtype`, `eq`, `eqio`, `tag`.
- Physical-device representation: `devtp`, `devs`.
- Applications using equipment phases: `phtype`, `ph`, `phio`.

These are the current agreed tables, not a requirement to invent hardware or phases in every application. Additional project worksheets are allowed. Dedicated mandatory tables for parentage, shared use, parameters, PATH/ROUTE and recipes have not yet been agreed.

## Equipment types

One `eqtype` row defines one equipment type. Its agreed mandatory fields are:

- `EQTID`: unique stable symbolic type identifier suitable for program identifiers.
- `EQTNAME`: unique human-readable type name, currently used to link equipment to the type.
- `EQTDESCR`: description explaining the type's purpose.

`LVL` and `PRFX` are optional. Classification values and rules for LVL remain open; do not restore the removed CM LVL0. PRFX may assist instance naming but is not needed as a mandatory field when the instance name is already supplied. `N`, `DOC`, `COMMENT` and declaration-template fields are not part of the agreed mandatory set. This is not authorization to remove existing fields.

Recommend an optional documentation-link field, such as DOC, in both eqtype and eq. Link type documentation from eqtype and instance-specific documentation from eq. Google Docs or PDF files in Google Drive are examples; other accessible document locations are allowed. Intended project users should have access to the linked material. This recommendation does not add mandatory fields.

## Equipment instances

The human contract is `masterdata/eq_uk.md`. One `eq` row represents a concrete equipment object. Its agreed mandatory fields are `EQID` (technological position designation from diagrams/documentation), `EQNAME` (symbolic engineering name), `EQDESCR` (human-readable description/purpose), and `EQTNAME` (reference to an existing type name in eqtype.EQTNAME). Do not confuse EQID with a numeric program ID. Detailed identifier formats and uniqueness constraints remain under discussion.

## Equipment-type signal interfaces

The human contract is `masterdata/eqio_uk.md`. One eqio row defines one signal of one equipment-type interface. Mandatory fields are EQTID, IOPROP, IOTYPE, IODESCR. Use EQTID referencing an existing eqtype.EQTID and optional derived EQTNAME corresponding to eqtype.EQTNAME. These replace the source example's DEVTNAME and DEVTDESCR; they describe equipment types, not hardware devices. Follow naming.md for interface signal suffixes: output commands start with C; feedback and PLC inputs do not. Explain numbered roles and signal meanings. Names do not replace explicit bindings.

eqio.EQTNAME (formerly DEVTDESCR) is a derived convenience field: automatically obtain it from eqtype.EQTNAME using EQTID. Do not fill or override it manually. eqtype owns the type name; no particular lookup tool or spreadsheet formula is mandated.

Validate eqio.EQTID against existing eqtype.EQTID values and eq.EQTNAME against existing eqtype.EQTNAME values. eqio.IOTYPE must name an existing PFw technological-variable type; the currently documented set is DIVAR, DQVAR, AIVAR, AQVAR, WIVAR, WQVAR, DWIVAR (see lvl1-types.md). An arbitrary cell label does not create a new type; additions need a defined and documented type first. Do not confuse the project equipment-type registry with a fixed core LVL2 catalog. Human validation rules are in masterdata/README.md.

Additional eqio fields from the example are IOSCALE, IOCOMMENT, DECLAR, HMIPROP, HMITYPE, CFGPROP, CFGTYPE. Their detailed formats and applicability remain under discussion; DECLAR is derived helper text, not mandatory source data. Signal presence in a type interface does not require a physical channel in every equipment instance. No fixed equipment-type library is implied by a type entry.

## Additional equipment-instance rules

`N` is excluded from the eq field contract, including additional fields. Numeric program ID is derived from EQNAME and can be computed for reconciliation or collision checks in tools/reports without an input column. It does not preserve identity across renaming. Do not require computation specifically inside the PLC; tools may supply the derived ID. This decision applies to the new eq contract, not automatically to other tables or existing applications; migration needs consumer checks.

The optional `eq.TASKID` field selects the task in which to place the equipment handler call during code generation. A missing column or blank value defaults to `0` (the main task). Values `1…65535` identify other tasks by their `TASK_CFG.ID` within the physical PLC. Do not add `TASKID` to equipment runtime structures. During code generation, CM LVL1 inherits its owner's task through `tag.EQNAME`. Additional consumers do not affect task selection. Do not add a separate `TASKID` field to `tag`. This is a design rule. Multitasking has not been tested in practice.

`AREAID` задають на рівні Unit або вище. Порожнє значення означає успадкування, явний 0 вибирає область за замовчуванням. Для меж контракту див. [TASK і AREA](runtime-contract.md). Остаточну схему майстерданих і перевірку прив’язки груп каналів до задач відкладено.

The human description inventories all other named columns from the selected example as additional fields pending semantic and applicability review. This does not approve their mandatory status. These include WCNAME, EQLVL, ISLOGIC, UNIT, S88NAME, technical characteristics, initialization/helper data, documentation and display data (DOC links are now recommended optional fields as described above). Preserve actual names, including ROTEDESCR and CAPCITY; do not silently correct them. Do not infer the meaning of UNIT or new parent/shared-use fields. When adding fields, record mandatory, optional or still-open status explicitly in both human and agent representations.

## Device types

DEVPLCTYPE is an agreed additional (optional) devtp field naming the data type of the device's PLC representation. Distinguish it from DEVTNAME, the hardware-device type designation. A supplied name must correspond to a described PLC implementation type; a cell does not create or validate the type. No default type-name derivation for a missing DEVPLCTYPE has been agreed. The separate devtpio worksheet is explicitly excluded from the new agreed inventory. Use optional devtp.DEVPLCTYPE for the PLC representation type name and describe its layout/interface with that data type. Preserve the separate-named-type principle. This decision does not delete original project worksheets or prove migration is complete.

`devtp` has two agreed mandatory fields: DEVTNAME (unique hardware-device/module type designation) and DEVTDESCR (human-readable description of purpose and distinguishing characteristics). See `masterdata/devtp_uk.md` and [device-model.md](device-model.md). Additional columns N, DOC, BRAND, MODI, MODELREF remain outside the mandatory minimum; do not infer the exact meaning of MODI/MODELREF or automatically remove N.

Every device type is intended to have a separate named interface data type, with independent data instances per installed device. Type layout, naming, mapping and any new metadata column remain open. This target does not imply all example device types already have such types: several currently map to the shared base WORD. No mandatory per-device FB follows from this rule.

## Device configuration entries

The human contract is `masterdata/devs_uk.md`. Mandatory fields: STN (station/PLC belonging), DEVNAME (device/island/local module group), MODNAME (unambiguous module/interface name in the binding namespace), MODTYPE (must exist in devtp.DEVTNAME). Detailed naming rules remain open.

MODPOS is optional, for convenient association with a module position; do not make it conditionally mandatory based on an earlier proposal. DEVCAD and BOX are additional documentation/location fields. ADR, ADR2 and ADRSW are additional addressing fields used when applicable; document interface-specific meaning rather than requiring every address or assuming a fixed port/IP format. N, DECLAR and source PRCINOT (called PRCINOUT in discussion) are excluded from the new devs contract, not automatically from other tables or existing projects.

## Technological-variable records

Human contract: masterdata/tag_uk.md. One row describes one LVL1 variable; TAGNAME is its symbolic designation, not the object. The same worksheet represents needed channel bindings and equipment-interface bindings; it is not a complete channel-budget inventory. No separate channel worksheet is mandated. Organize explanations by variable, channel and equipment-link information, distinguishing manual/selected, derived and still-open fields.

- Generally mandatory: unique TAGNAME and human-readable TAGDESCR. TAGNAME is a mandatory result, not a universally manual or computed field. EQNAME_ITEMNAME is recommended for equipment signals; concatenation is an automation example. Reserves/internal variables/diagram names may use other agreed forms. Preserve explicit names, uniqueness checks and explicit bindings; account for ID changes on renaming.
- Hardware I/O: MODNAME references devs.MODNAME; CHNAME is a textual channel/interface-element designation, replacing historical CHNMB (examples 0, AI0, ECUR, CMD). Both bindings must be supplied at readiness to enter code formation, not necessarily during early analysis. Internal variables may have no physical channel. Do not universally coerce CHNAME to numbers or extract digits.

The project developer specifies valid CHNAME values and how to validate them against the device interface. PFw prescribes no universal numbering rule. Capacity counts do not define channel names, and a passing budget check does not prove that a referenced channel exists.
- Automatically derive STN and DEVNAME from devs using MODNAME; optional BOX only when populated there. Do not override derived fields manually.
- CHSTA is an agreed optional calculated field naming the module/interface channel-status variable, not its runtime status or quality value. Do not fill it manually. Deriving MODNAME + "_STA" is an implementation example, not a universal naming rule. The status source and per-channel diagnostic selection depend on the device interface; CHSTA alone does not specify a bit or a complete CHBAD address. Do not infer a universal diagnostic-bit mapping from textual CHNAME.
- Retain CHTYPE as a channel classifier, not the proposed replacement IOTYPE. Typical classes are DI, DQ, AI, AQ. Other recommended classifications and characteristics may be added with explained semantics; this is not a closed enum. Detailed extension-to-LVL1 mapping remains open; do not force a legacy network-prefix scheme.
- For equipment-interface signals, select EQNAME from eq.EQNAME and ITEMNAME from eqio.IOPROP for that equipment type. Resolve via eq.EQTNAME → eqtype.EQTNAME → eqtype.EQTID → eqio.EQTID. Derive EQID, EQDESCR, EQTNAME, WCNAME from eq using EQNAME (WCNAME only when supplied); ITEMDESCR from eqio.IODESCR. No manual overrides. This does not make WCNAME mandatory in eq. Reserves without a role may leave equipment links and derived fields empty. The old example selected by EQID; the new contract selects by EQNAME. Do not claim source formulas have been migrated.
- For an equipment signal, `EQNAME` identifies the sole owner of the CM LVL1 variable and `ITEMNAME` defines its role in the owner's interface. Specify additional consumers in project code. Do not duplicate the `tag` row or add fields for these consumers. If automatic generation of these links becomes necessary, their representation in master data can be agreed separately. For task selection, inherit `eq.TASKID` via the owner.

SCALE is an agreed optional tag field for both analog scaling and discrete inversion. Do not introduce a separate inversion field as part of this contract. It describes variable-specific conversion, so variables reading one input may have different settings. Blank means use the relevant type/implementation defaults. One parenthesized range such as (0..100) sets the engineering range and retains the default raw range. Two parenthesized ranges explicitly set both ranges in the agreed legacy order: (raw minimum..raw maximum)(engineering minimum..engineering maximum), for example (0..10000)(0..100). The value -1 means inversion for both DI and DQ. Do not generalize the current generator's truthiness check into the contract. Agreement on these rules does not prove a specific generator implements them all.

PRCINOUT is a source-example service field excluded from the new tag contract, including optional fields. Do not propose it as an optional tag column or leave its inclusion pending. This does not authorize deleting the original project column.

OWNR is explicitly excluded from the new tag contract, including optional fields. DEBUDESCR, UNIT, CMID, LNK and TAGCOMMENT are also explicitly excluded from the general tag contract, including optional fields. Projects may add work marks, comments and other metadata under the extensibility rule without prescribed column names. Do not confuse the exclusion of tag.UNIT with the separately pending eq.UNIT.

Agreed shared-channel policy:

Current PFw uses channel bindings established during application preparation; dynamic runtime channel mapping/rebinding is not part of this version. Input channels are non-exclusive resources: multiple LVL1 variables may read the same input without exclusive acquisition by one consumer (resource-use terminology of ISA-88). This does not allow multiple independent physical-output writers or reinstate legacy channel rebind services. Value forcing is not channel rebinding.

1. Inputs may feed several distinct LVL1 variables, each with a unique tag, independent processing settings and equipment link where needed. Repeated input bindings are not automatically errors.
2. Each physical output has one writer. Only the owner of a CM LVL1 output controls it and supplies its process setpoint `V`. Other consumers, including those in other tasks, may read exposed fields and send permitted commands but cannot set `V` themselves.
3. Count channels by unique hardware points (STN + MODNAME + CHNAME within the defined interface), variables by unique tags. CHTYPE differences do not alone create separate channels. No extra reserve record is needed for a channel already covered by working variables.
4. Surface shared bindings and check consistency of shared channel characteristics. Variable-specific scaling/filtering/inversion can differ according to the contracts; do not silently overwrite contradictory channel metadata.

All bindings of the same hardware point must have the same CHTYPE. Conflicting values are a masterdata consistency error; resolve the conflict for trustworthy per-class occupancy. Do not count the point in multiple budget classes or treat the differing classifier as creating another channel.

Do not require tag to cover the entire available I/O inventory and do not recommend filling it with reserve records as an optional budgeting method. Budget and free-channel accounting are proposed in devs, with capacity derived from device types/configuration. A free channel is an available point with no variable binding in tag. Any binding, including a reserve record or a variable with no EQNAME, occupies it; repeated input bindings count once. Values and current ENBL do not affect this count. Optional devtp.DICNT, DQCNT, AICNT and AQCNT are agreed type capacities, obtained by devs through MODTYPE. Budget currently covers DI/DQ/AI/AQ only; network budgeting is deferred. A capacity of 0 means no channels of that class; a blank capacity means unspecified, not zero. Do not compute a free-channel count for a class whose capacity is unspecified or substitute zero for that result. For configurable channels, the project developer currently chooses capacity accounting; manual entry of actual capacity is allowed. No universal formula, mandatory devs override fields, override precedence or separate type per configuration is prescribed. For known capacity, the remaining balance is capacity minus distinct occupied hardware points of that class. Occupancy exceeding capacity is a masterdata consistency error; retain the negative balance rather than clamping it to zero. A negative balance expresses over-allocation, not a physical free-channel count. Error display is implementation-specific. Optional calculated devs.DIFREE, DQFREE, AIFREE and AQFREE are agreed remaining-balance fields for DI, DQ, AI and AQ respectively. Compute them under these rules rather than entering balances manually, including when configured capacity is entered manually. Spreadsheet formula implementation remains unspecified. Validate needed bindings before code formation, not coverage of every unused channel. Count distinct bound hardware points independently of tag row count; repeated input bindings count once. Existing reserve-variable semantics do not impose creating them for every free channel. This supersedes the former full-budget-in-tag rule.

Different technological roles may be represented by distinct LVL1 variables with unique TAGNAME values and their own equipment links, reading the same input point. Count that point once. Repeated complete STN+MODNAME+CHNAME bindings may be highlighted as a warning, not automatically an error; preserve the separate output-writer and CHTYPE consistency rules. Do not claim this requires additional fields or duplicate TAGNAME values. Human Google Sheets formula example: masterdata/channel_budget_sheets_uk.md, using COUNTUNIQUEIFS per fixed station/module/class and conditional formatting for repeated full hardware points. The example uses illustrative column positions and bounded ranges; it has not been deployed or tested in a cloud sheet. These agreed fields and rules do not by themselves prove complete code readiness.

N is explicitly excluded from the new tag contract, including optional fields. Numeric program ID is derived from TAGNAME and can be calculated in tools/reports for reconciliation and collision checks without an input column. Its computation is not required to occur inside the PLC; tools may supply it. Renaming may change ID and requires dependency coordination. Migration needs checks of existing ID consumers; do not delete original project data solely from this contract decision. This explicit tag decision does not settle N in other worksheets.

Mandatory fields of the remaining tables, detailed value formats and relationship constraints remain under discussion. Concrete LVL2 types belong to applications or additional libraries, not a fixed core catalog. Keep runtime states, commands, step numbers, accumulated execution time, statistics and current resource ownership distinct from masterdata definitions and settings.

A device/interface-level optional local/network access attribute in devs is under discussion. Its name, exact semantics and effect on CHTYPE are not agreed; do not infer a new field or remove existing channel classification rules. Placement/access can differ for instances of the same devtp type.

The developer defines local/network classification criteria for each project and documents them in its rules. PFw does not prescribe universal criteria or automatically classify remote I/O islands as network devices for this attribute.
