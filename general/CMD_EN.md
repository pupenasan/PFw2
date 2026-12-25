# Teams

[English](CMD_EN.md) | [Українська](CMD.md)



## 16#0xxx are universal
- 16#0010: read configuration
- 16#0011: Write configuration
- 16#0012: write the default value

## 16#100 - VARS

## 16#2000 - CM LVL2
- 16#2001: open
- 16#2002: close
- 16#2003: Switch
- 16#2004: confirm alarm
- 16#2005: reset alarm
- 16#2006: block
- 16#2007: unlock
- 16#2008: stop autotuning
- 16#2009: start autotuning
- 16#200A: enable protection algorithm
- 16#200B: Management permission
- 16#200C: permission to control when there is pressure in the system
- 16#200D: start calibration of speed sensor
- E..10 - free
- 16#2011: Run
- 16#2012: stop
- 16#2013: enable reverse
- 14-20 - free
- 16#2021: more
- 16#2022: less
- 23-30 - free
- 16#2031: enable manual mode
- 16#2032: enable automatic mode
- 16#2033: switch manual/automatic
- 16#2034: enable local mode
- 16#2035: disable local mode
- 16#2036: Decommission
- 16#2037: put into operation
- 38..40 - free
- 16#2041: reset the alarm counter
- 16#2042: reset the trigger/movement counter
- 16#2043: reset the trigger/movement counter
- 16#2044: reset the trigger/movement counter 

### 16#21xx - commands for VARS
- 16#211x - Commands for 1 and VARS
- 16#212x - Commands for 2 and VARS
...
For example, for 1th VARS  
- 16#2111: set to 1/MAX (when forcing)
- 16#2112: set to 0/MIN (when forcing)
- 16#2113: TOGGLE for disk, 50% for numeric (when forcing)
- 16#2115: switch forcing
- 16#2116: enable forcing
- 16#2117: disable forcing

## 16#7000 - Multilingual
