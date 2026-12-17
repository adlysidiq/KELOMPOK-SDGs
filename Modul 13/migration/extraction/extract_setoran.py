"""
Modul 13 - EXTRACTION
Menjalankan query ekstraksi (lihat extract_setoran.sql) di MySQL/MariaDB
lalu menyimpan hasil mentahnya ke data/setoran_raw.json.

Prasyarat: pip install mysql-connector-python
Jalankan dari folder Modul 13:  python migration/extraction/extract_setoran.py
"""
import json
import os
from datetime import date
from decimal import Decimal

import mysql.connector

OUTPUT = os.path.join("data", "setoran_raw.json")

QUERY = """
SELECT s.id_setoran, s.tanggal_setoran, s.status_setoran, s.jumlah,
       s.harga_setor, s.subtotal_setor,
       p.id_pengguna, p.nama, p.tipe_pengguna,
       a.kota, j.nama_jenis, k.nama_kategori
FROM setoran s
JOIN pengguna p        ON p.id_pengguna = s.id_pengguna
JOIN alamat a          ON a.id_alamat   = p.id_alamat
JOIN jenis_limbah j    ON j.id_jenis    = s.id_jenis
JOIN kategori_limbah k ON k.id_kategori = j.id_kategori
ORDER BY s.id_setoran
"""


def ke_json(nilai):
    """DATE dan DECIMAL belum bisa langsung ditulis ke JSON."""
    if isinstance(nilai, date):
        return nilai.isoformat()
    if isinstance(nilai, Decimal):
        return str(nilai)
    raise TypeError(f"Tipe {type(nilai)} tidak dikenali")


db = mysql.connector.connect(
    host="127.0.0.1", user="root", password="",
    database="olutra_jejaring_limbah_digital")
cur = db.cursor(dictionary=True)

cur.execute("SELECT COUNT(*) AS n FROM setoran")
jumlah_sumber = cur.fetchone()["n"]

cur.execute(QUERY)
baris = cur.fetchall()
cur.close()
db.close()

os.makedirs("data", exist_ok=True)
with open(OUTPUT, "w", encoding="utf-8") as f:
    json.dump(baris, f, default=ke_json, ensure_ascii=False)

print(f"Jumlah data sumber (COUNT setoran): {jumlah_sumber}")
print(f"Baris hasil ekstraksi (JOIN)      : {len(baris)}")
print(f"Disimpan ke                       : {OUTPUT}")
