# PFw2 Implementation Packages

Status: working package definition. Whole-package import stored in the repository is agreed. The final mandatory core, component partitioning into packages and concrete platform formats remain open.

A PFw2 implementation package is a consistent, versioned set of software components and supporting materials that implements a declared scope of PFw2 contracts for a specified platform and allows reproducible integration into an application. The platform includes the programming environment, runtime and applicable controllers. Shared contracts remain authoritative; a package explains their platform representation and use.

Describe purpose/scope, software and editable sources, platform adaptation, dependencies and integration, usage instructions, version/compatibility and distribution conditions, and actual verification results with deviations and limitations. Integration includes applicable global data and owners, libraries, task settings, initialization, call order, I/O and external exchange. These are content requirements, not mandatory separate files or a prescribed manifest/archive/native-library format. Identify missing materials explicitly for a package under development; the package label alone does not establish readiness.

A library is the software part of the package. Application examples demonstrate integration; their instances and hardware bindings do not automatically become shared components. Package membership does not require every application to use every component, finalize the mandatory framework core or make concrete LVL2 types mandatory.

## Whole-package import

Provide a ready-to-import artifact covering all declared package components in the companion repository's platform directory, matching the package revision and editable sources. Sources, a generator, external links or assembly instructions alone do not satisfy this requirement. Prefer one native file; where the platform requires several files or an archive, deliver one consistent set and state the import order. Include internal dependencies and shared declarations; document external libraries, task settings, hardware configuration and other preparation that the format cannot transfer. Whole-package import must not require manually assembling component fragments.

Update the import with source changes or explicitly mark the revision incomplete. A native import may itself be the editable source; avoid independently editable duplicate algorithms. Maintain version and change information, compatibility effects and upgrade actions. Verify clean-project import and compilation with declared dependencies; runtime/contract verification is separate. A demonstration project or starting template does not replace whole-library import. Missing import in a package under development is incomplete delivery, not evidence of an available package.

## Lifecycle guidance and skills

Provide lifecycle-use guidance separately from import commands and component descriptions, linking to the shared lifecycle and masterdata contract rather than duplicating them. Explain platform-specific instance creation, initialization, calls, bindings, HMI integration, manual deployment and automated deployment where available. For generators document version, availability, inputs/outputs, execution and regeneration boundaries, preserving manual additions and reconciling data with the authoritative source. Neither generators nor legacy PACFramework tool compatibility are assumed. Do not finalize open masterdata schemas from CFG layouts or old generation formats.

Record compatible package, PLC, HMI, masterdata, optional generator, documentation and verification revisions for reproduction/handover. Upgrade guidance covers name conflicts, application and retained-data impact, preservation of project code/data and restoration of the previous version. Shared checks remain under root tests; concrete platform checks and results belong under platforms/<platform>/tests/. A successful library import does not validate a plant application.

Where an applicable skill exists, link to it and explain scope and revision compatibility. PFw2 has this skill and the Machine Expert reference; skill installation is optional for manual package use. Skills do not replace human instructions, software artifacts or project evidence. Companion lifecycle guidance: `platforms/lifecycle_uk.md` and `platforms/lifecycle_en.md`.

Direct global access is permitted when supported by the platform and consistent with component contracts. Document required global data, ownership, creation and execution-context limits. Passing context through parameters is an alternative implementation decision, not a universal PFw2 requirement. Extraction alone does not mandate replacing global references.

The first package starts with Machine Expert / Logic Builder, based on an existing implementation verified at an operating site. Preserve this source status without claiming that every component or later contract adaptation has the same verification evidence. Separately verify reproducible extraction, clean-project integration and modified behavior. Site operation does not establish compliance with subsequently agreed contracts or validate a newly extracted package. Platform syntax and source application layout do not become portable-core rules.

## Shared example and test placement

Every platform must supply at least the agreed T1/T2, D1/D2 plant example with its shared selector valve (`lifecycle/example_uk.md` and `example_en.md` in the companion repository). Supply an initial plant-simulator project import and prepared execution configuration in the repository, including hardware configuration where supported by the format; state remaining settings. Supply whole-library import separately. A completed control application is an optional additional artifact, not the starting simulator project.

Provide a separate platform masterdata-adaptation description as required prior reading; data must be prepared before deployment-route instructions. The user imports the simulator project, imports the library, then chooses manual or automated deployment. Both routes are required for this shared example and use the same adapted masterdata. Document automation tools, versions, availability and execution. A generator remains optional for a user choosing manual deployment or developing another application. Missing artifacts or either route mean the example is incomplete. Verify both routes against the shared example and record compatible simulator, library, data and tool revisions.

Keep shared acceptance criteria and platform-independent scenarios under the repository's root `tests/`. Concrete platform procedures, executable tests, test imports, runners and result records belong with the implementation under `platforms/<platform>/tests/`. Component/package documents and the general test index link to these artifacts without duplicating them. Plans, code and actual execution results are distinct; relocation does not change verification status.

Human definition and navigation: `platforms/README.md` and `platforms/README_EN.md` in the companion PFw2 repository. The candidate Machine Expert inventory does not finalize package contents.
