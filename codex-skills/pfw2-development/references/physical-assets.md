# External physical assets and PFw2 references

Physical Asset represents an identifiable physical instance. Its model is external to PFw2: it is not a new equipment level, required runtime object, or framework asset-management service. The human description is `general/physical_assets_UA.md` in the documentation repository.

PFw2 permits masterdata fields that provide references to physical assets. Other implementation-related entities, engineering descriptions, documentation, integration configurations and maintenance records may also reference assets. This is an agreed extension boundary, not proof of a currently implemented integration. Asset tracking is optional.

Distinguish Equipment's technological role, Device's hardware configuration/interface position, and the installed physical asset. Replacing a compatible module can preserve the role, configuration name and signal binding while changing the asset reference. A devs or eq record does not automatically track a physical instance. Tags, addresses, channels and internal-memory sources do not automatically become assets.

The conceptual source is IEC 62264-2:2013 clauses 5.3.1 (physical asset model), 5.3.2 (physical asset) and 5.3.8 (equipment asset mapping with association periods). A public OPC UA mapping explaining these distinctions is https://reference.opcfoundation.org/specs/OPC-10030/8. This does not mandate that OPC UA implementation or claim full ISA-95 conformance.

No mandatory asset table, column names, serial-number scheme, protocol, one-to-one relationship or history mechanism is introduced. Project contracts choose the reference representation and authoritative asset source. As integration guidance, explain the subject/meaning of a link, identifier scope, maintenance responsibility and current versus historical association needs.

Do not equate asset identity with name-derived PFw ID, device type, channel address or AML exchange ID. Masterdata references need not be copied into PLC CFG/HMI/runtime data; include them only when required by the consumer's contract. Preserve the separation from Equipment and Device, including their existing agreed contracts.
