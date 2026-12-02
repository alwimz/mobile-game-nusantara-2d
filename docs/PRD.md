# Product Requirements Document (PRD) — GAME EXPLORE NUSANTARA 2D

- **Nama Proyek:** GAME EXPLORE NUSANTARA 2D *(Judul Komersial: **Nusantara Quest: Petualangan Pixel 2D**)*
- **Pemilik Produk:** Bos Alwi
- **Penyusun (Principal PM & Delivery Architect):** Iyan
- **Target Platform:** `mobile_only` — **Aplikasi Mobile Flutter (Android APK + Web Simulator Preview)**
- **Mode Penyimpanan:** **Apps Offline (100% Memori HP Lokal)** — SQLite (`sqflite` dengan `journal_mode=WAL` & `busy_timeout=5000`) + `shared_preferences` (serta adapter fallback lokal untuk Flutter Web Live Preview)
- **Larangan Arsitektur Mutlak:** **TIDAK ADA** folder `backend-api/`, **TIDAK ADA** API login server, dan **TIDAK ADA** Portal Web Admin / Vite + Tailwind UI.
- **Referensi Visual Wajib (95%+ Presisi):** [`docs/client-attachments/Petualangan Pixel di Tanah Toraja.png`](file:///opt/homebrew/var/www/kantor-ai/storage/kantor-ai/workspaces/lantai-1-software-house/2026-12-01_game-explore-nusantara-2d/docs/client-attachments/Petualangan%20Pixel%20di%20Tanah%20Toraja.png)
- **Versi Dokumen:** `v1.0` — Gerbang 1 (Planning Contract)

---

## 1. Ringkasan Eksekutif & Target Kualitas Komersial

### 1.1 Visi Produk
**Nusantara Quest: Petualangan Pixel 2D** adalah game platformer aksi 2D side-scrolling bergaya klasik *Mario Bros* dengan estetika **16/32-bit HD Pixel Art** yang mengangkat kekayaan budaya, suku, arsitektur adat, dan lanskap alam Indonesia di setiap pulau, stage, level, musuh, boss, dan karakter pahlawan (*hero*).

Aplikasi ini dirancang **100% offline** di perangkat mobile pengguna agar dapat dimainkan kapan saja tanpa kuota internet, namun tetap memiliki kedalaman produk komersial setara game Play Store papan atas:
- **4 Dunia Pulau & Suku Nusantara** (*Jawa/Sunda*, *Sulawesi/Toraja*, *Bali*, dan *Kalimantan–Papua/Dayak–Asmat*) dengan **12 Level Unik (`1-1` s/d `4-3`)**.
- **4 Karakter Ksatria Nusantara** unik lengkap dengan skill proyektil elemen pusaka masing-masing.
- **Toko Pusaka & Ksatria** berbasis ekonomi Koin Nusantara lokal yang atomik.
- **Pustaka Budaya (Codex Nusantara)** interaktif berisi ensiklopedia budaya tiap suku dengan fitur pencarian, filter pulau, dan pengurutan.
- **Papan Skor Lokal & Riwayat Petualangan** dengan filter, sort, dan paginasi.
- **Audio BGM & SFX Nyata** (`audioplayers`) yang terhubung ke seluruh aksi gameplay dan kontrol pengaturan persisten.

### 1.2 Kepatuhan Presisi terhadap Lampiran Referensi (`Petualangan Pixel di Tanah Toraja.png`)
Seluruh tim (**Winda**, **Iwar**, **Adi**, **Ikram**) wajib mematuhi cetak biru visual berikut tanpa menyimpang:

1. **Gaya Seni & Palet Warna Utama:**
   - Gaya: **16/32-bit Crisp HD Pixel Art** dengan pencahayaan cerah tropis Nusantara, garis tepi gelap (`#1F140E` / `#24140B`) yang kontras, dan lapisan parallax pegunungan serta air terjun.
   - **Langit & Latar Belakang:** Gradasi biru langit cerah (`#1E88E5` → `#64B5F6` → `#90CAF9`), awan pixel putih bervolume (`#FFFFFF` / `#E3F2FD`), siluet pegunungan biru-toska berlapis (`#1D6396`, `#2A7BB5`), dan air terjun putih berkilau (`#81D4FA`, `#E1F5FE`).
   - **Arsitektur & Properti Adat (Contoh Showcase Level 2-1 Toraja Land):** Rumah adat **Tongkonan** beratap melengkung coklat kayu (`#8D4B24`, `#C87A3E`, `#5C2E14`), pilar batu ukir Toraja (`#D7B377`, `#4A2B18`), jembatan kayu bertiang, peti kayu, guci keramik bermotif tenun (`#8B3A2B`, `#D9B382`), serta spanduk tenun merah-emas.
   - **Tile & Terrain:** Rumput pixel hijau cerah (`#4CAF50`, `#76FF03`, `#2E7D32`) di atas blok tanah terakota hangat (`#8D4E2A`, `#B56738`, `#5A2D15`), plus semak & bunga tropis di latar depan.

2. **Tata Letak HUD Gameplay (3 Zona Atas + 2 Zona Kontrol Bawah — Presisi Referensi):**
   - **Kiri Atas:**
     - Bingkai potret karakter kotak membulat (`48–56dp`, border putih-perak `#E2E8F0` & outline gelap `#1E1B18`) menampilkan wajah pixel hero aktif.
     - Baris atas sebelah potret: **5 Ikon Hati Pixel Merah** (`#EF4444` dengan kilau `#FCA5A5`).
     - Baris bawah sebelah potret: Indikator nyawa **`x 3`** (putih ber-outline hitam) + Ikon **Koin Emas** (`#FFD700` / `#F59E0B`) + **`x 125`**.
   - **Tengah Atas:**
     - **Plakat Kayu Ukiran** (`#7C4422` isi kayu, `#4A2511` tepi bevel gelap, `#A35E31` highlight dalam) dengan **ornamen belah ketupat motif tenun Nusantara/Toraja** (merah `#C62828`, krem `#F5E6CA`, hitam `#1F140E`) di sisi kiri & kanan.
     - Teks tengah 2 baris: Baris 1 `Level 2-1` (krem `#FFF3E0`), Baris 2 `Toraja Land` (kuning emas `#FFD54F` dengan shadow gelap).
   - **Kanan Atas:**
     - **Plakat Kayu Skor & Waktu** (`#7C4422` / `#4A2511`):
       - Baris 1: Ikon **Bendera Merah Putih** + `Skor : 002350` (6 digit *zero-padded*, `tabular-nums`).
       - Baris 2: Ikon **Jam** + `Waktu : 296` (hitung mundur detik).
     - Ujung kanan atas: **Tombol Pause Kotak Membulat Emas/Amber 3D** (`#F59E0B` / `#FBBF24`, border `#78350F`) dengan ikon **`||`**.
   - **Kiri Bawah (Kontrol Gerak Sentuh):**
     - Dua tombol bulat semi-transparan gelap (`rgba(30, 30, 35, 0.55)`) berbingkai cincin ganda putih tegas (`#FFFFFF`): **Panah Kiri (`<-`)** dan **Panah Kanan (`->`)**.
   - **Kanan Bawah (Kontrol Aksi Sentuh):**
     - Dua tombol bulat semi-transparan berbingkai cincin ganda putih tegas: **Tombol Skill Bola Api Pusaka** (ikon api menyala `#FF5722` / `#FFC107`) dan **Tombol Lompat** (ikon panah atas tebal putih).

3. **Target Kualitas Komersial (`>= 95%` / `9.5/10`):**
   - **Tactile Game UI di Seluruh Layar:** Tidak ada satu pun layar menu, toko, codex, riwayat, atau pengaturan yang memakai form putih polos/template Material generik. Semua layar memakai panel kayu ukir / batu gelap Nusantara, tombol 3D *beveled*, ilustrasi PNG penuh, dan animasi transisi halus (`AnimatedSwitcher`, `AnimatedScale`, `PageRouteBuilder`).
   - **Zero Box-Art Gameplay:** Hero, musuh, boss, prop adat, koin, blok `?`, dan awan **WAJIB** menggunakan aset PNG raster transparan via `ui.Image` / `Image.asset` — **dilarang** menggambar karakter kotak `drawRect` atau menempel awan balok putih di atas langit PNG.

---

## 2. User Personas & Matriks Hak Akses (RBAC / Konteks Lokal)

Karena aplikasi berjalan **100% offline di memori perangkat**, seluruh interaksi berlangsung melalui **Profil Pemain Lokal** (tanpa server otentikasi/admin portal), namun tetap menerapkan pemisahan hak mutasi data (*Integrity Guard*) agar progres, koin, dan statistik tidak korup.

| Persona | Profil & Motivasi | Kebutuhan Utama |
| :--- | :--- | :--- |
| **P1 — Gamer Kasual & Platformer Fans (Raka, 18–30 thn)** | Menyukai mekanik *Mario Bros* klasik yang responsif, mengejar 3 bintang & skor tertinggi di tiap level, serta bertarung melawan boss unik tiap pulau. | Kontrol sentuh presisi (coyote time, jump buffer), gameplay 60fps mulus, boss fight menantang, Papan Skor lokal, dan upgrade skill via Toko Pusaka. |
| **P2 — Pelajar & Penjelajah Budaya (Nadia, 10–17 thn)** | Ingin bermain game seru sekaligus mengenal rumah adat, senjata, pakaian tradisional, dan suku dari berbagai pulau di Indonesia. | Karakter ksatria suku otentik, showcase visual ikonik seperti Toraja Land, dan Pustaka Budaya (Codex) berbahasa Indonesia yang mudah dicari & dibaca. |

### Matriks Hak Akses & Operasi Data Lokal (`Local Integrity Matrix`)

| Fitur / Sumber Daya | Baca (Read) | Tulis / Mutasi (Write) | Aturan Validasi & Guard Integritas |
| :--- | :--- | :--- | :--- |
| **Peta Dunia & Master Level (`worlds`, `levels`)** | Ya (Semua Level) | Tidak (Read-Only Seed) | Data master disemai deterministik dari `assets/data/levels_seed.json`; tidak boleh diubah oleh aksi pemain. |
| **Progres Level & Bintang (`level_progress`)** | Ya | Ya (Hanya saat `victory`) | Skor/bintang hanya diperbarui jika melampaui rekor sebelumnya atau saat level pertama kali selesai (*idempotent per run_id*). |
| **Dompet Koin & Toko Pusaka (`player_profiles`, `player_inventory`)** | Ya | Ya (Transaksi Atomik) | Saldo koin dilarang menjadi `< 0`; pembelian hero/pusaka wajib dalam `db.transaction` dengan verifikasi stok/kepemilikan ganda. |
| **Profil Pemain (`nickname`, `active_hero_id`)** | Ya | Ya | `nickname` wajib 2–20 karakter alfanumerik/spasi (disanitasi dari karakter kontrol), `active_hero_id` wajib sudah terbuka (`is_unlocked = 1`). |
| **Pustaka Budaya (`cultural_codex`)** | Ya (Entri terbuka/terkunci) | Update flag `is_unlocked` | Entri terkunci hanya menampilkan siluet & petunjuk level pembuka; entri terbuka otomatis saat level terkait dimainkan/diselesaikan. |
| **Riwayat Petualangan (`run_history`)** | Ya (Paginasi) | Tambah saat run selesai / Reset | Reset progres seluruh data wajib melewati **Dialog Konfirmasi Ganda** dan mengembalikan data ke kondisi seed awal secara atomik. |
| **Pengaturan Audio & Kontrol (`app_settings`)** | Ya | Ya (Real-time persist) | Rentang `bgm_volume` & `sfx_volume` terkunci `0.0–1.0`; perubahan langsung diterapkan ke `AudioService`. |

---

## 3. End-to-End User Flows, State Machine & Edge Cases

### 3.1 Alur Pengguna Utama (Happy Path)

1. **Alur 1 — Onboarding & Bermain Pertama Kali (`Main Sekarang`):**
   - Pengguna membuka aplikasi → Splash animasi singkat (`<= 1.2s`) inisialisasi `GameDatabase` & `AudioService` → masuk **Layar Utama (Title Screen)** berlatar diorama pixel Nusantara bergerak dengan tombol 3D beveled **`Main Sekarang`**, **`Pilih Pulau`**, **`Toko Pusaka`**, **`Pustaka Budaya`**, **`Riwayat Skor`**, dan **`Pengaturan`**.
   - Pengguna mengetuk **`Main Sekarang`** → masuk **Peta Dunia Nusantara (World Map)** menampilkan 4 Pulau (Jawa, Toraja/Sulawesi, Bali, Borneo–Papua). Secara default pada instalasi awal, **`1-1 Desa Majapahit`** (Jawa) **DAN** **`2-1 Toraja Land`** (Sulawesi) sudah **terbuka (*unlocked*)** sebagai panggung awal & *Featured Showcase* sesuai lampiran klien, sedangkan level `1-2..1-3`, `2-2..2-3`, `3-1..3-3`, dan `4-1..4-3` terbuka berurutan saat level sebelumnya diselesaikan (atau gerbang bintang pulau terpenuhi).
   - Pengguna memilih **`Level 2-1: Toraja Land`** → melihat kartu pratinjau stage (nama suku, boss/penjaga, target bintang, tombol **`Mulai Petualangan`**) → layar transisi masuk **Gameplay Canvas + HUD 3-Zona**.
   - Pengguna menggerakkan hero dengan `<-` / `->`, melompat (`Up`), memukul blok `?` dari bawah untuk memunculkan koin / *Orb Api Pusaka*, menginjak musuh topeng bulu dari atas, menembakkan Bola Api (`Skill Api`), melewati checkpoint, mengalahkan/melewati penjaga tebing kanan, dan menyentuh **Bendera Merah Putih / Gerbang Kemenangan**.
   - Muncul **Modal Stage Clear** menampilkan perolehan Bintang (1–3), Rincian Skor (Skor Aksi + Bonus Waktu + Bonus Sisa Hati), Koin yang dikumpulkan, Entri Codex Budaya yang baru terbuka, serta tombol **`Level Berikutnya`**, **`Ulangi`**, dan **`Kembali ke Peta`**.

2. **Alur 2 — Toko Pusaka & Pemilihan Ksatria:**
   - Dari World Map atau Title Screen, pengguna membuka **Toko Pusaka & Ksatria** → tab **`Ksatria Suku`** & **`Pusaka Nusantara`**.
   - Pengguna mengetuk **`Beli / Buka`** pada *Made Agung (Bali)* (harga: `150 Koin`) atau *Kalung Hati Leluhur (+1 Max HP)* → muncul konfirmasi ringkas → SQLite mengeksekusi transaksi atomik: memotong `total_coins`, mengaktifkan item/hero, memperbarui UI seketika dengan SFX koin & umpan balik sukses, serta menyimpan status ke memori HP.

3. **Alur 3 — Pustaka Budaya Nusantara (Codex):**
   - Pengguna membuka **Pustaka Budaya** → mencari kata kunci `"Tongkonan"` di kotak pencarian, memilih filter chip pulau **`Toraja`**, dan mengurutkan **`Terbuka Dulu`** → mengetuk kartu **Rumah Adat Tongkonan** → membuka **Detail Modal Perkamen** berisi gambar PNG aset, penjelasan budaya terverifikasi, suku asal, dan fakta unik.

4. **Alur 4 — Papan Skor & Pengaturan:**
   - Pengguna membuka **Riwayat Skor** → memfilter berdasarkan Pulau/Stage, mengurutkan berdasarkan **Skor Tertinggi** / **Terbaru**, dan menavigasi halaman (*pagination* 10 item/halaman).
   - Pengguna membuka **Pengaturan** → menggeser slider **Volume BGM** & **Volume SFX** (langsung terdengar perubahan volume nyata pada BGM/tes suara), mengubah **Ukuran Kontrol Sentuh** (`Kecil` / `Sedang` / `Besar`), mengedit **Nama Petualang**, atau mengetuk **Reset Progres** yang dilindungi dialog konfirmasi eksplisit.

### 3.2 Mesin Status Gameplay (`GamePlayState` State Machine)

```mermaid
stateDiagram-v2
    [*] --> loading : Buka Stage (levelId)
    loading --> ready : Seed & PNG Sprite + Audio Siap
    loading --> error : Gagal Muat Aset / Level
    error --> loading : Coba Lagi
    ready --> playing : Countdown Selesai / Input Pertama
    playing --> paused : Tekan Pause (||) / App Background
    paused --> playing : Lanjutkan
    paused --> exiting : Keluar ke Peta
    playing --> boss_intro : Masuk Arena Boss (Level X-3)
    boss_intro --> playing : Dialog Singkat Boss Selesai
    playing --> victory : Sentuh Bendera Akhir / Boss Kalah
    playing --> game_over : Nyawa == 0 atau Waktu == 0 (habis nyawa)
    victory --> exiting : Simpan Skor Atomik (Idempotent) -> Keluar/Lanjut
    game_over --> loading : Main Ulang Stage
    game_over --> exiting : Kembali ke Peta
    exiting --> [*]
```

**Aturan Ketat Transisi Status:**
- Saat status bukan `playing` (`paused`, `boss_intro`, `victory`, `game_over`), loop fisika, pergerakan musuh, dan timer `Waktu` **WAJIB berhenti total**.
- Simpan skor `victory` memiliki `session_run_id` unik (UUID lokal) untuk mencegah duplikasi entri `run_history` maupun klaim koin ganda jika tombol diklik cepat berulang kali.
- Jika aplikasi berpindah ke *background* (`AppLifecycleState.paused` / `inactive`), game otomatis berpindah ke status `paused` dan BGM dipause.

### 3.3 Edge Cases & Penanganan Error

| Skenario Edge Case | Perilaku yang Diwajibkan |
| :--- | :--- |
| **Hero jatuh ke jurang (*pitfall*)** | Langsung kehilangan 1 Nyawa (`lives - 1`), memutar `sfx_hurt.wav`. Jika `lives > 0`, respawn di titik *checkpoint* terakhir (atau awal stage) dengan *invulnerability frame* `1.5 detik` dan HP pulih ke `max_hp` (5 hati). Jika `lives == 0`, masuk status `game_over`. |
| **HP mencapai 0 karena sentuhan musuh/duri** | Kurangi 1 Nyawa (`lives - 1`). Ada *knockback* & *invulnerability blink* `1.2 detik` tiap kali kena hit (`hp - 1`) agar hero tidak langsung mati dalam 1 frame. |
| **Timer `Waktu` mencapai `0`** | Memicu kekalahan instan 1 Nyawa (`lives = 0` atau `-1` sesuai nyawa sisa → langsung `game_over` dengan pesan *"Waktu Habis! Percepat langkahmu, Ksatria!"*). |
| **Saldo Koin tidak cukup saat beli Hero/Pusaka** | Tombol beli menampilkan state terkunci/peringatan kontras jelas (`"Butuh X Koin lagi"`), menolak mutasi di lapisan UI **dan** di lapisan `ShopRepository` (*throwing* `InsufficientCoinsException` yang ditangkap UI menjadi toast non-blocking). |
| **Nama Pemain kosong / simbol aneh / > 20 karakter** | Form edit profil di Pengaturan menampilkan pesan validasi tepat di bawah field (`"Nama minimal 2 karakter huruf/angka"`), menonaktifkan simpan sampai valid. |
| **Hasil Pencarian / Filter Codex atau Riwayat kosong** | Menampilkan **Empty State Berilustrasi Nusantara** + teks deskriptif + tombol CTA **`Reset Filter`** (bukan layar kosong putih!). |
| **Orientasi Layar Berubah (Portrait `390px` vs Landscape `844px` vs Tablet `1024px` / `1480px`)** | Menu/Map/Toko/Codex/Riwayat/Pengaturan responsif di Portrait maupun Landscape tanpa `RenderFlex overflow` atau teks terpotong; layar Gameplay mengunci/menyesuaikan kanvas 16:9 dengan HUD & tombol sentuh proporsional dalam `SafeArea`. |
| **Kegagalan baca SQLite atau aset korup** | Ditangkap secara eksplisit (nol `catch` kosong!), menampilkan layar/dialog Error dengan tombol **`Muat Ulang Data`**. |

---

## 4. Backlog Fitur Lengkap Siap Deploy (P0 Wajib Rilis) & Anti-Clone Seeder Contract

### 4.1 Daftar Fitur P0 (Wajib Rilis di Iterasi Ini)

| Kode | Modul / Layar | Deskripsi Fungsional & Standar Kualitas |
| :--- | :--- | :--- |
| **P0-01** | **Title Screen & Splash Nusantara** | Latar pixel diorama berlapis dengan animasi awan/daun lembut, logo judul berbingkai kayu ukir emas, 3D beveled CTA **`Main Sekarang`**, akses cepat **`Pilih Pulau`**, **`Toko Pusaka`**, **`Pustaka Budaya`**, **`Riwayat Skor`**, **`Pengaturan`**, serta ringkasan Profil Aktif (Avatar Hero, Nama, Total Koin, Total Bintang). |
| **P0-02** | **Peta Dunia Nusantara & Pemilih Level** | Peta visual 4 Pulau (*Jawa*, *Toraja/Sulawesi*, *Bali*, *Borneo–Papua*) berilustrasi PNG penuh (bukan gambar poligon SVG polos), filter pulau, daftar 12 stage (`1-1`..`4-3`) menampilkan nama suku, badge bintang (`0–3`), best score, status terkunci/terbuka, dan kartu pratinjau level. |
| **P0-03** | **Engine Platformer 2D (Mekanik Mario Bros)** | Fisika 60 FPS berbasis delta-time: percepatan lari horizontal, *variable jump height* (tahan tombol lompat lebih tinggi), *coyote time* `85ms`, *jump buffer* `110ms`, *stomp* musuh dari atas + pantulan otomatis, pukul blok bata & blok `?` dari bawah, partikel debu kaki & ledakan koin, proyektil **Bola Api Pusaka** memantul/meluncur mengenai musuh, *checkpoint flag*, dan *goal flag / boss trigger*. |
| **P0-04** | **HUD Gameplay & Kontrol Sentuh Presisi Referensi** | 100% mencocokkan posisi, warna, dan ornamen `Petualangan Pixel di Tanah Toraja.png`: Potret + 5 Hati + Nyawa + Koin (kiri atas), Plakat Kayu Ukiran Tenun `Level X-Y / Nama Stage` (tengah atas), Plakat `Skor` Merah-Putih + `Waktu` + Tombol Pause `||` Amber 3D (kanan atas), tombol bulat `<-` `->` (kiri bawah) & `Api` `Lompat` (kanan bawah) minimal `56x56dp` dengan dukungan multi-touch serentak (lari sambil lompat/menembak!). |
| **P0-05** | **AI Musuh & Pertarungan Boss 4 Pulau** | Minimal 4 tipe minion patroli/lompat + 4 Boss unik (`Buto Cakil`, `Panglima Tombak Toraja`, `Ratu Rangda`, `Naga Angkara`) dengan bar HP Boss di atas layar saat fase `boss_intro`/`playing`, pola serangan bertahap (lempar/serbu/lompat), dan efek kekalahan epik. |
| **P0-06** | **4 Karakter Ksatria Suku Nusantara** | *Satria Bagus* (Jawa - Unlock awal), *Lando Toraja* (Toraja - Unlock awal agar langsung bisa dimainkan di `2-1 Toraja Land`!), *Made Agung* (Bali - Unlock `150 Koin` / selesai Dunia 2), *Rangga Dayak* (Kalimantan - Unlock `250 Koin` / selesai Dunia 3). Masing-masing punya statistik unik ringan, potret HUD, sprite animasi, dan gaya proyektil api. |
| **P0-07** | **Toko Pusaka & Upgrade Lokal** | Pembelian Hero baru dan 4 Pusaka Nusantara (*Jimat Hati +1 Max HP*, *Bara Api Ganda*, *Sepatu Angin +10% Kecepatan*, *Pelindung Tenun / Mulai dengan Api Aktif*). Transaksi atomik SQLite dengan konfirmasi & riwayat kepemilikan. |
| **P0-08** | **Pustaka Budaya Nusantara (Codex)** | 16 entri budaya nyata (4 per pulau) dilengkapi fitur **Search bar real-time**, **Filter Chip Pulau** horizontal scrollable (`Semua`, `Jawa`, `Toraja`, `Bali`, `Borneo & Papua`), **Dropdown/Chip Sort** (`Terbuka Dulu`, `Judul A-Z`, `Pulau`), **Empty State**, dan **Modal Detail Perkamen** berilustrasi PNG. |
| **P0-09** | **Papan Skor Lokal & Riwayat Petualangan** | Statistik agregat (Total Skor, Total Koin, Bintang `X/36`, Stage Selesai) + Daftar Riwayat Run dengan **Filter per Pulau/Stage**, **Sort** (`Skor Tertinggi`, `Waktu Tercepat`, `Terbaru`), dan **Paginasi** (`10 baris/halaman` dengan kontrol `< Halaman X dari Y >`). |
| **P0-10** | **Pengaturan Lengkap & Reset Progres Aman** | Slider **Volume BGM (`0–100%`)**, Slider **Volume SFX (`0–100%`)**, Switch **Getaran Haptic**, Pilihan **Ukuran Tombol Kontrol** (`Kecil`, `Sedang`, `Besar`), Edit **Nama Petualang** (dengan validasi & label jelas), dan tombol **Reset Seluruh Progres** dengan **Confirm Reset Dialog**. |
| **P0-11** | **Audio Engine Nyata (`audioplayers`)** | Integrasi file WAV nyata (`bgm_menu.wav`, `bgm_gameplay.wav`, `sfx_jump.wav`, `sfx_coin.wav`, `sfx_stomp.wav`, `sfx_fireball.wav`, `sfx_powerup.wav`, `sfx_hurt.wav`, `sfx_clear.wav`, `sfx_click.wav`) menggunakan `AudioPlayer` terpisah untuk BGM (looping) & pool SFX (non-blocking) yang patuh penuh pada volume di `app_settings`. |
| **P0-12** | **Branding Android & Konfigurasi Rilis Offline** | `android:label="Explore Nusantara 2D"`, ikon aplikasi *mipmap* khusus hasil generate (bukan logo biru default Flutter), tanpa izin jaringan tidak perlu (atau whitelist lokal bila dipakai test/preview). |

### 4.2 Anti-Clone Seeder Contract (`1-1` s/d `4-3` — 12 Level Dijamin Unik!)

**Aturan Keras:** Dilarang keras menyalin layout platform, posisi blok `?`, koordinat koin, atau susunan musuh antartingkat (`1-1` tidak boleh sama dengan `1-2`, dst.). Setiap level wajib didefinisikan secara eksplisit di `assets/data/levels_seed.json` dan diverifikasi oleh unit test agar seluruh koordinat platform, blok, dan musuh berbeda antarlevel.

| Level ID | Nama Stage | Pulau & Suku | Hero Ikonik / Rekomendasi | Lebar Peta (Tiles @48px) | Waktu (dtk) | Fitur Mekanik & Geometri Unik | Musuh & Boss Unik | Entri Codex Terbuka |
| :---: | :--- | :--- | :--- | :---: | :---: | :--- | :--- | :--- |
| **`1-1`** | **Desa Majapahit** | Pulau Jawa (Suku Jawa) | *Satria Bagus* | `78 tiles` (`3744px`) | `300` | Dataran landai, gerbang bata merah Majapahit, tangga batu rendah, 4 blok `?` tutorial, 28 koin lengkung ramah pemula. | 4x *Prajurit Topeng Kayu* (patroli lambat) | *Candi Bata Majapahit*, *Keris Pusaka* |
| **`1-2`** | **Candi Prambanan Senja** | Pulau Jawa (Suku Jawa) | *Satria Bagus* | `92 tiles` (`4416px`) | `300` | Platform bertingkat vertikal ala stupa candi, 2 jembatan runtuh (*crumbling bridge*), 3 jurang sedang, 6 blok `?`, 36 koin. | 5x *Topeng Kayu*, 2x *Siluman Batu* (tahan injak 1x, lemah api) | *Candi Prambanan*, *Wayang Topeng* |
| **`1-3`** | **Benteng Keraton** | Pulau Jawa (Suku Jawa/Sunda) | *Satria Bagus* | `104 tiles` (`4992px`) | `320` | Lorong benteng berpagar duri bambu, platform bergerak horizontal, arena boss di `tile 88–102`. | 4x *Siluman Batu* + **Boss 1: Buto Cakil** (HP 8, lompat kejut + lempar gada) | *Gamelan & Keraton* |
| **`2-1`** | **Toraja Land** *(Showcase Utama)* | Pulau Sulawesi (Suku Toraja) | *Lando Toraja* | `88 tiles` (`4224px`) | `300` | **Presisi Referensi Klien:** Pilar monolit ukir Toraja di kiri (`tile 3`), dua rumah Tongkonan latar, jembatan kayu atas jurang (`tile 12–16`), gugusan batu + blok `?` tengah dengan 3 koin melayang (`tile 22–26`), 2 guci keramik Toraja di platform bawah, air terjun tebing kanan, & tebing tinggi bendera merah di akhir (`tile 78–86`). | 4x *Penjaga Topeng Bulu Kecil* + 1x *Ksatria Elite Bertombak & Perisai* di tebing tinggi akhir | *Rumah Adat Tongkonan*, *Ukiran Pa'tedong Toraja* |
| **`2-2`** | **Lembah Air Terjun** | Pulau Sulawesi (Suku Toraja) | *Lando Toraja* | `98 tiles` (`4704px`) | `300` | 3 zona air terjun bertingkat, jembatan gantung panjang, platform batu melayang di atas jurang dalam, 7 blok `?`, 42 koin. | 5x *Penjaga Topeng Bulu*, 3x *Pelompat Tebing Toraja* | *Kain Tenun Toraja*, *Guci Pemakaman & Adat Rambu Solo* |
| **`2-3`** | **Puncak Batu Londa** | Pulau Sulawesi (Suku Toraja) | *Lando Toraja* | `110 tiles` (`5280px`) | `330` | Pendakian tebing bertangga terjal, platform batu bergerak naik-turun, arena puncak berbendera Toraja (`tile 92–108`). | 4x *Pelompat Tebing* + **Boss 2: Panglima Tombak Toraja** (HP 10, serbu perisai + lempar tombak) | *Batu Londa & Passapu* |
| **`3-1`** | **Pura Tepi Pantai** | Pulau Bali (Suku Bali) | *Made Agung* | `94 tiles` (`4512px`) | `300` | Gerbang *Candi Bentar* kembar, pantai pasir keemasan, dermaga kayu di atas ombak biru, 5 blok `?`, 38 koin. | 5x *Leyak Mini* (bergerak melompat ritmis) | *Candi Bentar*, *Pura Tanah Lot* |
| **`3-2`** | **Terasering Subak Ubud** | Pulau Bali (Suku Bali) | *Made Agung* | `104 tiles` (`4992px`) | `310` | Sawah terasering berundak 4 level ketinggian, **Pegas Bambu** pelontar tinggi, jalur rahasia di kanopi atas berisi koin melimpah (`48 koin`). | 4x *Leyak Mini*, 3x *Penjaga Cakra* | *Sistem Irigasi Subak* |
| **`3-3`** | **Pura Agung Api** | Pulau Bali (Suku Bali) | *Made Agung* | `114 tiles` (`5472px`) | `340` | Kuil vulkanik gelap berobor api, lantai kolam lahar dengan pijakan batu berirama, arena boss pura megah (`tile 96–112`). | 5x *Penjaga Cakra* + **Boss 3: Ratu Rangda Nusantara** (HP 12, bola api menyebar + teleportasi pendek) | *Tari Barong & Rangda* |
| **`4-1`** | **Sungai Kapuas & Betang** | Pulau Kalimantan (Suku Dayak) | *Rangga Dayak* | `100 tiles` (`4800px`) | `310` | Rumah panjang *Betang* tinggi berpilar kayu ulin, rakit bergerak menyeberangi sungai deras, jembatan akar, 6 blok `?`, 44 koin. | 6x *Pemburu Rawa* (menembak proyektil sumpit lambat) | *Rumah Betang Dayak*, *Tameng Talawang* |
| **`4-2`** | **Ngarai Lembah Baliem** | Pulau Papua (Suku Asmat/Dani) | *Rangga Dayak* | `112 tiles` (`5376px`) | `320` | Lembah berkabut biru Papua, rumah bundar *Honai*, pilar totem ukir Asmat, tebing awan tinggi dengan pijakan sempit & 50 koin. | 4x *Pemburu Rawa*, 4x *Roh Burung Hitam* (terbang sinusoid) | *Rumah Honai Papua*, *Ukiran Totem Asmat* |
| **`4-3`** | **Takhta Garuda Nusantara** | Puncak Nusantara (Gabungan Suku) | *Semua Hero* | `124 tiles` (`5952px`) | `360` | Stage puncak epik menyatukan elemen candi, ukiran Toraja, gerbang Bali, & totem Papua menuju altar bendera Merah Putih megah (`tile 104–122`). | Elit seluruh pulau + **Final Boss: Naga Angkara** (HP 15, fase 1 terbang menyembur api, fase 2 serbu darat) | *Bhinneka Tunggal Ika & Garuda* |

---

## 5. Visual & Audio Asset Manifest (Wajib Dikerjakan Winda)

**Aturan Keras Anti-Placeholder (`kantor-ui-craft`):**
1. **DILARANG** menggambar hero, musuh, boss, rumah adat, pohon, atau awan menggunakan kotak/lingkaran `CustomPainter` (`drawRect` / `drawRRect` polosan).
2. Seluruh aset raster di bawah **WAJIB** di-generate oleh **Winda** memakai `image-generator` (mengacu pada gaya pixel art `docs/client-attachments/Petualangan Pixel di Tanah Toraja.png`), lalu diproses dengan script Python (`PIL`) jika perlu untuk memastikan **background transparan RGBA bersih (`alpha = 0`)** pada seluruh sprite karakter, musuh, boss, tile, prop, dan ikon!

### 5.1 Daftar Aset PNG Raster Wajib (`assets/images/`)

| Kategori | Path File Wajib (`assets/images/...`) | Spesifikasi Visual & Ukuran Target |
| :--- | :--- | :--- |
| **App Icon & Splash** | `app_icon.png` (+ Android `mipmap-*`) | Ikon kotak membulat menampilkan wajah pixel *Lando Toraja* berlatar langit Nusantara & plakat emas (bukan logo Flutter default!). |
| **Latar Parallax (4 Dunia)** | `bg_world_jawa.png`, `bg_world_toraja.png`, `bg_world_bali.png`, `bg_world_borneo_papua.png` | Ilustrasi *seamless* horizontal pixel art 16:9 (langit gradasi, awan pixel lembut, gunung biru, air terjun/candi/pantai/rimba sesuai pulau). Khusus `bg_world_toraja.png` harus mencerminkan rumah Tongkonan, gunung biru, & air terjun seperti lampiran klien. |
| **Peta Dunia Nusantara** | `world_map_nusantara.png`, `card_jawa.png`, `card_toraja.png`, `card_bali.png`, `card_borneo_papua.png` | Peta kepulauan Indonesia pixel art berwarna cerah + 4 artwork kartu pulau penuh tanpa template SVG polos. |
| **4 Hero (Portrait + Sprite)** | `heroes/hero_jawa_portrait.png`, `heroes/hero_jawa_sheet.png`<br>`heroes/hero_toraja_portrait.png`, `heroes/hero_toraja_sheet.png`<br>`heroes/hero_bali_portrait.png`, `heroes/hero_bali_sheet.png`<br>`heroes/hero_dayak_portrait.png`, `heroes/hero_dayak_sheet.png` | Latar transparan RGBA bersih! Tiap *spritesheet* / set frame memuat minimal 4 pose tajam: `idle`, `run_1`, `run_2`, `jump` (+ `attack`). *Lando Toraja* wajib persis baju merah-emas & ikat kepala *Passapu* dari lampiran. |
| **4 Minion & 4 Boss** | `enemies/enemy_topeng_kayu.png`, `enemies/enemy_toraja_minion.png`, `enemies/enemy_leyak.png`, `enemies/enemy_pemburu_rawa.png`<br>`enemies/boss_buto_cakil.png`, `enemies/boss_panglima_toraja.png`, `enemies/boss_rangda.png`, `enemies/boss_naga_angkara.png` | Latar transparan RGBA bersih! `boss_panglima_toraja.png` dan `enemy_toraja_minion.png` harus presisi mengikuti ksatria bertombak-perisai & penjaga topeng bulu di `Petualangan Pixel di Tanah Toraja.png`. |
| **Tileset & Platform** | `tiles/tile_grass_terracotta.png`, `tiles/tile_stone_candi.png`, `tiles/tile_brick.png`, `tiles/tile_mystery_block.png`, `tiles/tile_wood_bridge.png` | Tile pixel art `48x48` / `64x64` tajam, seamless tepi-ke-tepi. Blok `?` berwarna emas berbingkai batu bata sesuai referensi. |
| **Props Adat & Kolektibel** | `props/prop_tongkonan.png`, `props/prop_totem_toraja.png`, `props/prop_urn_toraja.png`, `props/prop_candi_bentar.png`, `props/prop_honai.png`, `props/prop_flag_merah_putih.png`<br>`props/coin_gold.png`, `props/heart_pixel.png`, `props/fire_orb.png`, `props/dust_puff.png` | Latar transparan RGBA bersih! Monolit ukir Toraja, guci keramik tenun, bendera Merah Putih, koin emas, hati merah pixel, bola api pusaka, & asap debu kaki. |
| **UI Chrome & Ornamen** | `ui/wood_plaque_center.png`, `ui/wood_plaque_score.png`, `ui/wood_panel_frame.png`, `ui/toraja_diamond_trim.png` | Tekstur kayu ukir gelap `#7C4422` bertepi `#4A2511` + motif tenun belah ketupat merah-krem-hitam (bisa dikombinasikan dengan dekorasi widget presisi agar tidak pecah saat melar). |

### 5.2 Daftar Aset Audio Nyata (`assets/audio/`)
Wajib di-generate menggunakan perintah:
`python3 /opt/homebrew/var/www/kantor-ai/storage/kantor-ai/tools/generate_game_audio.py --out assets/audio`

File audio yang wajib tersedia dan diputar oleh `AudioService` (`audioplayers`):
- `bgm_menu.wav` (Musik latar Title, World Map, Shop, Codex — looping)
- `bgm_gameplay.wav` (Musik petualangan ceria berirama 16-bit saat bermain — looping)
- `sfx_jump.wav` (Saat hero melompat atau memantul di atas musuh/pegas)
- `sfx_coin.wav` (Saat mengambil koin emas / koin keluar dari blok `?`)
- `sfx_stomp.wav` (Saat menginjak musuh atau membentur blok bata)
- `sfx_fireball.wav` (Saat menekan tombol skill Bola Api Pusaka)
- `sfx_powerup.wav` (Saat memperoleh item pusaka/hati atau membuka hero/item di toko)
- `sfx_hurt.wav` (Saat hero terkena serangan musuh atau jatuh ke jurang)
- `sfx_clear.wav` (Fanfare saat menang stage / mengalahkan boss)
- `sfx_click.wav` (Umpan balik taktil setiap tombol UI ditekan)

---

## 6. Arsitektur Data (ERD SQLite Lokal) & Kontrak Repository / DTO

### 6.1 Entity Relationship Diagram (SQLite Lokal Memori HP)

```mermaid
erDiagram
    PLAYER_PROFILES ||--o{ LEVEL_PROGRESS : tracks
    PLAYER_PROFILES ||--o{ PLAYER_INVENTORY : owns
    PLAYER_PROFILES ||--o{ RUN_HISTORY : records
    PLAYER_PROFILES ||--|| APP_SETTINGS : configures

    WORLDS ||--|{ LEVELS : contains
    WORLDS ||--|{ CULTURAL_CODEX : features
    LEVELS ||--o{ LEVEL_PROGRESS : has
    LEVELS ||--o{ RUN_HISTORY : logs
    HEROES ||--o{ PLAYER_PROFILES : active_hero
    HEROES ||--o{ RUN_HISTORY : played_with
    PUSAKA_ITEMS ||--o{ PLAYER_INVENTORY : referenced_in

    PLAYER_PROFILES {
        int id PK
        string nickname
        string active_hero_id FK
        int total_coins
        int total_score
        int total_stars
        string updated_at
    }
    WORLDS {
        int id PK
        string code
        string name
        string island_name
        string tribe_name
        string theme_key
        int unlock_stars_required
        int sort_order
    }
    LEVELS {
        string id PK "1-1 .. 4-3"
        int world_id FK
        int level_number
        string title
        string recommended_hero_id
        int time_limit_sec
        int max_coins
        string boss_id
        string seed_json_ref
        int is_default_unlocked
    }
    LEVEL_PROGRESS {
        string level_id PK_FK
        int is_unlocked
        int is_completed
        int stars_earned "0..3"
        int best_score
        int best_time_remaining
        string completed_at
    }
    HEROES {
        string id PK
        string name
        string tribe_origin
        string skill_name
        int price_coins
        int base_hp
        double speed_multiplier
        int is_unlocked
    }
    PUSAKA_ITEMS {
        string id PK
        string name
        string description
        string effect_type
        int effect_value
        int price_coins
    }
    PLAYER_INVENTORY {
        string item_id PK_FK
        int is_owned
        int is_equipped
        string acquired_at
    }
    CULTURAL_CODEX {
        string id PK
        int world_id FK
        string title
        string category
        string island_tribe
        string summary
        string detail_body
        string image_asset
        string unlock_level_id FK
        int is_unlocked
    }
    RUN_HISTORY {
        string run_id PK "UUID Idempotency Key"
        string level_id FK
        string hero_id FK
        int score
        int coins_collected
        int stars_earned
        int time_remaining_sec
        string outcome "victory | game_over"
        string played_at
    }
    APP_SETTINGS {
        int id PK "Always 1"
        double bgm_volume "0.0..1.0"
        double sfx_volume "0.0..1.0"
        int haptic_enabled "0|1"
        string control_size "small|medium|large"
        string updated_at
    }
```

### 6.2 DDL & Konfigurasi SQLite Wajib (`GameDatabase`)

Saat membuka database lokal di Android/iOS via `sqflite`, inisialisasi **WAJIB** mengeksekusi pragma berikut di `onConfigure`:
```sql
PRAGMA foreign_keys = ON;
PRAGMA journal_mode = WAL;
PRAGMA busy_timeout = 5000;
```
Serta indeks performa untuk query filter & sort:
- `CREATE INDEX idx_levels_world ON levels(world_id, level_number);`
- `CREATE INDEX idx_codex_world_unlocked ON cultural_codex(world_id, is_unlocked, title);`
- `CREATE INDEX idx_run_history_filter ON run_history(level_id, outcome, score DESC, played_at DESC);`

*(Catatan Flutter Web Preview: Karena `sqflite` tidak berjalan natif di browser Web saat simulator `flutter build web --release` dibuka oleh Adi untuk audit visual, `GameDatabase` wajib menyediakan abstraksi `LocalStoreAdapter` yang memakai SQLite WAL pada `Android/iOS` dan `SharedPreferences` JSON-persisted store yang identik secara skema/perilaku saat `kIsWeb` aktif — nol panggilan HTTP jaringan!)*

### 6.3 Kontrak Service, Repository & DTO Exact (Untuk Iwar & Adi)

Seluruh kode Flutter harus terstruktur bersih di bawah `lib/` (tidak ada widget raksasa > 550 baris) dengan kontrak berikut:

1. **`CampaignRepository`:**
   - `Future<List<WorldWithLevelsDto>> getWorldsWithLevels({int? worldFilterId})`
   - `Future<LevelDefinitionDto> getLevelDefinition(String levelId)` → membaca koordinat platform, blok `?`, koin, musuh, & boss dari `assets/data/levels_seed.json`
   - `Future<SaveRunResultDto> recordRunOutcome(SaveRunRequestDto req)` → berjalan di dalam `db.transaction(...)`:
     - Cek `run_history` berdasarkan `req.runId` (jika sudah ada → return idempotent tanpa menambah koin/skor ulang!).
     - Insert `run_history`.
     - Tambah `player_profiles.total_coins += req.coinsCollected`.
     - Jika `req.outcome == RunOutcome.victory`: update `level_progress` (ambil `max(best_score, req.score)`, `max(stars_earned, req.starsEarned)`), hitung ulang `total_stars` & `total_score`, buka (`is_unlocked = 1`) level berikutnya di dunia yang sama atau level `*-1` dunia berikutnya, dan buka entri `cultural_codex` yang terkait dengan `req.levelId`.

2. **`ShopRepository`:**
   - `Future<ShopOverviewDto> getShopOverview()` (saldo koin, daftar `HeroDto`, daftar `PusakaItemDto`)
   - `Future<PurchaseResultDto> purchaseHero(String heroId)` → transaksi atomik: pastikan `!isUnlocked` dan `totalCoins >= priceCoins`, potong koin, set `is_unlocked = 1` & opsional `active_hero_id`.
   - `Future<PurchaseResultDto> purchasePusaka(String itemId)` → transaksi atomik: pastikan belum dimiliki, potong koin, simpan ke `player_inventory` dengan `is_equipped = 1`.
   - `Future<void> selectActiveHero(String heroId)` & `Future<void> toggleEquipPusaka(String itemId)`

3. **`CodexRepository`:**
   - `Future<List<CodexEntryDto>> queryCodex({int? worldId, String searchQuery = '', CodexSort sort = CodexSort.unlockedFirst})`
   - Pencarian di-trim, *case-insensitive*, dan aman dari karakter wildcard `LIKE` (`%`, `_` di-escape!).

4. **`LeaderboardRepository`:**
   - `Future<PaginatedRunsDto> getRunHistory({int? worldId, String? levelId, RunSort sort = RunSort.highestScore, int page = 1, int pageSize = 10})`
   - `Future<PlayerSummaryDto> getPlayerSummary()`

5. **`SettingsRepository` & `AudioService`:**
   - `Future<AppSettingsDto> getSettings()`
   - `Future<void> updateSettings(AppSettingsDto settings)`
   - `Future<void> updateNickname(String nickname)` → validasi ketat `RegExp(r'^[a-zA-Z0-9 ]{2,20}$')`
   - `Future<void> resetAllProgress()` → transaksi atomik menghapus/mengembalikan `player_profiles`, `level_progress`, `player_inventory`, `run_history`, dan `cultural_codex` ke kondisi awal (`1-1` & `2-1` terbuka, 2 hero awal terbuka).

### 6.4 Kontrak Schema JSON Seed (`assets/data/levels_seed.json`)
Setiap item level dalam array `"levels"` wajib memiliki struktur tepat berikut:
```json
{
  "id": "2-1",
  "world_id": 2,
  "level_number": 1,
  "title": "Toraja Land",
  "tribe_label": "Suku Toraja",
  "recommended_hero_id": "hero_toraja",
  "time_limit_sec": 300,
  "tile_size": 48,
  "map_width_tiles": 88,
  "map_height_tiles": 14,
  "background_asset": "assets/images/bg_world_toraja.png",
  "spawn": { "tx": 2, "ty": 9 },
  "checkpoint": { "tx": 44, "ty": 8 },
  "goal_flag": { "tx": 83, "ty": 5 },
  "platforms": [
    { "tx": 0, "ty": 10, "w": 12, "h": 4, "type": "grass_terracotta" },
    { "tx": 12, "ty": 10, "w": 4, "h": 1, "type": "wood_bridge" }
  ],
  "blocks": [
    { "tx": 22, "ty": 6, "type": "brick" },
    { "tx": 24, "ty": 6, "type": "mystery_fire" }
  ],
  "coins": [
    { "tx": 23, "ty": 4 },
    { "tx": 24, "ty": 4 },
    { "tx": 25, "ty": 4 }
  ],
  "props": [
    { "tx": 3, "ty": 5, "asset": "assets/images/props/prop_totem_toraja.png", "w": 2, "h": 5 },
    { "tx": 7, "ty": 4, "asset": "assets/images/props/prop_tongkonan.png", "w": 5, "h": 6 },
    { "tx": 22, "ty": 9, "asset": "assets/images/props/prop_urn_toraja.png", "w": 1, "h": 2 }
  ],
  "enemies": [
    { "id": "e1", "type": "toraja_minion", "tx": 21, "ty": 9, "patrol_min_tx": 17, "patrol_max_tx": 27 },
    { "id": "e2", "type": "toraja_minion", "tx": 31, "ty": 9, "patrol_min_tx": 29, "patrol_max_tx": 35 },
    { "id": "boss_gate", "type": "toraja_elite_guard", "tx": 80, "ty": 5, "patrol_min_tx": 78, "patrol_max_tx": 82, "hp": 3 }
  ],
  "boss": null
}
```

### 6.5 Standar Keamanan & Reliabilitas (`kantor-security-reliability` Offline)
1. **Atomic SQLite Transactions & WAL:** Seluruh operasi multi-tabel (`recordRunOutcome`, `purchaseHero`, `purchasePusaka`, `resetAllProgress`) wajib menggunakan `db.transaction` agar tidak ada kondisi *race* atau koin minus.
2. **Idempotency Key per Run:** Setiap sesi permainan menghasilkan `run_id` UUID; pemanggilan ganda `recordRunOutcome` untuk `run_id` yang sama tidak akan memberi hadiah ganda.
3. **Zero Silent Failures:** Dilarang keras memakai `catch (_) {}` atau `.catchError((_) {})` kosong di seluruh codebase Dart. Setiap error wajib dicatat via `debugPrint`/`Logger` dan dikembalikan ke UI sebagai state error bermakna.
4. **Zero Hardcoded Secrets / Demo Bypass:** Tidak boleh ada API key, password, atau tombol bypass cheat/admin tersembunyi di release build (`kDebugMode` guard jika ada helper test).
5. **Validasi Input & Anti-Overflow:** Sanitasi `nickname`, batasi panjang teks, dan pastikan seluruh query SQLite memakai parameterized `?` placeholders (nol string concatenation SQL!).

---

## 7. Acceptance Criteria Objektif (Given / When / Then) — Gerbang 2 Sign-off

Seluruh kriteria di bawah wajib lolos pengujian oleh **Adi (QA)** dan **Ikram (Security)** sebelum **Iyan** menandatangani Gerbang 2:

### AC-01: Kepatuhan Visual Referensi (`2-1 Toraja Land` & HUD)
- **Given** pemain membuka stage **`Level 2-1: Toraja Land`**,
- **When** layar gameplay dirender,
- **Then** HUD atas menampilkan 3 zona presisi mengikuti [`Petualangan Pixel di Tanah Toraja.png`](file:///opt/homebrew/var/www/kantor-ai/storage/kantor-ai/workspaces/lantai-1-software-house/2026-12-01_game-explore-nusantara-2d/docs/client-attachments/Petualangan%20Pixel%20di%20Tanah%20Toraja.png): potret pixel hero + 5 hati merah + `x 3` + koin di kiri atas; plakat kayu ukir berornamen belah ketupat tenun bertuliskan `Level 2-1` & `Toraja Land` di tengah atas; plakat kayu `Skor : 000000` (bendera Merah Putih) + `Waktu : 300` (ikon jam) + tombol pause amber `||` di kanan atas; serta 4 tombol bulat cincin ganda putih (`<-`, `->`, `Api`, `Lompat`) di kiri & kanan bawah.
- **And** seluruh hero, musuh, boss, rumah Tongkonan, pilar ukir, guci, koin, & blok `?` tampil sebagai sprite PNG tajam (nol kotak balok `CustomPainter` dan nol awan balok di atas langit PNG).

### AC-02: Mekanik Platformer Mario-Style & State Machine
- **Given** pemain berada pada status `playing` di stage mana pun,
- **When** pemain menekan `->` lalu `Lompat` di atas musuh minion, menabrak blok `?` dari bawah, lalu menembakkan `Skill Api`,
- **Then** hero berlari dengan partikel debu kaki, melompat halus, menginjak musuh hingga musuh kalah + hero memantul ke atas + skor bertambah, blok `?` mengeluarkan koin atau mengaktifkan daya api, serta proyektil Bola Api meluncur dan mengalahkan musuh di jalur depan.
- **And** saat tombol `Pause (||)` ditekan, status berubah menjadi `paused`, timer `Waktu` berhenti tepat di angkanya, dan modal jeda bergaya papan kayu Nusantara muncul.

### AC-03: Anti-Clone 12 Level (`1-1` s/d `4-3`) & Progres Lokal
- **Given** aplikasi pertama kali dijalankan dari keadaan bersih (*fresh install*),
- **When** pemain membuka Peta Pulau Nusantara dan memeriksa seluruh 12 stage (`1-1` s/d `4-3`),
- **Then** stage `1-1` (*Desa Majapahit*) dan `2-1` (*Toraja Land*) tersedia langsung untuk dimainkan, dan setiap level dari `1-1` sampai `4-3` memiliki komposisi latar pulau, lebar peta, posisi platform, blok `?`, musuh, & boss yang unik (diverifikasi oleh unit test anti-clone terhadap `levels_seed.json`).
- **And** menyelesaikan suatu level menyimpan bintang (`1–3`), best score, dan koin ke SQLite lokal serta tetap tersimpan setelah aplikasi ditutup dan dibuka kembali.

### AC-04: Toko Pusaka & Transaksi Atomik (Happy Path & Edge Case)
- **Given** pemain memiliki `100 Koin` di dompet lokal,
- **When** pemain mencoba membeli item seharga `150 Koin` (`Made Agung` atau Pusaka),
- **Then** transaksi ditolak dengan pesan umpan balik jelas bahwa koin kurang dan saldo tetap `100` (tidak pernah negatif).
- **When** pemain memiliki `200 Koin` dan membeli item seharga `150 Koin`,
- **Then** saldo berkurang atomik menjadi `50 Koin`, item berpindah menjadi `Dimiliki`, SFX powerup berbunyi, dan status tetap persisten setelah restart.

### AC-05: Pustaka Budaya (Codex) & Riwayat Skor (Search, Filter, Sort, Pagination)
- **Given** pemain membuka layar **Pustaka Budaya** atau **Riwayat Skor**,
- **When** pemain mengetik kata kunci di kotak pencarian, memilih filter pulau (mis. `Toraja`), dan mengganti urutan sortir,
- **Then** daftar langsung terfilter dan tersortir akurat; bila kombinasi filter tidak menghasilkan data, tampil **Empty State berilustrasi + tombol `Reset Filter`** (nol layar kosong polos); pada Riwayat Skor > 10 baris, kontrol paginasi berpindah halaman mulus.

### AC-06: Audio Nyata & Pengaturan Persisten + Confirm Reset
- **Given** pemain membuka layar **Pengaturan**,
- **When** pemain menggeser slider Volume BGM ke `40%`, mengubah nama profil tidak valid (`""` atau `"!"`), lalu menguji tombol **Reset Progres**,
- **Then** validasi menolak nama tidak valid dengan pesan jelas di bawah input berlabel; nama valid (`"Raka Nusantara"`) tersimpan rapi; volume audio nyata menyesuaikan seketika; dan tombol Reset Progres memunculkan **Confirm Reset Dialog** sebelum menghapus progres.

### AC-07: Responsivitas Visual (`390px`, `1024px`, `1480px` + Landscape Mobile)
- **Given** aplikasi dirender pada lebar layar `390px` (Mobile Portrait), `844x390` (Mobile Landscape), `1024px` (Tablet), dan `1480px` (Wide Simulator),
- **When** seluruh layar (*Title*, *World Map*, *Shop*, *Codex*, *Riwayat*, *Pengaturan*, *Gameplay HUD*, dan *Modal*) diinspeksi,
- **Then** terdapat **0 horizontal overflow**, **0 teks terpotong** (*truncated unintentionally*), seluruh tombol sentuh minimal `48x48dp`, kontras teks `>= 4.5:1`, dan tidak ada Portal Web Admin / Vite di repositori.

### AC-08: Kualitas Kode, Keamanan & Audit Otomatis Gerbang 2
- **Given** implementasi mobile Flutter selesai oleh **Iwar** dan aset oleh **Winda**,
- **When** pengujian otomatis dijalankan:
  1. `flutter analyze` → **0 errors & 0 warnings kritis**
  2. `flutter test --no-pub --timeout 30s` → **100% pass** (termasuk test anti-clone 12 level, test fisika/collision, test transaksi koin atomik & idempotency `run_id`, test validasi & filter/sort)
  3. `node /opt/homebrew/var/www/kantor-ai/storage/kantor-ai/tools/audit_mobile_fast.mjs --workspace .` → **`auto_mobile_score >= 95`** & `auto_issues` kosong
  4. `php /opt/homebrew/var/www/kantor-ai/storage/kantor-ai/tools/audit_security_fast.php --workspace .` → **0 temuan `Critical` / `High`**
- **Then** proyek dinyatakan memenuhi syarat **Gerbang 2 (`VERDICT: PASS`)** dan siap diserahkan ke Bos Alwi.

---

## 8. Penugasan Tim Berikutnya (Hand-off Kontrak Lantai 1)

1. **Winda (Principal UI/UX & Pixel Artist):**
   - Generate seluruh aset PNG pada **Bagian 5.1** via `image-generator` (rujuk langsung [`docs/client-attachments/Petualangan Pixel di Tanah Toraja.png`](file:///opt/homebrew/var/www/kantor-ai/storage/kantor-ai/workspaces/lantai-1-software-house/2026-12-01_game-explore-nusantara-2d/docs/client-attachments/Petualangan%20Pixel%20di%20Tanah%20Toraja.png) untuk konsistensi gaya pixel art & palet), bersihkan latar belakang sprite menjadi RGBA transparan sejati, dan generate audio via `generate_game_audio.py`.
   - Rancang tema Tactile Game UI (`ThemeData`, komponen panel kayu ukir, tombol 3D beveled, ikon Lucide/pixel konsisten) di seluruh layar tanpa pengecualian.
2. **Iwar (Principal Flutter Mobile Engineer):**
   - Bangun aplikasi 100% offline di root workspace (`lib/`, `assets/`, `test/`, `android/`), mematuhi skema SQLite WAL + `LocalStoreAdapter` Web Preview, `levels_seed.json` anti-clone (`1-1`..`4-3`), kontrak DTO/Repository Bagian 6.3, dan *game loop* 60 FPS berbasis `ui.Image` sprite nyata + `audioplayers`.
   - **Dilarang** membuat `backend-api/` atau aplikasi Web Admin.
3. **Adi (QA Engineer) & Ikram (Security Engineer):**
   - Uji seluruh Acceptance Criteria (`AC-01` s/d `AC-08`), jalankan `audit_mobile_fast.mjs`, `audit_security_fast.php`, `flutter analyze`, `flutter test`, serta inspeksi visual screenshot nyata dibandingkan langsung dengan `Petualangan Pixel di Tanah Toraja.png`.
