# UI/UX Design Specification — Petualangan Nusantara (Explore Nusantara 2D)

- **Proyek:** GAME EXPLORE NUSANTARA 2D
- **Nama Brand Resmi:** **Petualangan Nusantara** *(Tagline: **Jelajahi Keindahan Indonesia**)*
- **Android App Label (`android:label`):** `Petualangan Nusantara`
- **Kredit Pengembang Wajib (Home Footer & Pengaturan — HURUF KAPITAL PERSIS):** `DEPELOPER BY MUH ALWI SYAHRIR`
- **Desainer (Principal UI/UX & Pixel Artist):** Winda
- **Target Platform:** `mobile_only` — **Flutter Android APK Horizontal-Only (Landscape-Locked)** (+ Flutter Web Horizontal Simulator Preview), **100% Offline** (SQLite WAL lokal / `LocalStoreAdapter`). **NOL Web Admin / NOL Portal Vite / NOL `backend-api/`.**
- **Referensi Visual Wajib (`>= 95%` Presisi):**
  - **Title / Home UI:** [`docs/client-attachments/Petualangan Nusantara_ Jelajah Indonesia.png`](file:///opt/homebrew/var/www/kantor-ai/storage/kantor-ai/workspaces/lantai-1-software-house/2026-12-01_game-explore-nusantara-2d/docs/client-attachments/Petualangan%20Nusantara_%20Jelajah%20Indonesia.png)
  - **Gameplay & HUD 3-Zona:** [`docs/client-attachments/Petualangan Pixel di Tanah Toraja.png`](file:///opt/homebrew/var/www/kantor-ai/storage/kantor-ai/workspaces/lantai-1-software-house/2026-12-01_game-explore-nusantara-2d/docs/client-attachments/Petualangan%20Pixel%20di%20Tanah%20Toraja.png)
- **Kontrak PRD:** [`docs/PRD.md`](file:///opt/homebrew/var/www/kantor-ai/storage/kantor-ai/workspaces/lantai-1-software-house/2026-12-01_game-explore-nusantara-2d/docs/PRD.md)

---

## 1. Filosofi Desain Horizontal-Only & Aturan Anti-"AI Slop"

1. **Horizontal-Only (Auto Landscape-Locked & Zero Clipping):**
   - Aplikasi dikunci penuh ke orientasi **Horizontal / Landscape (`landscapeLeft` & `landscapeRight`)** pada Android (`AndroidManifest.xml` `android:screenOrientation="sensorLandscape"` + `SystemChrome.setPreferredOrientations`).
   - Seluruh layar — khususnya **Home** dan **Peta Dunia (`WorldMapScreen`)** — dirancang **100% pas pada layar horizontal (`844×390`, `1024×768`, `1280×800`) tanpa terpotong (`zero overflow` & `zero cropped island`)**.
2. **Tactile Pixel Game UI (Zero White SaaS Forms):**
   - **DILARANG KERAS** memakai kartu putih korporat (`#FFFFFF` / `#F8FAFC`), search bar CRUD polos, atau `FilterChip` Material default.
   - Seluruh UI menggunakan **bingkai kayu ukir Nusantara** (`#7C4422`, bevel `#A35E31`, border gelap `#4A2511`, outline pixel `#1F140E`), **pita merah berlipat** (`#C62828` / `#D32F2F`), **plakat perkamen hangat** (`#F5E6CA`), **aksen ornamen tenun Nusantara**, dan **tombol 3D *beveled* ber-lip shadow**.
3. **Studio-Grade 16-Bit Pixel Art (Zero Block-Art / Zero Seam):**
   - Seluruh Hero (portrait & 4-frame sprite sheet `512x128`), Minion, Boss, Prop Adat, dan Tileset **WAJIB** berupa pixel art 16-bit detail tinggi dengan alpha RGBA bersih (`FilterQuality.none`).
   - Seluruh latar parallax dunia (`bg_world_*.png`) wajib seamless horizontal tanpa jalur cermin kabur di tepi kiri, tanpa smear piksel, dan tanpa blok platform yang tercetak di background.
   - Kartu terkunci wajib memakai matriks grayscale + `Opacity` halus, **DILARANG** `BlendMode.srcATop`.
4. **Kredit Pengembang Eksplisit (HURUF KAPITAL WAJIB):**
   - Teks exact **`DEPELOPER BY MUH ALWI SYAHRIR`** wajib tampil jelas, rapi, dan kontras tinggi di **bagian bawah Layar Utama (Home)** tepat di bawah plakat kayu pesan pelestarian budaya, serta di **Layar Pengaturan** pada kartu informasi pengembang.

---

## 2. Identitas Brand & Sistem Logo

| Aset Brand | Path File | Kegunaan |
| :--- | :--- | :--- |
| **Crest Judul Utama Home** | `assets/images/ui/home_title_crest.png` | Crest 16-bit RGBA transparan *Petualangan Nusantara — Jelajahi Keindahan Indonesia* lengkap dengan Garuda Pancasila, bendera Merah-Putih, daun tropis, dan bunga sepatu sesuai lampiran Revisi #2 & #3 |
| **Master Logo (Latar Terang / Perkamen)** | `assets/images/ui/brand-logo.svg` | Dokumen, panel perkamen terang (`#F5E6CA`) |
| **Master Logo Light (Latar Gelap / Kayu)** | `assets/images/ui/brand-logo-light.svg` | Header kayu gelap `#4A2511`, splash dark obsidian |
| **App Launcher Icon (Full-Bleed 100%)** | `assets/images/app_icon.png` + `android/app/src/main/res/mipmap-*/ic_launcher.png` | Ikon launcher Android full-bleed 100% kanvas |
| **Ornamen Tenun Belah Ketupat** | `assets/images/ui/toraja_diamond_trim.svg` | Hiasan sisi kiri & kanan plakat kayu HUD & judul modal |
| **Ikon Pita Kartu Home (HD RGBA)** | `assets/images/ui/ribbon_icon_map.png`, `ribbon_icon_book.png`, `ribbon_icon_gunungan.png` (`256×256` RGBA transparan) | Ikon tajam HD 16-bit pada pita merah 3 kartu utama Home (Revisi #8) |
| **Panah Penunjuk Kartu Aktif** | `assets/images/ui/home_arrow_down.png` | Panah emas 3D memantul di atas kartu aktif Home |

---

## 3. Design Tokens (`lib/theme/nusantara_theme.dart`)

### 3.1 Palet Warna Resmi (Terverifikasi dari 2 Referensi + WCAG AA `>= 4.5:1`)

| Token | Hex | Kegunaan & Kontras |
| :--- | :--- | :--- |
| `skyDeep` | `#1565C0` | Gradasi langit atas Nusantara |
| `skyMid` | `#42A5F5` | Gradasi langit tengah |
| `skyHorizon` | `#90CAF9` | Gradasi langit horison |
| `mapOceanBase` | `#089CC0` | Warna laut kanvas Peta Dunia (`BoxFit.contain` selaras tepi atas `world_map_nusantara.png`) |
| `mapOceanDeep` | `#0B9BBE` | Gradasi laut bawah kanvas Peta Dunia (`_NusantaraOceanRipplePainter`) |
| `woodBase` | `#7C4422` | Isi panel, bingkai kartu & plakat kayu utama |
| `woodHighlight` | `#A35E31` | Bevel atas & sorotan serat kayu |
| `woodBorderDark` | `#4A2511` | Bingkai luar plakat kayu & lip shadow bawah |
| `parchmentCard` | `#F5E2B8` | Bingkai dalam & area teks kartu Home (kontras dengan `#1F140E` = **13.2:1**) |
| `ribbonRed` | `#C62828` | Pita judul kartu Home (`Pilih Pulau`, `Toko Pustaka`, `Pusaka Budaya`), hati, tombol bahaya |
| `ribbonRedDark` | `#8E1B1B` | Lipatan ujung & bayangan pita merah |
| `inkOutline` | `#1F140E` | Outline pixel art & teks utama di atas perkamen |
| `parchmentBg` | `#F5E6CA` | Latar kartu/modal perkamen Codex |
| `parchmentMuted` | `#EAD2AC` | Latar sub-kartu / input di dalam perkamen |
| `obsidianPanel` | `#1E1713` | Latar modal gelap (kontras dengan `#FFF3E0` = **14.8:1**) |
| `obsidianSurface` | `#2C211B` | Kartu sekunder di atas latar gelap |
| `goldPrimary` | `#F59E0B` | Glow kartu aktif, tombol CTA 3D utama & koin emas |
| `goldBright` | `#FFD54F` | Teks `Petualangan`, judul stage, bintang penuh, panah penunjuk aktif |
| `goldDarkLip` | `#92400E` | Bibir 3D bawah tombol emas |
| `emeraldGrass` | `#2E7D32` | Rumput & status Terbuka |
| `textOnDark` | `#FFF3E0` | Teks utama di atas kayu/obsidian (kontras `>= 11:1`) |
| `textSubtleOnDark` | `#E6CCB2` | Subjudul/meta di atas kayu/obsidian (kontras `>= 7.4:1`) |
| `textOnParchment` | `#1F140E` | Teks utama di atas perkamen (kontras `>= 13.5:1`) |
| `hudTouchBg` | `rgba(25, 25, 30, 0.56)` | Latar tombol kontrol sentuh bulat gameplay |

### 3.2 Tipografi (`assets/fonts/` Lokal Bundled — Offline Safe)
- **Display / Judul Game & Pita Kartu:** `Fredoka` (SemiBold/Bold `w600–w700`), outline/shadow gelap `Offset(0, 2)` untuk keterbacaan di atas pita merah/kayu.
- **UI Body, Subjudul & Codex:** `PlusJakartaSans` (`w400`–`w800`), tinggi baris `1.4`.
- **Angka HUD (`125`, `Lv. 1`, `Skor : 002350`, `Waktu : 296`):** Wajib `FontFeature.tabularFigures()`.

---

## 4. Blueprint Responsif Horizontal-Only (`Landscape-Only`)

Seluruh layar dirancang untuk 3 profil horizontal utama (`zero overflow`, `SafeArea`, tanpa portrait fallback):

| Profil Layar Horizontal | Strategi Layout Wajib |
| :--- | :--- |
| **`844×390` (HP Landscape Standar — Utama!)** | **Home:** Komposisi 1-layar tanpa scroll: Top bar bersih dengan Crest `home_title_crest.png` di tengah atas, 3 kartu fitur sejajar horizontal di tengah-kanan (`ratio 4:3` artwork tajam + pita merah proporsional), Hero maskot idle di tebing kiri dengan balon kata, plakat slogan + kredit **`DEPELOPER BY MUH ALWI SYAHRIR`** tampil penuh di dasar layar. <br>**World Map:** Split horizontal `48% Peta Nusantara (BoxFit.contain)` : `52% Showcase Pulau + Grid 5×2 Level` tanpa memotong pulau maupun level! |
| **`1024×768` (Tablet Landscape)** | Proporsi lebih lega: kartu Home `210–245dp`, crest judul lebih besar, WorldMap 2-kolom dengan peta 6 pulau lega dan grid 5×2 level tajam tanpa scroll berlebih, Toko & Codex grid 3 kolom. |
| **`1280×800` / `1480×900` (Wide Landscape Simulator)** | Kanvas berpusat maksimal `1280px` dengan panorama full-bleed Nusantara mengisi tepi layar; 3 kartu Home `240–270dp`; WorldMap 2-kolom presisi tanpa cropping peta; Leaderboard tabel penuh horizontal. |

---

## 5. Struktur Dunia: 6 Pulau Terpisah (`Borneo` & `Papua` Dipisah!) — `6 Pulau × 10 Level = 60 Level`

Sesuai Revisi Klien #3, **Pulau Kalimantan (Borneo)** dan **Pulau Papua** wajib **dipisah penuh** sebagai dua pulau dan dunia yang berbeda (baik di Peta Dunia, daftar dunia, latar gameplay, kartu pulau, hero, maupun Codex), sehingga total menjadi **6 Pulau Nusantara**:

| World ID | Pulau & Tema Budaya | Hero Perwakilan | Minion & Boss Ikonik | Rentang Level | Aset Latar & Kartu Pulau |
| :---: | :--- | :--- | :--- | :---: | :--- |
| **1** | **Pulau Sumatra** *(Minangkabau, Aceh & Danau Toba)* | **Sutan Muda** *(Baju Adat Minang Merah-Emas & Deta)* | Minion: `Pendekar Silat Hitam` & `Harimau Rimba` <br> Boss (`1-10`): **Datuk Rimba** | `1-1` s/d `1-10` *(Introductory — Mudah)* | `bg_world_sumatra.png`, `card_sumatra.png` |
| **2** | **Pulau Jawa** *(Majapahit, Prambanan & Bromo)* | **Satria Bagus** *(Beskap Biru-Emas & Blangkon)* | Minion: `Topeng Kayu` & `Siluman Batu` <br> Boss (`2-10`): **Buto Cakil** | `2-1` s/d `2-10` *(Menengah)* | `bg_world_jawa.png`, `card_jawa.png` |
| **3** | **Pulau Sulawesi / Tanah Toraja** *(Tongkonan & Tebing Londa)* | **Lando Toraja** *(Kostum Tenun Toraja Merah-Emas)* | Minion: `Penjaga Topeng Bulu` & `Toraja Jumper` <br> Boss (`3-10`): **Panglima Tombak Toraja** | `3-1` s/d `3-10` *(Menengah-Tinggi — Showcase `3-1 Toraja Land`)* | `bg_world_toraja.png`, `card_toraja.png` |
| **4** | **Pulau Bali** *(Candi Bentar, Subak & Gunung Agung)* | **Made Agung** *(Udeng Putih-Emas & Saput Poleng)* | Minion: `Leyak` & `Cakra Guard` <br> Boss (`4-10`): **Ratu Rangda** | `4-1` s/d `4-10` *(Tinggi)* | `bg_world_bali.png`, `card_bali.png` |
| **5** | **Pulau Kalimantan (Borneo)** *(Suku Dayak — Sungai Kapuas & Rumah Betang)* | **Rangga Dayak** *(Rompi Manik Dayak & Tameng Talawang)* | Minion: `Pemburu Rawa` & `Siluman Batu` <br> Boss (`5-10`): **Datuk Rimba / Panglima Dayak** | `5-1` s/d `5-10` *(Tinggi-Ahli — Rimba & Sungai Borneo)* | `bg_world_borneo.png`, `card_borneo.png` |
| **6** | **Pulau Papua** *(Suku Asmat & Dani — Lembah Baliem, Jayawijaya & Rumah Honai)* | **Wira Papua** *(Ikat Kepala Bulu Cenderawasih & Busana Adat Papua)* | Minion: `Roh Burung` & `Pemburu Rawa` <br> Boss (`6-10`): **Naga Angkara** | `6-1` s/d `6-10` *(Ahli / Grand Finale)* | `bg_world_papua.png`, `card_papua.png` |

### Kurva Kesulitan Per 10 Level Dalam Satu Pulau (`X-1` s/d `X-10`)
1. **Stage `X-1` – `X-3` (Pengenalan Wilayah — Mudah):** Lebar peta `75–88 tile`, timer `300s`, jurang sempit (`2–3 tile`), 4–6 minion patroli darat (`HP 1`), banyak blok `?` berisi koin & hati.
2. **Stage `X-4` – `X-6` (Tantangan Medan — Menengah):** Lebar peta `90–102 tile`, timer `290–300s`, mulai muncul jembatan rapuh (*crumbling bridge*), pegas bambu, elevasi bertingkat, dan minion pelompat (`HP 1–2`).
3. **Stage `X-7` – `X-9` (Penjelajah Tangguh — Sulit):** Lebar peta `104–116 tile`, timer `280–310s`, platform bergerak horizontal/vertikal, musuh udara (`roh_burung` / `leyak`), `HP 2–3`, dan kombinasi jurang beruntun.
4. **Stage `X-10` (Benteng Boss Pulau — Puncak Kesulitan):** Lebar peta `120–130 tile`, timer `330–360s`, arena boss khusus dengan platform taktis atas-bawah + **Boss HP Bar** + pola serangan multi-fase.

> **Catatan Buka Awal:** Level `1-1` (Pulau Sumatra) **dan** `3-1` (`Toraja Land` — Showcase Referensi) terbuka sejak awal, sedangkan level `X-2..X-10` terbuka berurutan saat level sebelumnya diselesaikan (atau dunia baru terbuka setelah level boss pulau sebelumnya dikalahkan). Total bintang maksimum: **180 Bintang (`60 Level × 3`)**.

---

## 6. Blueprint Lengkap Layar Horizontal-Only

### 6.1 Layar 1 — Title / Home Screen (`lib/presentation/screens/title_screen.dart`)
**WAJIB RAPI, CANTIK, & >= 95% PRESISI `Petualangan Nusantara_ Jelajahi Indonesia.png`:**
1. **Latar Belakang Full-Bleed (`assets/images/bg_home_nusantara.png`):**
   - Panorama 16-bit Nusantara sesuai referensi: **Rumah Gadang Sumatra** di sisi kiri, langit biru cerah & danau/awan tenang di tengah (agar crest & 3 kartu terbaca bersih), serta **Candi Borobudur + Gunung + Pura Meru Bali + Air Terjun + Tangga Batu & Arca Penjaga** di sisi kanan + bunga sepatu merah-pink di dasar layar.
2. **Header Atas (`SafeArea`) — Tanpa Menumpuk / Berdesakan:**
   - Gunakan tata letak **Stack/Row proporsional** di mana **Crest Judul (`assets/images/ui/home_title_crest.png`)** bertengger di tengah-atas dengan lebar proporsional (`~34–38%` lebar layar), sehingga zona **Kiri Atas** dan **Kanan Atas** punya ruang lega tanpa tabrakan:
   - **Kiri Atas:**
     - Kotak potret Hero aktif (`46–52dp`, border ganda putih-gelap) sejajar dengan **5 Hati Pixel Merah (`heart_pixel.png`)** di baris atas dan **`Lv. X` + Dompet Koin (`coin_gold.png` + `tabular-nums` + tombol `+` amber)** di baris bawah dalam **1 baris rapi tanpa wrap ke baris ketiga**.
   - **Tengah Atas:**
     - Image **`assets/images/ui/home_title_crest.png`** (`FilterQuality.none`) yang sudah memuat Garuda Pancasila, bendera Merah-Putih, daun tropis & bunga sepatu, teks **`Petualangan Nusantara`**, dan pita kayu **`Jelajahi Keindahan Indonesia`**.
   - **Kanan Atas (3 Tombol Ikon Kayu Persegi + Label Outlined di Bawah Ikon):**
     1. Ikon Gear -> **`Pengaturan`**
     2. Ikon Piala Emas -> **`Leaderboard`**
     3. Ikon Silang Merah -> **`Keluar`** *(dialog konfirmasi keluar)*
3. **Area Panggung Tengah (2 Zona Sejajar Horizontal dengan Ruang Bernapas Rapi):**
   - **Zona Kiri (~24% lebar):** Hero aktif berdiri **pose idle tajam (`frame 0` dari `hero_*_sheet.png`)** di atas **tebing rumput hijau & batu terakota 16-bit** yang menapak rapi di dasar stage, dilengkapi gelembung bicara perkamen: **`"Ayo jelajahi pulau-pulau Indonesia!"`**.
   - **Zona Kanan (~76% lebar) — 3 Kartu Fitur Besar Sejajar Horizontal (`aspect ratio ~0.82–0.90`, simetris & tidak gepeng di `844×390`):**
     1. **Kartu 1 (Sorotan Aktif Berkilau Emas + Panah Kuning `home_arrow_down.png` Memantul di Atasnya):**
        - Artwork crisp (`512×384`): `assets/images/ui/card_home_pilih_pulau.png`
        - Pita Merah melintang dengan ikon `ribbon_icon_map.png`: **`Pilih Pulau`**
        - Perkamen bawah: **`Jelajahi berbagai pulau di Indonesia`**
     2. **Kartu 2:**
        - Artwork crisp (`512×384`): `assets/images/ui/card_home_toko_pustaka.png`
        - Pita Merah melintang dengan ikon `ribbon_icon_book.png`: **`Toko Pustaka`**
        - Perkamen bawah: **`Beli buku & akses konten edukasi`**
     3. **Kartu 3:**
        - Artwork crisp (`512×384`): `assets/images/ui/card_home_pusaka_budaya.png`
        - Pita Merah melintang dengan ikon `ribbon_icon_gunungan.png`: **`Pusaka Budaya`**
        - Perkamen bawah: **`Koleksi dan pelajari warisan budaya Indonesia`**
   - **Aturan Kerapihan Kartu Home:**
     - Bingkai kayu `#7C4422` dengan *inner bevel* `#A35E31` dan border luar `#4A2511`; artwork atas (`58%` tinggi kartu) & perkamen bawah `#F5E2B8` (`42%` tinggi kartu) dipisahkan oleh pita merah yang **overlap tepat di garis pertemuan** (`top: -14dp`), ujung pita memiliki siluet lipat/rapi tanpa terpotong `ClipRRect`, dan teks deskripsi memiliki padding simetris (`10dp` horizontal) serta `maxLines: 2`.
4. **Footer Bawah Tengah (Wajib):**
   - Plakat kayu berhias bunga sepatu: **`"Mari lestarikan budaya Indonesia melalui petualangan yang seru!"`**
   - Tepat di bawah plakat (selalu terlihat utuh di `844×390`, `1024×768`, `1280×800`): badge pill gelap elegan bertuliskan persis: **`DEPELOPER BY MUH ALWI SYAHRIR`** (`#FFD54F`, `fontWeight: w800`, `letterSpacing: 0.6`).

### 6.2 Layar 2 — Peta Dunia 6 Pulau & Pemilih 10 Level (`lib/presentation/screens/world_map_screen.dart`)
**PERBAIKAN HORIZONTAL-ONLY (ANTI TERPOTONG / ZERO CROP):**
1. **Header & Pill Strip 6 Pulau Ringkas:**
   - Top bar shell ringkas (`46–52dp`) + strip pill **6 Pulau** 1 baris (`1. Sumatra`, `2. Jawa`, `3. Toraja`, `4. Bali`, `5. Borneo`, `6. Papua`) dengan `SingleChildScrollView(scrollDirection: Axis.horizontal)` sehingga seluruh pill pulau dapat diakses tanpa memakan tinggi peta.
2. **Kolom Kiri (~48% lebar): Peta Kepulauan Nusantara Full-View (`world_map_nusantara.png`, `1376×768`):**
   - **WAJIB ZERO-CROP:** Panel peta menggunakan latar laut senada (`#0EA5C6`) dan merender `world_map_nusantara.png` dengan **`BoxFit.contain`** (Bukan `BoxFit.cover` yang memotong ujung Sumatra & Papua!).
   - Gunakan `applyBoxFit(BoxFit.contain, Size(1376, 768), Size(c.maxWidth, c.maxHeight))` untuk menghitung `Rect` gambar aktual di dalam `LayoutBuilder`, lalu posisikan **6 Pin Pulau** relatif terhadap `Rect` gambar aktual! Dengan cara ini, **seluruh 6 pulau dari Sumatra sampai Papua tidak pernah terpotong dan 6 pin selalu menempel tepat di atas pulaunya di resolusi horizontal mana pun (`844×390`, `1024×768`, `1280×800`)**!
   - **Koordinat Pin Ternormalisasi pada `world_map_nusantara.png` (`0.0..1.0`):**
     - `1. Sumatra`: `(0.14, 0.34)`
     - `2. Jawa`: `(0.30, 0.72)`
     - `3. Sulawesi / Toraja`: `(0.58, 0.38)`
     - `4. Bali`: `(0.47, 0.78)`
     - `5. Kalimantan / Borneo`: `(0.39, 0.34)`
     - `6. Papua`: `(0.84, 0.56)`
     *(Sesuaikan dengan posisi visual aktual pulau pada gambar `world_map_nusantara.png` yang sudah diverifikasi!)*
3. **Kolom Kanan (~52% lebar): Showcase Pulau Aktif & Grid 5×2 Level (`X-1` s/d `X-10`):**
   - Banner kartu pulau (`card_sumatra.png`, `card_jawa.png`, `card_toraja.png`, `card_bali.png`, `card_borneo.png`, `card_papua.png`) tinggi ringkas (`80–96dp`) + tombol cepat **`Main X-Y`**.
   - **Grid 5×2 Node Level (`cols: c.maxWidth >= 400 ? 5 : 3`):**
     - Di `844×390`, kolom kanan lebarnya `~420dp`, sehingga dengan threshold `>= 380` langsung menampilkan **Grid 5 kolom × 2 baris (10 node serentak terlihat!)** dengan tinggi kartu `76–88dp` sehingga seluruh 10 level pas di layar tanpa terpotong!
     - Node `X-10` bertanda **Mahkota Boss**. Mengetuk node membuka **Modal Pratinjau Stage Horizontal**.

### 6.3 Layar 3 — Gameplay Canvas & 3-Zona HUD (`lib/presentation/screens/gameplay_screen.dart`)
**100% Presisi `Petualangan Pixel di Tanah Toraja.png` (Horizontal Fullscreen):**
- **HUD Atas (`SafeArea`, 3 Zona Sejajar Horizontal):**
  - Kiri: Potret hero (`50x50dp`) + 5 Hati Pixel + `x Nyawa` + `Koin`.
  - Tengah: Plakat kayu ukiran tenun (`toraja_diamond_trim.svg`) 2 baris: `Level X-Y` / `Nama Stage`.
  - Kanan: Plakat kayu `Skor : 002350` (Bendera Merah Putih) + `Waktu : 296` + Tombol Pause Amber 3D (`||`).
- **Kontrol Sentuh Bawah (Multi-touch serentak):**
  - Kiri bawah: Tombol bulat cincin ganda putih `<-` dan `->`.
  - Kanan bawah: Tombol bulat `Bola Api` dan `Lompat`.

### 6.4 Layar 4 — Toko Pustaka, Ksatria & Pusaka (`lib/presentation/screens/shop_screen.dart`)
- Header ringkas horizontal dengan saldo koin `tabular-nums`, tanpa teks terpotong (`FittedBox` pada judul & tab).
- Tab bar taktil: **`Ksatria Suku`** (**6 Hero** termasuk *Sutan Muda* Sumatra, *Satria Bagus* Jawa, *Lando Toraja*, *Made Agung* Bali, *Rangga Dayak* Borneo, dan *Wira Papua*), **`Pusaka Nusantara`** (4 Upgrade), dan **`Buku Edukasi`** (koleksi buku budaya 6 pulau).
- Grid kartu 3–4 kolom horizontal berbingkai kayu dengan status `Aktif`, `Dimiliki`, atau harga koin atomik.

### 6.5 Layar 5 — Pusaka Budaya / Codex (`lib/presentation/screens/codex_screen.dart`)
- Toolbar horizontal ringkas: Search bar berlabel, Filter chip **6 pulau + Semua** (`Semua`, `Sumatra`, `Jawa`, `Toraja`, `Bali`, `Borneo`, `Papua`), dan Sort dropdown berlabel.
- Grid 3–4 kolom perkamen budaya (minimal 24 entri budaya: 4 entri per pulau — memisahkan entri Kalimantan/Dayak seperti *Rumah Betang*, *Tameng Talawang*, *Sungai Kapuas*, *Mandau* dari entri Papua seperti *Rumah Honai*, *Totem Asmat*, *Lembah Baliem*, *Burung Cenderawasih*) + Empty State berilustrasi + Modal Detail Perkamen horizontal 2-kolom.

### 6.6 Layar 6 — Leaderboard & Riwayat Skor (`lib/presentation/screens/leaderboard_screen.dart`)
- Ringkasan 4 kartu metrik di baris atas + toolbar filter **6 pulau** & sort di baris kedua + tabel riwayat horizontal rapi (`10 item/halaman`) dengan paginasi `>= 48dp`.

### 6.7 Layar 7 — Pengaturan & Info Pengembang (`lib/presentation/screens/settings_screen.dart`)
Layout **Horizontal 2-Kolom** (`SafeArea`, scroll aman di tinggi `390dp`):
- **Kolom Kiri:** Form `Nama Petualang` (`2–20 karakter`, validasi inline) + Kartu Audio (`Volume Musik Latar (BGM)` & `Volume Efek Suara (SFX)` + tombol `Tes Suara`).
- **Kolom Kanan:** Kontrol Sentuh (`Getaran Haptik`, `Ukuran Tombol Kontrol`: Kecil/Sedang/Besar), Zona `Reset Seluruh Progres` (dialog konfirmasi ganda), dan **Kartu Kredit Pengembang Resmi**:
  - Ikon emblem Garuda/Karya + judul **`Petualangan Nusantara`** + teks tegas huruf kapital persis: **`DEPELOPER BY MUH ALWI SYAHRIR`**.

---

## 7. Daftar Aset Visual Studio 16-Bit Pixel Art (`assets/images/`)

### 7.1 Aset Home UI & Peta 6 Pulau (Diperbaiki di Revisi #3)
- `assets/images/bg_home_nusantara.png` (`1376×768`) — Panorama Home gabungan Rumah Gadang Sumatra (kiri), langit bersih (tengah), Candi Borobudur + Gunung + Meru Bali + Air Terjun + Arca Batu (kanan) sesuai lampiran Revisi #2.
- `assets/images/ui/home_title_crest.png` (`800×320`, RGBA transparan) — Crest 16-bit *Petualangan Nusantara — Jelajahi Keindahan Indonesia* berhias Garuda Pancasila, bendera Merah-Putih, daun tropis & bunga sepatu.
- `assets/images/ui/card_home_pilih_pulau.png` (`640×400`), `card_home_toko_pustaka.png` (`640×400`), `card_home_pusaka_budaya.png` (`640×400`) — Ilustrasi HD 16-bit rasio seragam `16:10` dengan *safe margin* anti-crop untuk 3 kartu fitur utama Home (diperbarui Revisi #8).
- `assets/images/ui/ribbon_icon_map.png`, `ribbon_icon_book.png`, `ribbon_icon_gunungan.png` (`256×256`, RGBA transparan) — Ikon HD tajam pada pita merah 3 kartu Home (dibuat baru di Revisi #8).
- `assets/images/ui/home_arrow_down.png` (`128×128`, RGBA transparan) — Panah emas 3D penunjuk kartu aktif.
- `assets/images/world_map_nusantara.png` (`1376×768`) — Peta Nusantara **6 Pulau Terpisah** (*1. Sumatra*, *2. Jawa*, *3. Kalimantan/Borneo*, *4. Sulawesi/Toraja*, *5. Bali*, *6. Papua*) dengan margin laut aman di keempat sisi (`zero cut-off`).

### 7.2 Latar Dunia & Kartu Pulau (6 Dunia Terpisah — Seamless Horizontal, Zero Smear!)
- **World 1 — Sumatra:** `bg_world_sumatra.png` (`1376×768`), `card_sumatra.png` (`1376×768`)
- **World 2 — Jawa:** `bg_world_jawa.png` (`1376×768`), `card_jawa.png` (`1376×768`)
- **World 3 — Toraja (Sulawesi):** `bg_world_toraja.png` (`1376×768`), `card_toraja.png` (`1376×768`)
- **World 4 — Bali:** `bg_world_bali.png` (`1376×768`), `card_bali.png` (`1376×768`)
- **World 5 — Kalimantan / Borneo (DIPISAH BARU):** `bg_world_borneo.png` (`1376×768`), `card_borneo.png` (`1376×768`) — *Hanya tema Dayak Kalimantan (Rumah Betang, Sungai Kapuas, Rimba Tropis), nol Honai/salju Papua!*
- **World 6 — Papua (DIPISAH BARU):** `bg_world_papua.png` (`1376×768`), `card_papua.png` (`1376×768`) — *Hanya tema Papua (Pegunungan Jayawijaya bersalju, Lembah Baliem, Rumah Honai), nol Rumah Betang Dayak!*

### 7.3 Hero, Minion & Boss (16-Bit Studio Grade RGBA — 6 Hero Nusantara)
- **6 Hero (Portrait `256×256` + 4-Frame Sprite Sheet `512×128` `idle/run1/run2/jump`):**
  - `heroes/hero_sumatra_{portrait,sheet}.png` *(Sutan Muda — Sumatra)*
  - `heroes/hero_jawa_{portrait,sheet}.png` *(Satria Bagus — Jawa)*
  - `heroes/hero_toraja_{portrait,sheet}.png` *(Lando Toraja — Sulawesi/Toraja)*
  - `heroes/hero_bali_{portrait,sheet}.png` *(Made Agung — Bali)*
  - `heroes/hero_dayak_{portrait,sheet}.png` *(Rangga Dayak — Kalimantan/Borneo)*
  - `heroes/hero_papua_{portrait,sheet}.png` *(Wira Papua — BARU khusus Pulau Papua)*
- **Boss & Minion Regional (`256×256` RGBA):**
  - `enemies/boss_datuk_rimba.png`, `enemies/boss_buto_cakil.png`, `enemies/boss_panglima_toraja.png`, `enemies/boss_rangda.png`, `enemies/boss_naga_angkara.png`
  - `enemies/enemy_pendekar_silat.png`, `enemies/enemy_harimau_rimba.png`, `enemies/enemy_topeng_kayu.png`, `enemies/enemy_siluman_batu.png`, `enemies/enemy_toraja_minion.png`, `enemies/enemy_leyak.png`, `enemies/enemy_cakra_guard.png`, `enemies/enemy_pemburu_rawa.png`, `enemies/enemy_roh_burung.png`

### 7.4 Tileset & Props Adat (RGBA Transparan Tajam)
- **Tiles Dasar (`96×96` & `192×32` — Sudah Tersedia):** `tile_grass_terracotta.png`, `tile_stone_candi.png`, `tile_grass_andesit.png`, `tile_brick.png`, `tile_mystery_block.png`, `tile_wood_bridge.png`
- **Tiles Bioma & Rintangan Baru (`96×96` & `192×32` — Sudah Tersedia di `assets/images/tiles/`):**
  - `assets/images/tiles/tile_volcanic_rock.png` *(batu basalt gelap berurat bara api untuk stage kawah: Kerinci, Merapi, Bromo, Semeru, Agung)*
  - `assets/images/tiles/tile_snow_ice.png` *(lapisan salju putih-biru kristal di atas batu es untuk Jayawijaya & Gletser Carstensz Papua)*
  - `assets/images/tiles/tile_sand_beach.png` *(pasir pantai keemasan & batu karang untuk pesisir Bali & Teluk Cenderawasih)*
  - `assets/images/tiles/tile_mossy_temple.png` *(batu candi tua berlumut hijau untuk Dieng, rimba Borneo, & ngarai Lorentz)*
  - `assets/images/tiles/tile_crumble_plank.png` *(192×32 jembatan kayu retak berikat tali kuning peringatan untuk seluruh platform `crumbling: true`)*
  - `assets/images/tiles/tile_lava_surface.png` *(ubin permukaan lahar membara untuk lantai bahaya di stage Ekstrem & Bos)*
- **Badge SVG Kesulitan (`32×32` — Sudah Tersedia di `assets/images/ui/`):**
  - `badge_diff_mudah.svg`, `badge_diff_sedang.svg`, `badge_diff_sulit.svg`, `badge_diff_ekstrem.svg`, `badge_diff_bos.svg`
- **Props Adat (RGBA transparan):** `prop_rumah_gadang.png`, `prop_jam_gadang.png`, `prop_tongkonan.png`, `prop_totem_toraja.png`, `prop_urn_toraja.png`, `prop_candi_bentar.png`, `prop_honai.png`, `prop_totem_asmat.png`, `prop_flag_merah_putih.png`, `prop_checkpoint.png`, `prop_spring_pad.png`, `dust_puff.png`, `coin_gold.png`, `heart_pixel.png`, `fire_orb.png`

---

## 8. Revisi Klien #4 — Diferensiasi Total 60 Stage, Bioma Visual & Kurva Kesulitan Progresif

Menindaklanjuti masukan Bos Alwi (*"tiap level nya hampir sama, tolong update agar tiap level & stage berbeda dan tingkat kesulitannya juga berbeda-beda, serui levelnya jangan sama"*), **seluruh 60 level (`1-1` s/d `6-10`) wajib dibedakan secara visual, bioma, arsitektur, rintangan, maupun tingkat kesulitannya**.

### 8.1 Arsitektur 5 Tingkat Kesulitan & Mekanik Unik
| Tier Kesulitan | Rentang Level | Warna & Badge UI | Parameter Gameplay Wajib (`levels_seed.json` & `GameEngine`) |
| :--- | :---: | :--- | :--- |
| **Mudah** | `X-1` – `X-2` | Hijau Zamrud (`#22C55E`) • `badge_diff_mudah.svg` | Panjang `78–86 tile`, waktu `300–310 dtk`, celah jurang `2–3 tile`, `0` duri/lahar, `0` jembatan rapuh, musuh patroli darat `HP 1` kecepatan normal (`1.0×`). |
| **Sedang** | `X-3` – `X-4` | Amber Emas (`#F59E0B`) • `badge_diff_sedang.svg` | Panjang `88–98 tile`, waktu `285–295 dtk`, mulai hadir **Jembatan Rapuh** (`tile_crumble_plank.png`, jatuh `0.55s` setelah diinjak), **Pegas Bambu** (`spring_tx`), jalur bercabang atas-bawah, musuh `HP 1–2`. |
| **Sulit** | `X-5` – `X-6` | Jingga Bara (`#EA580C`) • `badge_diff_sulit.svg` | Panjang `100–110 tile`, waktu `270–285 dtk`, **Platform Bergerak Horizontal/Vertikal**, rintangan **Duri Bambu** / **Lantai Lahar** (`tile_lava_surface.png`), kombinasi musuh jarak jauh (`pemburu_rawa`) & udara (`roh_burung`), `HP 2`. |
| **Ekstrem** | `X-7` – `X-9` | Ungu Vulkanik (`#9333EA`) • `badge_diff_ekstrem.svg` | Panjang `112–122 tile`, waktu `260–275 dtk`, rantai *platforming* presisi (platform gerak + jembatan rapuh beruntun + jurang `4–5 tile`), efek medan khusus (batu vulkanik berlahar atau lantai es `tile_snow_ice.png` licin), musuh elit `HP 2–3` berkecepatan `1.2×`. |
| **Bos** | `X-10` | Merah Mahkota (`#DC2626`) • `badge_diff_bos.svg` | Panjang `124–134 tile`, waktu `330–360 dtk`, koridor tantangan menanjak menuju **Arena Bos 2-Lantai** (platform taktis kiri-kanan-atas), **Boss HP Bar**, serta pola serangan multi-fase unik per pulau. |

### 8.2 Peta Diferensiasi Visual & Mekanik 60 Level (`1-1` s/d `6-10`)

#### Dunia 1 — Pulau Sumatra (*Sutan Muda* • Boss: *Datuk Rimba*)
| ID | Nama Stage | Tier | Bioma & Latar (`background_asset`) | Tileset Terrain Utama | Prop & Ciri Khas Stage |
| :---: | :--- | :---: | :--- | :--- | :--- |
| `1-1` | **Lembah Harau Minang** | Mudah | Lembah Siang (`bg_world_sumatra.png`) | `grass_andesit` + `wood_bridge` | Rumah Gadang tutorial, tangga landai, 4 blok `?` hadiah. |
| `1-2` | **Menara Jam Gadang** | Mudah | Lembah Siang (`bg_world_sumatra.png`) | `grass_andesit` + `stone_candi` | Jam Gadang pusat kota, menara batu bertingkat, rute atap. |
| `1-3` | **Ngarai Sianok** | Sedang | Ngarai & Danau (`bg_sumatra_canyon_lake.png`*) | `grass_andesit` + `crumble_plank` | Lembah ngarai dalam, 2 jembatan rapuh pertama + 1 pegas bambu. |
| `1-4` | **Danau Maninjau** | Sedang | Ngarai & Danau (`bg_sumatra_canyon_lake.png`*) | `sand_beach` + `wood_bridge` | Dermaga tepi danau, jalur air rendah vs pijakan tebing atas. |
| `1-5` | **Jembatan Akar Bayang** | Sulit | Ngarai & Danau (`bg_sumatra_canyon_lake.png`*) | `mossy_temple` + `crumble_plank` | Jembatan gantung bertingkat, platform ayun horizontal, `pemburu_rawa`. |
| `1-6` | **Rimba Bukit Barisan** | Sulit | Ngarai & Danau (`bg_sumatra_canyon_lake.png`*) | `mossy_temple` + `grass_andesit` | Kanopi hutan gelap, musuh `harimau_rimba` cepat + `roh_burung`. |
| `1-7` | **Tepian Danau Toba** | Ekstrem | Ngarai & Danau (`bg_sumatra_canyon_lake.png`*) | `stone_candi` + `crumble_plank` | Pulau batu Samosir melayang di atas jurang, 4 platform gerak. |
| `1-8` | **Air Terjun Sipiso** | Ekstrem | Gunung Senja (`bg_sumatra_volcano_dusk.png`*) | `mossy_temple` + `volcanic_rock` | Pendakian vertikal di samping air terjun, 3 pegas bambu beruntun. |
| `1-9` | **Puncak Gunung Kerinci** | Ekstrem | Gunung Senja (`bg_sumatra_volcano_dusk.png`*) | `volcanic_rock` + `lava_surface` | Kawah berbara api, pijakan batu sempit di atas kolam lahar. |
| `1-10` | **Kubu Datuk Rimba** | Bos | Gunung Senja (`bg_sumatra_volcano_dusk.png`*) | `volcanic_rock` + `stone_candi` | Arena kuil rimba vulkanik + **Boss: Datuk Rimba** (`HP 10`). |

#### Dunia 2 — Pulau Jawa (*Satria Bagus* • Boss: *Buto Cakil*)
> **Perbaikan Desain Penting:** Jawa tidak lagi meminjam `prop_candi_bentar.png` milik Bali, melainkan memakai `prop_candi_majapahit.png` (Gapura Bata Majapahit / Candi Jawa) & `stone_candi` / `brick`.

| ID | Nama Stage | Tier | Bioma & Latar (`background_asset`) | Tileset Terrain Utama | Prop & Ciri Khas Stage |
| :---: | :--- | :---: | :--- | :--- | :--- |
| `2-1` | **Desa Majapahit** | Mudah | Pagi Majapahit (`bg_jawa_majapahit.png`*) | `grass_terracotta` + `brick` | Gapura bata merah Majapahit, dataran sawah tutorial & koin lengkung. |
| `2-2` | **Gerbang Trowulan** | Mudah | Pagi Majapahit (`bg_jawa_majapahit.png`*) | `brick` + `grass_terracotta` | Kolam situs Trowulan, blok bata bertingkat yang bisa dipecahkan/disundul. |
| `2-3` | **Bukit Menoreh** | Sedang | Pagi Majapahit (`bg_jawa_majapahit.png`*) | `grass_terracotta` + `crumble_plank` | Perbukitan curam dengan jembatan kayu rapuh & 2 pegas bambu. |
| `2-4` | **Teras Candi Dieng** | Sedang | Senja Candi (`bg_world_jawa.png`) | `mossy_temple` + `stone_candi` | Undakan candi batu berlumut tinggi dengan jalur rahasia di puncak stupa. |
| `2-5` | **Lembah Merapi** | Sulit | Senja Candi (`bg_world_jawa.png`) | `volcanic_rock` + `crumble_plank` | Lereng berbatu vulkanik, `siluman_batu` tahan 2x hit, hujan rintangan jurang. |
| `2-6` | **Pelataran Borobudur** | Sulit | Senja Candi (`bg_world_jawa.png`) | `stone_candi` + `mossy_temple` | Labirin stupa bertingkat 3 lapis + platform batu bergerak vertikal. |
| `2-7` | **Lorong Sukuh** | Ekstrem | Senja Candi (`bg_world_jawa.png`) | `stone_candi` + `volcanic_rock` | Piramida berundak sempit dijaga `cakra_guard` & `roh_burung`. |
| `2-8` | **Kawah Gunung Bromo** | Ekstrem | Bromo Malam (`bg_jawa_bromo_night.png`*) | `volcanic_rock` + `lava_surface` | Lautan pasir vulkanik gelap, pulau batu di atas kolam lahar panas. |
| `2-9` | **Tangga Semeru** | Ekstrem | Bromo Malam (`bg_jawa_bromo_night.png`*) | `volcanic_rock` + `crumble_plank` | Pendakian curam tanpa lantai dasar, kombinasi lift gerak & jembatan retak. |
| `2-10` | **Benteng Prambanan** | Bos | Bromo Malam (`bg_jawa_bromo_night.png`*) | `stone_candi` + `volcanic_rock` | Pelataran Prambanan malam + **Boss: Buto Cakil** (`HP 12`, lompat kejut + tebasan keris). |

#### Dunia 3 — Pulau Sulawesi / Tanah Toraja (*Lando Toraja* • Boss: *Panglima Tombak Toraja*)
| ID | Nama Stage | Tier | Bioma & Latar (`background_asset`) | Tileset Terrain Utama | Prop & Ciri Khas Stage |
| :---: | :--- | :---: | :--- | :--- | :--- |
| `3-1` | **Toraja Land** *(Showcase)* | Mudah | Siang Tongkonan (`bg_world_toraja.png` — sky seam fixed) | `grass_terracotta` + `wood_bridge` | **100% Setia Referensi Lampiran:** Tongkonan, pilar monolit ukir, guci keramik, blok `?` tengah, elite guard di tebing kanan. |
| `3-2` | **Desa Kete Kesu** | Mudah | Siang Tongkonan (`bg_world_toraja.png`) | `grass_terracotta` + `stone_candi` | Deretan lumbung padi (*Alang*) berundak dengan rute koin di atap. |
| `3-3` | **Sawah Lembang Toraja** | Sedang | Siang Tongkonan (`bg_world_toraja.png`) | `grass_andesit` + `crumble_plank` | Terasering lembah hijau dengan saluran air & jembatan bambu rapuh. |
| `3-4` | **Lembah Air Terjun** | Sedang | Tebing Berkabut (`bg_toraja_cliff_mist.png`*) | `mossy_temple` + `wood_bridge` | 3 zona air terjun bertingkat + pegas bambu untuk meloncat antar-tebing. |
| `3-5` | **Jembatan Sungai Sa'dan** | Sulit | Tebing Berkabut (`bg_toraja_cliff_mist.png`*) | `crumble_plank` + `grass_terracotta` | Dominan jembatan gantung di atas sungai deras + musuh `toraja_jumper`. |
| `3-6` | **Tebing Batu Londa** | Sulit | Tebing Berkabut (`bg_toraja_cliff_mist.png`*) | `stone_candi` + `mossy_temple` | Gua tebing pemakaman berundak dengan platform batu lift naik-turun. |
| `3-7` | **Karst Rammang-Rammang** | Ekstrem | Tebing Berkabut (`bg_toraja_cliff_mist.png`*) | `stone_candi` + `crumble_plank` | Pilar-pilar batu kapur tinggi sempit di atas kabut jurang dalam. |
| `3-8` | **Puncak Batu Londa** | Ekstrem | Puncak Senja (`bg_toraja_sacred_dusk.png`*) | `stone_candi` + `volcanic_rock` | Jalan setapak tebing sempit saat senja merah dengan serangan udara beruntun. |
| `3-9` | **Gerbang Rambu Solo** | Ekstrem | Puncak Senja (`bg_toraja_sacred_dusk.png`*) | `volcanic_rock` + `crumble_plank` | Gerbang upacara megah berobor, kombinasi duri & 2 *Elite Guard* penjaga. |
| `3-10` | **Benteng Puncak Toraja** | Bos | Puncak Senja (`bg_toraja_sacred_dusk.png`*) | `stone_candi` + `grass_terracotta` | Puncak Tongkonan agung + **Boss: Panglima Tombak Toraja** (`HP 13`). |

#### Dunia 4 — Pulau Bali (*Made Agung* • Boss: *Ratu Rangda*)
| ID | Nama Stage | Tier | Bioma & Latar (`background_asset`) | Tileset Terrain Utama | Prop & Ciri Khas Stage |
| :---: | :--- | :---: | :--- | :--- | :--- |
| `4-1` | **Pantai Sanur Pagi** | Mudah | Pesisir Pantai (`bg_bali_coastal.png`*) | `sand_beach` + `wood_bridge` | Dermaga kayu & pasir keemasan tepi ombak, musuh `leyak` lompat ritmis. |
| `4-2` | **Pura Tanah Lot** | Mudah | Pesisir Pantai (`bg_bali_coastal.png`*) | `sand_beach` + `stone_candi` | Karang laut berundak dengan Candi Bentar kembar menghadap samudra. |
| `4-3` | **Terasering Subak Ubud** | Sedang | Pura Hijau (`bg_world_bali.png`) | `grass_andesit` + `crumble_plank` | Sawah terasering 4 undakan + pegas bambu menuju kanopi atas kaya koin. |
| `4-4` | **Pura Tampak Siring** | Sedang | Pura Hijau (`bg_world_bali.png`) | `stone_candi` + `mossy_temple` | Kolam suci berbatu ukir + 3 jembatan kayu bertiang & blok `?` api. |
| `4-5` | **Hutan Kera Ubud** | Sulit | Pura Hijau (`bg_world_bali.png`) | `mossy_temple` + `crumble_plank` | Pijakan dahan & batu lumut tinggi + kombinasi `leyak` & `roh_burung`. |
| `4-6` | **Ngarai Ayung Bali** | Sulit | Pura Hijau (`bg_world_bali.png`) | `grass_terracotta` + `wood_bridge` | Ngarai sungai Ayung dengan platform rakit bergerak menyeberangi air deras. |
| `4-7` | **Kaldera Danau Batur** | Ekstrem | Kaldera Agung (`bg_bali_agung_volcano.png`*) | `volcanic_rock` + `stone_candi` | Tebing kaldera hitam + pengawal `cakra_guard` berkecepatan tinggi. |
| `4-8` | **Pura Besakih Senja** | Ekstrem | Kaldera Agung (`bg_bali_agung_volcano.png`*) | `stone_candi` + `lava_surface` | Tangga pura bertingkat di atas kolam bara api & gerbang berobor. |
| `4-9` | **Pura Agung Api** | Ekstrem | Kaldera Agung (`bg_bali_agung_volcano.png`*) | `volcanic_rock` + `lava_surface` | Kuil vulkanik penuh pijakan batu melayang di atas lahar menyala. |
| `4-10` | **Kawah Gunung Agung** | Bos | Kaldera Agung (`bg_bali_agung_volcano.png`*) | `volcanic_rock` + `stone_candi` | Altar kawah Gunung Agung + **Boss: Ratu Rangda** (`HP 14`, bola api ungu + teleportasi). |

#### Dunia 5 — Pulau Kalimantan / Borneo (*Rangga Dayak* • Boss: *Panglima Dayak*)
| ID | Nama Stage | Tier | Bioma & Latar (`background_asset`) | Tileset Terrain Utama | Prop & Ciri Khas Stage |
| :---: | :--- | :---: | :--- | :--- | :--- |
| `5-1` | **Rimba Mahakam** | Mudah | Kampung Dayak (`bg_borneo_village.png`*) | `grass_terracotta` + `wood_bridge` | Rumah Betang tepi sungai, Tameng Talawang, rute aman ramah eksplorasi. |
| `5-2` | **Desa Betang Dayak** | Mudah | Kampung Dayak (`bg_borneo_village.png`*) | `wood_bridge` + `grass_andesit` | Jalur panggung rumah panjang tinggi, rahasia di kolong jembatan kayu. |
| `5-3` | **Hutan Meratus** | Sedang | Kampung Dayak (`bg_borneo_village.png`*) | `mossy_temple` + `crumble_plank` | Hutan pegunungan Meratus dengan pegas bambu & jembatan rapuh bertingkat. |
| `5-4` | **Sungai Kapuas** | Sedang | Sungai Borneo (`bg_world_borneo.png`) | `wood_bridge` + `sand_beach` | Rakit kayu ulin bergerak menyeberangi lebar Sungai Kapuas. |
| `5-5` | **Sungai Barito** | Sulit | Sungai Borneo (`bg_world_borneo.png`) | `crumble_plank` + `wood_bridge` | Rangkaian dermaga sempit + proyektil sumpit `pemburu_rawa` dari dua arah. |
| `5-6` | **Rawa Kutai** | Sulit | Sungai Borneo (`bg_world_borneo.png`) | `mossy_temple` + `crumble_plank` | Rawa berkabut tanpa pijakan panjang, wajib ritme lompat antar-akar & jembatan. |
| `5-7` | **Bukit Raya Kalimantan** | Ekstrem | Ngarai Badai (`bg_borneo_storm_canyon.png`*) | `mossy_temple` + `stone_candi` | Tebing tinggi berlapis kabut + 5 platform bergerak vertikal/horizontal. |
| `5-8` | **Ngarai Muller** | Ekstrem | Ngarai Badai (`bg_borneo_storm_canyon.png`*) | `volcanic_rock` + `crumble_plank` | Jurang batu sempit selebar 4–5 tile dengan `roh_burung` menghadang di udara. |
| `5-9` | **Pegunungan Schwaner** | Ekstrem | Ngarai Badai (`bg_borneo_storm_canyon.png`*) | `stone_candi` + `mossy_temple` | Puncak batu purba berobor dengan penjaga elit bertameng Talawang. |
| `5-10` | **Benteng Rimba Dayak** | Bos | Ngarai Badai (`bg_borneo_storm_canyon.png`*) | `wood_bridge` + `stone_candi` | Benteng kayu ulin + **Boss: Panglima Dayak** (`HP 15`, serbuan tameng Talawang + sumpit api). |

#### Dunia 6 — Pulau Papua (*Wira Papua* • Boss: *Naga Angkara*)
| ID | Nama Stage | Tier | Bioma & Latar (`background_asset`) | Tileset Terrain Utama | Prop & Ciri Khas Stage |
| :---: | :--- | :---: | :--- | :--- | :--- |
| `6-1` | **Lembah Baliem** | Mudah | Lembah Hijau (`bg_world_papua.png`*) | `grass_andesit` + `wood_bridge` | Rumah bundar Honai & Totem Asmat di lembah sejuk berlatar gunung salju. |
| `6-2` | **Desa Honai Dani** | Mudah | Lembah Hijau (`bg_world_papua.png`*) | `grass_terracotta` + `wood_bridge` | Perkampungan terasering Dani + 2 pegas bambu menuju gugusan koin atas. |
| `6-3` | **Rawa Asmat** | Sedang | Lembah Hijau (`bg_world_papua.png`*) | `mossy_temple` + `crumble_plank` | Jembatan kayu rawa di antara totem Asmat + `pemburu_rawa` & `roh_burung`. |
| `6-4` | **Sungai Memberamo** | Sedang | Pesisir & Terumbu (`bg_papua_coastal_reef.png`*) | `sand_beach` + `wood_bridge` | Delta sungai luas & rakit bergerak melintasi arus deras Memberamo. |
| `6-5` | **Teluk Cenderawasih** | Sulit | Pesisir & Terumbu (`bg_papua_coastal_reef.png`*) | `sand_beach` + `crumble_plank` | Gugusan pulau karang tinggi di atas teluk biru dengan platform bergerak. |
| `6-6` | **Ngarai Lorentz** | Sulit | Pesisir & Terumbu (`bg_papua_coastal_reef.png`*) | `mossy_temple` + `stone_candi` | Transisi lembah hutan menuju zona dingin pegunungan, `HP` musuh `2–3`. |
| `6-7` | **Pegunungan Sudirman** | Ekstrem | Puncak Gletser (`bg_papua_glacier_peak.png`*) | `snow_ice` + `stone_candi` | Awal zona bersalju! Pijakan batu es berlapis salju dengan jarak lompatan presisi. |
| `6-8` | **Tebing Jayawijaya** | Ekstrem | Puncak Gletser (`bg_papua_glacier_peak.png`*) | `snow_ice` + `crumble_plank` | Tebing es curam tanpa lantai bawah + rantai `spring_pad` & `roh_burung` cepat. |
| `6-9` | **Gletser Carstensz** | Ekstrem | Puncak Gletser (`bg_papua_glacier_peak.png`*) | `snow_ice` + `volcanic_rock` | Ujian kelayakan puncak Nusantara: platform es bergerak + kombinasi elit 4 suku. |
| `6-10` | **Puncak Jayawijaya** | Bos | Puncak Gletser (`bg_papua_glacier_peak.png`*) | `snow_ice` + `stone_candi` | Altar salju abadi Merah-Putih + **Final Boss: Naga Angkara** (`HP 18`, 2 fase: terbang sembur api & serbu darat). |

### 8.3 Spesifikasi Upgrade Komponen UI (`WorldMap`, `StagePreview`, `Gameplay`)
1. **`LevelNodeTile` (`lib/presentation/widgets/world_level_grid.dart`):**
   - Ganti teks polos level dengan **Badge SVG Kesulitan** (`assets/images/ui/badge_diff_{mudah,sedang,sulit,ekstrem,bos}.svg`, `14×14dp`) + kode warna border per tier (`#22C55E` Mudah, `#F59E0B` Sedang, `#EA580C` Sulit, `#9333EA` Ekstrem, `#EF4444` Bos).
   - Tambahkan micro-pill bioma/mekanik ikon di pojok (mis. ikon gelombang gerak / jembatan retak / bara api / salju) sehingga pemain langsung melihat sebelum bermain bahwa tiap level punya tantangan berbeda!
2. **`StagePreviewSheet` (`lib/presentation/widgets/stage_preview_sheet.dart`):**
   - Tampilkan **Strip Thumbnail Bioma Stage** (`background_asset`) di bagian atas modal + Badge Kesulitan SVG + daftar **Tag Rintangan Aktif** (`Jembatan Rapuh`, `Platform Gerak`, `Lantai Lahar`, `Medan Salju`, `Pegas Bambu`, `Pertarungan Bos`) yang diambil dari data `levels_seed.json`.
3. **`GameplayPainter` & `GameplayScreen`:**
   - Tambahkan mapping rendering tileset baru di `GameplayPainter._drawPlatforms`: `volcanic_rock`, `snow_ice`, `sand_beach`, `mossy_temple`, `lava_surface`, serta gunakan `tile_crumble_plank.png` otomatis ketika `p.crumbling == true`.
   - Tambahkan efek partikel atmosfer halus per bioma (abu/bara tipis di stage vulkanik, serpihan salju di `snow_ice`, kunang-kunang di stage hutan/senja) dan *hazard collision* untuk `lava_surface` (memberikan `hurtHero` + *bounce* ke atas atau respawn checkpoint).

### 8.4 Status Kesiapan Aset & Antrian `image-generator` (Revisi #4)
- **Aset yang Sudah Selesai & Siap Pakai di Workspace:**
  1. `assets/images/bg_world_toraja.png` *(perbaikan sky seam horizontal `y=238..253` agar mulus saat parallax scroll)*
  2. `assets/images/tiles/tile_volcanic_rock.png` (`96×96` RGBA)
  3. `assets/images/tiles/tile_snow_ice.png` (`96×96` RGBA)
  4. `assets/images/tiles/tile_sand_beach.png` (`96×96` RGBA)
  5. `assets/images/tiles/tile_mossy_temple.png` (`96×96` RGBA)
  6. `assets/images/tiles/tile_crumble_plank.png` (`192×32` RGBA transparan)
  7. `assets/images/tiles/tile_lava_surface.png` (`96×96` RGBA)
  8. `assets/images/ui/badge_diff_{mudah,sedang,sulit,ekstrem,bos}.svg` *(5 ikon SVG vektor tajam)*
- **Aset Revisi #4 & #5 yang Telah Diselesaikan & Terhubung ke `levels_seed.json` (60/60 Stage):**
  - *Peningkatan Kualitas Aset Dunia, Boss & Prop:* `bg_world_papua.png`, `card_papua.png`, `card_borneo.png`, `enemies/boss_buto_cakil.png`, `enemies/boss_rangda.png`, `enemies/boss_panglima_dayak.png`, `props/prop_honai.png`, `props/prop_flag_merah_putih.png`, `props/prop_spring_pad.png`, `props/prop_candi_majapahit.png`, `props/prop_bamboo_spikes.png`, `props/prop_temple_torch.png`, serta kompresi `world_map_nusantara.png` (`<= 450KB`).
  - *12 Background Sub-Bioma Baru (Terhubung 100% di `assets/data/levels_seed.json`):* `bg_sumatra_canyon_lake.png`, `bg_sumatra_volcano_dusk.png`, `bg_jawa_majapahit.png`, `bg_jawa_bromo_night.png`, `bg_toraja_cliff_mist.png`, `bg_toraja_sacred_dusk.png`, `bg_bali_coastal.png`, `bg_bali_agung_volcano.png`, `bg_borneo_village.png`, `bg_borneo_storm_canyon.png`, `bg_papua_coastal_reef.png`, `bg_papua_glacier_peak.png`.

---

## 9. Revisi Klien #5 — Konsistensi Total World Map, Card Border & Pause Modal

Menindaklanjuti masukan Bos Alwi (*"dan kenapa word dan card border dan paau ngk konsisten dan ngk senada dengan style desainnya dengan yg lainnya, tolong di fix"*), seluruh sistem border kartu, layar Peta Dunia (`World`), dan Modal Pause (`GameplayPauseModal` beserta modal lain) disatukan ke **satu tata bahasa visual 16-bit Nusantara** yang sama persis dengan **Layar Utama (Home)** dan **HUD Gameplay**:

### 9.1 Sistem Border Kartu & Panel Terpadu (`WoodPlaquePanel`, `NusantaraArtworkFrame`, `NusantaraTactileChip`)
1. **Bingkai Kayu Bevel Ganda (Standar Tunggal Semua Layar):**
   - Seluruh kartu di **Home, World Map, Level Grid, Toko Pustaka, Pusaka Budaya (Codex), Leaderboard, Pengaturan, dan Modal** memakai struktur border identik:
     - **Outline Luar Pixel:** `#1F140E` (`2.2px`) — atau `#FFD54F` (`2.6px`) + pendar emas saat kartu aktif/bos/terpasang.
     - **Rangka Kayu Ukir:** Gradasi 3-tahap `#A35E31` → `#7C4422` → `#4A2511` (`frameThickness: 3.0–5.0dp`) — **tidak pernah hilang** meskipun isi kartu memakai latar gelap `obsidianSurface` (`overrideBg`) atau perkamen (`parchmentLight`/`parchmentEdge`).
     - **Bevel Dalam Krem-Emas:** `#E6C288` (`1.35px`) membingkai area isi kartu/artwork.
2. **Bingkai Potret & Artwork (`NusantaraArtworkFrame`):**
   - Semua potret ksatria, ikon pusaka, ilustrasi Codex, peta Nusantara, banner pulau, dan pratinjau bioma memakai bingkai ganda `#1F140E` (`2.0px`) + `#E6C288` (`1.3px`).
3. **Chip & Tab Selektor (`NusantaraTactileChip` & `ShopTabButton`):**
   - Tab pulau di Peta Dunia, tab Toko Pustaka, filter pulau Codex, dan pemilih ukuran kontrol di Pengaturan memakai chip kayu/emas 3D seragam dengan bibir bayangan bawah (`#1F140E` / `#92400E`).

### 9.2 Perbaikan Konsistensi Layar Peta Dunia (`WorldMapScreen`, `WorldMapInteractivePanel`, `WorldShowcaseAndLevelsPanel`, `LevelNodeTile`)
1. **Latar & Tab Pulau:** Latar belakang shell menyesuaikan `levels.first.backgroundAsset` pulau aktif (fallback ke `world.cardAsset`) dan tab pemilih pulau memakai `NusantaraTactileChip`.
2. **Panel Peta Kepulauan:** Kanvas `world_map_nusantara.png` dibingkai dalam `WoodPlaquePanel` + `NusantaraArtworkFrame` berbevel `#E6C288`; pin pulau diubah dari pill bulat generik menjadi **plakat kayu/emas persegi-membulat 16-bit (`borderRadius: 8`)** ber-outline `#1F140E` dengan lip shadow.
3. **Kartu Level (`LevelNodeTile`) Senada Kartu Home:**
   - Menggantikan kotak hitam bergaris neon SaaS (`#1E1713` + border hijau/ungu polos) dengan **miniatur kartu kayu + perkamen Nusantara**: rangka kayu berbevel `#E6C288`, bidang dalam **perkamen hangat (`#F8E7C0` → `#EBD09C`)** bertinta gelap `#1F140E` saat terbuka (dan kayu gelap *grayscale + opacity 0.72* saat terkunci), pill nomor stage berwarna tier kesulitan ber-outline `#1F140E`, serta `DifficultySvgBadge` + bintang emas.

### 9.3 Perbaikan Modal Pause & Modal Gameplay (`NusantaraModalPanel`, `GameplayPauseModal`, `GameplayVictoryModal`, `GameplayGameOverModal`, `StagePreviewSheet`)
1. **Header Pita Merah + Ornamen Tenun Toraja (`NusantaraFoldedRibbon`):**
   - Memperbaiki cacat lama di mana dua ornamen `toraja_diamond_trim.svg` mengapit tombol vertikal di tengah dialog. Kini **seluruh modal** menampilkan **Pita Merah Berlipat 3D** bertajuk modal (mis. **`Petualangan Dijeda`**) yang diapit ornamen tenun Toraja di **bagian atas bingkai kayu**, persis gaya pita kartu Home dan plakat tengah HUD Gameplay.
2. **Konteks Stage & Ergonomi Horizontal `844×390` pada Pause Modal:**
   - Menampilkan lencana perkamen **`Level X-Y: Nama Stage`** di bawah pita judul agar pemain tahu stage yang sedang dijeda.
   - Susunan tombol horizontal ringkas anti-sempit: CTA utama **`Lanjutkan`** (Hijau 3D lebar penuh), baris 2 kolom **`Ulangi Stage`** (Emas 3D) | **`Suara: Aktif/Mati`** (Kayu 3D), serta **`Keluar ke Peta`** (Merah 3D lebar penuh).
   - Tombol Pause `||` di pojok kanan atas HUD turut diberi bevel sorotan dalam `#FFF8E7` agar serasi dengan seluruh tombol 3D taktil lainnya.

---

## 10. Revisi Klien #6 — Keselarasan UI/UX Peta Dunia & Antrian Regenerasi Tekstur (`WorldMap`, `Borneo`, `Papua`)

Menindaklanjuti Revisi Klien #6 (*"desain ui ux dan tekstur map world dan card papa dan borneo wajib di generate ulang agar senada dan sama stlhnya dengan map world dna crd lainnya"*):

### 10.1 Pembaruan UI/UX World Map (Selesai Diterapkan)
1. **Hilangkan Kotak Belang Lautan & Ruang Kosong (`WorldMapInteractivePanel`):**
   - `NusantaraColors.mapOceanBase` (`#089CC0`) dan `mapOceanDeep` (`#0B9BBE`) disesuaikan dengan warna piksel tepi aktual `world_map_nusantara.png`, dilengkapi `_NusantaraOceanRipplePainter` (riak ombak pixel 16-bit) serta *soft edge feathering* pada tepi atas/bawah `imageRect` agar lautan menyatu mulus di seluruh rasio layar (`844×390` hingga `1440×900`).
   - Pada mode tinggi (tablet/desktop `maxHeight >= 310–360`), panel kiri menampilkan pita merah **`NusantaraFoldedRibbon`** (`Peta Kepulauan Nusantara`) di atas dan kartu perkamen **Ksatria Ikonik Pulau Aktif** (`hero_*_portrait.png`, suku, jumlah stage terbuka) di bawah peta.
   - Pin pulau dirampingkan dengan titik jangkar berkilau agar tidak menutupi landmark pulau di peta.
2. **Showcase Pulau Jernih 2-Zona Ala Home (`WorldShowcaseAndLevelsPanel`):**
   - Menghapus overlay hitam gelap yang sebelumnya menutupi artwork `card_*.png`. Kini `w.cardAsset` ditampilkan **jernih 100%** di sisi kiri dalam `NusantaraArtworkFrame` (berlencana `#1..#6`), bersanding dengan panel perkamen info pulau + bintang + tombol 3D **`Main X-Y`** di kanan.
3. **Kartu Level Terkunci Hangat (`LevelNodeTile`):**
   - Latar terkunci diubah ke nada kayu batu hangat (`#3A2D24`) bersama `grayscaleMatrixFilter` & `Opacity(0.72)` agar menyatu dengan kartu perkamen terbuka.

### 10.2 Spesifikasi Regenerasi Aset PNG yang Terblokir Kuota (`image-generator` HTTP 429)
Berdasarkan inspeksi visual langsung seluruh aset yang ada:
- **`assets/images/card_borneo.png` (`1376×768`):** Versi saat ini pikselnya masih kasar/blocky, Rumah Panjang Betang tampak melayang di atas kanopi pohon, dan belum memiliki panggung foreground tebing rumput-terakota + jembatan kayu + ornamen Dayak (Talawang/Sapundu) yang crisp seperti `card_sumatra.png`, `card_jawa.png`, `card_toraja.png`, dan `card_bali.png`.
- **`assets/images/card_papua.png` (`1376×768`):** Versi saat ini masih memiliki area hutan kiri yang kabur/smudge, Totem Asmat tampak datar tanpa integrasi bayangan tanah, dan belum memiliki panggung foreground tebing rumput-batu + jembatan kayu + tifa/ukiran Papua yang crisp seperti 4 kartu pulau lainnya.
- **`assets/images/world_map_nusantara.png` (`1376×768`):** Perlu regenerasi tekstur laut 16-bit yang lebih kaya (riak ombak & buih pesisir pixel tajam, landmark mini 6 pulau yang seragam ketajamannya, Phinisi & kompas 16-bit, tanpa noise berbintik datar).
- **Status Pemblokiran:** Pemanggilan subagent `image-generator` pada sesi ini ditolak oleh layanan model dengan error **`ResourceExhausted` (HTTP 429)** (*image generation quota exceeded — reset ~3 jam 8 menit*). Ketiga file PNG perlu di-generate ulang segera setelah kuota model image generation kembali tersedia, tanpa mengubah dimensi `1376×768` dan posisi pulau agar koordinat pin tetap presisi.

---

## 11. Revisi Klien #7 — Kejelasan Reward Blok `?` In-Game, Kitab Edukasi Multi-Lembar & Deskripsi Buku Utuh

Menindaklanjuti Revisi Klien #7 dari Bos Alwi (*"perbaiki bagian tanda tanya di game saya tanduk kok kita ngktau apa yg kita dapat, dan saya sudah beli buku edukasii di toka pas saya buka cuma ad jadul nkg ad buka lenavr2 pelrmabr edukasinya tolong fix , dan bagian deksripis buku juag ada ygvterpootng di drama caranya tolong fix"*), berikut spesifikasi lengkap UI/UX dan daftar aset visual yang **wajib diterapkan** oleh tim engineer berikutnya:

### 11.1 Perbaikan Blok Tanda Tanya (`?`) In-Game (`GameEngine`, `SpriteAtlas`, `GameplayPainter`, `GameplayScreen`)
Masalah sebelumnya: saat hero menyundul blok `?` (`_onBlockHitFromBelow`), `mystery_fire` dan `mystery_heart` hanya mengubah angka state tanpa memunculkan ikon/teks hadiah keluar dari blok, blok yang sudah disundul masih memakai gambar `?` yang sama (hanya digelapkan), dan `heart_pixel.png` belum dimuat ke `SpriteAtlas`.

1. **Sprite Blok Terpakai Tanpa Tanda `?` (`assets/images/tiles/tile_mystery_used.png` — `96×96` RGBA):**
   - `SpriteAtlas.loadForLevel` wajib memuat `assets/images/tiles/tile_mystery_used.png`, `assets/images/props/heart_pixel.png`, dan `assets/images/props/mystery_sparkle.png`.
   - Pada `GameplayPainter._drawBlocks`, saat `b.used == true` dan `b.type.startsWith('mystery')`, **wajib** merender `tile_mystery_used.png` (blok perunggu berpaku sudut polos tanpa tanda `?`), bukan mewarnai ulang `tile_mystery_block.png`.
2. **Pop-Out Ikon Hadiah + Pendar Cahaya + Lencana Teks Melayang (`FloatingRewardEntity`):**
   - Setiap kali `_onBlockHitFromBelow(b)` memicu hadiah pada blok `?` yang belum terpakai, engine wajib memunculkan **Pop-Out Hadiah Visual** dari bagian atas blok (`b.x + b.size / 2`, `b.y - 8`) yang meluncur naik sejauh `~56px` selama `1.25 detik` (*ease-out*) diiringi pendar `mystery_sparkle.png`:
     - **`mystery_coin`:** Merender `coin_gold.png` (`30×30px`) + teks ber-outline gelap (`#1F140E`, `2.5px`): **`+1 KOIN (+100)`** berwarna emas `#FFD54F`.
     - **`mystery_fire`:** Merender `fire_orb.png` (`34×34px`) + teks ber-outline gelap (`#1F140E`, `2.5px`): **`API PUSAKA AKTIF!`** berwarna jingga api `#FF8A3D`.
     - **`mystery_heart`:** Merender `heart_pixel.png` (`32×32px`) + teks ber-outline gelap (`#1F140E`, `2.5px`): **`+1 HATI PULIH!`** (atau **`HATI PENUH (+150)`** bila `hp == maxHp`) berwarna merah cerah `#FF6B6B`.
3. **Mini Toast HUD Non-Blocking (`GameplayScreen`):**
   - Khusus saat memperoleh power-up `mystery_fire` atau `mystery_heart`, tampilkan mini-ribbon notifikasi singkat (`1.8 detik`, `IgnorePointer`) tepat di bawah plakat stage tengah atas:
     - `mystery_fire`: **`Api Pusaka Aktif! Tekan tombol Api untuk menembak`**
     - `mystery_heart`: **`+1 Hati Dipulihkan! Tetap semangat, Ksatria!`**

### 11.2 Perbaikan Deskripsi Buku Terpotong di Toko Pustaka (`PusakaShopCard`, `HeroShopCard`, `ShopScreen`)
Masalah sebelumnya: `GridView.builder` memakai `mainAxisExtent: 178` dan `PusakaShopCard` membatasi deskripsi dengan `maxLines: 2` + `overflow: TextOverflow.ellipsis`, sehingga kalimat deskripsi buku edukasi terpotong `...` di dalam kartu.

1. **Teks Deskripsi 100% Utuh (Anti-Terpotong):**
   - **Hapus** `maxLines: 2` dan `TextOverflow.ellipsis` pada deskripsi di `PusakaShopCard` (serta periksa `HeroShopCard` agar tidak memotong deskripsi).
   - Berikan ruang vertikal yang lega pada tab **Buku Edukasi** (`mainAxisExtent: 256` pada `844×390` / `238` pada layar lebar, atau tinggi adaptif yang menampung judul `maxLines: 2`, badge jumlah lembar, seluruh paragraf `item.description` dengan `lineHeight: 1.38`, dan tombol CTA `44dp`) sehingga **nol teks terpotong `...` dan nol `RenderFlex overflow`**.
2. **Sampul Buku Koleksi 16-Bit & Badge Jumlah Lembar:**
   - Perbarui `icon_asset` 4 buku di `assets/data/catalog_seed.json` (dan pastikan database lokal menyegarkan `icon_asset` saat seed update) ke 4 sampul buku pixel baru:
     - `buku_arsitektur_sumatra` → `assets/images/ui/book_cover_sumatra.png`
     - `buku_hikayat_majapahit` → `assets/images/ui/book_cover_majapahit.png`
     - `buku_ukiran_toraja` → `assets/images/ui/book_cover_toraja.png`
     - `buku_subak_timur` → `assets/images/ui/book_cover_timur.png`
   - Tampilkan pill lencana di bawah harga/status buku: **`4 Lembar Edukasi`** (dengan warna emas/perkamen kontras tinggi).
   - Tombol pada kartu buku yang **sudah dibeli (`isOwned == true`)** bertuliskan **`Buka & Baca (4 Lembar)`** agar jelas bahwa buku dapat dibuka lembar demi lembar.

### 11.3 Kitab Edukasi Multi-Lembar Interaktif (`NusantaraBookReaderDialog`)
Masalah sebelumnya: `showBookReaderDialog` di `lib/presentation/widgets/shop_widgets.dart` hanya menampilkan modal kecil berisi judul, ikon, dan 1 kalimat `book.description` tanpa halaman bacaan edukasi.

1. **Arsitektur Modal Kitab Terbuka Nusantara (`maxWidth: 740`, tinggi adaptif hingga `88%` viewport `844×390`):**
   - Memakai bingkai kayu ukir `NusantaraModalPanel` / `WoodPlaquePanel` + header pita merah **`NusantaraFoldedRibbon`** (`book.name`) dengan lencana **`Lembar X / 4`** di kanan header.
2. **Komposisi 2-Halaman Terbuka (*Open-Book Spread* pada lebar `>= 540dp`, 1-kolom scrollable pada layar sempit):**
   - **Halaman Kiri (`~38%` lebar, latar perkamen `#EAD2AC`):**
     - `NusantaraArtworkFrame` menampilkan ilustrasi pixel khusus per lembar (mis. sampul buku pada Lembar 1, lalu `prop_rumah_gadang.png`, `prop_jam_gadang.png`, `card_sumatra.png` pada lembar berikutnya).
     - Pill bab warna merah pita/kayu: **`Lembar 1: Filosofi Atap Gonjong`**.
     - Kotak **`Tahukah Kamu?`** (*funFact*) berbingkai `#7C4422` tipis berisi fakta singkat yang mudah diingat pelajar.
   - **Jilid Tengah (*Book Spine*):**
     - Merender `assets/images/ui/book_spine_ornament.svg` (`24dp` lebar) sebagai pemisah jilid kiri-kanan bergaya pita merah Nusantara.
   - **Halaman Kanan (`~62%` lebar, latar perkamen hangat `#F8E7C0`):**
     - Judul Lembar (`Fredoka`, `#1F140E`, `17–19sp`), garis pembatas `assets/images/ui/book_chapter_divider.svg`, dan isi materi edukatif lengkap (**2–3 paragraf kaya informasi budaya, sejarah, teknik tradisional, & kearifan lokal**) di dalam **`SingleChildScrollView`** sehingga **bebas terpotong** pada resolusi `844×390` maupun `1280×800`.
3. **Navigasi Antar-Lembar & Konten Wajib 4 Buku × 4 Lembar (`16 Lembar Edukasi`):**
   - Footer kitab memuat:
     - Tombol 3D **`< Sebelumnya`** (disabled di Lembar 1)
     - Pil nomor halaman interaktif **`1` `2` `3` `4`** yang dapat diketuk langsung (lembar aktif disorot emas `#FFD54F`)
     - Tombol 3D **`Berikutnya >`** (berubah menjadi **`Selesai & Tutup`** di Lembar 4)
   - Transisi antar lembar memakai `AnimatedSwitcher` (`200ms`) + `audio.playSfx('sfx_click.wav')`.
   - Keempat buku (`buku_arsitektur_sumatra`, `buku_hikayat_majapahit`, `buku_ukiran_toraja`, `buku_subak_timur`) wajib memiliki **4 lembar edukasi terstruktur masing-masing** (mis. melalui data `book_pages.dart` atau JSON seed) — dilarang hanya mengulang `book.description`!

### 11.4 Daftar Aset Visual Baru Revisi #7 (Sudah Tersedia & Siap Dipasang)
Catatan Model: Pada sesi ini pemanggilan subagent `image-generator` mengalami limit kuota layanan (`RESOURCE_EXHAUSTED` HTTP 429 — reset ~2 jam 30 menit). Agar tim engineer tidak terblokir, seluruh aset pixel-art 16-bit & SVG di bawah ini telah dibuat dengan kerajinan pixel deterministik + komposisi *nearest-neighbor* dari aset studio yang sudah terverifikasi, bersih RGBA transparan, dan siap langsung dipakai:

| Aset Baru | Path File | Ukuran & Format | Kegunaan |
| :--- | :--- | :---: | :--- |
| **Blok `?` Sudah Terpakai** | `assets/images/tiles/tile_mystery_used.png` | `96×96` PNG RGBA | Mengganti `tile_mystery_block.png` setelah blok `?` disundul (`b.used == true`) |
| **Pendar Bintang Hadiah `?`** | `assets/images/props/mystery_sparkle.png` | `64×64` PNG RGBA | Aura kilau di belakang ikon Koin / Bola Api / Hati yang meluncur keluar dari blok `?` |
| **Sampul Buku Sumatra** | `assets/images/ui/book_cover_sumatra.png` | `128×128` PNG RGBA | Sampul koleksi `buku_arsitektur_sumatra` di Toko & Lembar 1 Reader |
| **Sampul Buku Majapahit** | `assets/images/ui/book_cover_majapahit.png` | `128×128` PNG RGBA | Sampul koleksi `buku_hikayat_majapahit` di Toko & Lembar 1 Reader |
| **Sampul Buku Toraja** | `assets/images/ui/book_cover_toraja.png` | `128×128` PNG RGBA | Sampul koleksi `buku_ukiran_toraja` di Toko & Lembar 1 Reader |
| **Sampul Buku Timur** | `assets/images/ui/book_cover_timur.png` | `128×128` PNG RGBA | Sampul koleksi `buku_subak_timur` di Toko & Lembar 1 Reader |
| **Ornamen Jilid Kitab** | `assets/images/ui/book_spine_ornament.svg` | `32×160` SVG | Pita pembatas jilid tengah pada tampilan 2-halaman Kitab Edukasi |
| **Garis Pembatas Bab Kitab** | `assets/images/ui/book_chapter_divider.svg` | `320×24` SVG | Pembatas dekoratif di antara judul lembar dan isi paragraf bacaan |

---

## 12. Revisi Klien #8 — Perbaikan Ikon & Artwork 3 Menu Utama Home (Anti-Terpotong & HD)

Menindaklanjuti Revisi Klien #8 dari Bos Alwi (*"bagian icon di 3 menu utama terpotong dan dan iconnya kurang jelas , kurang hd"*) beserta lampiran tangkapan layar `docs/client-attachments/landscape-01-home.png` dan 3 file `card_home_*.png`:

### 12.1 Akar Masalah Visual Sebelum Revisi #8
1. **Artwork 3 Kartu Menu Utama Terpotong & Kurang HD:**
   - `card_home_pusaka_budaya.png` sebelumnya berbentuk persegi `320×320` (`1:1`), sementara slot artwork kartu pada layar horizontal (`844×390`) berasio lebar `~1.8:1–2.0:1`, sehingga `BoxFit.cover` memotong mahkota Barong di atas dan bagian bawah kendang/keris/tameng Talawang.
   - `card_home_pilih_pulau.png` dan `card_home_toko_pustaka.png` sebelumnya hanya `320×220` beresolusi rendah/kabur tanpa *safe margin* bawah, sehingga pita merah yang menimpa (`overlap`) memotong buku terbuka, lentera, atap pendopo, serta puncak Pura Meru.
2. **Ikon Pita Merah Kurang Jelas & Kekecilan (`PixelRibbonIcon`):**
   - Tiga file `ribbon_icon_map.png`, `ribbon_icon_book.png`, `ribbon_icon_gunungan.png` belum tersedia di `assets/images/ui/`, sehingga kode jatuh ke grid ASCII `20×18` di `PixelRibbonIcon` yang tampak buram/kasar dan terjepit di dalam tinggi pita (`23–27dp`).

### 12.2 Spesifikasi Perbaikan untuk Tim Engineer (`TitleScreen`, `HomeFeatureCard`, `PixelRibbonIcon`)
1. **Ganti `PixelRibbonIcon` ke Aset PNG HD RGBA Transparan (`lib/presentation/widgets/title_pixel_icons.dart`):**
   - Render gambar PNG HD `256×256` RGBA transparan sesuai `HomeRibbonIconKind`:
     - `HomeRibbonIconKind.map` → `assets/images/ui/ribbon_icon_map.png`
     - `HomeRibbonIconKind.book` → `assets/images/ui/ribbon_icon_book.png`
     - `HomeRibbonIconKind.gunungan` → `assets/images/ui/ribbon_icon_gunungan.png`
   - Gunakan `Image.asset(..., width: size, height: size, fit: BoxFit.contain, filterQuality: FilterQuality.medium, gaplessPlayback: true)`.
   - Pertahankan API `PixelRibbonIcon(kind: ..., size: ...)` agar tidak mematahkan pemanggil lain.
2. **Perbesar & Bebaskan Ikon Pita dari Clipping (`lib/presentation/widgets/title_cards_and_footer.dart`):**
   - Pastikan `Stack` pada pita merah maupun `Stack` utama `HomeFeatureCard` tetap menggunakan `clipBehavior: Clip.none` agar ikon pita dapat menonjol sedikit di atas dan bawah garis pita seperti referensi `Petualangan Nusantara_ Jelajah Indonesia.png`.
   - Perbesar ukuran ikon pita dari `(27 * s).clamp(23.0, 33.0)` menjadi **`(37 * s).clamp(32.0, 44.0)`**, posisikan `left: (2 * s).clamp(1.0, 4.0)`, dan geser padding kiri teks judul pita menjadi **`left: (41 * s).clamp(36.0, 49.0)`** agar judul (`Pilih Pulau`, `Toko Pustaka`, `Pusaka Budaya`) tetap terpusat bersih tanpa menabrak ikon.
3. **Proporsi Slot Artwork & *Safe Framing* Anti-Potong (`HomeFeatureCard`):**
   - Seluruh 3 artwork (`card_home_pilih_pulau.png`, `card_home_toko_pustaka.png`, `card_home_pusaka_budaya.png`) kini berasio seragam **`640×400` (`16:10` lanskap HD)** dengan *safe headroom* di atas dan *safe margin* di bawah.
   - Atur komposisi vertikal kartu menjadi **`flex: 60` (artwork)** : **`flex: 40` (perkamen teks)** dengan `ribbonCenterY = cardBox.maxHeight * 0.59`, `alignment: Alignment.center` (atau `BoxFit.cover` dengan `filterQuality: FilterQuality.medium` dan `cacheWidth: 640`), serta padding atas perkamen `(16 * s).clamp(12.0, 20.0)` agar:
     - Seluruh puncak Pura Meru & pulau Bali pada *Pilih Pulau*, atap + rak + buku terbuka + lentera pada *Toko Pustaka*, serta mahkota Barong + kendang + keris + tameng Talawang pada *Pusaka Budaya* **tampil 100% utuh, HD, dan tidak terpotong di `844×390`, `1024×768`, maupun `1280×800`**.
4. **Precache Aset Baru (`lib/presentation/screens/title_screen.dart`):**
   - Tambahkan `ribbon_icon_map.png`, `ribbon_icon_book.png`, dan `ribbon_icon_gunungan.png` ke daftar `_staticPrecachePaths` agar langsung muncul tajam sejak frame pertama.

### 12.3 Daftar Aset Visual Revisi #8 (`assets/images/ui/`)
| Aset | Path File | Ukuran & Format | Kegunaan |
| :--- | :--- | :---: | :--- |
| **Artwork Kartu Pilih Pulau** | `assets/images/ui/card_home_pilih_pulau.png` | `640×400` PNG | Artwork HD 16:10 lanskap pulau & Pura Meru anti-terpotong |
| **Artwork Kartu Toko Pustaka** | `assets/images/ui/card_home_toko_pustaka.png` | `640×400` PNG | Artwork HD 16:10 lanskap pendopo pustaka, buku terbuka & lentera anti-terpotong |
| **Artwork Kartu Pusaka Budaya** | `assets/images/ui/card_home_pusaka_budaya.png` | `640×400` PNG | Artwork HD 16:10 lanskap kendang, Barong, keris & Talawang anti-terpotong |
| **Ikon Pita Pilih Pulau** | `assets/images/ui/ribbon_icon_map.png` | `256×256` PNG RGBA | Ikon peta Nusantara & pin merah tajam berlatar transparan |
| **Ikon Pita Toko Pustaka** | `assets/images/ui/ribbon_icon_book.png` | `256×256` PNG RGBA | Ikon buku edukasi terbuka tajam berlatar transparan |
| **Ikon Pita Pusaka Budaya** | `assets/images/ui/ribbon_icon_gunungan.png` | `256×256` PNG RGBA | Ikon Gunungan Wayang emas tajam berlatar transparan |



