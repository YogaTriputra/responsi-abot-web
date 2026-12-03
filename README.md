# abot — Miko Chan AI Companion

Server chatbot sederhana berbasis PHP (`abot`) beserta aplikasi klien mobile/web berbasis **Flutter** (**Miko Chan**). Client mengirim pertanyaan lewat parameter GET `input` beserta API key pada parameter `key`, lalu server membalas dengan JSON berisi jawaban yang paling mirip dari basis pengetahuan `data.json`.

## Struktur Folder

```text
responsi-abot-web/
├── README.md
├── .gitignore
├── backend/                     # API Server Chatbot (PHP)
│   ├── index.php                # Endpoint HTTP (validasi method, key, input, JSON output)
│   ├── funcs.php                # Normalisasi teks & pencarian jawaban terdekat (similar_text)
│   ├── data.json                # Basis pengetahuan Q&A bertema Miko Chan
│   └── test.php                 # Klien uji berbasis CLI
└── frontend/                    # Aplikasi Mobile/Web (Flutter — Miko Chan)
    ├── pubspec.yaml             # Dependensi: http, provider, shared_preferences, google_fonts
    ├── assets/images/           # Avatar (miko_chan.png), banner (miko_illustration.png), & sprite animasi (miko_anim/)
    └── lib/
        ├── main.dart            # Entry point, Provider & ThemeMode
        ├── theme/               # Palet Light/Dark Mode & tipografi
        ├── models/              # Model ChatMessage
        ├── services/            # HTTP GET client ke backend/index.php
        ├── providers/           # ChatProvider, state animasi/mood, & SharedPreferences
        ├── widgets/             # MikoAvatar, MikoAnimatedStage, ChatBubble, TypingBubble, FloatingNavBar
        └── screens/             # MainShell, HomeScreen, ChatScreen, HistoryScreen, SettingsScreen
```

| File / Folder | Peran |
|---|---|
| `backend/index.php` | Endpoint HTTP (API server). Validasi method, parameter, API key, lalu kirim jawaban JSON |
| `backend/funcs.php` | Logika inti: baca data, normalisasi teks, cari jawaban terdekat |
| `backend/data.json` | Basis pengetahuan bertema Miko Chan berupa daftar `input` → beberapa `response` |
| `backend/test.php` | Klien uji berbasis terminal (CLI), bukan bagian dari server |
| `frontend/` | Aplikasi klien **Flutter** (**Miko Chan**) yang terhubung ke API `backend/index.php` |

## Cara pakai

Endpoint: `GET index.php`

| Parameter | Wajib | Keterangan |
|---|---|---|
| `key` | Ya | API key. Saat ini: `qna-st407` |
| `input` | Ya | Pertanyaan dari user |

Contoh:

```
GET /index.php?key=qna-st407&input=halo
```

```json
{
  "timestamp": "2026-12-02 10:00:00",
  "message": "OK",
  "input": "halo",
  "response": "Hai!"
}
```

Dengan `curl`:

```bash
curl "http://localhost/abot/index.php?key=qna-st407&input=halo"
```

### Respons error

| Kondisi | HTTP | `message` |
|---|---|---|
| Method bukan GET | 405 | `Method not allowed. Use GET.` |
| `key` atau `input` tidak dikirim | 400 | `Missing required parameters: 'key' and 'input'.` |
| `key` salah | 401 | `API Key is not valid.` |
| `data.json` gagal dimuat | 500 | `Failed to load knowledge base.` |

## Alur request di `index.php`

1. **Header CORS** (`index.php:3-5`)
   Mengizinkan semua origin, method `GET`/`OPTIONS`, dan header `Content-Type`. Ini supaya bisa dipanggil dari app/browser lain.

2. **Preflight OPTIONS** (`index.php:7-10`)
   Kalau method `OPTIONS`, langsung balas `204` dan berhenti.

3. **Siapkan output default** (`index.php:14-21`)
   - API key server di-hardcode: `$_API_KEY = "qna-st407"`.
   - `$output` berisi `timestamp`, `message`, `input`, `response`.

