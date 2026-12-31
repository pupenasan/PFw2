# Control Expert implementation tests

[English](README_EN.md) | [Українська](README.md)

> **Example scope.** The parameterized `PLCFN` and global `SYS.PLCCFG` belong to the earlier implementation. Its tests do not validate [separate task and coordinator services](../../../runtime/plcfn_en.md) with AREA.

This directory holds concrete procedures, test artifacts and actual verification results for the [Control Expert package](../README_EN.md). Shared criteria and platform-independent scenarios remain in the [general testing section](../../../tests/README_EN.md).

- [TASKFN, PLCFN and T1/T2 acceptance](acceptance_en.md) — new scenarios CE01–CE05. The remaining material describes the previous bench.
- [Environment](control_expert_environment_en.md) — setup, compilation, local simulator, OPC UA and actual results within recorded limits.
- [PLCFN testing](plcfn_control_expert_en.md) — platform plan and implementation approach; shared contract plan: [PLCFN](../../../tests/plcfn_en.md).
- [Test agent](plcfn_agent/README_EN.md) — ST sections, import, runners and client checks.
- [First execution record](plcfn_agent/validation_en.md) — command-transport PASS in the author-corrected project; complete reverse-export reconciliation remains pending.
- [Relocation check](relocation_check_en.md) — 12 local client tests after moving files, artifact and link checks; no PLC access.

Relocation does not change verification status. The existing PASS does not validate the whole package, unreconciled XST or other scenarios. Add whole-import and both shared-example deployment-route results after actual execution.
