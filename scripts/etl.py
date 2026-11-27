import os
import pymysql
from pymongo import MongoClient
from dotenv import load_dotenv

load_dotenv()

CARPETA_SQL = os.path.join(os.path.dirname(__file__), "..", "sql")


def ejecutar_archivo_sql(cursor, nombre_archivo):
    """Lee un archivo .sql y ejecuta sus instrucciones una por una."""
    ruta = os.path.join(CARPETA_SQL, nombre_archivo)
    with open(ruta, encoding="utf-8") as archivo:
        for instruccion in archivo.read().split(";"):
            if instruccion.strip():
                cursor.execute(instruccion)


def extraer_mongo(cursor):
    """Lee reseñas y fichas técnicas de MongoDB Atlas y las guarda en el staging."""
    mongo = MongoClient(os.getenv("MONGO_URI"))["chrono_nosql"]

    cursor.execute("TRUNCATE TABLE chrono_stg.stg_resenas")
    for r in mongo.resenas.find():
        cursor.execute(
            "INSERT INTO chrono_stg.stg_resenas (id_vendedor, id_comprador, calificacion, fecha) "
            "VALUES (%s, %s, %s, %s)",
            (r["id_vendedor"], r["id_comprador"], r["calificacion"], r["fecha"]),
        )

    cursor.execute("TRUNCATE TABLE chrono_stg.stg_detalle_anuncios")
    for d in mongo.detalle_anuncios.find():
        cursor.execute(
            "INSERT INTO chrono_stg.stg_detalle_anuncios (id_anuncio, movimiento, material_caja, diametro_mm, anio) "
            "VALUES (%s, %s, %s, %s, %s)",
            (d["id_anuncio"], d["movimiento"], d["material_caja"], d["diametro_mm"], d["anio"]),
        )


# Conexión a MySQL
conexion = pymysql.connect(
    host=os.getenv("MYSQL_HOST"),
    user=os.getenv("MYSQL_USER"),
    password=os.getenv("MYSQL_PASS"),
)
cursor = conexion.cursor()

print("1. Extrayendo de MySQL al staging...")
ejecutar_archivo_sql(cursor, "03_extraer_mysql.sql")

print("2. Extrayendo de MongoDB al staging...")
extraer_mongo(cursor)

print("3. Transformando y cargando al data mart...")
ejecutar_archivo_sql(cursor, "04_transformar_datamart.sql")

conexion.commit()

# Resumen final
print("\nFilas en el data mart:")
for tabla in ["dim_comprador", "dim_vendedor", "dim_anuncio", "fact_pedidos"]:
    cursor.execute(f"SELECT COUNT(*) FROM chrono_dm.{tabla}")
    print(f"  {tabla}: {cursor.fetchone()[0]}")

conexion.close()
print("\nETL terminado correctamente")