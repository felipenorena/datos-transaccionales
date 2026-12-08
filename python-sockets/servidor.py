"""Servidor de transacciones RRHH (sockets TCP + Oracle).

Recibe un JSON por linea, ejecuta la operacion en Oracle dentro de UNA
transaccion (commit o rollback) y devuelve un JSON por linea.
Los resultados solo se muestran en el cliente.
"""
import json
import os
import socket
import threading
from datetime import date

import oracledb

HOST = os.environ.get("RRHH_HOST", "0.0.0.0")
PUERTO = int(os.environ.get("RRHH_PUERTO", "5000"))
ORA_USER = os.environ.get("ORA_USER", "POLI01")
ORA_PASSWORD = os.environ.get("ORA_PASSWORD", "Poli01#2026")
ORA_DSN = os.environ.get("ORA_DSN", "localhost:1521/XEPDB1")

# Un solo hilo escribe a la vez: los ids se calculan con MAX+1 de forma segura.
BLOQUEO = threading.Lock()


def conectar():
    return oracledb.connect(user=ORA_USER, password=ORA_PASSWORD, dsn=ORA_DSN)


class ErrorNegocio(Exception):
    pass


def nuevo_id(cur, tabla, col):
    cur.execute(f"SELECT COALESCE(MAX({col}), 0) + 1 FROM {tabla}")
    return cur.fetchone()[0]


def existe(cur, tabla, col, valor):
    cur.execute(f"SELECT 1 FROM {tabla} WHERE {col} = :v", {"v": valor})
    return cur.fetchone() is not None


def filas(cur):
    cols = [c[0].lower() for c in cur.description]
    out = []
    for f in cur.fetchall():
        d = {}
        for c, v in zip(cols, f):
            d[c] = v.strftime("%Y-%m-%d") if hasattr(v, "strftime") else v
        out.append(d)
    return out


def req(d, *campos):
    for c in campos:
        if d.get(c) in (None, ""):
            raise ErrorNegocio(f"Falta el campo obligatorio '{c}'")


# ---------------------------------------------------------------- operaciones
def crear_pais(cur, d):
    req(d, "nombre")
    i = nuevo_id(cur, "paises", "pais_id")
    cur.execute("INSERT INTO paises (pais_id, pais_nombre) VALUES (:i, :n)",
                {"i": i, "n": d["nombre"]})
    return {"mensaje": f"Pais creado con id {i}", "id": i}


def crear_ciudad(cur, d):
    req(d, "nombre", "pais_id")
    if not existe(cur, "paises", "pais_id", d["pais_id"]):
        raise ErrorNegocio(f"El pais {d['pais_id']} no existe")
    i = nuevo_id(cur, "ciudades", "ciud_id")
    cur.execute("INSERT INTO ciudades (ciud_id, ciud_pais_id, ciud_nombre) "
                "VALUES (:i, :p, :n)", {"i": i, "p": d["pais_id"], "n": d["nombre"]})
    return {"mensaje": f"Ciudad creada con id {i}", "id": i}


def crear_localizacion(cur, d):
    req(d, "direccion", "ciudad_id")
    if not existe(cur, "ciudades", "ciud_id", d["ciudad_id"]):
        raise ErrorNegocio(f"La ciudad {d['ciudad_id']} no existe")
    i = nuevo_id(cur, "localizaciones", "localiz_id")
    cur.execute("INSERT INTO localizaciones (localiz_id, localiz_ciudad_id, localiz_direccion) "
                "VALUES (:i, :c, :d)", {"i": i, "c": d["ciudad_id"], "d": d["direccion"]})
    return {"mensaje": f"Localizacion creada con id {i}", "id": i}


def crear_departamento(cur, d):
    req(d, "nombre", "localizacion_id")
    if not existe(cur, "localizaciones", "localiz_id", d["localizacion_id"]):
        raise ErrorNegocio(f"La localizacion {d['localizacion_id']} no existe")
    i = nuevo_id(cur, "departamentos", "dpto_id")
    cur.execute("INSERT INTO departamentos (dpto_id, dpto_nombre, dpto_localiz_id) "
                "VALUES (:i, :n, :l)", {"i": i, "n": d["nombre"], "l": d["localizacion_id"]})
    return {"mensaje": f"Departamento creado con id {i}", "id": i}


