# Control Expert artifact inventory

[English](artifacts_en.md) | [Українська](artifacts_uk.md)

The original files target the earlier parameterized `PLCFN` DFB. Do not import them over the new core. The shared name `PLC_HMI` does not imply a matching layout. See the [plan](plan_en.md) for the new design.

Table 1. Earlier artifacts and reuse limits

| File | Status and purpose |
|---|---|
| [`PLC_ALM1.xdd`](src/ddt/PLC_ALM1.xdd) · [`PLC_CFG.xdd`](src/ddt/PLC_CFG.xdd) · [`PLC_HMI.xdd`](src/ddt/PLC_HMI.xdd) · [`PLC_STA.xdd`](src/ddt/PLC_STA.xdd) · [`PLS.xdd`](src/ddt/PLS.xdd) | Legacy DDTs. Compare types, nesting and sizes against TASK and AREA before reuse. |
| [`PLCFN.xdb`](src/dfb/PLCFN.xdb) · [`PFw2_Main.xst`](src/sections/PFw2_Main.xst) | Scaffold 0.01 and MAST call. Import and build confirmed only for the old interface. |
| [`PFw2_Clock.xst`](src/sections/PFw2_Clock.xst) · [`PLCFN_FAST.xst`](import/PLCFN_FAST.xst) | Auxiliary FAST clock. Verify period, drift and rollover with the new TASKFN. |
| [`PLCFN.xst`](import/PLCFN.xst) | Version 0.02 with algorithm. XML checked. Build unconfirmed for this export. |
| [`PFw2.STA`](tests/plcfn_agent/PFw2.STA) | Project archive in the test agent directory. ZIP integrity checked. Verify program version and correspondence to exports on a separate copy. |
| [`Control.st`](tests/plcfn_agent/Control.st) · [`Test_Command.st`](tests/plcfn_agent/Test_Command.st) · [`Publish.st`](tests/plcfn_agent/Publish.st) | Previous agent ST sections for command transport. Adapt bindings to the new core. |
| [`build_import.py`](tests/plcfn_agent/build_import.py) · [`PLCFN_TEST_AGENT.xst`](tests/plcfn_agent/PLCFN_TEST_AGENT.xst) | Agent generator and import. The generator overwrites XST. Equivalence to the corrected bench version is unverified. |
| [`opcua_test.py`](tests/plcfn_agent/opcua_test.py) · [`opcua_config.example.json`](tests/plcfn_agent/opcua_config.example.json) · [`requirements.txt`](tests/plcfn_agent/requirements.txt) | OPC UA client, sample configuration and dependencies. Verify symbols and types before connecting. |
| [`test_opcua_client.py`](tests/plcfn_agent/test_opcua_client.py) | Offline client protocol tests. These do not execute PLC code. |

From `tests/plcfn_agent`, run `python -B -m unittest test_opcua_client`. The separate [previous bench report](tests/plcfn_agent/validation_en.md) covers one command transport run with six internal checks. The new [scenarios](tests/acceptance_en.md) await execution.
