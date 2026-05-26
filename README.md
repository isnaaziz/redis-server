# redis-server

Setup Redis lokal berbasis Docker Compose dengan satu script bootstrap.

## Fitur

- Menjalankan Redis 7 (`redis:7-alpine`) dalam container Docker
- Password authentication aktif (`requirepass`)
- Persistence AOF aktif (`appendonly yes`)
- Konfigurasi tersimpan di file `.env`
- Aman dijalankan ulang karena konfigurasi lama akan dipakai ulang

## Prasyarat

- Docker
- Docker Compose plugin (`docker compose`)

## Cara pakai

Jalankan:

```bash
chmod +x setup-redis.sh
./setup-redis.sh
```

Script akan membuat folder `redis-single/` yang berisi:

- `docker-compose.yml`
- `.env`

Lalu Redis akan dijalankan di background.

## Konfigurasi

Secara default script membuat `.env` berikut:

```env
REDIS_PASSWORD=mysecretpassword
REDIS_PORT=6379
REDIS_IMAGE=redis:7-alpine
REDIS_CONTAINER_NAME=redis
REDIS_APPENDONLY=yes
REDIS_DATA_VOLUME=redis_data
```

Kalau file `redis-single/.env` sudah ada, script tidak akan menimpanya. Jadi Anda bisa ubah nilainya lalu jalankan ulang script.

Contoh ganti password dan port:

```env
REDIS_PASSWORD=supersecret
REDIS_PORT=6380
```

Setelah itu jalankan lagi:

```bash
./setup-redis.sh
```

## Test koneksi

Masuk ke Redis CLI:

```bash
docker exec -it redis redis-cli
```

Lalu test:

```text
AUTH mysecretpassword
PING
```

Jika berhasil, Redis akan mengembalikan:

```text
PONG
```

## Struktur folder

```text
.
├── README.md
├── setup-redis.sh
└── redis-single/   # dibuat otomatis saat script dijalankan
```

## Catatan

- Folder `redis-single/` di-ignore dari git karena merupakan hasil generate lokal.
- Jika container sudah ada, `docker compose up -d` akan merekonsiliasi konfigurasi terbaru tanpa menghapus data volume.
