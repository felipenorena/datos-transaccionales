-- =====================================================================
-- Entrega 2 - Script 04: consultas de verificacion (para los pantallazos)
-- EJECUTAR CONECTADO COMO: POLI01
-- =====================================================================

-- 1. Cada tabla con sus datos
SELECT * FROM paises ORDER BY pais_id;
SELECT * FROM cargos ORDER BY cargo_id;
SELECT * FROM ciudades ORDER BY ciud_id;
SELECT * FROM localizaciones ORDER BY localiz_id;
SELECT * FROM departamentos ORDER BY dpto_id;
SELECT * FROM empleados ORDER BY empl_id;
SELECT * FROM historico ORDER BY emphist_id;

-- 2. Pais -> ciudad -> localizacion -> departamento (recorre 4 niveles de referencias)
SELECT p.pais_nombre, c.ciud_nombre, l.localiz_direccion, d.dpto_nombre
  FROM departamentos d
  JOIN localizaciones l ON l.localiz_id = d.dpto_localiz_id
  JOIN ciudades c       ON c.ciud_id    = l.localiz_ciudad_id
  JOIN paises p         ON p.pais_id    = c.ciud_pais_id
 ORDER BY d.dpto_id;

-- 3. Empleados con cargo, departamento, ciudad y gerente (autorreferencia)
SELECT e.empl_id,
       e.empl_primer_nombre || ' ' || NVL(e.empl_segundo_nombre, '') AS empleado,
       cg.cargo_nombre,
       d.dpto_nombre,
       c.ciud_nombre,
       g.empl_primer_nombre AS gerente
  FROM empleados e
  JOIN cargos cg         ON cg.cargo_id  = e.empl_cargo_id
  JOIN departamentos d   ON d.dpto_id    = e.empl_dpto_id
  JOIN localizaciones l  ON l.localiz_id = d.dpto_localiz_id
  JOIN ciudades c        ON c.ciud_id    = l.localiz_ciudad_id
  LEFT JOIN empleados g  ON g.empl_id    = e.empl_gerente_id
 ORDER BY e.empl_id;

-- 4. Historial laboral: la tabla asociativa resuelve Empleado - Cargo - Departamento
SELECT e.empl_primer_nombre AS empleado,
       cg.cargo_nombre      AS cargo_anterior,
       d.dpto_nombre        AS dpto_anterior,
       h.emphist_fecha_retiro
  FROM historico h
  JOIN empleados e      ON e.empl_id   = h.emphist_empl_id
  JOIN cargos cg        ON cg.cargo_id = h.emphist_cargo_id
  JOIN departamentos d  ON d.dpto_id   = h.emphist_dpto_id
 ORDER BY h.emphist_id;

-- 5. Referencias (llaves foraneas): hijo -> padre
SELECT a.table_name   AS tabla_hija,
       a.column_name  AS columna_fk,
       a.constraint_name,
       c_pk.table_name AS tabla_padre
  FROM user_cons_columns a
  JOIN user_constraints c    ON c.constraint_name = a.constraint_name
  JOIN user_constraints c_pk ON c_pk.constraint_name = c.r_constraint_name
 WHERE c.constraint_type = 'R'
 ORDER BY a.table_name, a.constraint_name;
