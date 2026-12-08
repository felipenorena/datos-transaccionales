-- =====================================================================
-- Script 08: cargo y departamento ACTUALES vs. asignacion ANTERIOR
-- Muestra en un mismo resultado la funcion de EMPLEADOS (estado actual)
-- y de HISTORICO (estado pasado).  Ejecutar como POLI01 (Ctrl+Enter).
-- =====================================================================
SELECT e.empl_id,
       e.empl_primer_nombre                AS empleado,
       cg_act.cargo_nombre                 AS cargo_actual,
       d_act.dpto_nombre                   AS dpto_actual,
       cg_ant.cargo_nombre                 AS cargo_anterior,
       d_ant.dpto_nombre                   AS dpto_anterior,
       h.emphist_fecha_retiro              AS fecha_retiro_anterior
  FROM empleados e
  JOIN cargos         cg_act ON cg_act.cargo_id = e.empl_cargo_id
  JOIN departamentos  d_act  ON d_act.dpto_id   = e.empl_dpto_id
  JOIN historico      h      ON h.emphist_empl_id = e.empl_id
  JOIN cargos         cg_ant ON cg_ant.cargo_id = h.emphist_cargo_id
  JOIN departamentos  d_ant  ON d_ant.dpto_id   = h.emphist_dpto_id
 ORDER BY e.empl_id;

-- Version para UNA persona (cambie el 2 por otro empl_id):
-- ... WHERE e.empl_id = 2
