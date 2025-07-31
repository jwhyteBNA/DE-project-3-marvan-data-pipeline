-- Test date consistency across models - basic row count validation
-- This test shows informational data about missing dates but should pass if counts are reasonable

SELECT 'SILVER_CA_ANTIBODY' as model_name, 'Missing REF_DATE' as issue, COUNT(*) as count
FROM {{ ref('SILVER_CA_ANTIBODY') }}
WHERE REF_DATE IS NULL
HAVING COUNT(*) > 100  -- Only fail if more than 100 missing dates

UNION ALL

SELECT 'SILVER_US_COVID_TESTS' as model_name, 'Missing DATA_AS_OF' as issue, COUNT(*) as count
FROM {{ ref('SILVER_US_COVID_TESTS') }}
WHERE DATA_AS_OF IS NULL  
HAVING COUNT(*) > 100  -- Only fail if more than 100 missing dates

UNION ALL

SELECT 'SILVER_CA_COVID_TESTS' as model_name, 'Missing REF_DATE' as issue, COUNT(*) as count
FROM {{ ref('SILVER_CA_COVID_TESTS') }}
WHERE REF_DATE IS NULL
HAVING COUNT(*) > 100  -- Only fail if more than 100 missing dates
