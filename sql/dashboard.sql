-- Consultas para el dashboard en Databricks (una por dataset).
-- Requieren las tablas Gold que crea el notebook.

-- 1. kpis
SELECT
  ROUND(SUM(peso) / 1e6, 2) AS negocios_millones,
  ROUND(100 * SUM(IF(ruc = 'Sin RUC', peso, 0)) / SUM(peso), 1) AS pct_sin_ruc,
  ROUND(100 * SUM(IF(tiene_prestamo, peso, 0)) / SUM(peso), 1) AS pct_con_prestamo,
  (SELECT MAX(brecha_puntos) FROM workspace.credito_mype.gold_modelo
   WHERE modelo LIKE '5.%') AS brecha_ajustada
FROM workspace.credito_mype.gold_base;

-- 2. brecha por ventas (para otra vista, cambia 'Ventas' por 'Región', 'Rubro', etc.)
SELECT categoria,
  STACK(2, 'Con RUC', prestamo_con_ruc, casos_con_ruc,
           'Sin RUC', prestamo_sin_ruc, casos_sin_ruc) AS (grupo, pct_prestamo, casos)
FROM workspace.credito_mype.gold_brecha
WHERE dimension = 'Ventas';

-- 3. modelo
SELECT modelo, brecha_puntos, min_95, max_95
FROM workspace.credito_mype.gold_modelo
ORDER BY modelo;

-- 4. razones para no tener crédito
SELECT razon_sin_credito AS razon,
  ROUND(100 * SUM(peso) / SUM(SUM(peso)) OVER (), 1) AS porcentaje,
  COUNT(*) AS casos
FROM workspace.credito_mype.gold_base
WHERE NOT tiene_prestamo AND NOT tiene_tarjeta AND razon_sin_credito IS NOT NULL
GROUP BY razon_sin_credito
ORDER BY porcentaje DESC;

-- 5. robustez
SELECT prueba, casos, casos_con_ruc, brecha_puntos, min_95, max_95
FROM workspace.credito_mype.gold_robustez;
