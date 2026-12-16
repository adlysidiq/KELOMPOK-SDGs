"""
02 — Unjuk kerja CRUD (SELECT, INSERT, UPDATE, DELETE) di Elasticsearch.
Jalankan setelah es_client.py. Screenshot output terminal tiap bagian
sebagai bukti di folder evidence/.

Dokumen uji memakai _id "uji-crud-001" dan id_setoran = 0 supaya tidak
mengganggu sinkronisasi inkremental es_client.py (yang memakai max id_setoran).
"""
from elasticsearch import Elasticsearch, NotFoundError

es = Elasticsearch("http://localhost:9200")
INDEX = "setoran"
DOC_ID = "uji-crud-001"

# Sesuaikan dengan isi data kalian
KATEGORI = "Plastik"


def judul(teks):
    print("\n" + "=" * 60)
    print(" " + teks)
    print("=" * 60)


def tampil_dokumen(doc_id):
    try:
        d = es.get(index=INDEX, id=doc_id)
        s = d["_source"]
        print(f"found=True  _version={d['_version']}")
        print(f"status={s['status_setoran']}  jumlah={s['jumlah']}  "
              f"subtotal=Rp{s['subtotal_setor']:,.0f}".replace(",", "."))
    except NotFoundError:
        print("found=False (dokumen tidak ada)")


# ---------------- SELECT ----------------
judul(f"SELECT: setoran kategori '{KATEGORI}', terbaru dulu")
res = es.search(
    index=INDEX,
    query={"bool": {"filter": [{"term": {"kategori.keyword": KATEGORI}}]}},
    sort=[{"tanggal_setoran": "desc"}],
    size=5,
)
print(f"Total cocok: {res['hits']['total']['value']}")
for h in res["hits"]["hits"]:
    s = h["_source"]
    print(f"  #{s['id_setoran']:<5} {s['tanggal_setoran'][:10]}  "
          f"{s['pengguna']['nama']:<20} {s['jenis_limbah']:<15} {s['jumlah']}")

judul("SELECT agregasi: total per kategori")
res = es.search(
    index=INDEX, size=0,
    aggs={"per_kategori": {
        "terms": {"field": "kategori.keyword"},
        "aggs": {"total_subtotal": {"sum": {"field": "subtotal_setor"}}},
    }},
)
for b in res["aggregations"]["per_kategori"]["buckets"]:
    nilai = f"Rp{b['total_subtotal']['value']:,.0f}".replace(",", ".")
    print(f"  {b['key']:<20} {b['doc_count']:>4} setoran  {nilai}")

# ---------------- INSERT ----------------
judul("INSERT: setoran baru (dokumen uji)")
es.create(
    index=INDEX, id=DOC_ID, refresh="wait_for",
    document={
        "id_setoran": 0,
        "tanggal_setoran": "2026-12-16",
        "status_setoran": "menunggu",
        "jumlah": 5,
        "harga_setor": 3000,
        "subtotal_setor": 15000,
        "pengguna": {"id": 1, "nama": "Pengguna Uji", "tipe": "rumah_tangga"},
        "kota": "Madiun",
        "jenis_limbah": "Botol PET",
        "kategori": "Plastik",
    },
)
tampil_dokumen(DOC_ID)

# ---------------- UPDATE ----------------
judul("UPDATE: verifikasi admin (status & jumlah timbang)")
es.update(
    index=INDEX, id=DOC_ID, refresh="wait_for",
    doc={"status_setoran": "selesai", "jumlah": 6, "subtotal_setor": 18000},
)
tampil_dokumen(DOC_ID)

# ---------------- DELETE ----------------
judul("DELETE: hapus dokumen uji")
es.delete(index=INDEX, id=DOC_ID, refresh="wait_for")
tampil_dokumen(DOC_ID)
sisa = es.count(index=INDEX, query={"ids": {"values": [DOC_ID]}})["count"]
print(f"Verifikasi SELECT ids -> {sisa} dokumen (harus 0)")
print(f"Total dokumen index sekarang: {es.count(index=INDEX)['count']}")
