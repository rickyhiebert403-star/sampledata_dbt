# sampledata_dbt

Proyecto dbt (dbt-duckdb + MotherDuck) sobre los datos de Airbyte Sample Data.

- **Modelo:** Star Schema (`fct_purchases` + `dim_users`, `dim_products`, `dim_date`).
- **Capas:** staging → intermediate → marts.
- **Siguiente fuente:** `exchange_rates` (Frankfurter) como `dim_exchange_rates`.

## Ejecutar
export MOTHERDUCK_TOKEN="..."
dbt run
dbt docs generate && dbt docs serve

## Calidad de datos

- **Paquetes:** dbt-expectations (`packages.yml`, instalar con `dbt deps`).
- **Generic tests:** `unique`, `not_null`, `relationships` y `accepted_values` sobre claves, dominios y relaciones.
- **dbt-expectations:** volumen de filas, rango de edad y rangos de precio.
- **Singular tests:** `assert_purchases_have_positive_price` y `assert_fact_matches_completed_purchases`.
- **Documentación:** `dbt docs generate && dbt docs serve`.
- **Evidencia:** `docs/dbt_build_output.txt`, `docs/dag_consigna2.png`, `docs/dbt_docs_modelo.png`.