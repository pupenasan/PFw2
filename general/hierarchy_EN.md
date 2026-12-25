# Interaction between levels

[English](hierarchy_EN.md) | [Українська](hierarchy.md)




## Interaction of LVL0 and LVL1
LVL0 is not available as a separate object in this version of PFw. The LVL1 communicates with the IO and PLC via the corresponding I/O and status diagnostic bits. 

## Interaction of LVL1 and LVL2
LVL2 subdues LVL1 and is responsible for its configuration. All idle variables are subject to PLC.
Configuration LVL1 through HMI is implemented through configuration LVL2. A configuration mechanism via VAR buffers is also available, but this mechanism is not expected via SCADA/HMI.

## Actions during forcing
When forcing discrete variables, the value is changed by one of the following options:
- commands from the buffer
- by changing the bits in HMI.STA
- by commands from the owner CM LVL2, which changes the value through STA (`STA.SET=TRUE` for one cycle)

When forcing analog variables, the value is changed by one of the following options:
- commands from buffer MIN/MAX
- by changing HMI.V to SCADA 
- by commands MIN/MAX from the owner CM LVL2, which changes the value through `CFG.V` (`STA.SET=TRUE` for one cycle)  
- by changing the value through `CFG.V` (`STA.SET=TRUE` for one cycle)
