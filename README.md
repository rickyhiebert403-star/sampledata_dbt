# sampledata_dbt

Proyecto dbt (dbt-duckdb + MotherDuck) sobre los datos de Airbyte Sample Data.

- **Modelo:** Star Schema (`fct_purchases` + `dim_users`, `dim_products`, `dim_date`).
- **Capas:** staging → intermediate → marts.
- **Siguiente fuente:** `exchange_rates` (Frankfurter) como `dim_exchange_rates`.

## Ejecutar
export MOTHERDUCK_TOKEN="..."
dbt run
dbt docs generate && dbt docs serve