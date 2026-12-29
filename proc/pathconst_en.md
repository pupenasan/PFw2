[PFw2](../README.md) > [procedural control](README_EN.md) > [List of entities](program_entities_en.md)

# PATHCONST — constants of routing mechanisms

[English](pathconst_en.md) | [Українська](pathconst_uk.md)

> **Deferred.** Final agreement on [the scope of procedural, recipe and coordination control](README_EN.md) is pending.

## Purpose and use

Common constants make visible agreements about contribution masks and the term of resource allocation. These should be distinguished with application codes of sources, receivers and route variants.

The material flow model is separated from the active phase algorithm. A path collects the states of its part of the circuit; the route connects the required paths. These objects are required where there is a self-contained aggregated state, route selection, or sharing, rather than for each physical site.

**Status.** Description of the available component; example tested by static analysis of export from 12 November 2026.

## Data and interface

Table 1. Common values ​​of the tested example.

| Constant | Type and value | Contents |
| --- | --- | --- |
| EXCL_NONE | WORD, 16#0 | All normal contributions are allowed. |
| EXCL_RMTREADY | WORD, 16#1 | Ignore RMTREADY this CM. |
| EXCL_AUTO | WORD, 16#2 | Disregard the remote/manual mode of this CM. |
| EXCL_STRTD | WORD, 16#4 | Disregard STRTD and STPD of this CM. |
| EXCL_ALL | WORD, 16#7 | A combination of the three exclusions rather than disabling all contributions. |
| ALLOC_TIMEOUT | UDINT, 1000 | The path allocation period in ms. |

## Behavior

PATH_AGGREQ_CORE reads masks, PATH_ALLOC_CTRL timeout. The values ​​SRC_*, DST_*, and ROUTE_* in the same container are application-specific domain codes; they are not a one-size-fits-all PFw reference.

## Application rules

Choose a timeout relative to the update cycle period and delays, rather than copying 1000 without evaluation. When changing the mask, check both operating states of STRTD/STPD. The reserve zero or special endpoint code must have the content described by the consumer.

## An example of implementation

The example reproduces the corresponding mechanism of the proven basis of Machine Expert. Comments shortened, design of ST agreed; technological names in adapted fragments are conditional. This text is not a compilation or execution protocol. Dependencies on types and services must be provided by the application.

```st
VAR_GLOBAL CONSTANT
    EXCL_NONE : WORD := 16#0;
    EXCL_RMTREADY : WORD := 16#1;
    EXCL_AUTO : WORD := 16#2;
    EXCL_STRTD : WORD := 16#4;
    EXCL_ALL : WORD := 16#7;
    ALLOC_TIMEOUT : UDINT := 1000;
END_VAR
```

## Features and limits

A shared container fragment is shown. Local source and sink IDs are not included in the portable set. The 1000 number is an implementation setting, not a regulatory requirement to provide the resource.

[Contribution CM](path_aggreq_core_en.md), [term control](path_alloc_ctrl_en.md).

## Checks

The criteria and procedures for this component are given in [the plan of inspections of procedural components](../tests/procedural_components_en.md). Integration scenarios — in [in general](../tests/procedural_control_en.md). Runtime checks were not performed during description preparation.
