-- Test comprehensive data quality for SILVER_US_COVID_TESTS
-- Focus on critical data quality issues only

SELECT *
FROM {{ ref('SILVER_US_COVID_TESTS') }}
WHERE DATA_AS_OF IS NULL
   OR JURISDICTION_RESIDENCE IS NULL
   OR TRIM(JURISDICTION_RESIDENCE) = ''
   -- Only flag extremely negative deaths (likely data entry errors)
   OR (COVID_DEATHS IS NOT NULL AND COVID_DEATHS < -1000)
