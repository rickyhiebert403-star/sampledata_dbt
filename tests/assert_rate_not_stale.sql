-- Regla: ninguna compra debe usar una tasa de más de 14 días de antigüedad.
-- Qué hacer si falla: recargar la tabla de Bundesbank (hay un hueco en la serie).
select e.date_key, d.full_date, e.source_rate_date
from {{ ref('dim_exchange_rates') }} e
join {{ ref('dim_date') }} d using (date_key)
where e.source_rate_date is not null
  and date_diff('day', e.source_rate_date, d.full_date) > 14