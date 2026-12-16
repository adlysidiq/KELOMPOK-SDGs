"""
Sinkronisasi inkremental MySQL/MariaDB -> Elasticsearch (index `setoran`).
Hanya setoran dengan id_setoran > id terbesar di Elasticsearch yang dikirim.
"""
import time
from datetime import datetime
from collections import Counter

import mysql.connector
from elasticsearch import Elasticsearch, helpers

es = Elasticsearch("http://localhost:9200")
INDEX = "setoran"


# 1. Cari id_setoran terbesar yang sudah ada di Elasticsearch
def id_terakhir():
    if not es.indices.exists(index=INDEX):
        return 0
    res = es.search(index=INDEX, size=0,
                    aggs={"maks": {"max": {"field": "id_setoran"}}})
    nilai = res["aggregations"]["maks"]["value"]
    return int(nilai) if nilai is not None else 0


last_id = id_terakhir()

# 2. Ambil hanya data yang lebih baru dari MySQL
db = mysql.connector.connect(
    host="127.0.0.1", user="root", password="",
    database="olutra_jejaring_limbah_digital")
cur = db.cursor(dictionary=True)
cur.execute("""
SELECT s.id_setoran, s.tanggal_setoran, s.status_setoran, s.jumlah, s.harga_setor, s.subtotal_setor,
       p.id_pengguna, p.nama, p.tipe_pengguna, a.kota, j.nama_jenis, k.nama_kategori
FROM setoran s
JOIN pengguna p ON p.id_pengguna = s.id_pengguna
JOIN alamat a ON a.id_alamat = p.id_alamat
JOIN jenis_limbah j ON j.id_jenis = s.id_jenis
JOIN kategori_limbah k ON k.id_kategori = j.id_kategori
WHERE s.id_setoran > %s
ORDER BY s.id_setoran
""", (last_id,))

# penampung ringkasan selama proses
id_masuk = []
per_kategori = Counter()
total_subtotal = 0.0


def aksi():
    global total_subtotal
    for r in cur:
        id_masuk.append(r["id_setoran"])
        per_kategori[r["nama_kategori"]] += 1
        total_subtotal += float(r["subtotal_setor"])
        yield {
            "_index": INDEX,
            "_id": r["id_setoran"],
            "_op_type": "create",
            "_source": {
                "id_setoran": r["id_setoran"],
                "tanggal_setoran": r["tanggal_setoran"].isoformat(),
                "status_setoran": r["status_setoran"],
                "jumlah": float(r["jumlah"]),
                "harga_setor": float(r["harga_setor"]),
                "subtotal_setor": float(r["subtotal_setor"]),
                "pengguna": {"id": r["id_pengguna"], "nama": r["nama"], "tipe": r["tipe_pengguna"]},
                "kota": r["kota"],
                "jenis_limbah": r["nama_jenis"],
                "kategori": r["nama_kategori"],
            },
        }


# 3. Kirim ke Elasticsearch
mulai = time.time()
sukses, errors = helpers.bulk(es, aksi(), raise_on_error=False)
durasi = time.time() - mulai

dilewati = [e for e in errors if e.get("create", {}).get("status") == 409]
gagal = [e for e in errors if e.get("create", {}).get("status") != 409]

es.indices.refresh(index=INDEX)
total_index = es.count(index=INDEX)["count"]

cur.close()
db.close()

# 4. Ringkasan
print("=" * 50)
print(" SINKRONISASI MySQL -> Elasticsearch")
print("=" * 50)
print(f"Waktu sinkron       : {datetime.now():%d-%m-%Y %H:%M:%S}")
print(f"ID terakhir sebelum : {last_id}")

if id_masuk:
    print(f"Rentang ID baru     : {min(id_masuk)} s.d. {max(id_masuk)}")
    print(f"Berhasil diindeks   : {sukses} data")
    print(f"Total nilai setoran : Rp{total_subtotal:,.0f}".replace(",", "."))
    print("Per kategori        :")
    for kat, n in per_kategori.most_common():
        print(f"   - {kat:<20} {n} data")
else:
    print("Tidak ada data baru, Elasticsearch sudah sinkron.")

print(f"Dilewati (sudah ada): {len(dilewati)}")
print(f"Gagal               : {len(gagal)}")
for e in gagal[:5]:
    info = e.get("create", {})
    print(f"   - ID {info.get('_id')}: {info.get('error', {}).get('reason')}")

print(f"Total dokumen index : {total_index}")
print(f"Lama proses         : {durasi:.2f} detik")
print("=" * 50)
