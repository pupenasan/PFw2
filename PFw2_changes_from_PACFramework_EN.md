# PFw2: key changes relative to the classic PACFramework

[English](PFw2_changes_from_PACFramework_EN.md) | [Українська](PFw2_changes_from_PACFramework_UA.md)




## Purpose of the document

PFw2 does not establish a fixed list of LVL2 object types. The composition of types and their subject behavior is defined by a specific application, implementation library, or industry standard. They are common [principles of construction and interaction of LVL2](cm/lvl2_en.md); the listed equipment types are examples, not a mandatory directory of the framework.

This document describes the architectural principles and rules of PFw2, which differ from the classic PACFramework. The document is intended for AI agents (Codex, ChatGPT, Claude, etc.) and developers who generate or maintain PFw2 code.

---

# 1. General principles

## 1.1. PFw2 is not compatible with PFw1

Backwards compatibility is not the goal.

Allowed:
- complete replacement of old mechanisms;
- review of architectural solutions;
- waiving the historical limitations of the PACFramework.

---

## 1.2. Masterdata is the source of truth

In PFw2, the source of truth is masterdata.

Based on them, the following are generated:
- I/O mapping;
- basic structures;
- equipment configuration;
- navigation;
- documentation;
- IoT models.

PLC should not duplicate information already in masterdata.

---

## 1.3. AI-first architecture

The architecture should be understandable to AI agents.

All rules must be formalized in the form of text documents within the project.

---

## 1.4. The LVL2 framework and specific type library are separated

In the library implementations of PACFramework v1, along with common mechanisms, typical handlers of executive mechanisms, in particular drive and valves, were supplied.

**PFw2 does not contain a ready-made list of specific LVL2 types as a mandatory part of the framework.** The framework defines the common principles of construction and interaction of objects, their common data and mechanisms. Equipment types with the required interfaces and behavior are developed for the application; ready-made implementations can be supplied in an additional library.

So, using PFw2 does not mean choosing equipment from a ready-made skeleton catalog. If there is an additional library, its types can be reused after checking the appropriateness of the task. The described patterns and types from the implementation examples are not a ready-made PFw2 library. Common rules are given in [description CM LVL2](cm/lvl2_en.md).

---

# 2. Rejecting LVL0

## Was in PACFramework

I/O → LVL0 Channel → LVL1 Variable → LVL2 Equipment

LVL0 provided:
- abstraction I/O;
- forcing;
- dynamic mapping;
- PLC Map;
- search for free channels.

## In PFw2

I/O → LVL1 Variable → LVL2 Equipment

LVL0 is missing.

### Consequences

Deleted:
- channels;
- PLC Map;
- Dynamic Mapping;
- channel budget.

Saved:
- forcing at the LVL1/LVL2 level.

Redundancy is implemented through reserve variables.

---

# 3. Identification of objects

## 3.1. CLSID missing

PFw2 does not use `CLSID` as a universal class identifier. Residual historical procedural declarations in the template do not set this rule for equipment.

The class is defined by:
- object type;
- data structure;
- configuration;
- bit signs.

---

## 3.2. Hash-based ID

For equipment and variables, the following is used:

ID = HASH(ObjectName)

where ObjectName is the symbolic name of the object.

### Rules

- ID is generated automatically.
- Renaming the object changes ID.
- Manual assignment of ID is not used.
- ID is a derivative of the name.

### type

ID has type UDINT (32 bits).

Hashing does not guarantee uniqueness: the exchange set needs to be checked for collisions. `ID` does not encode the parameter type or scheme; mapping index LVL1 is a separate addressing method.

---

# 4. Buffer exchange

## Concept

A buffer is a data transport.

The buffer is not owned by the client.

The buffer does not contain session state.

---

## 4.1. Local copy in SCADA

After reading, the data is copied to the local database SCADA.

The buffer is not held by the client.

SCADA works mainly with local copy.

---

## 4.2. REQID

REQID is used as:

- transaction identifier;
- version number;
- update token.

The verified `EQ_BUF` uses fields `REQID` and `RESPID`. When reading, PLC writes to `RESPID := REQID` after filling in the data and calculating the hash. The client checks for `REQID = RESPID`, the expected `ID`, and the hash. The difference between the marker and the local one reveals a different version; it does not prove chronological novelty after restarting or rotating the counter.

For a record, the handler checks the command, `ID` match, `REQID <> RESPID` inequality, and hash. Reading and writing have different acceptance conditions.

---

## 4.3. HASH

The buffer contains HASH useful data.

Before accepting the data, it is necessary to check:

HASH_RECEIVED == HASH_CALCULATED

---

## 4.4. Commit After Validation

Data acceptance procedure:

1. Check REQID.
2. Check HASH.
3. Consistency check.
4. Commit.

If any check is not passed, the data is rejected.

---

# 5. Technological variables (LVL1)

## New role LVL1

LVL1 is no longer an independent HMI object.

LVL1 is an internal implementation of LVL2.

---

## Basic functions of the LVL1

Allowed:

- scaling;
- filtration;
- inversion.

---

## It is forbidden to include in the basic LVL1

- alarm;
- prescription settings;
- specific algorithms;
- project extensions;
- technological logic.

---

## alarm

All technological alarms are implemented on LVL2 and above.

LVL1 should not generate technological alarms.

---

## forcing

forcing must be done through the equipment interface (LVL2), not through a separate variable interface.

---

# 6. CFG and HMI

## Separation of models

The purpose of the data and the method of access to it are considered separately. The main explanation is given in the document ["Object data, configuration and external exchange"](general/object_data_and_exchange_EN.md).

### Internal data CFG

`*_CFG` can contain current values, states, commands, configuration parameters, statistics, and algorithm working memory. The historical name does not mean that all these fields are settings or should be stored in persistent memory.

### Operating interface HMI

The suffix `HMI` reflects the primary application for SCADA/HMI. This same agreed interface is also used by other external clients, such as IoT gateways and integration applications.

`*_HMI` is a compact external contract for continuous monitoring and management. It contains the required values, states, modes, alarms, and commands, and if necessary, an identifier or selected options. The entire runtime state of PLC is not copied to it.

### parameter exchange as needed

Settings are transferred via a buffer with a local copy to the client and a separate request to apply changes. Service diagnostics has its own interfaces; the diagnostic current value does not become a configuration. Statistics, identity, and internal memory also have separate semantics.

---

## HMI-model

HMI must not repeat the internal structure of PLC.

HMI is a separate exchange contract.

It should be:

- compact;
- stable;
- platform independent.

---

## Minimize HMI

Before adding a field to HMI, you must check:

"Does the operator or an external system need it?"

If not, the field should not enter HMI.

---

# 7. Communication model

PFw2 explicitly separates:

- Data Model;
- Communication Model;
- HMI Model.

The communication model may differ significantly from the internal model of the PLC.

---

# 8. Architectural priority

The center of the architecture is equipment (LVL2).

Not channels.
Not variables.

The equipment itself is the main object of the system.

LVL1 exists only for signal processing and isolation of LVL2 from the specific implementation of I/O.

---

# A brief summary

PACFramework:

LVL0 → LVL1 → LVL2

PFw2:

I/O → LVL1 → LVL2

Where:
- LVL0 missing;
- LVL1 is maximally simplified;
- LVL2 is the main object;
- ID are generated from HASH(ObjectName);
- buffer is data transport;
- SCADA works with local cache;
- alarm are implemented on LVL2+;
- CFG and HMI are separated;
- masterdata is the source of truth.
