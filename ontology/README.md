# Business Ontology Experiments

[Back to project overview](../README.md)

The project investigated three approaches to business ontology in Microsoft Fabric. The goal was to understand whether business knowledge could be maintained independently of physical data and metric implementation, and whether a Data Agent could reliably use that knowledge.

## 1. Model-Derived Ontology

The first ontology was generated from the migrated SaaS_DirectLake semantic model. DAX measures remained the authoritative metric implementation.

The generated ontology was refined to represent business entities and relationships instead of reproducing every report-facing semantic model object. Work included:

- Renaming conceptual entities and clarifying their relationships.
- Retaining physical bindings and governed metric definitions.
- Correcting renamed semantic column mappings.
- Removing presentation-specific measures and calculation helpers.
- Synchronizing the opportunity-level ARR audit relationship and descriptions.

The export and refinement workflow is in [Notebook 04](../notebooks/04_Ontology_Management.ipynb), with further exploratory operations in [Ontology Management](../notebooks/Ontology_Management.ipynb). The [ontology evidence](../docs/evidence/01-semantic-model-derived-ontology.docx) and [built-in ontology agent tests](../docs/evidence/02-ontology-agent-manual-tests.docx) record the design and analytical behavior.

A standalone native export of the refined model-derived ontology is not present in this directory. The Direct Lake Data Agent export contains its associated ontology context and data source configuration.

## 2. Independent, Unbound Business Ontology

The second ontology was authored independently of the Power BI semantic model, with no physical backing tables. It represents business concepts, relationships, conceptual metrics and business rules separately from DAX and SQL implementation.

| Artifact | Description |
| --- | --- |
| [conceptual-business-ontology.md](conceptual-business-ontology.md) | Human-readable conceptual design and core business rules. |
| [SaaS_Analytics_Minimal_Ontology_Unbound.json](SaaS_Analytics_Minimal_Ontology_Unbound.json) | Native Fabric definition envelope containing TMDL parts for the unbound ontology. |
| [Notebook 10](../notebooks/10_Deploy_Minimal_Business_Ontology.ipynb) | Creation and post-deployment validation. |
| [Minimal ontology evidence](../docs/evidence/07-independent-business-ontology.docx) | Design, deployment and agent experiments. |

The deployed definition was verified to contain 13 entity types, 14 relationships, 11 business rules and zero backing tables. It was connected to a Data Agent alongside the published Bookings, ARR and Product Usage semantic models and the Lakehouse account knowledge source.

The conceptual separation worked. However, the tested Standard Runtime did not reliably propagate or apply the ontology business rules when generating analytical queries. Explicit instructions in the agent improved behavior without changing the ontology or data. This is an observed limitation of the tested configuration, not a claim about every Fabric runtime.

## 3. Lakehouse-Bound Ontology with Explicit SQL Metrics

The final experiment examined whether a standalone ontology could implement the same business metrics through SQL instead of DAX or a published semantic model.

[SaaS_Analytics_Explicit_SQL_Ontology.json](SaaS_Analytics_Explicit_SQL_Ontology.json) contains the experimental bound definition, including five backing table parts and nine explicit SQL metric definitions:

- Monthly Bookings and YTD Bookings
- Preliminary ARR, True ARR and Backdated ARR
- Students SYTD and Launches SYTD
- School Launches per Student SYTD and Active Districts SYTD

The standalone Lakehouse-bound ontology was successfully created, but applying the full explicit-metric definition failed because the API required targetScopes, which the tested public TMDL authoring path could not express. SQL parameter and query-context behavior remained unverified.

This file is an experimental definition, not a deployable working SQL metric implementation. See [Explicit SQL Metrics](../docs/evidence/08-lakehouse-bound-ontology-sql-metrics.docx) for the observed failure.

## Additional Direct Lake Model Snapshot

[SaaS_DirectLake.json](SaaS_DirectLake.json) in this directory is a native **SemanticModel** export, not an ontology definition. It contains definition.pbism, model.bim and .platform parts. It represents a Direct Lake model snapshot with the additional ARR Issue Filtering calculation group and selector (19 tables, 11 relationships, 74 explicit measures).

The separate [semantic_model/SaaS_DirectLake.json](../semantic_model/SaaS_DirectLake.json) contains the 17-table version with 11 relationships and 74 explicit measures. Both use the corrected opportunity-level ARR audit relationship. These are retained snapshots, not two distinct ontology variants.

![Fabric workspace with ontology and Direct Lake items](../assets/screenshots/workspace/03-ontologies-and-directlake.webp)

## Definition Format

Native Fabric ontology exports use JSON definition envelopes with Base64-encoded TMDL parts. Decode the parts to inspect entities, rules, relationships, backing definitions and experimental metrics. These artifacts retain environment-specific references where applicable.

The original RDF/XML and Turtle graph exports were useful for inspecting conceptual relationships but did not preserve the full backing semantic definition required for the experiment. Native definitions and explicit validation were therefore used for programmatic management.

## Main Finding

A business ontology and a semantic layer serve complementary purposes. The ontology explains what the business means; the semantic layer determines how governed metrics are calculated. To produce reliable answers, the agent must also select the correct metric, scenario, reporting period and entity scope. A documented rule is not the same as a rule enforced at execution time.
