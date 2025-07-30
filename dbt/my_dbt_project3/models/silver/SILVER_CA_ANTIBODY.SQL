{{ config(
    materialized='incremental',
    unique_key='ID',
) }}


SELECT
    ROW_NUMBER() OVER (ORDER BY VECTOR) AS ID,
    REF_DATE,
    GEO,
    DGUID,
    "SEX AT BIRTH" AS SEX_AT_BIRTH,
    "AGE GROUP" AS AGE_GROUP,
    VALUE,
    CHARACTERISTICS,
    UOM_ID,
    VECTOR,
    COORDINATE
FROM {{ source('COVID_19_DATA', 'CA_ANTIBODY') }}