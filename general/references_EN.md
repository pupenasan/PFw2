[PFw2](../README.md)

# Sources for developing the PFw2 concept

[English](references_EN.md) | [Українська](references_UA.md)




The collection contains sources and explanations of their applicability to PFw2 descriptions. Publication, author's interpretation of the standard, and verified implementation behavior have different statuses. A theoretical source by itself does not prove the existence of a corresponding mechanism in the framework.

## Software development life cycle and management

[ISO/IEC/IEEE 12207:2026 — Software life cycle processes](https://www.iso.org/standard/90219.html) describes the common basis of software development processes without establishing one mandatory development model. It is used as a reference for distinguishing processes and their organization in iteration.

[ISO/IEC/IEEE 15289:2019 — Content of life-cycle information items](https://www.iso.org/standard/74909.html) describes the purpose and content of information outputs of processes: plans, descriptions, specifications, procedures, reports and records. For PFw2, it helps to distinguish between planned work, project decision and evidence of actual output.

[NASA Software Development/Management Plan, SWE-102](https://swehb.nasa.gov/spaces/7150/pages/16450568/SWE-102%2B-%2BSW%2BDevelopment-Management%2BPlan) — an open example of the composition of the development plan: organization and responsibility, approach to work, resources, deadlines and control. It is used as a methodical guideline; NASA special requirements do not become PFw2 requirements.

Applicability: [management of the control system software development center](../lifecycle/README_EN.md). The cited sources do not mean confirmation of the project's compliance with the full set of requirements of the standards.

## ISA-106, decomposition of equipment and procedural control

**Pupena O. Methods of the ISA-106 standard for automating the procedures of operations of continuous processes.** Automation of technological and business processes. 2024. Vol. 16, No. 4. P. 101–109. [DOI: 10.15673/atbp.v16i4.3017](https://doi.org/10.15673/atbp.v16i4.3017). The publication is included in [magazine issue archive](https://atbp.ontu.edu.ua/uk/site/archives/16_4).

The subject is the basics of ISA-106, comparison with ISA-88/ISA-95 and application to the automation of continuous process procedures. This is the author's analytical source, not the text of the standard or the PFw2 specification.

The author's following conclusions are important for the development of PFw2:

- related standards require coordination of names and contents of levels; the same place in the scheme does not prove the identity of entities;
- the interpretation of Device in ISA-106 differs from CM ISA-88, in particular beyond the physical element and the associated software logic;
- decomposition criteria need to be specified for application; renaming levels in itself does not indicate object boundaries;
- the value of ISA-106 for the automation of transition procedures and the life cycle does not eliminate the need for reuse tools and procedure composition;
- the author recommends considering a combination of principles and tools ISA-88 and ISA-106 with preliminary reconciliation of differences.

These theses represent the author's position. For exact requirements of a particular ISA-106 edition, refer to the relevant standard; early technical reports and their reviews should not be automatically equated to a later standard.

Applicability: [Equipment model](equipment_hierarchy_EN.md), [model of hardware devices](device_model_EN.md), [decomposition of equipment](equipment_decomposition_EN.md), [procedural control](../proc/README_EN.md). The article helps to assess the compatibility of concepts; it does not set the automatic mapping of Device PFw2/AR APC to Device ISA-106, the mandatory prescription system, or the rejection of FSM in PFw2.
