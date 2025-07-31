# dbt Testing Strategy Documentation

## Overview
This document outlines the testing strategy for the COVID-19 data pipeline project.

## Test Categories

### 1. Schema Tests (Built-in)
- **not_null**: Ensures critical fields are never empty
- **unique**: Ensures primary keys and identifiers are unique
- **accepted_values**: Validates categorical data against expected values
- **relationships**: Ensures referential integrity between tables

### 2. Custom Data Tests
- **test_valid_dates_ca_antibody.sql**: Validates date ranges
- **test_reasonable_values_ca_antibody.sql**: Checks for reasonable numeric values
- **test_no_business_duplicates_ca_antibody.sql**: Prevents business logic duplicates

### 3. Integration Tests
- **test_geographic_consistency.sql**: Ensures geographic data consistency across tables

### 4. Advanced Tests (using dbt-utils)
- **row_count**: Ensures tables have data
- **expression_is_true**: Custom business logic validation
- **not_empty_string**: Ensures string fields are not empty

## Running Tests

### Install dependencies first:
```bash
cd dbt/my_dbt_project3
dbt deps
```

### Run all tests:
```bash
dbt test
```

### Run tests for a specific model:
```bash
dbt test --select SILVER_CA_ANTIBODY
```

### Run tests for a specific tag:
```bash
dbt test --select tag:data_quality
```

### Run only schema tests:
```bash
dbt test --select test_type:schema
```

### Run only data tests:
```bash
dbt test --select test_type:data
```

### Run with detailed output:
```bash
dbt test --store-failures
```

## Test Monitoring

Monitor test results in dbt Cloud or set up alerts for test failures.
Consider implementing:
- Slack notifications for test failures
- Dashboard showing test success rates
- Automated re-runs for flaky tests

## Best Practices

1. **Write tests before models**: Follow TDD principles
2. **Test at every layer**: Bronze, Silver, and Gold layers
3. **Use descriptive test names**: Make failures easy to understand
4. **Document test expectations**: Include comments explaining business logic
5. **Regular test reviews**: Update tests as business logic evolves

## Test Types Created

### Schema Tests (in sources.yml and schema.yml):
- not_null on critical fields
- unique on ID and VECTOR columns
- accepted_values for categorical data
- dbt_utils advanced tests

### Custom Data Tests (in tests/ directory):
- Date validation (test_valid_dates_ca_antibody.sql)
- Value validation (test_reasonable_values_ca_antibody.sql)
- Duplicate detection (test_no_business_duplicates_ca_antibody.sql)
- Geographic consistency (test_geographic_consistency.sql)

### Test Macros (in macros/ directory):
- Minimum distinct values validation
- Date range validation

## Next Steps

1. Run `dbt deps` to install packages
2. Run `dbt test` to execute all tests
3. Fix any failing tests
4. Set up automated testing in your CI/CD pipeline
5. Monitor test results and update as needed
