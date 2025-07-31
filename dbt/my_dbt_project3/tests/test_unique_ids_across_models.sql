-- Test that IDs are unique within each model

WITH duplicate_ids AS (
    SELECT 'SILVER_CA_ANTIBODY' as model_name, ID, COUNT(*) as count
    FROM {{ ref('SILVER_CA_ANTIBODY') }}
    GROUP BY ID
    HAVING COUNT(*) > 1
    
    UNION ALL
    
    SELECT 'SILVER_US_COVID_TESTS' as model_name, ID, COUNT(*) as count
    FROM {{ ref('SILVER_US_COVID_TESTS') }}
    GROUP BY ID
    HAVING COUNT(*) > 1
    
    UNION ALL
    
    SELECT 'SILVER_CA_COVID_TESTS' as model_name, ID, COUNT(*) as count
    FROM {{ ref('SILVER_CA_COVID_TESTS') }}
    GROUP BY ID
    HAVING COUNT(*) > 1
)

SELECT * FROM duplicate_ids
