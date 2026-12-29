[masterdata PFw](README_EN.md)

# eqtype — types of equipment

[English](eqtype_en.md) | [Українська](eqtype_uk.md)

> **Deferred.** Final agreement on [the scope of master data and generation](README_EN.md) is pending.

Table table describes the types of equipment to which specific objects belong. One line represents one type: its symbolic identifier, human-readable name, and purpose. Specific types are chosen for the application; this table does not establish a ready-made catalog of types or the availability of their software handlers.

## Mandatory fields

Table 1. Agreed mandatory fields `eqtype`.

| field | Contents | requirement |
| --- | --- | --- |
| `EQTID` | Character type identifier | Unique in directory, stable, suitable for program identifiers |
| `EQTNAME` | Human-readable type name | Unique in the directory; in the current tabular representation is used to communicate with equipment |
| `EQTDESCR` | Type assignment description | Explains which equipment the type represents; complements the short title |

## Optional fields

`LVL` and `PRFX` are not included in the mandatory set. `LVL` may contain a reference classification, but its permissible values ​​and rules of application still require a separate definition. `PRFX` can help generate instance names; the presence of an already given name does not require a prefix as a separate mandatory field.

`N`, `DOC`, `COMMENT` and declaration template fields are also not included in the agreed mandatory set. This is not a requirement to remove them from existing project data.

## Links to documentation

It is recommended to add a field with a reference to the type documentation, for example `DOC`. It helps to move from writing a type to describing its purpose, interfaces, behavior, and usage. Documentation can be Google Docs or PDF in Google Drive, as well as other documents available to project participants. The link should lead to material of the appropriate type; participants who need it must have access to it. This is an additional field, not an extension of the mandatory set.

## Limits of agreement

`EQTID`, `EQTNAME`, `EQTDESCR` are the mandatory set. The full format of the values, the detailed identifier restrictions, and the rules for referencing from other tables are worked out later. Example-specific names and fields should not subtly extend this set.