def crear_cargo(cur, d):
    req(d, "nombre", "sueldo_minimo", "sueldo_maximo")
    i = nuevo_id(cur, "cargos", "cargo_id")
    cur.execute("INSERT INTO cargos (cargo_id, cargo_nombre, cargo_sueldo_minimo, cargo_sueldo_maximo) "
                "VALUES (:i, :n, :mi, :ma)",
                {"i": i, "n": d["nombre"], "mi": d["sueldo_minimo"], "ma": d["sueldo_maximo"]})
    return {"mensaje": f"Cargo creado con id {i}", "id": i}


def crear_empleado(cur, d):
    req(d, "primer_nombre", "email", "fecha_nac", "sueldo", "cargo_id", "dpto_id")
    for tabla, col, k in (("cargos", "cargo_id", "cargo_id"),
                          ("departamentos", "dpto_id", "dpto_id")):
        if not existe(cur, tabla, col, d[k]):
            raise ErrorNegocio(f"{k} {d[k]} no existe")
    if d.get("ciudad_id") and not existe(cur, "ciudades", "ciud_id", d["ciudad_id"]):
        raise ErrorNegocio(f"La ciudad {d['ciudad_id']} no existe")
    i = nuevo_id(cur, "empleados", "empl_id")
    cur.execute(
        "INSERT INTO empleados (empl_id, empl_primer_nombre, empl_segundo_nombre, empl_email, "
        "empl_fecha_nac, empl_sueldo, empl_comision, empl_cargo_id, empl_gerente_id, empl_dpto_id, "
        "empl_direccion, empl_ciudad_id, empl_borrado) "
        "VALUES (:i, :pn, :sn, :em, :fn, :su, :co, :ca, :ge, :dp, :di, :ci, 0)",
        {"i": i, "pn": d["primer_nombre"], "sn": d.get("segundo_nombre") or None,
         "em": d["email"], "fn": date.fromisoformat(d["fecha_nac"]),
         "su": d["sueldo"], "co": d.get("comision"), "ca": d["cargo_id"],
         "ge": d.get("gerente_id"), "dp": d["dpto_id"],
         "di": d.get("direccion") or None, "ci": d.get("ciudad_id")})
    return {"mensaje": f"Empleado creado con id {i}", "id": i}


CONSULTA = """
SELECT e.empl_id AS id, e.empl_primer_nombre AS nombre, e.empl_email AS email,
       e.empl_sueldo AS sueldo, c.cargo_nombre AS cargo, p.dpto_nombre AS departamento,
       e.empl_direccion AS direccion, ci.ciud_nombre AS ciudad,
       e.empl_borrado AS borrado,
       (SELECT MAX(h.emphist_fecha_retiro) FROM historico h
         WHERE h.emphist_empl_id = e.empl_id) AS fecha_retiro
  FROM empleados e
  JOIN cargos c         ON c.cargo_id = e.empl_cargo_id
  JOIN departamentos p  ON p.dpto_id  = e.empl_dpto_id
  LEFT JOIN ciudades ci ON ci.ciud_id = e.empl_ciudad_id
"""


def consultar_empleado(cur, d):
    if d.get("id") in (None, ""):
        cur.execute(CONSULTA + " ORDER BY e.empl_id")
    else:
        cur.execute(CONSULTA + " WHERE e.empl_id = :i", {"i": d["id"]})
    datos = filas(cur)
    if d.get("id") not in (None, "") and not datos:
        raise ErrorNegocio(f"No existe el empleado {d['id']}")
    return {"mensaje": f"{len(datos)} registro(s)", "datos": datos}


