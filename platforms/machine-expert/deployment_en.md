# Deploying the PFw2 example in Machine Expert

[English](deployment_en.md) | [Українська](deployment_uk.md)

## Before starting

This document defines manual and automated routes for the [shared example](example_en.md). **Status: working procedure; [library import](import/pfw2-machine-expert.xml) is produced and statically checked; the native initial-project import is not yet available, and the automated route for this example is not implemented.** The sequence is not a successful-run record.

Read [masterdata preparation](masterdata_en.md) beforehand and have adapted data ready. Provide compatible tools, system libraries and runtime as specified in [platform decisions](implementation_en.md). The operating-site source project is not the initial training-plant project.

## Shared starting point

1. Obtain coordinated package, simulator-project, library-import and adapted-masterdata revisions.
2. Restore or import the initial simulator project in its supplied format. Check device, tasks, libraries and separation from physical I/O.
3. Check the standalone model: INIT, cyclic step, commands and feedback availability. This does not require deployed PFw2 control.
4. Import the whole-library set into the relevant application. Compare imported DUTs, POUs and shared declarations with package contents and check name conflicts/dependencies.
5. Save a base project revision from which each route can be independently reproduced.

Native project restoration and PLCopen program-object import are different actions. Add exact IDE commands, versions and artifact names after verification; do not present unverified filenames as existing deliverables.

## Manual route

1. Create signal, equipment and external-representation containers/instances from prepared masterdata using implemented types.
2. Apply agreed initialization, IDs, parameters and signal bindings. Do not invent missing addresses or scaling.
3. Connect equipment signal interfaces to model buffers through LVL1 and the defined Device interface.
4. Organize PLCFN, input processing, equipment, aggregation and outputs in the agreed order. Implement application algorithms from example contracts; the library does not replace them.
5. Connect commands, indication and parameter exchange within scope. Compile and run applicable example checks.

## Automated route

Use the same adapted-masterdata revision. Delivery includes an available generator or scripts, versions/dependencies, library-type mapping, execution instructions and output inventory. A project generator is not automatically a reusable package tool merely because it was used at an operating site.

1. Validate inputs and type contracts. Report unresolved types/bindings explicitly as errors or incomplete elements.
2. Generate declarations, initialization, calls, bindings and other declared outputs. Identify application code the generator does not produce.
3. Import outputs into a copy of the same base project. Regeneration preserves manual additions according to documented file/POU ownership boundaries.
4. Check output contents, compile and execute the same behavioral scenarios as the manual route.

Add execution commands and output filenames after extracting an applicable tool. Do not assume old PFwTools or a private Node-RED flow supports this dataset without verification.

## Results and upgrades

Record project, library, data and tool versions, compilation and behavior results. Both routes reproduce the same task and agreed interfaces; identical source text is not required. Store records and test artifacts in [tests](tests/README_EN.md).

Before upgrading, preserve a reproducible prior revision and assess impact on data, parameters and interfaces. Do not resolve repeated-import conflicts by automatic renaming/replacement without checking references. Add version-specific migration instructions with package changes.
