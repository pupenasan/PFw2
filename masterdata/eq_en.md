[masterdata PFw](README_EN.md)

# eq — specific equipment

[English](eq_en.md) | [Українська](eq_uk.md)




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

## Numeric identifier of the software object

The `N` field has been removed from the `eq` contract, including additional fields. The numeric `ID` of the program object is derived from `EQNAME` and does not require a separate output column. It can be calculated in the validation tools or report for reconciliation and collision checking. Renaming changes the hash regardless of whether it was stored in the table.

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