def actualizar_empleado(cur, d):
    req(d, "id")
    sets, p = [], {"i": d["id"]}
    if d.get("direccion"):
        sets.append("empl_direccion = :di"); p["di"] = d["direccion"]
    if d.get("ciudad_id"):
        if not existe(cur, "ciudades", "ciud_id", d["ciudad_id"]):
            raise ErrorNegocio(f"La ciudad {d['ciudad_id']} no existe")
        sets.append("empl_ciudad_id = :ci"); p["ci"] = d["ciudad_id"]
    if not sets:
        raise ErrorNegocio("No se indico direccion ni ciudad para actualizar")
    cur.execute("UPDATE empleados SET " + ", ".join(sets) +
                " WHERE empl_id = :i AND empl_borrado = 0", p)
    if cur.rowcount == 0:
        raise ErrorNegocio(f"El empleado {d['id']} no existe o ya esta retirado")
    return {"mensaje": f"Empleado {d['id']} actualizado"}


def retirar_empleado(cur, d):
    """Retiro = marca logica (empl_borrado=1) + fila en HISTORICO, atomico."""
    req(d, "id")
    cur.execute("SELECT empl_borrado, empl_cargo_id, empl_dpto_id FROM empleados "
                "WHERE empl_id = :i", {"i": d["id"]})
    f = cur.fetchone()
    if f is None:
        raise ErrorNegocio(f"El empleado {d['id']} no existe")
    if f[0] == 1:
        return {"mensaje": f"El empleado {d['id']} ya estaba retirado; historico sin cambios"}
    h = nuevo_id(cur, "historico", "emphist_id")
    cur.execute("INSERT INTO historico (emphist_id, emphist_empl_id, emphist_cargo_id, "
                "emphist_dpto_id, emphist_fecha_retiro) VALUES (:h, :e, :c, :p, :f)",
                {"h": h, "e": d["id"], "c": f[1], "p": f[2], "f": date.today()})
    cur.execute("UPDATE empleados SET empl_borrado = 1 WHERE empl_id = :i", {"i": d["id"]})
    return {"mensaje": f"Empleado {d['id']} retirado; historico {h} registrado"}


OPERACIONES = {
    "crear_pais": crear_pais, "crear_ciudad": crear_ciudad,
    "crear_localizacion": crear_localizacion, "crear_departamento": crear_departamento,
    "crear_cargo": crear_cargo, "crear_empleado": crear_empleado,
    "consultar_empleado": consultar_empleado, "actualizar_empleado": actualizar_empleado,
    "retirar_empleado": retirar_empleado,
}


def procesar(d):
    op = OPERACIONES.get(d.get("op"))
    if op is None:
        return {"ok": False, "error": f"Operacion desconocida: {d.get('op')}"}
    with BLOQUEO:
        con = None
        try:
            con = conectar()
            cur = con.cursor()
            r = op(cur, d)
            con.commit()
            r["ok"] = True
            return r
        except ErrorNegocio as e:
            if con: con.rollback()
            return {"ok": False, "error": str(e)}
        except Exception as e:  # ORA-xxxxx, restricciones, conexion...
            if con: con.rollback()
            return {"ok": False, "error": f"Error de base de datos (rollback): {e}"}
        finally:
            if con: con.close()


def atender(conn, addr):
    with conn, conn.makefile("rwb") as f:
        linea = f.readline()
        if not linea:
            return
        try:
            d = json.loads(linea.decode("utf-8"))
            print(f"[{addr[0]}] {d.get('op')} {d}")
            r = procesar(d)
        except json.JSONDecodeError:
            r = {"ok": False, "error": "Mensaje no es JSON valido"}
        print(f"[{addr[0]}] -> ok={r['ok']} {r.get('mensaje') or r.get('error')}")
        f.write((json.dumps(r, default=str) + "\n").encode("utf-8"))
        f.flush()


def main():
    with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as s:
        s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
        s.bind((HOST, PUERTO))
        s.listen()
        print(f"Servidor RRHH escuchando en {HOST}:{PUERTO}  (Oracle {ORA_DSN} / {ORA_USER})")
        while True:
            conn, addr = s.accept()
            threading.Thread(target=atender, args=(conn, addr), daemon=True).start()


if __name__ == "__main__":
    main()
