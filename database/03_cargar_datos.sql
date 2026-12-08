-- =====================================================================
-- Entrega 2 - Modelo de Recursos Humanos (Oracle)
-- Script 03: carga manual de datos de prueba (minimo 5 filas por tabla)
-- EJECUTAR CONECTADO COMO: POLI01
-- Orden obligatorio: padres -> hijas -> nietas -> bisnietas -> ...
-- Sueldos en pesos colombianos (COP). empl_comision es una fraccion (0.05 = 5 %).
-- =====================================================================

-- ---------- 1. PAISES (padre) -----------------------------------------
INSERT INTO paises (pais_id, pais_nombre) VALUES (1, 'Colombia');
INSERT INTO paises (pais_id, pais_nombre) VALUES (2, 'Mexico');
INSERT INTO paises (pais_id, pais_nombre) VALUES (3, 'Argentina');
INSERT INTO paises (pais_id, pais_nombre) VALUES (4, 'Chile');
INSERT INTO paises (pais_id, pais_nombre) VALUES (5, 'Peru');

-- ---------- 2. CARGOS (padre) -----------------------------------------
INSERT INTO cargos (cargo_id, cargo_nombre, cargo_sueldo_minimo, cargo_sueldo_maximo)
  VALUES (1, 'Gerente General', 12000000, 25000000);
INSERT INTO cargos (cargo_id, cargo_nombre, cargo_sueldo_minimo, cargo_sueldo_maximo)
  VALUES (2, 'Gerente de Talento Humano', 8000000, 15000000);
INSERT INTO cargos (cargo_id, cargo_nombre, cargo_sueldo_minimo, cargo_sueldo_maximo)
  VALUES (3, 'Analista de Nomina', 3500000, 6000000);
INSERT INTO cargos (cargo_id, cargo_nombre, cargo_sueldo_minimo, cargo_sueldo_maximo)
  VALUES (4, 'Desarrollador de Software', 4000000, 9000000);
INSERT INTO cargos (cargo_id, cargo_nombre, cargo_sueldo_minimo, cargo_sueldo_maximo)
  VALUES (5, 'Contador', 4500000, 8500000);
INSERT INTO cargos (cargo_id, cargo_nombre, cargo_sueldo_minimo, cargo_sueldo_maximo)
  VALUES (6, 'Auxiliar Administrativo', 1800000, 3000000);

-- ---------- 3. CIUDADES (hija de PAISES) ------------------------------
INSERT INTO ciudades (ciud_id, ciud_pais_id, ciud_nombre) VALUES (1, 1, 'Bogota');
INSERT INTO ciudades (ciud_id, ciud_pais_id, ciud_nombre) VALUES (2, 1, 'Medellin');
INSERT INTO ciudades (ciud_id, ciud_pais_id, ciud_nombre) VALUES (3, 1, 'Cali');
INSERT INTO ciudades (ciud_id, ciud_pais_id, ciud_nombre) VALUES (4, 2, 'Ciudad de Mexico');
INSERT INTO ciudades (ciud_id, ciud_pais_id, ciud_nombre) VALUES (5, 3, 'Buenos Aires');
INSERT INTO ciudades (ciud_id, ciud_pais_id, ciud_nombre) VALUES (6, 4, 'Santiago');
INSERT INTO ciudades (ciud_id, ciud_pais_id, ciud_nombre) VALUES (7, 5, 'Lima');

-- ---------- 4. LOCALIZACIONES (nieta: hija de CIUDADES) ---------------
INSERT INTO localizaciones (localiz_id, localiz_ciudad_id, localiz_direccion)
  VALUES (1, 1, 'Calle 100 # 15-20, Torre Norte');
INSERT INTO localizaciones (localiz_id, localiz_ciudad_id, localiz_direccion)
  VALUES (2, 2, 'Carrera 43A # 1-50, Piso 8');
INSERT INTO localizaciones (localiz_id, localiz_ciudad_id, localiz_direccion)
  VALUES (3, 3, 'Avenida 6N # 25-10, Oficina 301');
INSERT INTO localizaciones (localiz_id, localiz_ciudad_id, localiz_direccion)
  VALUES (4, 4, 'Paseo de la Reforma 250, Piso 12');
INSERT INTO localizaciones (localiz_id, localiz_ciudad_id, localiz_direccion)
  VALUES (5, 5, 'Avenida Corrientes 1234, Piso 5');
INSERT INTO localizaciones (localiz_id, localiz_ciudad_id, localiz_direccion)
  VALUES (6, 6, 'Avenida Providencia 1500, Oficina 702');

-- ---------- 5. DEPARTAMENTOS (bisnieta: hija de LOCALIZACIONES) -------
INSERT INTO departamentos (dpto_id, dpto_nombre, dpto_localiz_id) VALUES (1, 'Gerencia', 1);
INSERT INTO departamentos (dpto_id, dpto_nombre, dpto_localiz_id) VALUES (2, 'Talento Humano', 1);
INSERT INTO departamentos (dpto_id, dpto_nombre, dpto_localiz_id) VALUES (3, 'Tecnologia', 2);
INSERT INTO departamentos (dpto_id, dpto_nombre, dpto_localiz_id) VALUES (4, 'Contabilidad', 3);
INSERT INTO departamentos (dpto_id, dpto_nombre, dpto_localiz_id) VALUES (5, 'Operaciones', 4);

