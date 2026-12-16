"""
01 — Membangun ulang index `setoran` dengan mapping eksplisit.
PERINGATAN: menghapus index lama. Setelah ini jalankan es_client.py
untuk mengisi ulang data dari MySQL/MariaDB.
"""
from elasticsearch import Elasticsearch

es = Elasticsearch("http://localhost:9200")
INDEX = "setoran"

teks = {"type": "text", "fields": {"keyword": {"type": "keyword"}}}

mapping = {
    "properties": {
        "id_setoran": {"type": "integer"},
        "tanggal_setoran": {"type": "date"},
        "status_setoran": teks,
        "jumlah": {"type": "float"},
        "harga_setor": {"type": "float"},
        "subtotal_setor": {"type": "float"},
        "pengguna": {"properties": {
            "id": {"type": "integer"},
            "nama": teks,
            "tipe": teks,
        }},
        "kota": teks,
        "jenis_limbah": teks,
        "kategori": teks,
    }
}

if es.indices.exists(index=INDEX):
    es.indices.delete(index=INDEX)
    print(f"Index '{INDEX}' lama dihapus.")

es.indices.create(index=INDEX, mappings=mapping)
print(f"Index '{INDEX}' dibuat dengan mapping eksplisit.")
print("Langkah berikutnya: jalankan es_client.py untuk mengisi data.")
