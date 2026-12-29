[PFw2](../README.md) > [Equipment hierarchy](../general/equipment_hierarchy_EN.md)

# Technological variables — CM LVL1

[English](lvl1_en.md) | [Українська](lvl1_uk.md)

This document explains [purpose](#purpose), [channel binding](#binding-to-channels), [variable types](#types-of-variables), [data access rules](#shared-data-and-its-purpose), [enablement](#enablement-reserve-and-template-variables), [quality](#quality-and-technological-alarms) and [service modes](#forcing-simulation-and-service-viewing). [Shared types and ST helper functions](#common-elements-of-implementation-examples) appear at the end; complete handlers are provided in the individual type descriptions.

A separate section, ["Differences from PACFramework"](#differences-from-pacframework), is provided for readers familiar with the first version of the framework.

## Purpose

Equipment process logic needs signals with defined meaning, units and quality. CM LVL1 process these signals between the input/output interface and equipment objects: they convert value representations, scale and filter values where needed, attach quality flags and support service intervention. This allows control of a pump, valve or other equipment to remain independent of channel addresses and device register formats.

In the [Equipment model](../general/equipment_hierarchy_EN.md), these objects belong to **CM LVL1**. A specific instance has a technological role, such as pump running feedback or pump discharge pressure. The variable type defines its representation and processing method. Together with CM LVL2, these objects are control modules without their own ISA-88 procedural control.

Each LVL1 technological variable has a symbolic designation — a **tag** (`TAGNAME`). The variable itself is an object with a type, value, quality and service data. A tag identifies the variable; it should not be equated with the entire object or a physical channel address. The term "tag" may have a broader meaning in other tools, such as SCADA; external exchange tags should not automatically be equated with individual PFw technological variables.

Reserve LVL1 variables without an assigned technological role may be created in a project where needed. If such a variable is created, it has its own tag. Their use is optional; the distinction between a reserve variable, a free channel and a disabled signal is explained in a [separate section](#enablement-reserve-and-template-variables).

The LVL1 description covers object roles, program data, signal processing, interaction with equipment objects and the platform, and service viewing. It is also used in the [platform abstraction model](../general/platform_abstraction_EN.md) and the description of [object data and exchange](../general/object_data_and_exchange_EN.md).

A variable's project description contains its tag, purpose, relationships and settings. Their representation in masterdata is described separately in the [tag contract](../masterdata/tag_en.md); worksheet and field names do not replace the LVL1 object contract.

## Binding to channels

For hardware input/output (I/O), distinguish the description of the data source or destination from the execution of processing. The [Device model](../general/device_model_EN.md) describes hardware devices and the available elements of their interfaces. A binding identifies the element used by a particular variable. An adapter performs the required mapping and data conversion, while LVL1 provides equipment with a signal whose representation and quality follow the agreed contract.

```text
Hardware interface described by the Device model
  input: value and diagnostics → adapter → LVL1 handler → equipment object
  output: command reception    ← adapter ← LVL1 handler ← equipment object
```

Diagram 1. Value transfer directions between the hardware interface and equipment

For an input, the adapter supplies a value in the handler argument's format, such as `DI : BOOL` or `AI : INT`, and the `CHBAD` flag. For an output, it receives the handler result, such as `DQ : BOOL` or `AQ : INT`, and supplies channel diagnostics through `CHBAD`. The diagram shows value directions; diagnostics also reach LVL1 for outputs. The corresponding LVL1 handler performs scaling to or from engineering units; the adapter handles network formats, byte order and device profile decoding.

An internal variable may have no hardware binding. In that case, its value source and quality generation are explicitly defined; the absence of a physical channel does not by itself mean `DUMMY = TRUE` or simulation.

Technological variables are bound to hardware channels during application preparation. Runtime rebinding is not provided. Forcing a variable value also does not change its channel binding.

Input channels do not require exclusive use: several LVL1 variables with their own technological roles and processing settings may read one channel. In ISA-88 resource-use terms, exclusive acquisition of the input by a single consumer is not required here. Shared reading does not create additional hardware channels. Each physical output has one writer.

## Types of variables

PFw uses the following CM LVL1 types and corresponding handlers for signal processing:

Table 1. Variable types

| Type | Value `V` | Purpose | Handler |
| --- | --- | --- | --- |
| [DIVAR](divar_en.md) | `BOOL` | Discrete input signal | `DIFN` |
| [DQVAR](dqvar_en.md) | `BOOL` | Discrete output signal | `DQFN` |
| [AIVAR](aivar_en.md) | `REAL` | Analog input in engineering units | `AIFN` |
| [AQVAR](aqvar_en.md) | `REAL` | Analog output setpoint in engineering units | `AQFN` |
| [WIVAR](wivar_en.md) | `WORD` | Input word: a code or a set of bits | `WIFN` |
| [WQVAR](wqvar_en.md) | `WORD` | Output word: a command or a set of bits | `WQFN` |
| [DWIVAR](dwivar_en.md) | `DINT` | Signed 32-bit integer input | `DWIFN` |

Outputs use the letter `Q`: the type names are `DQVAR`, `AQVAR` and `WQVAR`. A network source does not by itself create a separate variable type: value delivery and LVL1 processing are considered separately. The list allows for additional types.

### Capabilities of the provided handlers

Shared fields do not imply that all types support the same modes. Table 2 describes the provided implementation examples; it does not define a mandatory capability set for every PFw implementation. The individual type descriptions explain the algorithms and their limitations.

Table 2. Processing and mode support in the implementation examples

| Handler | Scaling | Filtering | Forcing | `SML` handling | Value under `NOT ENBL` without forcing |
| --- | --- | --- | --- | --- | --- |
| `DIFN` | None | Discrete level stability | Yes; setting through the agreed interface of the technological variable owner, service MIN/MAX | Skips input sampling | Input processing continues |
| `DQFN` | None | None | Yes; setting through the agreed interface of the technological variable owner, service MIN/MAX | No separate branch | Passes `V` to `DQ`; no output gate |
| `AIFN` | Raw code → engineering units | Analog filter; time base and units require verification | Yes; service SET/MIN/MAX | Skips input sampling | Input processing continues |
| `AQFN` | Engineering units → raw code | None | Yes; service SET/MIN/MAX | No separate branch | Sets `V := LOENG` |
| `WIFN` | None | None | Not supported | Does not hold a simulated value | Input processing continues |
| `WQFN` | None | None | Yes; service SET/MIN/MAX | No separate branch | Sets `V := 0` |
| `DWIFN` | None | None | Yes; service SET, no MIN/MAX | Skips input sampling | Input processing continues |

The table describes the supplied implementations. The agreed behavior for all inputs (`DIFN`, `AIFN`, `WIFN` and `DWIFN`) gives forcing priority over simulation and simulation priority over raw sampling. Mark a simulated input on every call requiring it. The earlier `WIFN` implementation does not yet meet this rule.

Simulation is for testing. PFw2 defines no special entry or exit sequence. `DQFN`, `AQFN` and `WQFN` still return the computed `DQ`, `AQ` and `WQ` through `VAR_OUTPUT`. Simulation does not isolate physical outputs. The project must arrange isolation where required.

Each variable inherits its owner’s `AREAID`. Other consumers do not determine its `AREA`. The area model remains untested. During input simulation the model supplies `VARCFG.V`. With `SML = TRUE` skip `VARCFG.STA.ALBAD := CHBAD`. With `SML = FALSE` update quality from the adapter.

## Interaction with equipment and platform

CM LVL1 provide equipment with signal values, their quality and agreed command and configuration interfaces. Shared mechanisms for basic-control objects are described in the [CM LVL2 document](lvl2_en.md); direct use of LVL1 is not restricted to that level.

Program object handlers execute independently, without nesting according to the role hierarchy. They are expected to share the same task context; call order defines when a consumer sees a new value or command. For inputs, the usual sequence is I/O data acquisition, LVL1 processing, then use by equipment. For outputs, it is setpoint generation by the responsible object, LVL1 processing, then transfer to I/O. The specific schedule should be coordinated with simulation and diagnostic publication. Interaction between tasks requires a separate exchange contract.

### Direct use of technological variables

Equipment objects may directly use CM LVL1 when those variables serve their own functions. This applies to CM LVL2, EM, Unit and Work Center, including Process Cell. For example, a Unit may use its own temperature measurement through the LVL1 interface without creating a separate CM LVL2 merely to forward the value.

The **technological variable owner** is the equipment object responsible for the variable's technological application and for coordinating access to its settings and commands. The owner may be a CM LVL2, EM, Unit or Work Center, including Process Cell. A **technological variable consumer** is an object that uses the variable's agreed values and quality.

Each CM LVL1 variable with a technological role has exactly one equipment owner. Only the owner handles the variable at the equipment level. Other consumers may only read exposed fields and, when needed, send permitted commands through the agreed interface. An artificial owner is not assigned to a reserve variable without a technological role.

Run the handler of a given CM LVL1 instance in exactly one task. The project developer decides whether to use the same variable in tasks with different polling periods. A faster task may read the same sample repeatedly, while a slower task may miss a brief signal change. The developer is responsible for assessing these effects and ensuring consistent value and quality readings.

When signal processing and its technological evaluation belong to a subordinate CM LVL2, the higher object uses that CM's interface. For example, a procedure considers valve state, while the valve CM handles its limit switches. Direct LVL1 access must not take over or duplicate the mechanism's responsibility.

When two CM LVL2 objects use one CM LVL1 variable, only its owner includes `STA.ALBADL` in its `ALM.AL3` group. The other CM LVL2 may use signal quality in its logic without counting the same fault again in `CNTBAD`.

Sharing one technological variable among several consumers is atypical. Agree on the interaction for each such case during project design. Several consumers may read the agreed values and quality of one variable. This does not create new variable instances.

Only the owner of a CM LVL1 output controls it and supplies its process setpoint `V`. Other consumers, including those in other tasks, may read exposed fields and send permitted commands but cannot set `V` themselves. The owner coordinates command sources and processing order, including forcing and configuration changes.

Access is permitted only through agreed external fields. Private LVL1 handler memory, such as `T_PREV`, `T_STEP1` and `STEP1`, belongs to that handler. Objects at any level must not use it for their own timers or other state.

This access rule does not establish a complete implementation of all services for EM, Unit or Work Center. In the provided examples, `ENBL` participation, forcing, diagnostics and aggregation are mainly handled through LVL2. A different technological variable owner or multiple consumers require explicit responsibility assignment and verification of these mechanisms. Consumers must not independently toggle a shared `ENBL` flag according to their local needs. This rule introduces no new fields or ready-made universal higher-level handler. The access rules below describe the technological variable owner's responsibility; service implementation outside LVL2 must be agreed separately.

Channel addresses, network exchange formats, byte order and device profile conversion are handled by the corresponding adapter. The presence of `CHBAD` means that quality is passed to the handler; it does not mean that the handler automatically detects every device failure.

### Channel quality and remote data

A peer PLC can be a Device providing a data interface. Use its exposed HMI data for controller-to-controller exchange. For example, PLC2 can read a temperature value and quality from PLC1 via Modbus TCP and bind its own LVL1 variable to that value. Consider both remote quality and the local link when forming `CHBAD`.

Set `CHBAD` according to the validity of the individual channel. A station outage affects all channels depending on the lost connection. A module failure affects its unreliable channels. A single-channel fault should affect that channel alone. Leave valid channels unaffected by unrelated device diagnostics.

The HAL adapter maps diagnostics to `CHBAD`. For example, an `IOSTA` word can hold one status bit per channel. If only module status is available, supply it to the affected channels. Neither the name nor the word layout is mandatory. Hardware determines their format and acquisition. PFw2 requires no universal `DEVICE_CFG`, `DEVICE_HMI` or `DEVICEFN` for this purpose. Define `PLCERR` sources in the project. Bad quality by itself does not replace the signal value. Equipment determines its response.

## Shared data and its purpose

`V` contains the processed value. The `STA : VAR_STA` structure combines externally visible flags and internal memory; the structure's name does not mean that external code may arbitrarily change all its fields. Their purposes are listed in the table.

In normal operation, LVL1 generates the input variable value and consumers read it. The LVL1 handler processes the owner's setpoint `V` and produces the output for the adapter. The output handler may also change `V` itself, for example by limiting it to the scale or substituting a value under `NOT ENBL`. During forcing, a supported service mechanism supplies the value; an input simulator writes `V` and sets `SML` at the agreed point in the cycle.

Table 3. Shared data and access rules

| `STA` field | Meaning | Writing, reading and consumption |
| --- | --- | --- |
| `V` | Compact Boolean representation of the value | Usually generated by LVL1 according to the type's rule. In `DIFN`/`DQFN`, it also receives a value from an agreed setting source together with `SET`; in the provided example, that source is LVL2. `DWIFN` does not update this field |
| `ENBL` | Shared participation flag for all consumers of the variable | Participation is set under the technological variable owner's responsibility and read by the handler. In the example, `DIFN`/`DQFN` also set it to `TRUE` on the first scan; initialization order should be coordinated with the technological variable owner |
| `DUMMY` | A template variable in place of a real signal | Set when preparing the template variable; the equipment object distinguishes it from a real variable. It is not a disable command |
| `FRC` | Active forcing | The project specifies command sources. Supported handlers also change it through service commands 13/14. It is not automatically cleared at the end of a call |
| `SML` | The value was generated by simulation | Set by the simulator before processing and cleared by the handler. Only some types support skipping I/O sampling |
| `SET` | A value-setting request or result | In `DIFN`/`DQFN`, an agreed source submits the request together with `STA.V`; the handler consumes and clears it. In `AIFN`/`AQFN`/`WQFN`/`DWIFN`, the handler writes the result of accepting a service setting during the current call. `WIFN` writes `FALSE` |
| `ALBAD` | Current quality fault | Follows `CHBAD` outside simulation and retains model quality during simulation |
| `ALBADL` | Latched fault flag | Set and cleared by LVL1 according to its fault-latching rule; a consumer should not bypass that rule by writing the field directly |
| `CMDACK` | Request to acknowledge the latched flag | An external request arrives through the agreed interface of the technological variable owner; LVL1 processes and clears it at the end of the call |
| `VPREV` | Internal memory of the previous discrete value | Read and changed by the handler; it is not a field for arbitrary writes by the technological variable owner or other consumers |
| `DISAL` | Inhibits consideration of the analog signal in `ANALOG_ALARM` | Set by the technological variable owner according to alarm-processing rules. When `TRUE`, `ANALOG_ALARM` does not generate `LOLO/LO/HI/HIHI` threshold alarms; this does not disable basic LVL1 processing or change `ENBL`. The flag is published in service status bit 2 |

Technological parameters and participation are the technological variable owner's responsibility. This does not authorize arbitrary changes to private LVL1 handler memory. Discrete and word LVL1 types have no separate `PRM`. Support for inversion or another transformation is defined by the corresponding handler's algorithm and interface.

Scale, filter and internal memory fields are described for each type. The entire variable structure is not a set of parameters to persist: values, commands, state and processing memory differ from configuration. Persistence and access rules must be established separately.

## Enablement, reserve and template variables

The owner sets `STA.ENBL` for all consumers of the variable. When `STA.ENBL = FALSE`, neither the owner nor any other consumer uses its value or quality in process logic. Project-specific code enforces this rule. No additional library access control mechanism is required.

For example, if two mechanisms use the same pressure signal and its owner disables it, both mechanisms stop using the signal in their process logic. Basic LVL1 processing continues so technicians can still inspect the value and quality during commissioning. The signal retains its assigned process role.

Disabling here means **excluding the LVL1 variable from equipment process logic**, rather than disabling an individual alarm. Equipment must not generate technological alarms and blocking conditions dependent on that variable's value or quality; independent alarm causes remain valid. Disabling does not make the signal valid or turn it into a dummy. In the example with a CM LVL2 owner, the presence of a real disabled signal is collected in `EQCFG.C.STA.DSBL`; the general PLC flag is also named `DSBL`. For other technological variable owners and shared reading, diagnostic collection and aggregation rules must be agreed and verified separately.

A reserve variable is an LVL1 instance created in the project without an assigned technological role. Such variables are permitted but are not mandatory for every available channel. When bound to I/O, a reserve variable may be used for value processing and service viewing. It has a tag and an entry in the variable registry; no artificial equipment object is created for it. Creating or displaying such a variable does not itself establish technological belonging. The contribution of reserve variables to general diagnostics requires a separate rule.

The hardware channel budget is accounted for using devices, their capacities and actual variable bindings; reserve variables need not be created for the complete inventory of available channels. A free channel may have no tag, LVL1 program instance or variable service record. Information about its availability belongs to the hardware configuration. Detailed rules are given in the [description of channel budgets and free channels](../masterdata/devs_en.md#budget-and-free-channels).

The optional nature of reserve variables does not mean that their existing bindings may be omitted from accounting. If a reserve variable is bound to a channel, that hardware point counts as occupied by a program binding, even without a technological role. Several variables reading one input occupy one hardware point; a separate reserve variable is not needed for an already bound channel. The current `ENBL` value does not free a channel.

`DUMMY = TRUE` denotes an absent real signal for which a template variable of the required type is connected. A template variable substitutes for an absent signal in an equipment interface; it is not a way to account for a free channel or mark a reserve variable. A real disabled signal and a reserve variable with a real hardware binding should not be marked as dummy.

For outputs not used by the technological variable owner, process logic must not drive the physical output. The handler must provide an agreed safe value or explicit service forcing. In the checked example, `AQFN` and `WQFN` have a `NOT ENBL` branch, while `DQFN` does not. This is a limitation of the example, not a change to the general rule.

Stopping technological control, substituting a numeric value and reaching a safe equipment state are different conditions. In the example, `AQFN` substitutes `LOENG` and `WQFN` substitutes `0`; these branches alone do not prove that the result is safe. With a reverse analog scale, `LOENG` may be the numerical maximum, and the device profile determines the meaning of a zero command word. The required value and equipment response are agreed for the specific application; these examples provide no arbitrary safe-substitution parameter. Explicit service forcing is a separate intervention, not confirmation that a substituted value is safe.

## Quality and technological alarms

**Quality during simulation.** With `STA.SML = TRUE`, preserve the model's `STA.ALBAD` by skipping the assignment from `CHBAD`. Clear `STA.SML` after processing. On the next call without simulation, sample channel quality again. Forcing alone does not override quality. The earlier ST example below copies quality unconditionally and requires adaptation.

In the provided examples, `CHBAD = TRUE` does not stop value calculation: in normal mode, inputs continue to be processed and outputs continue to be generated according to their algorithms. Invalid quality alone does not activate last-good-value holding, substitution or output disablement. These handlers do not implement such a common policy. The technological variable owner and other consumers assess whether the value may be used within their functions and agreed responsibilities; any value holding by the device or adapter must be described separately.

For all seven types, a simulated value and its quality can be tested independently. A channel fault by itself does not change the computed value. Equipment decides how to respond.

`ALBAD` is a quality flag. Technological alarms, thresholds, activation delays and blocking conditions belong to the responsible equipment objects. LVL1 is not an independent technological alarm object.

In the example, `ALBADL` is set when `ENBL AND ALBAD` holds after `TQ >= 10`. Clearing for `NOT ENBL` or `CMDACK` occurs only in the following `ELSIF` branch: acknowledgement does not clear the latch while the set condition is active. `CMDACK` is cleared at the end of processing. The specific time threshold is a feature of this example, not a universal PFw contract.

## Forcing, simulation and service viewing

Place forcing controls where the operator needs them, for example on the relevant equipment faceplate. The examples use an LVL2 faceplate. The project determines where controls appear and how commands from permitted sources reach the variable. LVL1 processes the signal; it is not a separate independent HMI object with its own technological behavior. Equipment simulation generates the required signals and sets flags so that normal I/O sampling does not overwrite simulated values. Support must be checked for each handler.

`VARHMI` is a compact display and service-command interface that may be passed through selective buffers. In the example, it contains `V : REAL`, `STA : WORD` and `VPRC : UINT`. The presence of `VARHMI` does not turn LVL1 into an independent HMI object. Fields that a particular function does not update cannot be treated as its results.

In the checked `VARSTA_TO_HMI` mapping, bits `STA.0..4` contain `V`, `FRC`, `DISAL`, `ENBL` and `ALBAD`, respectively; bits `5..15` are cleared. This function does not transmit `DUMMY`, `SML` or `ALBADL`. In the command direction, supported handlers read bit `10` — set value, `11` — MIN/0, `12` — MAX/1, `13` — force and `14` — unforce; command support depends on the type. Publishing status clears the command bits. If both `13` and `14` are set, unforcing is processed last.

The service publication index must be unique within the PLC. It differs from the `ID` argument; in the checked generator, `ID` is a hash of the symbolic name. Declaring an argument does not mean that a particular function uses it in its algorithm.

### Example of service command consumption

For `AIFN`, one exchange through `VARHMI` proceeds as follows:

1. Before calling the handler, the service mechanism writes the required value to `VARHMI.V` and sets bits 13 and 10 of `VARHMI.STA` to enable forcing and set the value.
2. The handler accepts the command, sets `FRC`, copies the service value to `V` and writes `SET` as the result of accepting the setting. Normal input sampling and filtering are skipped for this call; quality still comes from `CHBAD`.
3. The handler publishes the final `V` and packs status into `VARHMI.STA`. Packing clears the command bits; the buffer now contains status rather than the initial request. The internal `SET` result is not transmitted by this packing.
4. Forcing remains active without another command. To remove it, the service mechanism submits bit 14 before a subsequent call; normal input sampling resumes after processing unless simulation is active.

This illustrates service exchange, not a separate LVL1 operator object or a universal delivery acknowledgement mechanism. The request must arrive before the corresponding call and status must be read afterwards; shared-buffer access is coordinated with the processing cycle.

`AIFN` does not update `VARHMI.VPRC`; only `AQFN` writes this field in the provided set. Previous `VPRC` contents, including those left after reusing a buffer for another type, must therefore not be displayed as a current `AIFN` result. Similarly, the common status packing does not transmit `DUMMY`, `SML` or `ALBADL`. Exact viewing of large `DWIVAR` integers must also account for the [limitations of publication through REAL](dwivar_en.md#service-review-and-accuracy).

## Example of use

A pump may use `DIVAR` for running feedback and `DQVAR` for the start command. The input handler receives a value and quality from the adapter, LVL2 evaluates the feedback and generates a command, and the output handler passes it to the adapter. The pump LVL2 object evaluates a command/feedback mismatch; the individual variables do not.

If the same pump is replaced with a network device, the signal roles may be retained. The adapter supplies normalized data of the corresponding type, and equipment continues to work through the agreed signals. Device status codes and bit masks may require `WIVAR`/`WQVAR`; LVL2 interprets their technological meaning.

Another application is a temperature measurement belonging directly to a Unit. That Unit is the technological variable owner: it reads the processed `AIVAR.V` and quality and performs its own technological evaluation. An intermediate CM LVL2 merely forwarding the measurement is unnecessary. This illustrates a permitted responsibility allocation; forcing, enablement and aggregation readiness for this application require separate verification.

## Differences from PACFramework

This section is intended for readers familiar with the first PACFramework version. The main text describes PFw2 independently; historical names and mechanisms are not needed to apply it.

- **Hardware model.** PFw2 has no former CM LVL0. A separate Device model describes hardware configuration and interfaces; it is neither a new Equipment level nor a renaming of CM LVL0.
- **Channel binding.** Bindings established during application preparation replace dynamic mapping. Runtime service rebinding is not provided.
- **Output type names.** The described discrete and analog outputs use `DQVAR` and `AQVAR`. Historical names `DOVAR`/`AOVAR` should not be applied to their current structures.
- **Parameters and technological alarms.** The provided LVL1 layouts have no separate `PRM` bit-parameter set for discrete and word variables. Technological parameters and participation are the technological variable owner's responsibility; technological alarms and blocking belong to responsible equipment objects. The model of an independent LVL1 technological alarm object is not used.
- **Disabled-signal indication.** Equipment and general PLC state use `DSBL`; the historical general PLC flag name `ALDIS` is not used. This does not change the separate `VAR_STA.DISAL` field described in Table 3.

### Migrating structures from earlier exports

Obsolete unused fields and timing memory that did not affect results have been removed from the provided layouts. The associated empty timing calculation has been removed from `DWIFN`. This refines the PFw2 examples; it is not a separately established difference between every implementation of the first and second framework versions.

Earlier implementation exports may still contain these fields; the reduced description does not automatically change those projects. Structure migration should coordinate field layouts, memory placement and dependent interfaces. The presence of a historical field does not itself establish that the current handler supports the corresponding mechanism.

## The basis of the description and implementation features

This document describes PFw objects and mechanisms. Its technical basis was checked against the current Machine Expert implementation, which supplied the verified structures, interfaces and algorithms. Other implementations may adapt platform data types, syntax and call organization while preserving interface meaning. Specific code limitations are distinguished from expected framework behavior.

A declaration does not establish an implemented capability. Known handler limitations are stated alongside the relevant algorithms so that they are not silently incorporated into the general contract. Detailed information about the checked artifacts is retained in the local maintenance context.

Handlers are declared as functions returning `BOOL`, but not all explicitly assign a return value. The function result should not be used as a universal processing-success indication without checking the specific code.

## Verification

The contract verification plan and example-specific checks are provided in the [separate LVL1 test document](../tests/lvl1_en.md). The existence of a plan does not mean that PLC tests have been executed.

## Common elements of implementation examples

The implementation examples for [DIVAR](divar_en.md#an-example-of-implementation), [DQVAR](dqvar_en.md#an-example-of-implementation), [AIVAR](aivar_en.md#an-example-of-implementation), [AQVAR](aqvar_en.md#an-example-of-implementation), [WIVAR](wivar_en.md#an-example-of-implementation), [WQVAR](wqvar_en.md#an-example-of-implementation) and [DWIVAR](dwivar_en.md#an-example-of-implementation) contain structures and complete handlers. Their shared dependencies are collected below to avoid repeating them in every document.

The examples use ST syntax applicable to Machine Expert. Direct word-bit access and function output declarations must be adapted for another platform. `SYS.PLCCFG.STA.SCN1`, `SYS.PLCCFG.TQMS` and `SYS.PLCCFG.TQ` are, respectively, the first-scan flag, millisecond time base and operating time in seconds from the task-service context. They are provided by [PLCFN](../runtime/plcfn_en.md); physical I/O addresses are outside these examples.

The examples declare only the local calculation variables needed by their function bodies. Known algorithm characteristics are retained, including the timing calculation in `AIFN`/`A_FLTR`, the absence of an ENBL output gate in `DQFN` and unsupported `WIFN` modes. They are described in the type documents and do not define the general PFw contract. These examples are not presented as a compiled or PLC-tested library.

The `BOOL` return in this implementation basis is not a universal diagnostic result: some functions do not explicitly assign it. Values, quality and processing results should be obtained from the specified outputs and variable structure.

### Shared types

```st
TYPE VAR_STA :
STRUCT
    V : BOOL;
    FRC : BOOL;
    DISAL : BOOL;
    ENBL : BOOL;
    DUMMY : BOOL;
    ALBAD : BOOL;
    ALBADL : BOOL;
    CMDACK : BOOL;
    VPREV : BOOL;
    SML : BOOL;
    SET : BOOL;
END_STRUCT
END_TYPE
```

```st
TYPE VARHMI :
STRUCT
    V : REAL;
    STA : WORD;
    VPRC : UINT;
END_STRUCT
END_TYPE
```

### Service state packaging

```st
FUNCTION VARSTA_TO_HMI : WORD
VAR_INPUT
    STA : VAR_STA;
END_VAR

VARSTA_TO_HMI.0 := STA.V;
VARSTA_TO_HMI.1 := STA.FRC;
VARSTA_TO_HMI.2 := STA.DISAL;
VARSTA_TO_HMI.3 := STA.ENBL;
VARSTA_TO_HMI.4 := STA.ALBAD;
VARSTA_TO_HMI.5 := FALSE;
VARSTA_TO_HMI.6 := FALSE;
VARSTA_TO_HMI.7 := FALSE;
VARSTA_TO_HMI.8 := FALSE;
VARSTA_TO_HMI.9 := FALSE;
VARSTA_TO_HMI.10:= FALSE;
VARSTA_TO_HMI.11:= FALSE;
VARSTA_TO_HMI.12:= FALSE;
VARSTA_TO_HMI.13:= FALSE;
VARSTA_TO_HMI.14:= FALSE;
VARSTA_TO_HMI.15:= FALSE;
END_FUNCTION
```

### Input scaling

```st
FUNCTION SCALEIN : REAL
VAR_INPUT
    RAWIN : REAL;
    RAWMIN : REAL;
    RAWMAX : REAL;
    SCALEMIN : REAL;
    SCALEMAX : REAL;
END_VAR

SCALEIN := (RAWIN - RAWMIN) * (SCALEMAX - SCALEMIN)/(RAWMAX - RAWMIN) + SCALEMIN;
END_FUNCTION
```

### Output scaling

```st
FUNCTION SCALEOUT : INT
VAR_INPUT
    SCALEIN : REAL;
    RAWMIN : INT;
    RAWMAX : INT;
    SCALEMIN : REAL;
    SCALEMAX : REAL;
END_VAR
VAR
    RAWMINr : REAL;
    RAWMAXr : REAL;
END_VAR

IF ABS(SCALEMAX - SCALEMIN) < 0.0001 THEN
    SCALEOUT := RAWMIN;
ELSE
    RAWMINr := INT_TO_REAL(RAWMIN);
    RAWMAXr := INT_TO_REAL(RAWMAX);
    SCALEOUT := REAL_TO_INT(
        (SCALEIN - SCALEMIN) * (RAWMAXr - RAWMINr) / (SCALEMAX - SCALEMIN) + RAWMINr
    );
END_IF
END_FUNCTION
```

### Analog filter

This reproduces the formula from the checked implementation basis; unit consistency and time-memory updates require verification, as explained in the [AIVAR description](aivar_en.md).

```st
FUNCTION A_FLTR : REAL
VAR_INPUT
    IN : REAL;
    dT1 : UDINT;
    T_FLT : REAL;
    VALPRV : REAL;
END_VAR
VAR
    dTr : REAL;
END_VAR

IF T_FLT <= 0.0 THEN
    A_FLTR := IN;
ELSE
    dTr := UDINT_TO_REAL(dT1);
    A_FLTR := VALPRV + dTr / (T_FLT * 0.001 + dTr) * (IN - VALPRV);
END_IF
END_FUNCTION
```
