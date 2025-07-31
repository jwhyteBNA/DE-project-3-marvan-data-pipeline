-- Test comprehensive data quality for SILVER_CA_ANTIBODY

-- Test that all required fields are populated and values are valid
SELECT *
FROM {{ ref('SILVER_CA_ANTIBODY') }}
WHERE REF_DATE IS NULL
   OR GEO IS NULL
   OR DGUID IS NULL
   OR AGE_GROUP IS NULL
   OR VALUE IS NULL
   OR CHARACTERISTICS IS NULL
   OR UOM_ID IS NULL
   OR VECTOR IS NULL
   OR TRY_CAST(VALUE AS NUMBER) < 0  -- Use TRY_CAST to handle empty strings
   OR TRIM(GEO) = ''
   OR TRIM(AGE_GROUP) = ''
   OR TRIM(CHARACTERISTICS) = ''
