# Fabric Development Notebooks

[Back to project overview](../README.md)

The notebooks document the development process in Microsoft Fabric, from Lakehouse preparation and Power BI migration to ontology and Semantic View experiments. The saved outputs are part of the research evidence.

## Notebook Guide

| Notebook | Responsibility |
| --- | --- |
| [01 - Lakehouse Data Preparation](01_Lakehouse_Data_Preparation.ipynb) | Load eight CSV/Parquet source datasets into managed Delta tables, build the Gold layer, create/check shortcuts, and materialize ARR, usage and licensing data. |
| [02 - Semantic Model Migration](02_Semantic_Model_Migration.ipynb) | Migrate the published SaaS Import semantic model to Direct Lake on OneLake; recreate relationships, measures, calculated objects, metadata, hierarchies and curated synonyms; repair ARR audit rules and document model recovery. |
| [03 - Semantic Model Validation](03_Semantic_Model_Validation.ipynb) | Compare source and target DAX results, resolve a customer-count precision issue, execute regression checks, clone the report and document visual repairs. |
| [04 - Ontology Management](04_Ontology_Management.ipynb) | Export, refine, deploy and validate a model-derived ontology; fix bindings, remove presentation-specific metrics, synchronize the ARR audit relationship and export definitions. |
| [05 - Data Agent Management](05_Data_Agent_Management.ipynb) | Retrieve native Data Agent definitions, inspect encoded configuration and investigate example query validation. |
| [06 - Data Agent Evaluation](06_Data_Agent_Evaluation.ipynb) | Build independent DAX ground truth for 15 benchmark questions; evaluate the published Direct Lake Data Agent and test a draft agent in the sandbox stage. |
| [07 - Semantic View Data Preparation](07_Semantic_View_Data_Preparation.ipynb) | Create and reconcile Materialized Lake Views for ARR, product usage and account knowledge, including account metrics preparation. |
| [08 - Semantic View Management](08_Semantic_View_Management.ipynb) | Export OneLake YAML, generate ARR and Product Usage definitions, deploy and publish Semantic Views, and validate the generated semantic models. The UI-created Bookings definition is the initial reference. |
| [09 - Semantic Views Agent Evaluation](09_Semantic_Views_Agent_Evaluation.ipynb) | Generate reference answers from published semantic models and run the same 15-question benchmark against the Semantic Views Data Agent. |
| [10 - Deploy Minimal Business Ontology](10_Deploy_Minimal_Business_Ontology.ipynb) | Deploy an independent unbound ontology, retrieve its definition and validate that it has no physical data bindings. |
| [Ontology Management](Ontology_Management.ipynb) | Supplemental exploratory ontology export, adjustment, creation and comparison operations. Retained as part of the development history. |

## Logical Development Sequence

1. Prepare the Lakehouse and Gold tables (01).
2. Migrate and validate the Direct Lake semantic model and cloned report (02-03).
3. Refine the generated ontology, configure the dedicated Data Agent, and evaluate it (04-06).
4. Prepare the focused analytical data layer, publish Semantic Views and evaluate a separate agent (07-09).
5. Deploy and test an independent business ontology alongside the Semantic Views sources (10).

The SQL metric experiment is supplied as an [experimental ontology definition](../ontology/SaaS_Analytics_Explicit_SQL_Ontology.json) and [documented evidence](../docs/evidence/08-lakehouse-bound-ontology-sql-metrics.docx); it is not represented as a successful end-to-end notebook deployment.

## Execution and Reproducibility

The notebooks are exported Fabric notebooks, not generic local Python notebooks. They use the attached Lakehouse and Spark session, Fabric authentication, Semantic Link (sempy.fabric), Semantic Link Labs (sempy_labs), REST APIs and the Fabric Data Agent Evaluation SDK.

Before rerunning:

- Create or select the appropriate workspace and Lakehouse, and provide the source extracts and published Import model required by the migration.
- Resolve workspace, Lakehouse, semantic model, ontology and agent identifiers for the target environment.
- Upload the relevant definitions and benchmark inputs to Notebook Resources at the paths specified in the notebook.
- Complete manual checkpoints for OneLake shortcuts, cloud connections, report binding and agent source configuration.
- Review all write, overwrite, deployment, refresh and update cells. Some saved configuration values enable writes; historical recovery or diagnostic cells are not a universal deployment sequence.
- Review package versions and API compatibility. The experiments used available Fabric features and SDKs at the time of testing.
- Re-run validation in the intended environment rather than treating previous saved outputs as current state.

Some rich Fabric widget outputs may not render fully in GitHub's notebook viewer. The text outputs, documented benchmark judgements, and [experiment evidence](../docs/README.md) remain useful for reviewing the results.
