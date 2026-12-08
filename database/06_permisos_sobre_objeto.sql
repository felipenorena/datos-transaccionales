-- =====================================================================
-- Entrega 2 - Script 06 (OPCIONAL): permiso sobre objeto, como en la guia
-- EJECUTAR CONECTADO COMO: SYSTEM para crear el usuario y luego como POLI01 para otorgar.
-- =====================================================================

-- (como SYSTEM)
CREATE USER poli02 IDENTIFIED BY "Poli02#2026"
  DEFAULT TABLESPACE datos TEMPORARY TABLESPACE temp QUOTA 0 ON datos;
GRANT CREATE SESSION TO poli02;

-- (como POLI01, duenio de las tablas)
GRANT SELECT, INSERT, UPDATE, DELETE ON empleados TO poli02;
GRANT SELECT ON cargos TO poli02;

-- (como POLI02) prueba: la primera consulta funciona; la segunda falla con ORA-00942
-- SELECT * FROM poli01.empleados;
-- SELECT * FROM poli01.historico;
