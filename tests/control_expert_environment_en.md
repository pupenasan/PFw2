# Control Expert: PFw2 environment verification

[English](control_expert_environment_en.md) | [Українська](control_expert_environment_uk.md)




## Purpose and conditions

Establish initial readiness of engineering access, compiler, simulator and symbolic reads for the [PFw2 platform implementation](../platforms/control-expert/README_EN.md). This checks the bench before library-component development. It uses the author's `PFw2` project and a local simulator; a physical PLC is outside this report's target.

## Procedure and criteria

1. Verify VM identity, SSH access, MCP initialize/tools/list and the Control Expert version.
2. Open the agreed project, check Data dictionary and perform a full build. Criterion: `built_ok`, 0 errors and 0 warnings.
3. Save the project, explicitly select the local simulator, connect and transfer the application. Criterion: `connected_equal`, `pc_equals_plc=true`.
4. Run the application in the simulator. Criterion: `plc_state=run` with application equality unchanged.
5. Verify that the OPC UA alias targets this simulator; establish a secure session, browse symbols again after transfer and read available elementary fields. Criterion: actual responses with `Good` status.
6. Confirm that the author can see Control Expert with the project. A successful API call without visibility confirmation is insufficient.

## Report dated 2026-11-25

Table 1. Actual bench-preparation results.

| Check | Result |
| --- | --- |
| Engineering access | SSH and Control Expert MCP 0.9.0 work |
| Platform | Control Expert V16.4; project CPU M580 BME P58 3040, catalog 04.60 |
| Data dictionary | Enabled by the author; `true` read through MCP |
| Full build | `built_ok`, 0 errors, 0 warnings |
| Saving | Author's STU saved through MCP |
| Transfer and execution | Local simulator: `connected_equal`, `pc_equals_plc=true`, `run` |
| OPC UA | MCP 0.6.0; Server Expert 2.1, build 4904.2; secure session, server `Running` |
| Data reads | Service values and two application diagnostic-structure fields read with `Good` status |
| Editor visibility | Confirmed by the author after reporting a missing window |

## Result limits

Initial preparation is complete. PFw2 components have not yet been implemented or functionally tested on Control Expert. Reading diagnostic fields in the simulator does not establish correct diagnostics of physical hardware.

OPC UA MCP operates in observation mode. Value writes and subscriptions were not checked in this report. Before controlled-input tests, configure a restricted writable test-node list and verify write/read on those particular nodes.

Technical addresses, local paths, backups and raw MCP responses remain in the project's local context.

## Additional PLCFN scaffold check — 2026-11-25

Five DDTs (`PLC_STA`, `PLC_ALM1`, `PLS`, `PLC_CFG`, `PLC_HMI`), DFB `PLCFN` with IN_OUT PLC/PLCHMI parameters, and ST section `PFw2_Main` were imported into the author's PFw2 project. list_variables confirmed `PLC : PLC_CFG`, `PLCHMI : PLC_HMI`, `PFW_PLCFN : PLCFN`.

A full build checked the DFB Services section and MAST call: `built_ok`, 0 errors, 0 warnings. The STU was saved. The author separately confirmed seeing PFw2 on the VM; the agent performed no visual actions.

This verifies the structure and binding of the [source components](../platforms/control-expert/src/README_EN.md), not PLCFN behavior: its algorithm still consists only of a comment. This additional step did not transfer the new version to the simulator or issue RUN/STOP commands or runtime writes.
