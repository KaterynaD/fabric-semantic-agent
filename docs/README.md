# Research Documentation and Evidence

[Back to project overview](../README.md)

Start with [experiment-findings.md](experiment-findings.md), a consolidated account of the Fabric research results, including the follow-up MCP integration and comparative analytical experience. The original evidence includes development screenshots, configuration choices, diagnostic information, manual agent conversations, query outputs and observed limitations.

## Evidence Index

| Document | What it records |
| --- | --- |
| [01 - Model-derived ontology](evidence/01-semantic-model-derived-ontology.docx) | Ontology generation from the Power BI semantic model, conceptual refinement, entity relationships and initial rule interpretation. |
| [02 - Built-in Ontology Agent manual tests](evidence/02-ontology-agent-manual-tests.docx) | One-session business questions, analytical results, incorrect scenario selection, entity identification and query scope. |
| [03 - Direct Lake Data Agent configuration and evaluation](evidence/03-directlake-data-agent-configuration-and-evaluation.docx) | Agent instructions, source-level guidance, DAX examples, export, evaluation and manual evaluator verification. |
| [04 - Direct Lake Data Agent manual tests](evidence/04-directlake-data-agent-manual-tests.docx) | Detailed business questions, answers and the coordinated ARR audit correction across the Fabric stack. |
| [05 - Semantic View development](evidence/05-semantic-view-development.docx) | Architectural rationale, Materialized Lake Views, YAML definitions, publication and validation. |
| [06 - Semantic Views Data Agent manual tests](evidence/06-semantic-views-agent-manual-tests.docx) | Business reasoning, visualization issues, semantic drift, revised instructions and future MCP research questions. |
| [07 - Independent business ontology](evidence/07-independent-business-ontology.docx) | Minimal conceptual ontology, unbound deployment, mixed-source Data Agent and targeted tests of business rule propagation. |
| [08 - Lakehouse-bound ontology and explicit SQL metrics](evidence/08-lakehouse-bound-ontology-sql-metrics.docx) | SQL metric experiment, deployment blocker and remaining research questions. |

Word documents can be downloaded and opened for the complete evidence, including embedded screenshots. Some documents describe early configurations or planned steps rather than the final deployed state; the notebooks and native definitions provide complementary technical artifacts.

## MCP Integration and Experiment

The published Semantic Views Data Agent was subsequently connected to ChatGPT via its native MCP endpoint. The setup and two manual analytical test sessions are preserved in the original research archive.

| Document | What it records |
| --- | --- |
| [MCP connection guide](../mcp/README.md) | Reproducible native Fabric MCP connection, Microsoft Entra ID OAuth registration and delegated permissions, ChatGPT configuration and example analytical outputs. |
| [MCP server Entra ID setup](archive/MCP%20server%20Entra%20ID%20setup.docx) | Original configuration evidence for the working OAuth integration. |
| [Microsoft Fabric Semantic Views Agent via ChatGPT](archive/Microsoft%20Fabric%20Semantic%20Views%20Agent%20via%20ChatGPT.docx) | First documented manual test session using the Fabric agent through ChatGPT; business questions and responses. |
| [Microsoft Fabric Semantic Views Agent via ChatGPT v2](archive/Microsoft%20Fabric%20Semantic%20Views%20Agent%20via%20ChatGPT%20v2.docx) | Second test session, beginning with explicit analytical collaboration instructions and followed by the same 17 business questions, with screenshots of responses and visualizations. |

Use [the native Fabric agent manual tests](evidence/06-semantic-views-agent-manual-tests.docx) alongside these records for a qualitative comparison of the two analytical interfaces. The MCP sessions are separate from the saved automated Fabric Data Agent evaluations.

## Workspace Screenshots

- [Development notebooks and Data Agents](../assets/screenshots/workspace/01-workspace-notebooks-and-agents.webp)
- [Lakehouse and Semantic View models](../assets/screenshots/workspace/02-lakehouse-and-semantic-views.webp)
- [Ontologies and Direct Lake artifacts](../assets/screenshots/workspace/03-ontologies-and-directlake.webp)

The workspace inventory also shows Blue/Green experiment items belonging to the separate deployment work.

## Original Research Archive

The [archive/](archive/) directory preserves the working documents and earlier notes, including alternate document versions and related Blue/Green deployment research. The curated evidence directory and consolidated findings are the recommended reading path for this repository. The archive contains supporting historical material as well as the completed MCP setup and follow-up experiments indexed above.

Product behavior discussed in the documents reflects the tested Fabric configuration and the available preview features at the time of the experiments.
