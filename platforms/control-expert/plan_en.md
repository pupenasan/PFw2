# PFw2 implementation plan on Control Expert

[English](plan_en.md) | [Українська](plan_uk.md)




The agreed direction of work from 2026-11-25. The Control Expert project is called **PFw2**. The agent performs implementation, compilation and tests on a virtual machine; the Control Expert editor with the working project must be visible to the author. We work in iterations: implementation → compilation → runtime check → fixation of the result.

1. **Environment preparation — performed 2026-11-25.** Project `PFw2` already created by the author was used; the author has enabled Data dictionary. Checked VM, Control Expert 16.4, engineering MCP, compilation (0 errors, 0 warnings), transfer to local simulator, RUN and reading via OPC UA MCP. The author confirmed the visibility of the editor. [Inspection protocol and limits](../../tests/control_expert_environment_en.md). Test records through OPC UA have not yet been tested; a separate list of allowed test variables is required before the relevant scenarios.
2. **Platform Solutions - Fixed 2026-11-25.** [Implementation description](implementation_en.md): DDT/DFB, result via output, object memory, initial time adapter, order MAST and component import files. Compilation and runtime verification of the components themselves belong to the following stages; the accuracy of the time adapter has not yet been confirmed.
3. **PLCFN - Started.** Created [DDT, shell DFB and instance](src/README_EN.md); import and compilation checked 2026-11-25. The service algorithm has not yet been implemented. Next, implement services and check startup, restart, pulses, counters, diagnostics, and overflow.
4. **LVL1.** Sequentially implement discrete, analog and numerical variables with common dependencies; check quality, filters, scaling, forcing and dummy.
5. **Common components of LVL2.** Implement kernel, state machine, commands, ACK, signal representation and aggregation PLC.
6. **Parametric and service exchange.** Check addressing, read/write, checksum and rejection of incorrect requests.
7. **Examples LVL2.** Discrete valve, control valve, agitator drive; normal modes, failures and recoveries.
8. **Library Kit.** Check import into clean project, integration and prepare deployment instructions.

Code, import files, and platform descriptions are placed in this directory. Detailed procedures and protocols — in [tests](../../tests/README_EN.md). Machine addresses, local paths, sessions, and work records remain in the non-public local context of the project. Separately, we fix the compilation, actually executed runtime tests and unresolved limitations.
