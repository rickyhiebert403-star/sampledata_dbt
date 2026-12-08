-- Regla de negocio: toda compra debe tener un producto con precio mayor que cero.
-- Falla si hay compras sin precio (producto inexistente en el catálogo) o con precio <= 0.
-- Qué hacer: revisar en products si falta el product_id y corregir la carga o filtrar esas compras.
select
    purchase_id,
    product_key,
    price
from {{ ref('fct_purchases') }}
where price is null
   or price <= 0