-- Test comprehensive data quality for SILVER_CA_COVID_TESTS

-- Test that all required fields are populated and valid
SELECT *
FROM {{ ref('SILVER_CA_COVID_TESTS') }}
WHERE REF_DATE IS NULL
   OR GEO IS NULL
   OR NAICS IS NULL
   OR COVID_19_RAPID_TEST_KITS_DEMAND_AND_USAGE IS NULL
   OR VALUE IS NULL
   OR UOM IS NULL
   OR VECTOR IS NULL
   OR TRY_CAST(VALUE AS NUMBER) < 0  -- Use TRY_CAST to handle empty strings
   OR TRIM(GEO) = ''
   OR TRIM(COVID_19_RAPID_TEST_KITS_DEMAND_AND_USAGE) = ''
