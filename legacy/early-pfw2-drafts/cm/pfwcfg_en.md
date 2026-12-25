# PFwCFG global variable 

[English](pfwcfg_en.md) | [Українська](pfwcfg_uk.md)




> Historical draft. This document does not define the current PFw2 contract; see the [main documentation](../../../README.md) for current rules.


## General description

The variable `PFwCFG` is intended for: 

- saving configuration parameters for the entire PLC
- saving `DUMMY` variables (blocks)
-  

Table 1. General description

| name      | type/bit  | descr                | note          |
| --------- | --------- | -------------------- | ------------- |
| TSKLSTNMB | UINT      | number of tasks - 1  |               |
| ANMB      | UINT      | number of the last zone | 0 - one zone |
| TMPDIVAR  | DIVAR_CFG |                      |               |
| TMPAIVAR  | AIVAR_CFG |                      |               |
| TMPDOVAR  | DOVAR_CFG |                      |               |
| TMPAOVAR  | AOVAR_CFG |                      |               |
