import os
import pymysql
from pymongo import MongoClient
from dotenv import load_dotenv

load_dotenv()

# 1. Conectar a MongoDB Atlas (origen) y a MySQL, base chrono_stg (destino)
mongo = MongoClient(os.getenv("MONGO_URI"))["chrono_nosql"]
mysql = pymysql.connect(
    host=os.getenv("MYSQL_HOST"),
    user=os.getenv("MYSQL_USER"),
    password=os.getenv("MYSQL_PASS"),
    database="chrono_stg",
)
cursor = mysql.cursor()

# 2. Reseñas: se leen de Mongo y se guardan en stg_resenas
# (el comentario no se copia: el dashboard solo necesita la calificación)
cursor.execute("TRUNCATE TABLE stg_resenas")
for r in mongo.resenas.find():
    cursor.execute(
        "INSERT INTO stg_resenas (id_vendedor, id_comprador, calificacion, fecha) VALUES (%s, %s, %s, %s)",
        (r["id_vendedor"], r["id_comprador"], r["calificacion"], r["fecha"]),
    )

# 3. Fichas técnicas: se leen de Mongo y se guardan en stg_detalle_anuncios
cursor.execute("TRUNCATE TABLE stg_detalle_anuncios")
for d in mongo.detalle_anuncios.find():
    cursor.execute(
        "INSERT INTO stg_detalle_anuncios (id_anuncio, movimiento, material_caja, diametro_mm, anio) VALUES (%s, %s, %s, %s, %s)",
        (d["id_anuncio"], d["movimiento"], d["material_caja"], d["diametro_mm"], d["anio"]),
    )

mysql.commit()
mysql.close()
print("Mongo extraído a staging correctamente")