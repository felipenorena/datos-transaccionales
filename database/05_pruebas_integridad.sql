-- =====================================================================
-- Entrega 2 - Script 05: pruebas de integridad (CADA SENTENCIA DEBE FALLAR)
-- EJECUTAR CONECTADO COMO: POLI01. Ejecute una sentencia a la vez y tome pantallazo.
-- =====================================================================

-- ORA-02291: no existe el padre (pais 99)
INSERT INTO ciudades (ciud_id, ciud_pais_id, ciud_nombre) VALUES (99, 99, 'Ciudad Fantasma');

-- ORA-02292: no se puede borrar un padre que tiene hijos (Colombia tiene ciudades)
DELETE FROM paises WHERE pais_id = 1;

-- ORA-00001: llave primaria duplicada
INSERT INTO paises (pais_id, pais_nombre) VALUES (1, 'Brasil');

-- ORA-00001: nombre unico repetido (correo)
INSERT INTO empleados (empl_id, empl_primer_nombre, empl_email, empl_fecha_nac, empl_sueldo,
                       empl_cargo_id, empl_dpto_id)
  VALUES (9, 'Prueba', 'carlos.ramirez@empresa.com', DATE '2000-01-01', 2000000, 6, 4);

-- ORA-02290: viola CHECK (sueldo negativo)
INSERT INTO empleados (empl_id, empl_primer_nombre, empl_email, empl_fecha_nac, empl_sueldo,
                       empl_cargo_id, empl_dpto_id)
  VALUES (9, 'Prueba', 'prueba@empresa.com', DATE '2000-01-01', -1, 6, 4);

-- ORA-01400: NULL en columna obligatoria (departamento)
INSERT INTO empleados (empl_id, empl_primer_nombre, empl_email, empl_fecha_nac, empl_sueldo,
                       empl_cargo_id, empl_dpto_id)
  VALUES (9, 'Prueba', 'prueba2@empresa.com', DATE '2000-01-01', 2000000, 6, NULL);

ROLLBACK;
