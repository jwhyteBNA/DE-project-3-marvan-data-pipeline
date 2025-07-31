-- Test that all silver tables have data

WITH row_counts AS (
    SELECT 'SILVER_CA_ANTIBODY' as table_name, COUNT(*) as row_count
    FROM {{ ref('SILVER_CA_ANTIBODY') }}
    
    UNION ALL
    
    SELECT 'SILVER_US_COVID_TESTS' as table_name, COUNT(*) as row_count
    FROM {{ ref('SILVER_US_COVID_TESTS') }}
    
    UNION ALL
    
    SELECT 'SILVER_CA_COVID_TESTS' as table_name, COUNT(*) as row_count
    FROM {{ ref('SILVER_CA_COVID_TESTS') }}
)

SELECT * 
FROM row_counts 
WHERE row_count = 0
