# Agent Evaluation and Analytical Reliability

[Back to project overview](../README.md)

The evaluation strategy distinguishes correct data and metric implementation from reliable AI reasoning and answer presentation. It reuses a common benchmark from the companion [Snowflake Semantic Agent project](https://github.com/KaterynaD/snowflake-semantic-agent).

## Test Artifacts

| Artifact | Purpose |
| --- | --- |
| [agent_eval_questions.csv](agent_eval_questions.csv) | 15 benchmark questions, stable IDs, business domains, reference query IDs, evaluation criteria and expected analytical tool. |
| [ground_truth_queries.json](ground_truth_queries.json) | 15 independent SQL reference definitions with expected result row counts. |
| [manual-test-questions.md](manual-test-questions.md) | Broader documented manual question inventory, including charts, cross-domain analytics, business methodology and account qualification. |

The manual inventory and the SDK benchmark are separate test suites. The manual question numbering preserves the historical record and skips Q14; this is not a missing row from the 15-question SDK benchmark.

## Automated Evaluation Workflow

1. Load the benchmark with stable question IDs and analytical criteria.
2. Generate architecture-specific expected answers independently of the agent by executing reference queries against the governed Fabric data sources. The evaluation notebooks implement DAX reference queries for the relevant semantic models; the SQL JSON provides a separate reference definition.
3. Validate reference result shapes, serialize expected answers and construct an evaluation dataset.
4. Run a smoke test, then the full 15-question benchmark using the Fabric Data Agent Evaluation SDK.
5. Retrieve the summary and detailed judgements, preserve notebook outputs, and export evaluation results to Fabric Notebook Resources.
6. Review failures against actual queried data, chart values and the intended business definition. Do not equate evaluator judgement with ground truth.

The [Direct Lake evaluation notebook](../notebooks/06_Data_Agent_Evaluation.ipynb) also tests the unpublished agent in the sandbox stage. A deliberate change to the default ARR instruction produced a different answer, demonstrating that the draft configuration could be evaluated independently of the published configuration.

## Recorded Results

| Configuration | Automated judgement | Interpretation |
| --- | ---: | --- |
| Direct Lake Data Agent | 12/15 (80.0%) | Three questions were flagged by the evaluator. |
| Semantic Views Data Agent | 14/15 (93.3%) | The booking-category question was flagged. |
| Independent Minimal Ontology Data Agent | Not scored | Targeted qualitative tests examined business rule application before and after editing agent instructions. |

The automated results above are counted from the saved full-run detailed judgement tables in Notebooks 06 and 09. Intermediate result CSV files generated in Fabric are not separately distributed in this repository.

For the Direct Lake run, manual verification found that two of the three flagged responses matched the reference results (including structured/chart data), raising the manually verified result to 14/15 (93.3%). The remaining discrepancy involved detailed booking categories versus summarized booking classifications. See the [agent configuration and evaluation evidence](../docs/evidence/03-directlake-data-agent-configuration-and-evaluation.docx).

The Semantic Views score is the saved automated judgement, not an independently verified 93.3% accuracy claim. The architecture-specific benchmark datasets reflect their run-time model and exclusion rules; some recorded ARR reference values predate later reconciliation changes. Scores should therefore not be interpreted as a definitive head-to-head comparison of the final corrected configurations or as universal agent accuracy.

## Manual Competency Questions

Interactive testing covers behavior that a single numerical score cannot fully capture:

- Selecting an ARR scenario for forecasting or board reporting.
- Explaining why ARR snapshots and distinct student counts cannot be summed over time.
- Aggregating bookings across an entire fiscal year.
- Distinguishing a paying Customer from a school, district or organization with usage but no direct ARR.
- Combining financial and product analytics into an executive overview.
- Maintaining definitions and filter context across conversational follow-up questions.
- Producing suitable charts with complete and correct underlying data.

The [evidence index](../docs/README.md) includes recorded answers and diagnostics for the built-in Ontology Agent, Direct Lake Data Agent, Semantic Views Data Agent and minimal ontology experiment.

## Manual MCP Analytical Experience Tests

After completing the original Fabric experiments, the published Semantic Views Data Agent was connected to ChatGPT via the native MCP endpoint. Two documented ChatGPT sessions repeat a 17-question business test sequence covering Bookings, ARR, student engagement, cross-domain executive analytics, analytical reasoning, fiscal-year-end scenarios and account knowledge.

The second session begins with an explicit analytical collaboration framework:

- Use the Fabric Data Agent as the source of business data, preserve its numerical results and business definitions, and use only information from the current conversation.
- Request fresh data through the agent or clarify ambiguity when needed.
- Provide helpful charts, analytical comparisons and executive interpretation while identifying additional calculations and distinguishing them from results returned by Fabric.
- Avoid technical diagnostics unless explicitly requested.

The evidence illustrates the external interface's ability to present KPI summaries, additional charts and clearly identified derived analysis on top of the governed Fabric results. Comparisons with the native Fabric interface are qualitative; these sessions are not a new automated benchmark or a controlled accuracy comparison across identical runtime conditions. The recorded SDK results above remain unchanged.

- [Native Fabric Semantic Views Data Agent manual tests](../docs/evidence/06-semantic-views-agent-manual-tests.docx)
- [First ChatGPT MCP test session](../docs/archive/Microsoft%20Fabric%20Semantic%20Views%20Agent%20via%20ChatGPT.docx)
- [Second ChatGPT MCP test session](../docs/archive/Microsoft%20Fabric%20Semantic%20Views%20Agent%20via%20ChatGPT%20v2.docx)
- [Integration setup and selected example outputs](../mcp/README.md)

## What the Tests Demonstrate

- Correct data and calculations are prerequisites, but they do not guarantee correct analytical query generation.
- Conversational consistency and reproducibility are distinct from correctness.
- The same agent may select different business definitions between sessions or even within one session.
- Automated judgement must be verified against the actual result, especially for rankings, charts, formatting and ambiguous business classifications.
