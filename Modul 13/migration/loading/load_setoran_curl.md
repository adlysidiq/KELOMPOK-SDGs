# Loading tanpa Python (alternatif)

File `data/setoran_bulk.ndjson` hasil transformasi bisa langsung dikirim ke Bulk API:

```bash
curl -s -H "Content-Type: application/x-ndjson" \
     -X POST "http://localhost:9200/_bulk?refresh=true" \
     --data-binary "@data/setoran_bulk.ndjson" > bulk_result.json
```

Validasi jumlah dokumen:

```bash
curl -s "http://localhost:9200/setoran/_count"
```

Angka `count` harus sama dengan hasil `SELECT COUNT(*) FROM setoran;` di MySQL.
Kalau file NDJSON sangat besar (lebih dari ±100 MB), pecah dulu per beberapa ribu baris
atau gunakan `load_setoran.py`.
