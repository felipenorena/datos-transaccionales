-- =====================================================================
-- Entrega 2 - Modelo de Recursos Humanos (Oracle)
-- Script 01: tablespace DATOS y usuario POLI01
-- EJECUTAR CONECTADO COMO: SYSTEM  (servicio XEPDB1 en Oracle XE 21c,
--                                    o FREEPDB1 en Oracle Database Free)
-- Ejecutar todo con F5 (Ejecutar script).
-- =====================================================================

-- 1. Tablespace DATOS.
--    "DATAFILE SIZE 100M" sin ruta falla con ORA-02236 cuando la base no tiene
--    carpeta por defecto para archivos nuevos. Este bloque toma la carpeta donde
--    ya estan los archivos de la base y crea alli datos01.dbf (100 MB, crece
--    solo hasta 500 MB). El "/" final es necesario.
DECLARE
  v_ruta VARCHAR2(600);
  v_dir  VARCHAR2(600);
BEGIN
  SELECT file_name INTO v_ruta
    FROM dba_data_files
   WHERE tablespace_name = 'SYSTEM' AND ROWNUM = 1;
  v_dir := SUBSTR(v_ruta, 1, GREATEST(INSTR(v_ruta, '\', -1), INSTR(v_ruta, '/', -1)));
  EXECUTE IMMEDIATE 'CREATE TABLESPACE datos DATAFILE ''' || v_dir ||
     'datos01.dbf'' SIZE 100M AUTOEXTEND ON NEXT 10M MAXSIZE 500M';
END;
/

-- Alternativa manual: consulte la ruta con
--   SELECT file_name FROM dba_data_files;
-- y ejecute (cambiando la ruta de ejemplo):
-- CREATE TABLESPACE datos
--   DATAFILE 'C:\app\oradata\XE\XEPDB1\datos01.dbf' SIZE 100M
--   AUTOEXTEND ON NEXT 10M MAXSIZE 500M;

-- 2. Usuario POLI01: tablespace por defecto DATOS y temporal TEMP.
--    Cambie la clave por una suya (guardela en un Bloc de notas).
CREATE USER poli01 IDENTIFIED BY "Poli01#2026"
  DEFAULT TABLESPACE datos
  TEMPORARY TABLESPACE temp
  QUOTA UNLIMITED ON datos;

-- 3. Permisos: sesion, conexion y creacion de objetos (roles CONNECT y RESOURCE).
GRANT CREATE SESSION TO poli01;
GRANT CONNECT        TO poli01;
GRANT RESOURCE       TO poli01;

-- 4. Verificacion
SELECT username, default_tablespace, temporary_tablespace
  FROM dba_users
 WHERE username = 'POLI01';
