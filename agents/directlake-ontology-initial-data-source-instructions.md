# Initial Direct Lake data source instructions

Historical instruction snapshot recorded during initial configuration; not the final deployed configuration.

Use existing DAX business measures, not raw fact sums. Filter reporting periods by DIM_MONTH[MON_LASTDAY]. Fiscal and school years run July-June.

ARR: month-end snapshot; never sum across months or ARR scenarios (True, Preliminary, Backdated).

Customers: use scenario-specific customer measures; group by DIM_ACCOUNT[CUSTOMER_NAME], not account IDs.

Retention: NDR/GDR apply only to Preliminary and Backdated ARR; evaluate at one month end.

Bookings: Monthly Bookings are additive over time; never sum YTD snapshots.

Usage: use Students/Launches Monthly or SYTD measures at the requested geography and one month end. Never sum repeated snapshot values, distinct students or SYTD snapshots. Default Product and Grade Level to "(All)"; product categories overlap.

Engagement: use Launches per Student measures.

Licensing: use Licensed Students and License Utilization %. Capacity is an estimate, not exact seats; utilization may exceed 100%.

Use PY measures for prior-year comparisons. Do not average or sum ratios.
