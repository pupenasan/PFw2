# Interaction between levels

[English](hierarchy_EN.md) | [Українська](hierarchy.md)

## From channel to process variable

[Device](device_model_EN.md) describes hardware and interfaces. The [CM LVL1](../cm/lvl1_en.md) handler reads an input or generates an output and processes channel quality. PFw2 has no separate CM LVL0.

## Owner and consumers

Each process variable has exactly one owner. A CM LVL2, EM, Unit or work center such as a Process Cell can own it directly. A level sensor belonging to a Unit needs no intermediate CM LVL2. A Unit uses the drive's interface for functions belonging to the drive.

The owner controls participation in process logic and accounts for faults. Other consumers may read exposed fields and send permitted commands. Only one consumer controls an output. Disabling participation through `ENBL` preserves ownership and basic signal processing.

See the [equipment model](equipment_hierarchy_EN.md) for relationships, shared use and group control.

## Forcing

Use the interface provided for the signal type. `VARHMI` serves diagnostic displays and is not normally exposed directly to SCADA. See [addressed commands](../cm/eqcmd_to_var_en.md).

For a discrete signal the owner can set `STA.V` and assert `STA.SET` for one scan. For a numeric signal, set `V` and assert `STA.SET`. A service buffer may also deliver `MIN` and `MAX` where supported.

Place forcing controls where operators need them. Define access to HMI values and bits explicitly, taking account of data direction and call order.
