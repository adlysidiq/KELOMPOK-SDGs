"""
Modul 13 - LOADING
Memasukkan data/setoran_bulk.ndjson ke index `setoran` di Elasticsearch
lewat Bulk API, lalu memvalidasi jumlah dokumen.

Prasyarat:
  - Elasticsearch aktif di http://localhost:9200
  - Index `setoran` sudah dibuat (target-dbms/structure/mapping_setoran.http)
  - pip install elasticsearch
Jalankan dari folder Modul 13:  python migration/loading/load_setoran.py
"""
import json
import os
import time

from elasticsearch import Elasticsearch, helpers

INPUT = os.path.join("data", "setoran_bulk.ndjson")
INDEX = "setoran"

es = Elasticsearch("http://localhost:9200")


def baca_aksi():
    with open(INPUT, encoding="utf-8") as f:
        while True:
            meta = f.readline()
            if not meta:
                break
            doc = json.loads(f.readline())
            info = json.loads(meta)["index"]
            yield {"_op_type": "index", "_index": info["_index"],
                   "_id": info["_id"], "_source": doc}


mulai = time.time()
sukses, gagal = helpers.bulk(es, baca_aksi(), raise_on_error=False)
durasi = time.time() - mulai

es.indices.refresh(index=INDEX)
total = es.count(index=INDEX)["count"]

print("=" * 45)
print(" MIGRASI MySQL -> Elasticsearch (index setoran)")
print("=" * 45)
print(f"Berhasil diindeks : {sukses}")
print(f"Gagal             : {len(gagal)}")
for e in gagal[:5]:
    print("   -", e)
print(f"GET /setoran/_count: {total}")
print(f"Lama proses       : {durasi:.2f} detik")
print("Bandingkan angka _count dengan SELECT COUNT(*) FROM setoran di MySQL.")
