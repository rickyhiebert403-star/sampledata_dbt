# sampledata_dbt

Pipeline ELT de punta a punta: compras sintéticas (Airbyte Sample Data) y tipo de cambio PYG/USD (Bundesbank en MySQL), cargados con Airbyte a MotherDuck, modelados con dbt, orquestados con Prefect y visualizados en Metabase.

**Autor:** Ricky Hebert

## Arquitectura

```
Faker ──────────┐
                ├─ Airbyte ─ MotherDuck (main) ─ dbt ─ Metabase
MySQL (Bundesbank) ┘                              (main_staging → main_intermediate → main_marts)

Prefect coordina: sync Airbyte (x2) → dbt build
```

## Modelo de datos

Star Schema: `fct_purchases` (una fila por compra) con `dim_users`, `dim_products`, `dim_date` y `dim_exchange_rates`. `rpt_purchases` es una vista plana para Metabase.

## Estructura del repositorio

- `models/` — staging, intermediate y marts
- `tests/` — singular tests
- `orchestration/pipeline.py` — flow de Prefect
- `data/` y `sql/` — serie del Bundesbank y script de carga a MySQL
- `docs/` — capturas y evidencias
- `.env.example` — plantilla de variables de entorno

## Requisitos

Docker Desktop, Python 3.9+, Git, cuenta y token de MotherDuck.

## Cómo reproducirlo

1. Clonar e instalar:
   ```bash
   git clone <URL_DEL_REPO> && cd sampledata_dbt
   python -m venv .venv && source .venv/bin/activate
   pip install -r requirements.txt
   cp .env.example .env   # completar con credenciales propias
   ```
2. MySQL con la serie del Bundesbank:
   ```bash
   docker run -d --name mysql-cambios -e MYSQL_ROOT_PASSWORD=<clave> \
     -e MYSQL_DATABASE=exchange_db -p 3306:3306 \
     -v mysql_cambios_data:/var/lib/mysql mysql:8.0
   docker cp data/bundesbank_exchange_rates.csv mysql-cambios:/var/lib/mysql-files/
   ```
   Luego ejecutar `sql/create_and_load_bundesbank.sql` en la base `exchange_db`.
3. Airbyte (`abctl local install`): crear el destino MotherDuck, los sources (Faker y MySQL) y las dos connections en modo *Full refresh | Overwrite*; copiar sus IDs al `.env`.
4. dbt:
   ```bash
   dbt deps
   dbt build
   ```
5. Prefect:
   ```bash
   prefect server start                 # terminal 1
   python orchestration/pipeline.py     # terminal 2
   prefect deployment run "sampledata-elt/sampledata-daily" --watch
   ```
6. Metabase (puerto 3000) con la base `md:airbyte_sampledata`.

## Calidad de datos

Tests genéricos (`unique`, `not_null`, `relationships`, `accepted_values`), 6 tests de dbt-expectations y 3 singular tests. Se ejecutan con `dbt build`.

## Evidencias

![Connection Airbyte](docs/01_airbyte_connection_mysql.png)
![DAG](docs/05_dag.png)
![Prefect](docs/07_prefect_run_ok.png)
![Dashboard](docs/09_dashboard.png)

## Limitaciones

Datos sintéticos; precios asumidos en USD; la serie del Bundesbank no tiene cotización todos los días, por eso se arrastra la última tasa conocida.