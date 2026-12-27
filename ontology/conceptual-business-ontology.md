# SaaS Analytics — Minimal Business Ontology

A scenario-specific ontology representing the minimum business knowledge required for financial performance, product adoption, and student engagement analytics.

## 1. Business concepts
| Concept | Type | Domain |
| --- | --- | --- |
| Account | Entity | Shared |
| Opportunity | Entity | Financial |
| Opportunity Product Line | Entity | Financial |
| Booking | Event | Financial |
| Recurring Revenue | State | Financial |
| Student | Entity | Product Usage |
| Lesson | Entity | Product Usage |
| Lesson Launch | Event | Product Usage |
| Reporting Period | Temporal Entity | Shared |

## 2. Business relationships

### Financial domain
- An Account has Opportunities.
- An Opportunity contains Opportunity Product Lines.
- Opportunity Product Lines generate Bookings.
- Opportunity Product Lines contribute to Recurring Revenue.

### Product Usage domain
- An Account has associated Students.
- A Student performs Lesson Launches.
- A Lesson Launch represents the launch of a Lesson.

### Temporal context
- Bookings occur within a Reporting Period.
- Recurring Revenue is measured as of a Reporting Period.
- Lesson Launches occur within a Reporting Period.

## 3. Business measures
| Business measure | Measures |
| --- | --- |
| Bookings | Monetary value of Bookings |
| ARR | Annualized value of Recurring Revenue |
| Launches | Number of Lesson Launch events |
| Active Students | Number of distinct Students who launched Lessons |

## 4. Mapping to the Semantic Layer
| Conceptual measure | Semantic View | Implemented metrics |
| --- | --- | --- |
| Bookings | Bookings | Monthly Bookings, YTD Bookings |
| ARR | ARR | Preliminary ARR, True ARR, Backdated ARR |
| Launches | Product_Usage | Launches SYTD |
| Active Students | Product_Usage | Students SYTD |

## 5. Core Business Rules
| Ontology element | Business Rule |
| --- | --- |
| Reporting Period | The fiscal year and school year run from July through June. |
| Account | An Account may represent a school, district, state department of education, or another commercial organization. Commercial and educational organizational hierarchies do not necessarily coincide. |
| Account, ARR | A Customer is a top-level commercial account identified by its Account Name being equal to its Customer Name . Its total ARR, including contributions from all subordinate accounts sharing the same Customer Name, must be strictly positive for the applicable reporting period and ARR scenario. |
| Account, Student | Schools and districts may receive product access through state-sponsored initiatives or other indirect commercial arrangements without being paying Customers themselves. |
| Opportunity, Booking, Recurring Revenue | Closed Won and invoiced opportunities generate Bookings. Eligible opportunity product lines contribute to Recurring Revenue. |
| ARR | The business recognizes three ARR scenarios: Preliminary, True, and Backdated. Preliminary ARR is the default business reporting scenario. |
| Opportunity, ARR | Opportunities classified as Negative Opp or Replacement Opp are excluded from ARR by default. |
| Student, Lesson Launch | A Student is considered active if they have launched at least one Lesson during the applicable reporting period. Student engagement is normally evaluated within the school year. |

### ARR scenario definitions
| Scenario | Business definition |
| --- | --- |
| Preliminary ARR | Expected recurring revenue based on the same initial recognition principles as True ARR, but allowing for delayed renewals through business-defined grace periods: six months for State/Business Development, 90 days for Texas districts, and 60 days for other districts. Preliminary ARR is the default scenario for operational reporting, financial forecasting, and long-term revenue trend analysis. |
| True ARR | Confirmed recurring revenue based on actual invoicing and commercial confirmations. Closed Won opportunities contribute to ARR from the later of the contractual start date and the invoice date. Closed Lost renewals are reflected based on their close dates. No renewal grace periods or retrospective adjustments to contractual start dates apply. True ARR represents the confirmed financial position of the business. |
| Backdated ARR | Historically adjusted recurring revenue attributed to the applicable contractual periods rather than the dates of commercial confirmation. Late invoicing or opportunity close confirmations may retrospectively change historical ARR within a rolling 12-month adjustment window. No renewal grace periods apply. Backdated ARR provides a historically restated view of recurring revenue. |

*Extracted from the documented conceptual design. This is a human-readable definition, not an importable Fabric deployment payload.*
