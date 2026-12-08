-- =====================================================================
-- Entrega 2 - Modelo de Recursos Humanos (Oracle)
-- Script 02: creacion de tablas, llaves, referencias e indices
-- EJECUTAR CONECTADO COMO: POLI01
-- Orden: tablas padre primero, luego hijas, nietas, bisnietas...
-- =====================================================================

-- ---------- Nivel 1: tablas sin dependencias (padres) ----------------
CREATE TABLE paises (
  pais_id      NUMBER(4)     NOT NULL,
  pais_nombre  VARCHAR2(60)  NOT NULL,
  CONSTRAINT pk_paises        PRIMARY KEY (pais_id),
  CONSTRAINT uq_paises_nombre UNIQUE (pais_nombre)
);

CREATE TABLE cargos (
  cargo_id             NUMBER(4)     NOT NULL,
  cargo_nombre         VARCHAR2(60)  NOT NULL,
  cargo_sueldo_minimo  NUMBER(12,2)  NOT NULL,
  cargo_sueldo_maximo  NUMBER(12,2)  NOT NULL,
  CONSTRAINT pk_cargos        PRIMARY KEY (cargo_id),
  CONSTRAINT uq_cargos_nombre UNIQUE (cargo_nombre),
  CONSTRAINT ck_cargos_sueldo CHECK (cargo_sueldo_minimo >= 0
                                     AND cargo_sueldo_maximo >= cargo_sueldo_minimo)
);

-- ---------- Nivel 2: hijas de PAISES ---------------------------------
CREATE TABLE ciudades (
  ciud_id       NUMBER(6)     NOT NULL,
  ciud_pais_id  NUMBER(4)     NOT NULL,
  ciud_nombre   VARCHAR2(60)  NOT NULL,
  CONSTRAINT pk_ciudades      PRIMARY KEY (ciud_id),
  CONSTRAINT fk_ciud_pais     FOREIGN KEY (ciud_pais_id) REFERENCES paises (pais_id)
);

-- ---------- Nivel 3: nietas ------------------------------------------
CREATE TABLE localizaciones (
  localiz_id          NUMBER(6)      NOT NULL,
  localiz_ciudad_id   NUMBER(6)      NOT NULL,
  localiz_direccion   VARCHAR2(120)  NOT NULL,
  CONSTRAINT pk_localizaciones PRIMARY KEY (localiz_id),
  CONSTRAINT fk_localiz_ciudad FOREIGN KEY (localiz_ciudad_id) REFERENCES ciudades (ciud_id)
);

-- ---------- Nivel 4: bisnietas ---------------------------------------
CREATE TABLE departamentos (
  dpto_id          NUMBER(4)     NOT NULL,
  dpto_nombre      VARCHAR2(60)  NOT NULL,
  dpto_localiz_id  NUMBER(6)     NOT NULL,
  CONSTRAINT pk_departamentos  PRIMARY KEY (dpto_id),
  CONSTRAINT uq_dpto_nombre    UNIQUE (dpto_nombre),
  CONSTRAINT fk_dpto_localiz   FOREIGN KEY (dpto_localiz_id) REFERENCES localizaciones (localiz_id)
);

-- ---------- Nivel 5: EMPLEADOS (referencia a CARGOS, DEPARTAMENTOS y a si misma)
CREATE TABLE empleados (
  empl_id              NUMBER(6)     NOT NULL,
  empl_primer_nombre   VARCHAR2(40)  NOT NULL,
  empl_segundo_nombre  VARCHAR2(40),
  empl_email           VARCHAR2(80)  NOT NULL,
  empl_fecha_nac       DATE          NOT NULL,
  empl_sueldo          NUMBER(12,2)  NOT NULL,
  empl_comision        NUMBER(3,2),
  empl_cargo_id        NUMBER(4)     NOT NULL,
  empl_gerente_id      NUMBER(6),
  empl_dpto_id         NUMBER(4)     NOT NULL,
  CONSTRAINT pk_empleados       PRIMARY KEY (empl_id),
  CONSTRAINT uq_empl_email      UNIQUE (empl_email),
  CONSTRAINT ck_empl_email      CHECK (empl_email LIKE '%_@_%._%'),
  CONSTRAINT ck_empl_sueldo     CHECK (empl_sueldo >= 0),
  CONSTRAINT ck_empl_comision   CHECK (empl_comision BETWEEN 0 AND 1),
  CONSTRAINT fk_empl_cargo      FOREIGN KEY (empl_cargo_id)   REFERENCES cargos (cargo_id),
  CONSTRAINT fk_empl_gerente    FOREIGN KEY (empl_gerente_id) REFERENCES empleados (empl_id),
  CONSTRAINT fk_empl_dpto       FOREIGN KEY (empl_dpto_id)    REFERENCES departamentos (dpto_id)
);

-- ---------- Nivel 6: HISTORICO (tabla asociativa Empleado-Cargo-Departamento)
CREATE TABLE historico (
  emphist_id           NUMBER(8)  NOT NULL,
  emphist_empl_id      NUMBER(6)  NOT NULL,
  emphist_cargo_id     NUMBER(4)  NOT NULL,
  emphist_dpto_id      NUMBER(4)  NOT NULL,
  emphist_fecha_retiro DATE       NOT NULL,
  CONSTRAINT pk_historico      PRIMARY KEY (emphist_id),
  CONSTRAINT fk_emphist_empl   FOREIGN KEY (emphist_empl_id)  REFERENCES empleados (empl_id),
  CONSTRAINT fk_emphist_cargo  FOREIGN KEY (emphist_cargo_id) REFERENCES cargos (cargo_id),
  CONSTRAINT fk_emphist_dpto   FOREIGN KEY (emphist_dpto_id)  REFERENCES departamentos (dpto_id)
);

-- ---------- Indices sobre las llaves foraneas -------------------------
-- (Oracle crea solo los indices de PRIMARY KEY y UNIQUE; las llaves foraneas
--  se indexan a mano para acelerar uniones y evitar bloqueos al borrar padres.)
CREATE INDEX idx_ciudades_pais      ON ciudades (ciud_pais_id);
CREATE INDEX idx_localiz_ciudad     ON localizaciones (localiz_ciudad_id);
CREATE INDEX idx_dpto_localiz       ON departamentos (dpto_localiz_id);
CREATE INDEX idx_empl_cargo         ON empleados (empl_cargo_id);
CREATE INDEX idx_empl_gerente       ON empleados (empl_gerente_id);
CREATE INDEX idx_empl_dpto          ON empleados (empl_dpto_id);
CREATE INDEX idx_emphist_empl       ON historico (emphist_empl_id);
CREATE INDEX idx_emphist_cargo      ON historico (emphist_cargo_id);
CREATE INDEX idx_emphist_dpto       ON historico (emphist_dpto_id);

-- ---------- Verificacion (para los pantallazos) -----------------------
SELECT table_name FROM user_tables ORDER BY table_name;

SELECT table_name, constraint_name, constraint_type
  FROM user_constraints
 WHERE constraint_type IN ('P', 'R', 'U')
 ORDER BY table_name, constraint_type, constraint_name;

SELECT index_name, table_name, uniqueness
  FROM user_indexes
 ORDER BY table_name, index_name;
