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

## Experiment 5 - Native Fabric Data Agent through ChatGPT via MCP

The follow-up proposed in the Semantic Views Agent experiment was successfully completed. The published SaaS Analytics - Semantic Views Data Agent was connected directly to ChatGPT through its native MCP endpoint using Microsoft Entra ID OAuth and delegated Data Agent permissions. No custom MCP server, proxy, or additional application code was required.

The original 17 business questions were repeated through ChatGPT in two documented sessions. The second session established an explicit analytical collaboration framework: Fabric remained authoritative for business data, metric definitions, business rules and domain-specific conclusions, while ChatGPT was encouraged to explore, calculate derived comparisons, present findings and ask additional questions through MCP. Only data retrieved through MCP and the current conversation could be used.

### Findings

- **The analytical experience depends on more than the underlying semantic layer.** The native Fabric interface previously demonstrated correct metric retrieval alongside inconsistent chart generation and a relatively transactional response style. Using the same published Data Agent through ChatGPT demonstrated a richer, more exploratory business analytics experience without rebuilding the semantic models or the Fabric agent.
- **An external reasoning layer can add analytical value.** In the bookings example, ChatGPT presented monthly results returned by Fabric, calculated quarterly contributions and additional seasonality measures, and connected those findings to forecasting and sales planning. It identified the additional calculations and distinguished them from the Fabric agent's findings.
- **Cross-domain results can become a coherent business narrative.** The September 2026 executive overview combined bookings, month-end ARR and student reach in one KPI presentation, connecting the returned metrics with comparisons and interpretation. The account-knowledge example used an illustrative hierarchy diagram to explain how organizations can have product usage without being direct paying Customers.
- **Presentation is an independent architectural responsibility.** KPI cards, tables, charts, executive summaries and illustrative diagrams can be created by the external interface using the governed results. This allows the presentation layer to be improved independently of the data and semantic models, rather than relying exclusively on the native Fabric visualization behavior.
- **A second reasoning layer needs a clear analytical contract.** Because the MCP tool is itself a Data Agent rather than a direct semantic query interface, both Fabric and ChatGPT participate in reasoning. The external assistant must preserve returned business meanings and numerical results, label derived insights, and request clarification through the agent rather than silently substituting its own assumptions or prior knowledge. The second session demonstrates how explicit collaboration instructions support this separation while allowing analytical freedom.

The experiment establishes successful interoperability and demonstrates qualitative improvements in analytical presentation, synthesis and business interpretation. It does not establish that MCP improves the native Fabric agent's query generation, metric selection or underlying numerical accuracy. The original SDK benchmark results remain unchanged.

Evidence: [MCP connection and examples](../mcp/README.md), [original Entra ID setup](archive/MCP%20server%20Entra%20ID%20setup.docx), [native Fabric manual tests](evidence/06-semantic-views-agent-manual-tests.docx), [first ChatGPT session](archive/Microsoft%20Fabric%20Semantic%20Views%20Agent%20via%20ChatGPT.docx), [second ChatGPT session and collaboration framework](archive/Microsoft%20Fabric%20Semantic%20Views%20Agent%20via%20ChatGPT%20v2.docx).

## Cross-experiment conclusions

- A semantic layer can supply governed calculations, but an agent can still select an inappropriate metric, scenario or aggregation level.
- Defining a business rule in an ontology is not equivalent to enforcing that rule during analytical query execution.
- Business knowledge duplicated across agent instructions creates a maintenance and semantic-drift risk.
- Evaluation should verify actual numerical results, chart data and business reasoning, not just an automated aggregate score.
- Versioned definitions and recoverable exports are important when coordinating changes across Fabric layers.
- Fabric's native MCP endpoint and Microsoft Entra ID OAuth enable a working external ChatGPT analytics interface without a custom MCP server.
- Governed metrics, business knowledge, analytical reasoning and presentation are complementary but distinct architectural responsibilities. The MCP experiment demonstrates that the external reasoning and presentation layer can enrich the business analytics experience while retaining the existing Fabric analytical backend.
- Multi-agent collaboration introduces another boundary for semantic integrity. The external assistant should preserve the agent's authoritative results, distinguish derived analysis and interpretation, and use follow-up tool calls to resolve ambiguity instead of silently overriding the source.

The Power BI Desktop implementation and deployment/CI-CD workflows belong to their own repositories. This research record does not include the underlying business data or claim to be a complete independently deployable solution.
