# ST Style for Machine Expert

Use the existing project style unless changing it is necessary for correctness.

For bits in `WORD`, `DWORD`, and similar bit-addressable values, direct dot access is allowed when supported by the project environment and used in the existing code:

```st
useLOLO := PRM.0;
useLO   := PRM.1;
useHI   := PRM.2;
useHIHI := PRM.3;
```

Prefer dot access for static parameter bits when it is clearer than masks such as `(PRM AND 16#0004) <> 0`.

In this Machine Expert context, do not put a standalone semicolon after final block constructs such as `END_IF`, `END_CASE`, `END_FOR`, or `END_WHILE`. Such a semicolon is treated as an empty instruction. Keep semicolons after normal ST instructions inside constructs.

When editing generated PLCopen XML, prefer changing the generator or source data rather than hand-editing generated outputs, unless the user explicitly asks for a temporary/generated artifact.
