{{ config(
    materialized='incremental',
    unique_key='ID',
) }}


WITH FILTERED_CA_ANTIBODY AS (
    SELECT
        GEO,
        SEX_AT_BIRTH,
        AGE_GROUP,
        CASE 
          WHEN VALUE = '' OR VALUE IS NULL THEN NULL
          ELSE TRY_CAST(VALUE AS DECIMAL(10,2))
        END AS ANTIBODY_PERCENT
    FROM {{ source('CLEANED_DATA', 'SILVER_CA_ANTIBODY') }}
    WHERE Characteristics = 'Percent'
      AND VALUE IS NOT NULL 
      AND VALUE <> ''
),
PIVOTED_CA_ANTIBODY AS (
    SELECT *
    FROM (
        SELECT 
            GEO,
            REPLACE(UPPER(SEX_AT_BIRTH), ' ', '_') || '_' || 
            REPLACE(UPPER(AGE_GROUP), ' ', '_') AS DEMO_GROUP,
            ANTIBODY_PERCENT
        FROM FILTERED_CA_ANTIBODY
    )
    PIVOT (
        MAX(ANTIBODY_PERCENT) FOR DEMO_GROUP IN (
            'BOTH_SEXES_AGES_1_AND_OVER',
            'BOTH_SEXES_AGES_1_TO_19',
            'BOTH_SEXES_AGES_20_TO_59',
            'BOTH_SEXES_AGES_60_AND_OVER',
            'MALES_AGES_1_AND_OVER',
            'MALES_AGES_1_TO_19',
            'MALES_AGES_20_TO_59',
            'MALES_AGES_60_AND_OVER',
            'FEMALES_AGES_1_AND_OVER',
            'FEMALES_AGES_1_TO_19',
            'FEMALES_AGES_20_TO_59',
            'FEMALES_AGES_60_AND_OVER'
        )
    ) AS p (GEO, BOTH_SEXES_AGES_1_AND_OVER, BOTH_SEXES_AGES_1_TO_19, BOTH_SEXES_AGES_20_TO_59, BOTH_SEXES_AGES_60_AND_OVER, MALES_AGES_1_AND_OVER, MALES_AGES_1_TO_19, MALES_AGES_20_TO_59, MALES_AGES_60_AND_OVER, FEMALES_AGES_1_AND_OVER, FEMALES_AGES_1_TO_19, FEMALES_AGES_20_TO_59, FEMALES_AGES_60_AND_OVER)
),
PIVOTED_CA_COVID_TESTS AS (
    SELECT *
    FROM (
      SELECT
        GEO,
        REF_DATE,
        CASE 
          WHEN VALUE = '' OR VALUE IS NULL THEN NULL
          ELSE TRY_CAST(VALUE AS DECIMAL(10,2))
        END AS VALUE,
        COVID_19_RAPID_TEST_KITS_DEMAND_AND_USAGE AS USAGE_CATEGORY
      FROM {{ source('CLEANED_DATA', 'SILVER_CA_COVID_TESTS') }}
      WHERE VALUE IS NOT NULL AND VALUE <> ''
    )
    PIVOT (
      MAX(VALUE) FOR USAGE_CATEGORY IN (
        'Percent of businesses that used COVID-19 rapid test kits to test on-site employees',
        'Percent of businesses that did not use COVID-19 rapid test kits to test on-site employee',
        'Percent of businesses that plan to use COVID-19 rapid test kits to test on-site employees in the next three months',
        'Percent of businesses that do not plan to use COVID-19 rapid test kits to test on-site employees in the next three months',
        'Percent of businesses that don''t know if they will be using COVID-19 rapid test kits to test on-site employees in the next three months',
        'Percent of businesses that, on average, test employees using COVID-19 rapid test kits once a week',
        'Percent of businesses that, on average, test employees using COVID-19 rapid test kits more than twice a week',
        'Percent of businesses that, on average, test employees using COVID-19 rapid test kits less than once a week'
      )
    ) AS pivot_table (
      GEO,
      REF_DATE,
      PCT_USED_ONSITE_RAW,
      PCT_NOT_USED_ONSITE_RAW,
      PCT_PLAN_TO_USE_RAW,
      PCT_DO_NOT_PLAN_RAW,
      PCT_DONT_KNOW_RAW,
      PCT_TEST_ONCE_WEEKLY_RAW,
      PCT_TEST_MORE_THAN_TWICE_RAW,
      PCT_TEST_LESS_THAN_WEEKLY_RAW
    )
)
SELECT 
    ROW_NUMBER() OVER (ORDER BY COALESCE(T.GEO, A.GEO), T.REF_DATE NULLS LAST) AS ID,
    COALESCE(T.GEO, A.GEO) AS GEO,
    T.REF_DATE,
    ROUND(COALESCE(A.BOTH_SEXES_AGES_1_AND_OVER, 0), 2) AS ANTIBODIES_BOTH_SEXES_AGES_1_AND_OVER,
    ROUND(COALESCE(A.BOTH_SEXES_AGES_1_TO_19, 0), 2) AS ANTIBODIES_BOTH_SEXES_AGES_1_TO_19,
    ROUND(COALESCE(A.BOTH_SEXES_AGES_20_TO_59, 0), 2) AS ANTIBODIES_BOTH_SEXES_AGES_20_TO_59,
    ROUND(COALESCE(A.BOTH_SEXES_AGES_60_AND_OVER, 0), 2) AS ANTIBODIES_BOTH_SEXES_AGES_60_AND_OVER,
    ROUND(COALESCE(A.MALES_AGES_1_AND_OVER, 0), 2) AS ANTIBODIES_MALES_AGES_1_AND_OVER,
    ROUND(COALESCE(A.FEMALES_AGES_1_AND_OVER, 0), 2) AS ANTIBODIES_FEMALES_AGES_1_AND_OVER,
    ROUND(COALESCE(T.PCT_USED_ONSITE_RAW, 0), 2) AS PCT_USED_ONSITE,
    ROUND(COALESCE(T.PCT_NOT_USED_ONSITE_RAW, 0), 2) AS PCT_NOT_USED_ONSITE,
    ROUND(COALESCE(T.PCT_PLAN_TO_USE_RAW, 0), 2) AS PCT_PLAN_TO_USE,
    ROUND(COALESCE(T.PCT_DO_NOT_PLAN_RAW, 0), 2) AS PCT_DO_NOT_PLAN,
    ROUND(COALESCE(T.PCT_DONT_KNOW_RAW, 0), 2) AS PCT_DONT_KNOW,
    ROUND(COALESCE(T.PCT_TEST_ONCE_WEEKLY_RAW, 0), 2) AS PCT_TEST_ONCE_WEEKLY,
    ROUND(COALESCE(T.PCT_TEST_MORE_THAN_TWICE_RAW, 0), 2) AS PCT_TEST_MORE_THAN_TWICE,
    ROUND(COALESCE(T.PCT_TEST_LESS_THAN_WEEKLY_RAW, 0), 2) AS PCT_TEST_LESS_THAN_WEEKLY
FROM PIVOTED_CA_ANTIBODY A
FULL OUTER JOIN PIVOTED_CA_COVID_TESTS T ON A.GEO = T.GEO
ORDER BY COALESCE(T.GEO, A.GEO), T.REF_DATE NULLS LAST