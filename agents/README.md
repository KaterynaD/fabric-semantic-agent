# Fabric Data Agent Configurations

[Back to project overview](../README.md)

Three Data Agent configurations were developed to compare model-derived business knowledge, domain-specific Semantic Views and an independent business ontology.

## Configurations

| Export | Analytical sources and context | Experimental role |
| --- | --- | --- |
| [SaaS_Business_Analytics_Agent.json](SaaS_Business_Analytics_Agent.json) | Model-derived ontology with the nested SaaS_DirectLake semantic model | Dedicated agent over a mature Power BI semantic model and ontology; instructions, DAX examples and benchmark evaluation. |
| [SaaS_Analytics___Semantic_Views.json](SaaS_Analytics___Semantic_Views.json) | Published Bookings, ARR and Product Usage models, plus the Lakehouse account knowledge source | Tests a focused governed semantic layer without an ontology. |
| [SaaS_Analytics_Minimal_Agent.json](SaaS_Analytics_Minimal_Agent.json) | Independent minimal business ontology plus the same three published models and account knowledge | Tests whether reusable conceptual business knowledge can be separated from physical metrics and agent instructions. |

The first two JSON files include draft and published stage definitions. The minimal-agent export contains draft stage parts. Some exports additionally preserve decoded parts and staging diagnostics.

## Agent Instructions

| File | Purpose |
| --- | --- |
| [direct-lake-initial-agent-instructions.md](direct-lake-initial-agent-instructions.md) | Initial Direct Lake agent instructions, before later business-rule refinements. |
| [directlake-ontology-initial-data-source-instructions.md](directlake-ontology-initial-data-source-instructions.md) | Initial source-level guidance for using governed DAX measures and aggregation rules. |
| [semantic-views-agent-instructions.md](semantic-views-agent-instructions.md) | Documented instruction version for the Semantic Views Agent, including domain selection, ARR scenarios, customer qualification and conversational consistency. |

The Markdown documents are readable historical instruction snapshots, not necessarily byte-for-byte copies of the saved active configuration. The JSON exports contain the persisted aiInstructions in their stage configuration parts. The Semantic Views and minimal-agent stage exports each contain 15,000-character instruction values; do not assume the longer documented Markdown prompt was saved verbatim.

The native Direct Lake export also contains nested semantic model datasource and few-shot configuration parts. Example query availability in an export does not by itself establish that every example was validated or selected by the agent.

## Business Knowledge and Agent Behavior

The agents were required to distinguish:

- ARR scenarios and period-end snapshot logic.
- Monthly bookings versus cumulative YTD bookings.
- Distinct students versus launch events, overlapping product and grade scopes, and appropriate usage geography.
- Paying Customers versus subordinate Accounts, state-funded districts and product users that may not directly pay.

For the model-derived and minimal ontology configurations, testing showed that ontology-level rule descriptions did not reliably become execution-level constraints. Repeating the critical rules in agent instructions improved results. The Semantic Views Agent also demonstrated semantic drift without any underlying data or model changes.

These observations motivate reusable business knowledge, governed metric definitions, explicit query constraints and independent evaluation rather than relying solely on a large agent prompt.

## Management and Evaluation

- [Data Agent Management notebook](../notebooks/05_Data_Agent_Management.ipynb) - export the available agent definition and investigate example query validation.
- [Direct Lake Data Agent evaluation](../notebooks/06_Data_Agent_Evaluation.ipynb)
- [Semantic Views Data Agent evaluation](../notebooks/09_Semantic_Views_Agent_Evaluation.ipynb)
- [Evaluation methodology and results](../evaluation/README.md)
- [Manual test records](../docs/README.md)

Exports retain native configuration and environment-bound references for inspection and version control. They are not portable, one-click deployment packages. Any redeployment requires source remapping, runtime and stage review, permissions and validation.

## External MCP Integration

The published SaaS Analytics - Semantic Views Data Agent was successfully connected to ChatGPT through its native Fabric MCP endpoint using Microsoft Entra ID OAuth. This is an additional interface to the existing agent, not a fourth Fabric Data Agent configuration. The agent's governed semantic models, account knowledge and published instructions remain the analytical foundation.

The external experiment evaluates how ChatGPT presents, combines and interprets results returned by the agent. Its separate conversational instructions are documented in the second manual MCP test; they are not changes to the exported Fabric agent configuration.

- [MCP connection setup and experimental examples](../mcp/README.md)
- [MCP experiment documents](../docs/README.md#mcp-integration-and-experiment)
