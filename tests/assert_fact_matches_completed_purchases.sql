-- Regla de integridad: el hecho debe tener exactamente una fila por compra concretada.
-- Falla si el número de filas de fct_purchases difiere del de compras con purchased_at.
-- Qué hacer: si sobran filas, hay productos duplicados que multiplican filas en el join;
-- si faltan, algún filtro del modelo intermedio está descartando compras.
with expected as (
    select count(*) as n
    from {{ ref('stg_purchases') }}
    where purchased_at is not null
),

actual as (
    select count(*) as n
    from {{ ref('fct_purchases') }}
)

select
    expected.n as expected_rows,
    actual.n   as actual_rows
from expected
cross join actual
where expected.n <> actual.n