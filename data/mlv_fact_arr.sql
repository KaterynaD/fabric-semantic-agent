CREATE OR REPLACE MATERIALIZED LAKE VIEW {{TARGET_SCHEMA}}.mlv_fact_arr AS

WITH opportunities_issues AS (
    SELECT
        a.OPPORTUNITY_ID,
        CONCAT_WS(
            ', ',
            SORT_ARRAY(COLLECT_LIST(i.ISSUE))
        ) AS ISSUES
    FROM gold.dim_arr_audit a
    JOIN gold.dim_arr_issue i
        ON a.ISSUE_ID = i.ISSUE_ID
    GROUP BY a.OPPORTUNITY_ID
)

SELECT
    fa.ARR_TYPE,
    fa.MON_YEAR,
    fa.MON_LASTDAY,
    fa.FISCALYEAR,
    fa.FISCALYEAR_MON,
    fa.BUCKET,
    fa.ACCOUNT_ID,
    SUM(fa.TOTAL_PRICE) AS TOTAL_PRICE,
    SUM(fa.PARENT_TOTAL_PRICE) AS PARENT_TOTAL_PRICE,
    SUM(fa.ARR_AMOUNT) AS ARR_AMOUNT,
    MAX(fa.LOADDATE) AS LOADDATE
FROM gold.fact_arr fa
LEFT OUTER JOIN opportunities_issues i
    ON fa.OPPORTUNITY_ID = i.OPPORTUNITY_ID
WHERE CURRENT_DATE() BETWEEN
        fa.ARR_ACTIVATION_DATE AND fa.ARR_DEACTIVATION_DATE
    AND LOWER(COALESCE(i.ISSUES, 'Valid'))
        NOT LIKE '%negative opp%'
    AND LOWER(COALESCE(i.ISSUES, 'Valid'))
        NOT LIKE '%replacement opp%'
    AND fa.RECORD_TYPE = 'ARR'
GROUP BY
    fa.ARR_TYPE,
    fa.RECORD_TYPE,
    fa.MON_YEAR,
    fa.MON_LASTDAY,
    fa.FISCALYEAR,
    fa.FISCALYEAR_MON,
    fa.BUCKET,
    fa.ACCOUNT_ID;
