"""Cliente RRHH: captura datos, los envia al servidor (IP y puerto) y muestra el resultado."""
import argparse
import json
import socket


def enviar(ip, puerto, datos):
    with socket.create_connection((ip, puerto), timeout=15) as s:
        s.sendall((json.dumps(datos) + "\n").encode("utf-8"))
        return json.loads(s.makefile("rb").readline().decode("utf-8"))


def mostrar(r):
    if not r.get("ok"):
        print(f"  ERROR: {r.get('error')}")
        return
    print(f"  OK: {r.get('mensaje')}")
    datos = r.get("datos")
    if datos:
        cols = list(datos[0].keys())
        anch = [max(len(c), *(len(str(f[c])) for f in datos)) for c in cols]
        print("  " + " | ".join(c.ljust(a) for c, a in zip(cols, anch)))
        print("  " + "-+-".join("-" * a for a in anch))
        for f in datos:
            print("  " + " | ".join(str(f[c] if f[c] is not None else "").ljust(a)
                                    for c, a in zip(cols, anch)))


def pedir(txt, tipo=str, obligatorio=True):
    while True:
        v = input(f"  {txt}: ").strip()
        if not v:
            if obligatorio:
                print("  (obligatorio)"); continue
            return None
        try:
            return tipo(v)
        except ValueError:
            print("  Valor invalido")


MENU = """
===== CLIENTE RRHH =====
 1. Crear pais            6. Crear empleado
 2. Crear ciudad          7. Consultar empleado(s)
 3. Crear localizacion    8. Actualizar direccion/ciudad
 4. Crear departamento    9. Retirar empleado
 5. Crear cargo           0. Salir
"""


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--ip", default="127.0.0.1")
    ap.add_argument("--puerto", type=int, default=5000)
    a = ap.parse_args()
    while True:
        print(MENU)
        o = input("Opcion: ").strip()
        if o == "0":
            break
        if o == "1":
            m = {"op": "crear_pais", "nombre": pedir("Nombre del pais")}
        elif o == "2":
            m = {"op": "crear_ciudad", "nombre": pedir("Nombre de la ciudad"),
                 "pais_id": pedir("Id del pais", int)}
        elif o == "3":
            m = {"op": "crear_localizacion", "direccion": pedir("Direccion"),
                 "ciudad_id": pedir("Id de la ciudad", int)}
        elif o == "4":
            m = {"op": "crear_departamento", "nombre": pedir("Nombre del departamento"),
                 "localizacion_id": pedir("Id de la localizacion", int)}
        elif o == "5":
            m = {"op": "crear_cargo", "nombre": pedir("Nombre del cargo"),
                 "sueldo_minimo": pedir("Sueldo minimo", float),
                 "sueldo_maximo": pedir("Sueldo maximo", float)}
        elif o == "6":
            m = {"op": "crear_empleado", "primer_nombre": pedir("Primer nombre"),
                 "segundo_nombre": pedir("Segundo nombre (opcional)", obligatorio=False),
                 "email": pedir("Email"), "fecha_nac": pedir("Fecha nacimiento AAAA-MM-DD"),
                 "sueldo": pedir("Sueldo", float), "cargo_id": pedir("Id del cargo", int),
                 "dpto_id": pedir("Id del departamento", int),
                 "gerente_id": pedir("Id del gerente (opcional)", int, False),
                 "direccion": pedir("Direccion de residencia", obligatorio=False),
                 "ciudad_id": pedir("Id ciudad de residencia (opcional)", int, False)}
        elif o == "7":
            m = {"op": "consultar_empleado",
                 "id": pedir("Id del empleado (Enter = todos)", int, False)}
        elif o == "8":
            m = {"op": "actualizar_empleado", "id": pedir("Id del empleado", int),
                 "direccion": pedir("Nueva direccion (opcional)", obligatorio=False),
                 "ciudad_id": pedir("Nuevo id de ciudad (opcional)", int, False)}
        elif o == "9":
            m = {"op": "retirar_empleado", "id": pedir("Id del empleado a retirar", int)}
        else:
            print("Opcion invalida"); continue
        try:
            mostrar(enviar(a.ip, a.puerto, m))
        except OSError as e:
            print(f"  No se pudo conectar con {a.ip}:{a.puerto} -> {e}")


if __name__ == "__main__":
    main()
