[masterdata PFw](README_EN.md)

# An example of channel accounting in Google Sheets

[English](channel_budget_sheets_en.md) | [Українська](channel_budget_sheets_uk.md)

> **Deferred.** Final agreement on [the scope of master data and generation](README_EN.md) is pending.

Multiple tags can refer to a single hardware point. For the budget, it is counted once, and repeated bindings can be highlighted as a warning. This is an example of formulas for agreed rules, not a requirement for column placement or new mandatory fields.

## Conditional arrangement of data

Table 1. Sheet columns `tag` in this example.

| Column | field |
| --- | --- |
| A | `TAGNAME` |
| B | `STN` |
| C | `MODNAME` |
| D | `CHNAME` |
| E | `CHTYPE` |

Table 2. Sheet columns `devs` in this example.

| Column | Contents |
| --- | --- |
| A | `STN` |
| B | `MODNAME` |
| C | Capacity `DI` obtained by type or specified according to project rules |
| D | `DIFREE` |

Line 1 contains headers. The data range in the example is lines 2–5000; it should be changed according to the sheet size. `CHNAME` is maintained as a consistent textual designation. Excellent records of the same designation must first be agreed according to the rules of the project. For a different arrangement of columns, references in formulas are adapted. The formulas are given with the argument separator `;`; another locale may require `,`.

## Remaining channels

In `devs!D2` you can use:

```text
=IF(OR(A2="";B2="";C2="");"";C2-COUNTUNIQUEIFS(tag!$D$2:$D$5000;tag!$B$2:$B$5000;A2;tag!$C$2:$C$5000;B2;tag!$E$2:$E$5000;"DI";tag!$D$2:$D$5000;"<>"))
```

The formula is copied down for other modules. For `DQFREE`, `AIFREE`, `AQFREE`, use the capacity of the corresponding class and replace the criterion `DI` with `DQ`, `AI`, `AQ`.

For fixed `STN` and `MODNAME`, the function counts unique non-empty `CHNAME`s, not tag strings. Therefore, three tags of one input occupy one channel. If there are no bindings, there are zero occupied channels; unknown capacity leaves the result empty. The negative remainder is not limited to zero and requires an indication of consistency error. The behavior of the function is described in [Google Help COUNTUNIQUEIFS](https://support.google.com/docs/answer/9584429?hl=en).

`CHTYPE` conflicts for one point must be resolved before classification. The balance formula is not a substitute for this check and for valid `CHNAME` checks.

## Highlighting of the common binding

For the range `tag!A2:E5000`, you can create a conditional formatting rule with a custom formula:

```text
=AND($B2<>"";$C2<>"";$D2<>"";SUMPRODUCT(($B$2:$B$5000=$B2)*($C$2:$C$5000=$C2)*($D$2:$D$5000=$D2))>1)
```

The rule compares the full point `STN` + `MODNAME` + `CHNAME`, without `CHTYPE`: a different classifier value does not create a new point. For example, a yellow fill indicates a "channel used by several tags" warning. Empty bindings are not highlighted, and identical channel names of different modules or stations do not match.

Repeating the binding itself is not an error for shared input reading. Conflicting `CHTYPE`s and multiple writers for one output remain separate violations that are not rescinded by a replay warning. Formulas are examples for adaptation; they have not yet been implemented and tested in the cloud table.
