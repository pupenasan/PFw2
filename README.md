# PFw2

PFw2 (PACFramework V2) is a set of rules, recommendations, data structures, and software components for developing PLC/PAC application software. In this repository the current machine-readable PFw2 rules are maintained as a Codex skill.

## Current Sources

- `codex-skills/pfw2-development` - current source copy of the reusable Codex skill. Update this first when changing general PFw2 rules, then sync it to `C:\Users\OleksandrPupena\.codex\skills\pfw2-development`.
- [PFw2_guide_UA.md](PFw2_guide_UA.md) - Ukrainian human-readable guide to PFw2 architecture and implementation rules.
- `PFw2_changes_from_PACFramework_UA.md` - current Ukrainian summary of key PFw2 differences from classical PACFramework, if present in the working tree.
- `cm/plcfn_uk.md` - PLC-level notes. Treat as a working/historical document until it is reconciled with the current one-task PFw2 implementation and the Codex skill.
- `general/` - working notes for general mechanisms such as buffers and FSM.

## Legacy Material

`legacy/early-pfw2-drafts` contains older PFw/PFw2 draft documents. They are kept for migration context and to explain why older scripts or structures were created, but they are not current PFw2 rules.

In particular, documents that describe `LVL0`, channel maps, old `AIVARHMI`/`AIVARCFG` HMI models, `MODULES/CH`, or the old `TASK` model must not override the current PFw2 rules in `codex-skills/pfw2-development`.

## Related Project

The active seed plant generation project references this repository from:

`C:\san\Projects\simple energy насін завод\scripts\AGENTS.md`