-- ---------- 6. EMPLEADOS ----------------------------------------------
-- Primero el gerente general (sin jefe); luego quienes dependen de un jefe ya cargado.
INSERT INTO empleados (empl_id, empl_primer_nombre, empl_segundo_nombre, empl_email, empl_fecha_nac,
                       empl_sueldo, empl_comision, empl_cargo_id, empl_gerente_id, empl_dpto_id)
  VALUES (1, 'Carlos', 'Andres', 'carlos.ramirez@empresa.com', DATE '1975-03-12',
          18000000, NULL, 1, NULL, 1);
INSERT INTO empleados (empl_id, empl_primer_nombre, empl_segundo_nombre, empl_email, empl_fecha_nac,
                       empl_sueldo, empl_comision, empl_cargo_id, empl_gerente_id, empl_dpto_id)
  VALUES (2, 'Maria', 'Fernanda', 'maria.lopez@empresa.com', DATE '1982-07-21',
          10500000, NULL, 2, 1, 2);
INSERT INTO empleados (empl_id, empl_primer_nombre, empl_segundo_nombre, empl_email, empl_fecha_nac,
                       empl_sueldo, empl_comision, empl_cargo_id, empl_gerente_id, empl_dpto_id)
  VALUES (3, 'Juan', 'Pablo', 'juan.gomez@empresa.com', DATE '1990-11-05',
          4200000, 0.05, 3, 2, 2);
INSERT INTO empleados (empl_id, empl_primer_nombre, empl_segundo_nombre, empl_email, empl_fecha_nac,
                       empl_sueldo, empl_comision, empl_cargo_id, empl_gerente_id, empl_dpto_id)
  VALUES (4, 'Laura', 'Sofia', 'laura.martinez@empresa.com', DATE '1988-01-30',
          6500000, NULL, 4, 1, 3);
INSERT INTO empleados (empl_id, empl_primer_nombre, empl_segundo_nombre, empl_email, empl_fecha_nac,
                       empl_sueldo, empl_comision, empl_cargo_id, empl_gerente_id, empl_dpto_id)
  VALUES (5, 'Andres', 'Felipe', 'andres.torres@empresa.com', DATE '1995-09-17',
          5200000, NULL, 4, 4, 3);
INSERT INTO empleados (empl_id, empl_primer_nombre, empl_segundo_nombre, empl_email, empl_fecha_nac,
                       empl_sueldo, empl_comision, empl_cargo_id, empl_gerente_id, empl_dpto_id)
  VALUES (6, 'Diana', 'Carolina', 'diana.rojas@empresa.com', DATE '1985-05-09',
          6000000, NULL, 5, 1, 4);
INSERT INTO empleados (empl_id, empl_primer_nombre, empl_segundo_nombre, empl_email, empl_fecha_nac,
                       empl_sueldo, empl_comision, empl_cargo_id, empl_gerente_id, empl_dpto_id)
  VALUES (7, 'Santiago', NULL, 'santiago.perez@empresa.com', DATE '1999-12-02',
          2200000, NULL, 6, 6, 4);
INSERT INTO empleados (empl_id, empl_primer_nombre, empl_segundo_nombre, empl_email, empl_fecha_nac,
                       empl_sueldo, empl_comision, empl_cargo_id, empl_gerente_id, empl_dpto_id)
  VALUES (8, 'Valentina', NULL, 'valentina.ortiz@empresa.com', DATE '1997-04-25',
          3800000, 0.03, 3, 1, 5);

-- ---------- 7. HISTORICO (cargos y departamentos anteriores de los empleados) ----
INSERT INTO historico (emphist_id, emphist_empl_id, emphist_cargo_id, emphist_dpto_id, emphist_fecha_retiro)
  VALUES (1, 3, 6, 2, DATE '2022-06-30');
INSERT INTO historico (emphist_id, emphist_empl_id, emphist_cargo_id, emphist_dpto_id, emphist_fecha_retiro)
  VALUES (2, 4, 3, 3, DATE '2021-12-31');
INSERT INTO historico (emphist_id, emphist_empl_id, emphist_cargo_id, emphist_dpto_id, emphist_fecha_retiro)
  VALUES (3, 5, 6, 5, DATE '2023-03-15');
INSERT INTO historico (emphist_id, emphist_empl_id, emphist_cargo_id, emphist_dpto_id, emphist_fecha_retiro)
  VALUES (4, 2, 3, 2, DATE '2019-08-31');
INSERT INTO historico (emphist_id, emphist_empl_id, emphist_cargo_id, emphist_dpto_id, emphist_fecha_retiro)
  VALUES (5, 7, 6, 5, DATE '2024-01-31');
INSERT INTO historico (emphist_id, emphist_empl_id, emphist_cargo_id, emphist_dpto_id, emphist_fecha_retiro)
  VALUES (6, 6, 3, 4, DATE '2020-05-31');

COMMIT;

-- ---------- Verificacion: filas por tabla -----------------------------
SELECT 'PAISES' AS tabla, COUNT(*) AS filas FROM paises
UNION ALL SELECT 'CARGOS',         COUNT(*) FROM cargos
UNION ALL SELECT 'CIUDADES',       COUNT(*) FROM ciudades
UNION ALL SELECT 'LOCALIZACIONES', COUNT(*) FROM localizaciones
UNION ALL SELECT 'DEPARTAMENTOS',  COUNT(*) FROM departamentos
UNION ALL SELECT 'EMPLEADOS',      COUNT(*) FROM empleados
UNION ALL SELECT 'HISTORICO',      COUNT(*) FROM historico;
