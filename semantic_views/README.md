# Semantic Views and Materialized Lake Views

[Back to project overview](../README.md)

The second analytical architecture separates core business metrics from the existing presentation-oriented Power BI model. YAML-based Semantic Views define focused domains and publish governed, read-only semantic models used by the Data Agent.

## Physical Data Preparation

The source is the Gold layer in the existing Fabric Lakehouse. Three Materialized Lake Views are prepared in the semantic_poc schema.

| SQL template | Purpose |
| --- | --- |
| [mlv_fact_arr.sql](../data/mlv_fact_arr.sql) | Prepare ARR at reporting month, scenario, bucket and account grain. Filter to active ARR records and exclude entire opportunities associated with Negative Opp or Replacement Opp audit issues. |
| [mlv_fact_product_usage.sql](../data/mlv_fact_product_usage.sql) | Expose precomputed cumulative distinct student counts and launch events with explicit geography, school year, grade and product context. |
| [mlv_account_knowledge.sql](../data/mlv_account_knowledge.sql) | Enrich account records with commercial, licensing, usage, training and support context for account-level reasoning. |

The SQL templates use the TARGET_SCHEMA placeholder. Substitute the intended schema and confirm the Gold inputs exist before executing. The original data preparation in [Notebook 07](../notebooks/07_Semantic_View_Data_Preparation.ipynb) includes source preparation and reconciliation queries.

Bookings and the conformed calendar and account dimensions reuse Gold tables directly.

## Semantic View Definitions

| Definition | Data sources | Governed metrics |
| --- | --- | --- |
| [Bookings.yaml](Bookings.yaml) | gold.fact_booking, gold.dim_month, gold.dim_account | Monthly Bookings; YTD Bookings |
| [ARR.yaml](ARR.yaml) | semantic_poc.mlv_fact_arr, gold.dim_month, gold.dim_account | Preliminary ARR; True ARR; Backdated ARR |
| [Product_Usage.yaml](Product_Usage.yaml) | semantic_poc.mlv_fact_product_usage, gold.dim_month | Students SYTD; Launches SYTD; School Launches per Student SYTD; Active Districts SYTD |

There are nine governed metrics across the three definitions. The published Semantic Views are intentionally narrower than the original Power BI model and do not recreate its retention, licensing or report-interaction logic.

### Aggregation Semantics

- **Monthly Bookings:** additive flows over nonoverlapping reporting periods. YTD Bookings are cumulative snapshots and are selected as of a period end rather than summed across months.
- **ARR:** semi-additive balances. The latest available reporting month in a selected period is used consistently; alternative scenarios must never be added together.
- **Students SYTD:** non-additive distinct counts. Select the appropriate precomputed geography and independently calculated overall product and grade categories.
- **Launches SYTD:** cumulative activity events; additive across appropriate nonoverlapping schools, but not across cumulative time snapshots or overlapping product and grade categories.
- **Account knowledge:** organizational context is not a substitute for governed financial qualification or product usage metrics.

## Development and Validation

The Bookings definition was first created in the Fabric UI and exported as the reference format. ARR and Product Usage were generated programmatically. The management notebook deploys YAML to the OneLake Context folder, verifies the uploaded content, publishes the Semantic View and queries the generated model using DAX.

| Metric validation suite | Passed |
| --- | ---: |
| ARR | 6/6 |
| Product Usage | 21/21 |

See [Notebook 08](../notebooks/08_Semantic_View_Management.ipynb) for the definition generation, OneLake deployment, publishing, updates and regression tests.

![Published Semantic View models and Lakehouse inventory](../assets/screenshots/workspace/02-lakehouse-and-semantic-views.webp)

## Role in the Agent Architecture

The [Semantic Views Data Agent](../agents/README.md) consumes the three published semantic models and the account knowledge Materialized Lake View. The same sources are also combined with an independent business ontology in the minimal ontology experiment.

The YAML definitions and published models govern metrics. Business interpretation and tool selection remain separate responsibilities of the agent. In the tested configuration, correct metric definitions alone did not prevent the agent from changing its Customer definition within a conversation.

See the [manual experiment record](../docs/evidence/06-semantic-views-agent-manual-tests.docx) for examples.