4. **Validasi berlapis** (`index.php:23-47`)
   - Bukan `GET` → **405** `"Method not allowed. Use GET."`
   - `key` atau `input` tidak ada → **400** `"Missing required parameters: 'key' and 'input'."`
   - `key` salah → **401** `"API Key is not valid."`
   - `key` benar → muat `data.json`:
     - gagal/tidak valid → **500** `"Failed to load knowledge base."`
     - berhasil → `message = "OK"`, `input` dikembalikan, dan `response` diisi hasil `get_response()`.

5. **Kirim JSON** (`index.php:49-50`)
   `Content-Type: application/json` lalu `json_encode` (UTF-8, karakter unicode tidak di-escape).

## Alur di `funcs.php`

- **`load_data($file_name)`** (`funcs.php:3-11`)
  Cek file ada → baca isi → `json_decode(..., true)` jadi array asosiatif. Kalau file tidak ada → `false`; kalau JSON rusak → `null` (ditangani sebagai error di `index.php`).

- **`normalize($input)`** (`funcs.php:20-25`)
  `trim` → huruf kecil (`strtolower`) → hapus **semua spasi** (`\s+` → kosong) → buang `. , ? !`.
  Contoh: `" Halo, apa kabar? "` → `"haloapakabar"`.

- **`get_response($input, $qna)`** (`funcs.php:27-45`)
  1. Normalisasi input user.
  2. Loop semua entri di `data.json`, normalisasi juga tiap `input` pola.
  3. Hitung kemiripan dengan `similar_text()`; persentasenya ditampung di `$simscore`.
  4. Simpan indeks dengan skor tertinggi (`$idxmax`).
  5. Ambil `response` milik entri itu (berupa array), lalu pilih **satu secara acak** dengan `random_int()`.

- **`scoredump()`** (`funcs.php:13-18`)
  Helper debug: cetak skor kemiripan semua entri. **Tidak dipakai** oleh `index.php`.

## Format `data.json`

Array objek, tiap objek:

```json
{
  "input": "halo",
  "response": ["Halo! Ada yang bisa aku bantu?", "Hai!", "Halo, senang bertemu denganmu."]
}
```

Satu pertanyaan pola punya beberapa variasi jawaban agar bot tidak monoton.

## `test.php`

`test.php` adalah klien uji berbasis CLI (`abot-client`) untuk memastikan daftar pertanyaan-jawaban di `data.json` berjalan dengan baik.

- Membaca `data.json` **lokal** dari folder yang sama (bukan URL remote).
- Loop `readline("Me: ")`; input kosong dilewati; `/exit` keluar.
- Mencetak hasil `get_response()` — jadi ini hanya untuk mencoba logika tanpa lewat HTTP.

Jalankan dengan:

```bash
php test.php
```

---

## Frontend Flutter (`frontend/` — Miko Chan)

Aplikasi klien Flutter bertema karakter anime **Miko Chan** (21 tahun, pecinta berkebun dan budidaya jamur) dengan palet warna **Midnight Navy (`#071B2B`)**, **Teal (`#167D8D`)**, **Ice Cyan (`#B9E4E8`)**, dan **Matte Off-White (`#EEEEEE`)**.

### Fitur Utama
- **Home (`home_screen.dart`)**:
  - Indikator status koneksi server (`Online` / `Offline`), avatar Miko Chan, dan tombol **Start Chat**.
  - Kartu **Tentang Miko Chan** berisi banner ilustrasi (bisa diklik / ikon kaca pembesar untuk *zoom* ukuran penuh), biodata singkat, serta daftar *Fun Facts*.
  - **Quick Topics** untuk langsung memulai percakapan dengan satu ketukan.
