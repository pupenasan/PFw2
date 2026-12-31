# Platform implementations of PFw2

[English](README_EN.md) | [Українська](README.md)

> **Example scope.** The parameterized `PLCFN` and global `SYS.PLCCFG` belong to the earlier implementation. Its tests do not validate [separate task and coordinator services](../runtime/plcfn_en.md) with AREA.

## Package purpose

PFw2 defines shared concepts, contracts and interaction rules. Using them in a particular environment requires software components, platform services and guidance on integrating them into an application. An implementation package brings these materials together as a consistent set.

**A PFw2 implementation package is a consistent, versioned set of software components and supporting materials that implements a declared scope of PFw2 contracts for a specified platform and allows reproducible integration of those components into an application.**

The platform includes the programming environment, runtime and applicable controllers. Each package specifies its compatibility boundaries. Shared contracts remain in PFw2 component documentation; the package explains their platform representation, dependencies and use.

**Status: working package definition.** Whole-package import from the repository is an agreed requirement. The final mandatory core, division of components into packages and concrete platform formats have not yet been established.

## Contents and use

A package should allow a developer to understand what it provides, prepare the environment, integrate the components and verify the result. Its description therefore covers:

- **Purpose and scope:** implemented PFw2 contracts and components, platform-specific features, included extensions and examples.
- **Software materials:** data types, handlers, helpers and required platform adaptation. Components must have an identified editable source; import files and libraries may serve as distribution forms.
- **Whole-package import:** a ready-to-import set in this repository matching the software revision and covering the entire declared package scope.
- **Dependencies and integration:** required libraries, global data, system services, task settings, initialization, call order, I/O and external exchange connections as applicable.
- **Usage instructions:** how to prepare, import or build components and integrate them into an application; include an integration example where needed to explain their use.
- **Lifecycle guidance:** a separate description of package use in design, masterdata maintenance, implementation, verification, deployment and maintenance; links to applicable generators and skills where available.
- **Version and compatibility:** package revision, applicable PFw2 contract, environment and runtime versions, verified targets, and conditions for using and distributing the materials.
- **Verification status:** what was actually checked, in which environment, results, known deviations and limitations. Shared criteria belong in [tests](../tests/README_EN.md); concrete tests and results belong under `platforms/<platform>/tests/`, referenced by the package description.

These are contents of the set, not a requirement for a separate file or a special machine-readable manifest per item. Actual formats depend on the platform. A package under development can explicitly list missing materials; creating it does not establish readiness for use.

A library is the software part of a package. The package also explains dependencies, integration and verified usage boundaries. An application example demonstrates package use; its project instances and hardware bindings do not automatically become shared components.

Direct global access is not prohibited in itself. If an implementation uses it, the package must define the required global data and owners, how they are created and execution-context limitations. Passing context as a parameter is another possible decision. The implementation chooses its approach while preserving component contracts.

A package implements its declared PFw2 scope. Including a component does not require every application to use it or introduce a new general mandatory-core rule.

## Whole-package import and version maintenance

A package must support importing all declared components as a whole. Store the ready import artifact in the relevant platform directory in this repository. Component sources, a generator, an external link or build instructions alone are insufficient. Prefer one native import file; if the platform requires several files or an archive, supply one consistent set with an explicit import order.

Whole-package import covers library types, handlers and required shared declarations within the declared scope. Instructions list system libraries, hardware configuration, task settings and other actions the format cannot transfer. Include internal dependencies; name external dependencies and their installation requirements. After documented environment preparation, import must be possible without manually assembling the library from fragments.

Associate the import set with the package version and editable sources. Source changes require updating the import or explicitly marking the revision incomplete. A changelog explains interface and compatibility changes and required upgrade actions. If a native platform import is itself the editable source, state that explicitly; do not create parallel independently edited algorithm copies.

Verify the set by clean-project import and compilation with the specified dependencies. Runtime and contract verification have their own scopes. For a package under development, identify missing whole-package import as incomplete delivery.

## Shared example for every platform

Every platform package must include at least one implementation of the agreed [T1/T2, D1/D2 plant with a shared selector valve](../lifecycle/example_en.md). The process task is shared; software representation and masterdata are adapted to the platform.

The repository supplies a plant-simulator project import with prepared execution configuration, a separate whole-library import, adapted example masterdata and instructions for both deployment routes. Include hardware configuration in the project import where supported by the platform format; explicitly document external settings. The initial simulator project is the base into which the user imports the library and deploys control. A completed example with control already deployed may be supplied additionally.

Before starting the deployment routes, the user must read a separate masterdata-adaptation description and prepare data for the selected platform. Next, import the simulator project, import the library and choose manual or automated deployment. **Both routes must be documented for the example and use the same adapted masterdata.** The automated route includes applicable tools or links, versions and execution instructions. Mark the example incomplete if an artifact or route is missing.

Simulator project, library, masterdata and tool versions must be coordinated. The example does not replace whole-library import. See [lifecycle guidance](lifecycle_en.md) for the workflow and verification scope.

## Package tests and results

Each package links to applicable plans/procedures, test code and imports where available, execution instructions and actual result records under `platforms/<platform>/tests/`. Shared criteria and scenarios remain in [tests](../tests/README_EN.md). Check components, whole-package import and both shared-example deployment routes separately. Associate results with package, masterdata, tool revisions and execution environment. A plan or test code does not establish test execution.

Work has already started: see the [Control Expert environment record](control-expert/tests/control_expert_environment_en.md), [PLCFN test agent](control-expert/tests/plcfn_agent/README_EN.md) and [first command-transport PASS record](control-expert/tests/plcfn_agent/validation_en.md). That result applies to the specific author-corrected project; it does not validate the entire package, an unreconciled import or all PLCFN tests. Do not duplicate detailed procedures and results in platform documentation.

## Package lifecycle use and skills

Keep application workflow guidance separate from import instructions and component descriptions. Shared guidance is in [package lifecycle use](lifecycle_en.md), the [development lifecycle](../lifecycle/README_EN.md) and the [masterdata contract](../masterdata/README_EN.md). A platform package adds its settings, manual and automated deployment methods, tool limitations and application upgrade rules. Do not duplicate the shared method in every package.

Where an applicable skill exists, link to it and explain its scope and revision compatibility. PFw2 provides the [pfw2-development skill](../codex-skills/pfw2-development/SKILL.md) and [Machine Expert guidance](../codex-skills/pfw2-development/references/example-machine-expert.md). A skill supports agent work; installing it is not a prerequisite for manual package use and does not replace software artifacts or human documentation.

## First platform and verification status

Start with **EcoStruxure Machine Expert / Logic Builder**, using the existing PFw2 implementation verified at an operating site. This is the technical basis for extracting the first package; describe behavior and dependencies from actual implementation artifacts.

Site verification of the source implementation and verification of the extracted package have different scopes. After extraction, separately confirm reproducibility, clean-project integration and behavior of modified components. Operating experience does not remove known deviations from subsequently agreed contracts. Do not automatically assign the same verification status to every component.

At this stage, define the package and its boundaries. Code extraction and the final contents of the first package are subsequent work.

## Platform materials

- [Control Expert](control-expert/README_EN.md) — [new core and T1/T2 implementation plan](control-expert/plan_en.md).
- [Machine Expert](machine-expert/README_EN.md) — extracted library 0.1.0: 23 DUTs, 23 POUs and SYS, whole import and readable ST. Offline checks passed; IDE/runtime unverified.

Agent guidance: [implementation packages](../codex-skills/pfw2-development/references/implementation-packages.md).
