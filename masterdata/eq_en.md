[masterdata PFw](README_EN.md)

# eq — specific equipment

[English](eq_en.md) | [Українська](eq_uk.md)

> **Deferred.** Final agreement on [the scope of master data and generation](README_EN.md) is pending.

Table table represents specific equipment objects. One line connects the technological designation of the object with its engineering name, description and type. Additional information may describe the property's ownership, characteristics, equipment, and documentation.

## Mandatory fields

Table 1. Agreed mandatory fields `eq`.

| field | Contents |
| --- | --- |
| `EQID` | Technological designation of the position according to the diagram or documentation |
| `EQNAME` | Symbolic engineering name of a specific object |
| `EQDESCR` | Human-readable description of the object and its purpose |
| `EQTNAME` | Reference to the human-readable name of the type in [`eqtype`](eqtype_en.md) |

The detailed format of the designations and the rules for their uniqueness and management are still being clarified. The technological designation `EQID` should be distinguished from the symbolic name `EQNAME` and the numerical identifier of the software object.

`EQTNAME` is selected only from the existing values ​​of `eqtype.EQTNAME`. An arbitrary name without a corresponding type entry is not allowed. This is a directory of application equipment types, not an assumption of a ready-made fixed catalog LVL2 in the framework.

## Operator area assignment

`AREA` is part of the baseline design and remains untested. Configure at least one area. Assign `AREAID` explicitly only at Unit level or above. A blank value inherits the parent area. With no inherited value use `AREAID = 0`. An explicit zero overrides a parent's assignment. For example, a Unit under a Process Cell with `AREAID = 2` can explicitly belong to area 0. With `3` areas the valid indices are 0, 1 and 2. Each object belongs to one area. Lower levels, including CM LVL1, inherit the owner's area.

## Task selection for code generation

A single-task project can omit `eq.TASKID`. All calls then belong to the default task.

### Multitasking considerations

**Note.** This untested design covers cyclic and periodic tasks only.

The optional `eq.TASKID` field selects the task in which to place the equipment handler call during code generation. A missing column or blank value defaults to `0` (the main task). Values `1…65535` identify other tasks by their `TASK_CFG.ID` within the physical PLC. Do not add `TASKID` to equipment runtime structures.

During code generation, CM LVL1 inherits its owner's task through `tag.EQNAME`. Additional consumers do not affect task selection. Do not add a separate `TASKID` field to `tag`. PFw2 multitasking is a theoretical design and has not been tested in practice.

## Numeric identifier of the software object

The `N` field has been removed from the `eq` contract, including additional fields. The numeric `ID` of the program object is derived from `EQNAME` and does not require a separate output column. It can be calculated in the validation tools or report for reconciliation and collision checking. Renaming changes the hash regardless of whether it was stored in the table.

Check generated `ID` values within each physical PLC, across all tasks and areas. CM LVL2 and higher equipment share one namespace. All CM LVL1 types share a second namespace. The same value may occur in different namespaces or on different controllers. When combining data, include the PLC identity and distinguish namespaces where needed.

[The ID contract](../general/object_data_and_exchange_EN.md) reserves `ID = 0` for equipment and process variables. Reject a zero hash or a collision in the same namespace during generation. Report the PLC, namespace, ID and affected names. Never renumber automatically. A rename changes the hash. Zero remains valid for `TASK_CFG.ID` and `AREAID`.

The location of the hash calculation is not defined by this contract. For example, it might be calculated by the application preparation tool and passed to the handler as `ID`. Do not assume that it is necessarily calculated by PLC itself. This decision applies to the new contract `eq`; porting to existing applications requires validation of their ID consumers. The status of columns of the same name in other tables is considered separately.

## Links to documentation

It is recommended to add a field with a reference to the documentation of a specific instance of equipment, for example `DOC`. It can lead to a description of the configuration, application features or other documentation of this particular object. Documentation can be Google Docs or PDF in Google Drive, as well as other documents available to project participants. It is advisable to associate the general description of the type with the entry in `eqtype`, and the specifics of the instance with the entry in `eq`. Participants who need the documentation must have access to it. The field remains additional.

## Additional fields of the original example

An optional by field can be added for notes during development and debugging [the general rule of working marks](README_EN.md#expanding-the-composition-of-the-fields). The project developer chooses the name and format; checkmark is not the current state of equipment during program execution.

The rest of the column names of the project example are preserved below as a basis for further discussion. They are not included in the agreed mandatory set. Their availability, conditional binding, exact semantics and value format are still being negotiated; grouping in a table does not establish a new contract for these fields.

Table 2. Additional fields `eq` for further clarification.

| fields | Subject of clarification |
| --- | --- |
| `WCNAME` | Belonging to the work center |
| `EQLVL`, `S88NAME` | Object classification and coordination with the Equipment model |
| `ISLOGIC` | Difference of the independent control object from other items in the list |
| `PWR_kW`, `ECUR_NOM_A`, `MXSPEED_rpm` | Power, rated current and speed characteristics |
| `ACC`, `DEC`, `MINFRQ_Hz`, `SCALEMX_A` | Drive and scaling parameters; units and applicability need clarification |
| `INITPARA`, `TMPPRG` | Initialization and auxiliary project information; the exact content is being clarified |
| `EQCOMMENT`, `NOTE` | Comments and notes |
| `PAGECONTENT`, `EQIMG` | Presentation of the object and image; the format is being refined |
| `UNIT` | The value and difference from other fields of belonging need to be checked; do not automatically identify with Units of Measure or the Unit role |
| `MODEL`, `BRAND` | Model and manufacturer |
| `ROTEDESCR`, `MANBEH`, `CLNBEH` | Project descriptions and behavior; the exact semantics is clarified, the spelling of `ROTEDESCR` is retained from the example |
| `DOC`, `PID` | `DOC` is a recommended additional reference to the instance documentation; `PID` — compliance with technological schemes, the format is still being clarified |
| `CAPCITY`, `SIZE` | Capacity or performance and dimensions; the content and units are clarified, the spelling of `CAPCITY` is retained from the example |
| `PWR220`, `PWR380`, `PWRCTRL`, `DISTRIB` | Power supply and distribution; exact values and rules of use are being clarified |

The need for an additional field should not be justified only by the presence of a field of the same name in the program structure. For each field, it is necessary to specify the content, applicability and method of communication with other data. The parent object field and sharing relationships are not yet established by this document.
