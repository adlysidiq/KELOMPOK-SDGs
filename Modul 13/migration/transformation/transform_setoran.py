"""
Modul 13 - TRANSFORMATION
Mengubah baris relasional hasil ekstraksi menjadi dokumen JSON Elasticsearch.

Transformasi yang dilakukan:
  - 1 baris setoran            -> 1 dokumen, _id = id_setoran
  - DECIMAL (jumlah, harga...)  -> float
  - DATE (tanggal_setoran)      -> string ISO YYYY-MM-DD (tipe date di ES)
  - id_pengguna, nama, tipe_pengguna -> objek "pengguna" {id, nama, tipe}
  - nama_jenis                  -> jenis_limbah
  - nama_kategori               -> kategori

Input : data/setoran_raw.json        (hasil extract_setoran.py)
Output: data/setoran_bulk.ndjson     (format _bulk Elasticsearch)
Jalankan dari folder Modul 13:  python migration/transformation/transform_setoran.py
"""
import json
import os

INPUT = os.path.join("data", "setoran_raw.json")
OUTPUT = os.path.join("data", "setoran_bulk.ndjson")
INDEX = "setoran"


def ke_dokumen(r):
    return {
        "id_setoran": int(r["id_setoran"]),
        "tanggal_setoran": str(r["tanggal_setoran"])[:10],
        "status_setoran": r["status_setoran"],
        "jumlah": float(r["jumlah"]),
        "harga_setor": float(r["harga_setor"]),
        "subtotal_setor": float(r["subtotal_setor"]),
        "pengguna": {
            "id": int(r["id_pengguna"]),
            "nama": r["nama"],
            "tipe": r["tipe_pengguna"],
        },
        "kota": r["kota"],
        "jenis_limbah": r["nama_jenis"],
        "kategori": r["nama_kategori"],
    }


if __name__ == "__main__":
    with open(INPUT, encoding="utf-8") as f:
        baris = json.load(f)

    with open(OUTPUT, "w", encoding="utf-8") as f:
        for r in baris:
            doc = ke_dokumen(r)
            # "index" menimpa dokumen dengan _id yang sama, jadi impor ulang
            # tidak menggandakan data.
            f.write(json.dumps({"index": {"_index": INDEX, "_id": doc["id_setoran"]}}) + "\n")
            f.write(json.dumps(doc, ensure_ascii=False) + "\n")

    print(f"Dokumen hasil transformasi: {len(baris)}")
    print(f"Disimpan ke               : {OUTPUT}")
