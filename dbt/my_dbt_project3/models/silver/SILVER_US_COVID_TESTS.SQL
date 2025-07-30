{{ config(
    materialized='incremental',
    unique_key='ID',
) }}


SELECT 
    ROW_NUMBER() OVER (ORDER BY data_as_of) AS ID,
    data_as_of AS DATA_AS_OF,
    jurisdiction_residence AS JURISDICTION_RESIDENCE,
    data_period_start AS DATA_PERIOD_START,
    data_period_end AS DATA_PERIOD_END,
    "GROUP" AS GROUP_NAME,
    subgroup1 AS SUBGROUP1,
    subgroup2 AS SUBGROUP2,
    COVID_deaths AS COVID_DEATHS,
    crude_COVID_rate AS CRUDE_COVID_RATE,
    aa_COVID_rate AS AA_COVID_RATE,
    crude_COVID_rate_ann AS CRUDE_COVID_RATE_ANN,
    aa_COVID_rate_ann AS AA_COVID_RATE_ANN,
    footnote AS FOOTNOTE
FROM {{ source('COVID_19_DATA', 'US_COVID_TESTS') }}