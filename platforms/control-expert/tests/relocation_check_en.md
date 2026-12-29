# Verification of Control Expert test relocation

[English](relocation_check_en.md) | [Українська](relocation_check_uk.md)

Date: 2026-12-26. Checked relocation from root `tests/` to `platforms/control-expert/tests/` in the repository working copy with uncommitted changes. This was a local file-organization and client check, without running Control Expert or accessing a PLC.

- `python -m unittest discover -s platforms/control-expert/tests/plcfn_agent -p test_opcua_client.py` passed: 12 tests, 0 errors.
- Confirmed unchanged contents for 9 relocated non-Markdown artifacts tracked in HEAD, ignoring CRLF/LF differences. These include ST, XST, Python, the example configuration and dependency list.
- Checked local Markdown-link targets in changed documentation and platform descriptions; no missing targets were found.

Success does not validate XST import or execution. The earlier [command-transport PASS](plcfn_agent/validation_en.md) retains its own conditions and limitations. Relocation did not change PLC algorithms or verification status.
