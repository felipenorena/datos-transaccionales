-- =====================================================================
-- Script 07: ver el contenido de las 7 tablas (para las capturas, Figura 12)
-- EJECUTAR CONECTADO COMO: POLI01   (Ctrl+A y luego F5)
-- La salida aparece en la pestana "Salida de Script", tabla por tabla.
-- =====================================================================
SET PAGESIZE 100
SET LINESIZE 220
SET FEEDBACK ON

COLUMN pais_nombre          FORMAT A20
COLUMN cargo_nombre         FORMAT A30
COLUMN ciud_nombre          FORMAT A15
COLUMN localiz_direccion    FORMAT A28
COLUMN dpto_nombre          FORMAT A22
COLUMN empl_primer_nombre   FORMAT A12
COLUMN empl_segundo_nombre  FORMAT A12
COLUMN empl_email           FORMAT A30

PROMPT
PROMPT ===== PAISES =====
SELECT * FROM paises ORDER BY pais_id;

PROMPT
PROMPT ===== CARGOS =====
SELECT * FROM cargos ORDER BY cargo_id;

PROMPT
PROMPT ===== CIUDADES =====
SELECT * FROM ciudades ORDER BY ciud_id;

PROMPT
PROMPT ===== LOCALIZACIONES =====
SELECT * FROM localizaciones ORDER BY localiz_id;

PROMPT
PROMPT ===== DEPARTAMENTOS =====
SELECT * FROM departamentos ORDER BY dpto_id;

PROMPT
PROMPT ===== EMPLEADOS =====
SELECT * FROM empleados ORDER BY empl_id;

PROMPT
PROMPT ===== HISTORICO =====
SELECT * FROM historico ORDER BY emphist_id;
