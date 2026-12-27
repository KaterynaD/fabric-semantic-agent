# Fabric semantic agent experiments — findings

This is a research record of the tested Microsoft Fabric configurations for a fictional educational SaaS business. The experiments use common ARR, bookings, product usage and account-level questions to compare how semantic definitions and business knowledge are used. Results are observations of the tested configurations, not universal claims about Fabric.

## Experiment 1 — Power BI semantic model, Direct Lake and model-derived ontology

A Power BI semantic model and report were migrated to Fabric and a Direct Lake analytical model was prepared. The ontology generated from the semantic model was refined toward business concepts rather than report-specific calculation helpers.

Testing the ontology's built-in agent revealed an important distinction: correctly explaining a business rule did not guarantee that it was applied in a query. Several results agreed with the Snowflake reference, but incorrect ARR scenario selection, customer qualification, and usage granularity were observed.

The dedicated Direct Lake Data Agent provided an additional instruction layer. The exported ontology context inspected during testing contained entities, properties, physical mappings and example queries, but not the separately documented ontology business rules. Duplicating relevant rules in agent instructions improved the answers.

For one documented 15-question evaluation run, the automated score was 12/15 (80%). Manual verification of two incorrectly failed responses, including chart data, raised the verified score to 14/15 (93.3%). This result applies to that benchmark run; the evaluator itself needed verification.

An ARR audit relationship correction also exposed a recovery problem: a data-and-schema refresh in the UI removed 11 relationships and reverted column mappings. Recovery required restoring the versioned TMSL definition and coordinating changes across the semantic model, ontology and agent instructions.

Evidence: [ontology development](evidence/01-semantic-model-derived-ontology.docx), [ontology agent tests](evidence/02-ontology-agent-manual-tests.docx), [data agent configuration and evaluation](evidence/03-directlake-data-agent-configuration-and-evaluation.docx), [manual data agent tests](evidence/04-directlake-data-agent-manual-tests.docx).

## Experiment 2 — Semantic Views and Materialized Lake Views

The second architecture used three Semantic Views (Bookings, ARR, Product Usage) and three Materialized Lake Views supporting ARR, product usage and account knowledge. The Data Agent consumed published semantic models and the account-knowledge Lakehouse view, without an ontology.

The experiment demonstrated programmatic development, deployment, publishing and validation of Semantic Views. In the tested implementation, publication produced read-only semantic models; the semantic definitions were maintained independently of report presentation logic.

A key finding was semantic drift within a single conversation: the agent changed its Customer definition while the underlying data and models remained unchanged. Explicit account qualification and ARR rules in the agent instructions improved behavior. Visualization output remained inconsistent in some tests, even when underlying numerical results were available.

Evidence: [Semantic View development](evidence/05-semantic-view-development.docx), [manual agent tests](evidence/06-semantic-views-agent-manual-tests.docx).

## Experiment 3 — Independent, unbound business ontology

A minimal conceptual business ontology was created independently of physical tables and a Data Agent was configured with that ontology, the published Semantic View models and account knowledge. This was intended to separate business knowledge from physical data and metric execution.

The agent initially failed to apply documented ARR defaults and Customer qualification rules. Diagnostic logs contained entity definitions but no evidence that the ontology business rules were retrieved or applied in the tested Standard Runtime configuration. Reusing the Semantic Views Agent instructions improved behavior without changing the ontology or data.

This demonstrates that architectural separation was possible; reliable propagation and enforcement of business rules was not demonstrated in this configuration.

Evidence: [independent business ontology](evidence/07-independent-business-ontology.docx).

## Experiment 4 — Lakehouse-bound ontology and explicit SQL metrics

A standalone ontology was successfully deployed with direct Lakehouse and Materialized Lake View bindings. The experiment attempted to represent nine existing additive, semi-additive and non-additive DAX measures as explicit SQL metrics.

Deployment of those metric definitions was blocked by a required targetScopes property that could not be represented using the tested TMDL path. No manual SQL metric creation option was found in the tested interface. The equivalent aggregation and filter-context behavior therefore could not be evaluated. This is a product implementation limitation observed in the experiment, not a demonstrated limitation of SQL.

Evidence: [explicit SQL metrics](evidence/08-lakehouse-bound-ontology-sql-metrics.docx).

## Cross-experiment conclusions

- A semantic layer can supply governed calculations, but an agent can still select an inappropriate metric, scenario or aggregation level.
- Defining a business rule in an ontology is not equivalent to enforcing that rule during analytical query execution.
- Business knowledge duplicated across agent instructions creates a maintenance and semantic-drift risk.
- Evaluation should verify actual numerical results, chart data and business reasoning, not just an automated aggregate score.
- Versioned definitions and recoverable exports are important when coordinating changes across Fabric layers.
- Connecting the published Fabric Data Agent to an external MCP client was identified as a potential follow-up; compatibility and analytical improvements were not established in these experiments.

The Power BI Desktop implementation and deployment/CI-CD workflows belong to their own repositories. This research record does not include the underlying business data or claim to be a complete independently deployable solution.
