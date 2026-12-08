-- =====================================================================
-- 09_extension_sockets.sql  (Entrega final - Escenario 7)
-- Ejecutar conectado como POLI01 (conexion POLI01_XE), despues de 01..03.
-- Agrega a EMPLEADOS la direccion, la ciudad de residencia y la marca de
-- retiro logico (empl_borrado), necesarias para la demo del servidor.
-- =====================================================================
ALTER TABLE empleados ADD (
  empl_direccion  VARCHAR2(120),
  empl_ciudad_id  NUMBER(6),
  empl_borrado    NUMBER(1) DEFAULT 0 NOT NULL
);

ALTER TABLE empleados ADD CONSTRAINT fk_empl_ciudad
  FOREIGN KEY (empl_ciudad_id) REFERENCES ciudades (ciud_id);

ALTER TABLE empleados ADD CONSTRAINT ck_empl_borrado
  CHECK (empl_borrado IN (0, 1));

CREATE INDEX idx_empl_ciudad ON empleados (empl_ciudad_id);

-- Verificacion
SELECT column_name, data_type, nullable, data_default
  FROM user_tab_columns
 WHERE table_name = 'EMPLEADOS'
 ORDER BY column_id;