- **Chat AI (`chat_screen.dart`)**:
  - **Panggung Animasi Interaktif Miko Chan (`MikoAnimatedStage`)** di bagian atas halaman chat (dapat di-*collapse*/*expand*):
    - Bernapas halus & berkedip otomatis saat *idle*, *lip-sync* mulut saat membalas pesan, dan deteksi ekspresi otomatis (*Idle*, *Happy*, *Thinking*, *Shy*) berdasarkan status loading maupun isi balasan.
    - Dilengkapi **3 variasi pose tangan** (menggenggam di depan sebagai pose default, melambai dengan siku tertekuk saat menyapa/senang, serta lengan terbuka ekspresif saat berpikir/berbicara) dan reaksi interaktif saat karakter diketuk (*tap*).
  - Bubble chat responsif dengan animasi mengetik (`TypingBubble`) dan animasi munculnya pesan.
  - *Quick-reply chips* di atas kolom input, tombol salin teks, serta penanganan error HTTP (`400`, `401`, `405`, `500`) dan timeout.
  - Toggle **`{ } JSON`** untuk melihat payload JSON asli dari server `index.php` beserta HTTP status code.
- **History (`history_screen.dart`)**:
  - Riwayat obrolan tersimpan secara lokal menggunakan `SharedPreferences`.
  - Dikelompokkan otomatis per tanggal (`Hari Ini`, `Kemarin`, dst.) dalam kartu *expandable* yang dapat dibuka untuk melihat percakapan hari tersebut.
- **Settings (`settings_screen.dart`)**:
  - Uji koneksi server (*Server Status*), ubah **Endpoint URL** dan **API Key** (dilengkapi ikon mata untuk menampilkan/menyembunyikan key).
  - Toggle **Dark Mode** / **Light Mode**, **Raw JSON**, dan **Save History** yang baru diterapkan dan disimpan setelah menekan tombol **Save**.

### Struktur Folder `frontend/`

```text
frontend/
├── assets/
│   └── images/
│       ├── miko_chan.png            # Avatar profil Miko Chan
│       ├── miko_illustration.png    # Banner ilustrasi berkebun Miko Chan
│       └── miko_anim/               # 21 sprite PNG transparan (ekspresi, lip-sync, & 3 variasi pose tangan)
├── pubspec.yaml                     # Dependensi: http, provider, shared_preferences, google_fonts
└── lib/
    ├── main.dart                    # Entry point, Provider & ThemeMode setup
    ├── theme/
    │   └── app_theme.dart           # Palet warna Light/Dark Mode & tipografi
    ├── models/
    │   └── chat_message.dart        # Model data pesan chat & payload JSON
    ├── services/
    │   └── abot_api_service.dart    # HTTP GET client ke index.php
    ├── providers/
    │   └── chat_providers.dart      # State management, mood/animasi Miko Chan, & SharedPreferences
    ├── widgets/
    │   ├── miko_avatar.dart         # Widget foto profil bulat dengan stroke
    │   ├── miko_animated_stage.dart # Panggung animasi 2D interaktif Miko Chan (multi-pose & lip-sync)
    │   ├── chat_bubble.dart         # Bubble chat user/bot & blok Raw JSON
    │   ├── typing_bubble.dart       # Animasi indikator mengetik
    │   └── floating_nav_bar.dart    # Bottom navigation bar mengambang
    └── screens/
        ├── main_shell.dart          # Kerangka navigasi 4 tab utama
        ├── home_screen.dart         # Halaman Home, biodata, & banner ilustrasi
        ├── chat_screen.dart         # Halaman percakapan dengan Miko Chan
        ├── history_screen.dart      # Riwayat chat dikelompokkan per tanggal
        └── settings_screen.dart     # Pengaturan API, tema, & preferensi
```

### Cara Menjalankan Aplikasi Lengkap

1. **Jalankan Backend PHP** di folder `backend/`:

   ```bash
   cd backend
   php -S 0.0.0.0:8000
   ```

2. **Jalankan Frontend Flutter** di folder `frontend/`:

   ```bash
   cd frontend
   flutter pub get
   flutter run
   ```

> **Catatan URL Endpoint:**
> - **Chrome / Windows Desktop:** otomatis menggunakan `http://localhost:8000/index.php`.
> - **Android Emulator:** otomatis menggunakan `http://10.0.2.2:8000/index.php`.
> - **Perangkat Fisik:** ubah **Endpoint URL** di menu **Settings** ke IP lokal laptop (misal `http://192.168.1.x:8000/index.php`) lalu tekan **Save**.

---

## Tim Pengembang

**Kelompok Pasukan Rongawi Kuno** — Kelas `25S1IF02`  
Program Studi Informatika, Fakultas Ilmu Komputer  
**Universitas Amikom Yogyakarta** (Mata Kuliah Pemrograman Mobile — ST407)

| Nama | NIM |
|---|---|
| Bernardus Mariotanalan Wihanaputra | 25.11.6352 |
| Yoga Setia Triputra | 25.11.6394 |
| Alvin Nur Rohman | 25.11.6362 |
| Nadzifah Anindya Noor Zakiah | 25.11.6385 |

*Dosen Pengampu: Bayu Setiaji, M.Kom.*

