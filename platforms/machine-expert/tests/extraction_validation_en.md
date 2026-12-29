# Machine Expert library 0.1.0 extraction verification

[English](extraction_validation_en.md) | [Українська](extraction_validation_uk.md)

Date: 2026-12-27 UTC. Checked the [extracted library](../library_en.md) in the repository working copy. The [machine-readable record](extraction_validation.json) contains environment, exact time, results and whole-import SHA-256. Source export was read without modification; its private location is not a package-build dependency.

Table 1. Actually executed offline checks

| Check | Result |
| --- | --- |
| Source equivalence | 47 objects: 23 DUTs, 23 POUs, SYS GVL; declarations, fields, bodies, comments and native object metadata match |
| Algorithm changes | 0; whole-package header and export selection are assembled separately from objects |
| Local dependencies | Types, calls and SYS.PLCCFG accounted for; 5 external types and 4 system calls listed explicitly |
| Derived outputs | 51 files match sources: whole XML, 47 separate ST files, combined ST and 2 indexes |
| Automated checks | 10 tests, 0 errors, 0 failures |

Commands from repository root:

```powershell
python platforms/machine-expert/tools/build_library.py --check
python -m unittest discover -s platforms/machine-expert/tests -p test_library.py -v
```

Checks cover whole-import contents without plant configuration, object equality with component XML, complete ST declarations/bodies, DUT dependency order and XML/text field consistency. Negative scenarios detect missing types, helpers or global context and changed field order. Comments/strings do not create false call dependencies.

Separately executed `extract_library.py --source <provided-export> --verify-only`; 47 objects match supplied source. Normal builds and the ten tests do not require that export.

## Result limits

No IDE was started. Machine Expert/CODESYS import and compilation, system-library installation, runtime execution and the complete example were not verified. Tests establish extraction integrity, not PLC algorithm execution. Known source-code deviations from current contracts are preserved. Record subsequent actual checks separately.
