# Microsoft Fabric Semantic Agents: Direct Lake, Ontology and Semantic Views

A comparative implementation of governed AI-powered business analytics in Microsoft Fabric.

[Overview](#project-overview) | [Architecture](#architecture) | [Experiments](#experiments) | [Business Semantics](#business-semantics) | [Evaluation](#validation-and-evaluation) | [Findings](#key-findings) | [Repository Guide](#repository-guide)

## Project Overview

This project explores how Microsoft Fabric can turn a governed analytical data platform into a reliable business analytics agent for a fictitious K-12 educational SaaS company.

Rather than simply building a natural-language interface to data, the project investigates three responsibilities:

- Data preparation and governed business metric calculation.
- Representation of business knowledge, relationships and interpretation rules.
- AI reasoning, query generation, tool selection and analytical presentation.

The same business domains and a common evaluation benchmark are used to compare several Fabric architectures, from a migrated Power BI semantic model to independently authored Semantic Views and business ontologies. The project records both working implementations and unsuccessful attempts, including product limitations discovered during development.

The demonstration data is illustrative, with masked account names. It does not represent actual business performance. Raw source datasets are not distributed.

## Architecture

The experiments share one Fabric Lakehouse and a governed Gold data layer. Two analytical paths reuse the underlying business data:

1. An existing Power BI Import semantic model is migrated to Direct Lake on OneLake, retaining the DAX calculations and report-facing metadata required for BI and agent use.
2. Three independently authored Semantic Views define a focused analytical layer, with published read-only semantic models and an additional account knowledge source.

A model-derived ontology is tested with the first path. An independently authored ontology is then tested with the second path, separating the conceptual business model from physical data bindings.

```mermaid
flowchart TD
    RAW["CSV and Parquet extracts"] --> LH["Fabric Lakehouse - Delta tables"]
    LH --> GOLD["Gold analytical layer"]
    PB["Existing Power BI Import model"] -. "Migrate metadata" .-> DL["Direct Lake semantic model"]
    GOLD --> DL
    DL --> REPORT["Power BI report"]
    DL --> DERIVED["Model-derived business ontology"]
    DERIVED --> OA["Built-in Ontology Agent"]
    DERIVED --> DLA["Direct Lake Data Agent"]
    GOLD --> MLV["Materialized Lake Views"]
    GOLD --> SV["Semantic Views: Bookings, ARR, Product Usage"]
    MLV --> SV
    SV --> PUB["Published read-only semantic models"]
    MLV --> AK["Account knowledge"]
    PUB --> SVA["Semantic Views Data Agent"]
    AK --> SVA
    PUB --> MINA["Minimal Ontology Data Agent"]
    AK --> MINA
    MINO["Independent, unbound business ontology"] --> MINA
    MLV -. "SQL metric experiment" .-> SQLO["Lakehouse-bound ontology"]
    GOLD -.-> SQLO
```

The Direct Lake migration preserved 74 explicit DAX measures, 11 business relationships, 10 business calculated columns and 140 curated business synonyms. The Semantic Views path focuses on nine governed metrics across three domain definitions.

The paths are alternatives evaluated during the research, not a single production deployment topology.

## Experiments

| Experiment | Architecture or activity | Outcome |
| --- | --- | --- |
| 1. Direct Lake migration | Power BI Import model and report to Fabric Lakehouse and Direct Lake | Migrated DAX, relationships, calculated objects and metadata; cloned and repaired the report; recorded regression checks passed. |
| 2. Model-derived ontology | Ontology generated from the Direct Lake semantic model | Refined technical entities into business concepts, retained semantic bindings and removed presentation-only measures. |
| 3. Built-in Ontology Agent | Business questions against the generated and refined ontology | Demonstrated business vocabulary and some correct results, but inconsistent application of ARR scenarios, customer rules and usage granularity. |
| 4. Direct Lake Data Agent | Dedicated Data Agent using the model-derived ontology and Direct Lake | Added instructions and DAX examples; exported agent configuration and benchmarked analytical answers. |
| 5. Semantic Views | Materialized Lake Views and YAML-based semantic definitions | Programmatic definition, deployment, publication and regression validation of governed domain metrics. |
| 6. Semantic Views Data Agent | Three published semantic models plus Lakehouse account knowledge, without an ontology | Tested analytical accuracy, cross-domain reasoning, visualizations and semantic drift. |
| 7. Independent business ontology | Unbound conceptual ontology plus the same Semantic View models and account knowledge | Successfully deployed and connected; explicit business instructions remained necessary for reliable rule application in the tested runtime. |
| 8. Explicit SQL metrics | Standalone Lakehouse-bound ontology with SQL metric definitions | Data-bound ontology deployed, but deployment of nine explicit SQL metrics was blocked by the required targetScopes property. |

See the [experiment findings](docs/experiment-findings.md) and [documentary evidence index](docs/README.md) for the research record, including screenshots, example conversations, technical diagnostics and limitations.

## Business Semantics

The project is designed around actual analytical behavior rather than generic table-to-query translation.

| Domain | Metric behavior | Business rules |
| --- | --- | --- |
| Bookings | Additive monthly commercial flows | Fiscal-year totals sum monthly bookings. Cumulative YTD snapshots must not be summed or combined with monthly flows. |
| ARR | Semi-additive recurring revenue balance | Use the latest available reporting month within the selected period. Preliminary, True and Backdated ARR are alternative scenarios, not additive components. Default to Preliminary ARR unless business context specifies otherwise. |
| Product usage | Non-additive distinct student counts; cumulative launches | Use independently calculated geography, product and grade-level scopes. Do not sum overlapping counts or cumulative school-year snapshots. |
| Customer and account knowledge | Context-dependent business entities | A paying Customer is a top-level account with positive customer-level ARR for the reporting month and scenario. Product usage can exist without direct commercial payment. |

Both fiscal and school years run from July through June.

The opportunity-level ARR audit correction illustrates why business rules belong in executable data and metric definitions wherever possible. For the Semantic View architecture, the ARR Materialized Lake View enforces default exclusion of Negative Opp and Replacement Opp opportunities before metric evaluation. The Direct Lake report architecture instead supports configurable audit exclusion through an additional calculation group and selector.

See [Semantic Views and Materialized Lake Views](semantic_views/README.md) and the [conceptual business ontology](ontology/conceptual-business-ontology.md).

## Validation and Evaluation

Validation is separated into different layers. Passing a metric regression test does not prove that an agent will select the right metric; passing an automated agent judgement does not prove every aspect of the response is correct.

### Data and semantic validation

| Validation suite | Recorded result |
| --- | ---: |
| Direct Lake migration regression suite | 295/295 passed |
| ARR Semantic View metric checks | 6/6 passed |
| Product Usage Semantic View metric checks | 21/21 passed |
| Independent unbound ontology deployment | 13 entity types, 14 relationships, 11 rules, 0 backing tables |

These results come from the saved outputs in the [migration validation notebook](notebooks/03_Semantic_Model_Validation.ipynb), [Semantic View management notebook](notebooks/08_Semantic_View_Management.ipynb), and [minimal ontology deployment notebook](notebooks/10_Deploy_Minimal_Business_Ontology.ipynb). They are snapshots of completed runs, not a promise that a new deployment will reproduce them unchanged.

### Data Agent evaluation

A common 15-question benchmark covers ARR, bookings and product usage. Independent reference queries calculate expected answers for each Fabric architecture before running the Fabric Data Agent Evaluation SDK.

| Agent | Saved automated judgement | Manual review |
| --- | ---: | --- |
| Direct Lake Data Agent | 12/15 (80.0%) | 14/15 (93.3%) after verifying two incorrectly failed responses |
| Semantic Views Data Agent | 14/15 (93.3%) | Additional manual conversational tests documented separately |
| Minimal Ontology Data Agent | Not scored in a comparable full benchmark | Targeted tests before and after adding explicit agent instructions |

The failed booking-category question illustrates a business semantics issue: the benchmark expects detailed stored booking buckets rather than a summarized classification. Other failures in the Direct Lake evaluation required manual verification of structured result and chart data.

Scores describe the saved evaluation runs and their reference datasets. They are not a controlled comparison of every later corrected configuration. The project also documents evaluation of an unpublished (sandbox) agent configuration and a broader manual test suite focused on business knowledge, charts, consistency and account qualification.

See [Evaluation methodology and artifacts](evaluation/README.md).

## Key Findings

1. **Accurate data is necessary but not sufficient.** Even with validated semantic metrics, an AI agent can select an incorrect ARR scenario, use the wrong aggregation level or redefine a Customer during a conversation.
2. **Business knowledge and metric execution are different responsibilities.** The ontology describes the business, while the semantic layer implements governed calculation logic. Documenting a rule does not guarantee its application in a generated query.
3. **Semantic drift can occur without a data or model change.** In the tested Fabric configurations, important rules had to be repeated in agent instructions. This improved behavior but introduced duplicated business definitions and potential drift between agents.
4. **Semantic Views offer modular governed definitions.** YAML represents domain-specific datasets, relationships and metrics; the tested publication workflow generates read-only semantic models for downstream consumption. ARR and Product Usage were generated, deployed, published and validated programmatically.
5. **Versioned definitions support recovery.** A schema refresh disrupted semantic model relationships during the ARR audit correction. Restoring a saved definition and coordinating changes across the Lakehouse, semantic model, ontology and agent were essential to recover the implementation.
6. **Evaluation itself requires validation.** Automated LLM-based judgements can misclassify correct answers. Numerical results, query scope, chart data and business explanations should be checked independently.
7. **The failed SQL metric deployment is a useful boundary.** The experiment did not establish whether SQL-defined ontology metrics offer equivalent dynamic filter and aggregation behavior to DAX. It established a deployment limitation in the tested implementation.

These observations describe the specific Fabric configurations and product capabilities tested in December 2026, including features in preview. They should not be generalized to every Fabric runtime, release or tenant.

## Repository Guide

| Location | Contents |
| --- | --- |
| [notebooks/](notebooks/README.md) | Fabric development, migration, validation, ontology management, agent evaluation and Semantic View notebooks with saved outputs. |
| [data/](data/) | Three SQL templates for Materialized Lake Views. |
| [semantic_model/](semantic_model/) | Exported Direct Lake semantic model definition. |
| [semantic_views/](semantic_views/README.md) | Bookings, ARR and Product Usage YAML definitions and semantic-layer design. |
| [ontology/](ontology/README.md) | Conceptual ontology, unbound deployment definition, experimental SQL metric payload and an additional Direct Lake model snapshot. |
| [agents/](agents/README.md) | Native agent exports, recorded instructions and configuration details. |
| [evaluation/](evaluation/README.md) | Benchmark questions, SQL reference definitions, manual competency questions and evaluation methodology. |
| [docs/](docs/README.md) | Experiment findings, supporting Word documents and original research archive. |
| [assets/screenshots/workspace/](assets/screenshots/workspace/) | Workspace, Lakehouse, semantic model and ontology inventory screenshots. |

![Fabric workspace showing development notebooks and Data Agents](assets/screenshots/workspace/01-workspace-notebooks-and-agents.webp)

## Project Scope and Reproduction

This repository is an architectural reference and evidence of a working experimental implementation, not a standalone deployment package.

To reproduce the experiments, an appropriately configured Fabric workspace, Lakehouse, source data and access to the relevant Fabric features are required. The migration also assumes an existing published Power BI Import semantic model and report. The notebooks use Fabric-native execution, Semantic Link, Semantic Link Labs, REST APIs, OneLake APIs and the Fabric Data Agent Evaluation SDK. Some operations require manual setup, including OneLake shortcuts, connections and agent configuration.

The exported artifacts contain environment-specific item and workspace references. Review and replace those references, provide required Notebook Resources, validate package/API compatibility, and review write or deployment flags before running the notebooks. Do not replay historical notebook cells against an existing production workspace without review. The original execution results are retained for documentation and may include intermediate diagnostics.

Source data, environment provisioning and the original Power BI project are outside this repository. Blue/Green deployment and production CI/CD automation are separate work.

## Related Projects

- [Power BI SaaS Analytics](https://github.com/KaterynaD/powerbi-saas-analytics) - the original business intelligence and semantic modeling implementation.
- [Snowflake Semantic Agent](https://github.com/KaterynaD/snowflake-semantic-agent) - the companion experiment using Snowflake Semantic Views, Cortex Agent and MCP for the same business analytics domains.

Together, these projects investigate governed business metrics, reusable business knowledge, AI agent architecture and analytical reliability across different platforms.
