---
name: kantor-ui-craft
description: Standar Principal UI/UX Design & Creative Direction 100% kelas studio & startup global (Apple, Linear, Stripe, Nintendo, Supercell) untuk Web, Apps, Web Game, & Mobile Game pada Lantai 1.
---

# Kantor UI/UX Craft — Standar Desain Flagship 100% (`Lantai 1`)

Tujuan skill ini memastikan setiap produk (**Website, SaaS, Web App, Mobile App, Web Game, & Mobile Game**) dirancang dengan **kreativitas penuh tanpa batasan kaku**, sekaligus tetap kokoh di tata letak, hierarki visual, tipografi, interaksi nyata, responsivitas multi-layar, dan bebas bug runtime.

## 0. Wajib Baca 100% Brief & Lampiran Referensi Klien (`docs/client-attachments/`)
- **Iyan, Winda, Alif, Iwar, dan Adi WAJIB memanggil `read_file` langsung pada seluruh lampiran klien** sebelum merancang, coding, atau mengaudit.
- Tangkap komposisi layar, mood, palet, HUD, mekanik, dan flow klien **100%** — dilarang menurunkan standar atau memotong ide kreatif klien.

---

## 1. Filosofi Desain 100% Bebas Kreatif vs "AI Slop" (Anti Kotak Monoton!)
Gunakan kreativitas penuh sesuai karakter brand/produk klien. **Yang dilarang keras hanyalah kemalasan visual ("AI Slop"):**
1. **Dilarang Menumpuk Kotak Monoton di Semua Halaman:** Jangan membungkus semua menu dengan pola kartu/panel identik yang membosankan (baik kotak form putih kantor maupun kotak panel game yang diulang-ulang di setiap tab). Setiap layar punya ritme, fokus, & komposisi sesuai perannya.
2. **Dilarang Penuh Teks & Pill Sesak:** Beri *breathing room* / ruang bernapas nyaman, pisahkan hirarki H1/subjudul/body dengan kontras ukuran & bobot tajam, jaga padding & jarak seimbang.
3. **Dilarang Hanya Rapi di Beranda:** Kualitas visual, tipografi, konsistensi warna, & kehalusan interaksi wajib sama matangnya di **Halaman Dalam, Auth, Dashboard, Form, Modal, Settings, Empty State, & Error State**.
4. **Dilarang Blokir Loading di Safari/Web:** Transisi halus (`200ms ease`), micro-interactions nyata, dan **DILARANG `await audio.playBgm(...)` sebelum loading selesai (`_loading = false`)** agar preview Safari & Chrome tidak pernah macet.

---

## 2. Mode Website, SaaS, Marketplace & Web App
Berikan identitas visual berkarakter kuat (editorial, arsitektural, sleek dark, warm luxury, atau modern clean sesuai brief — bebas dari template klise 3 kartu putih simetris):
- **Tipografi & Hierarki Tajam:** Gunakan webfont/font bundling yang cocok dengan karakter brand + angka `tabular-nums` untuk data/harga/metrik.
- **Konsistensi End-to-End:**
  - Navbar desktop 1 baris bersih (`whitespace-nowrap`), navigasi mobile nyaman (`>= 44x44px`).
  - Setiap `<input>`, `<select>`, `<textarea>` wajib memiliki `<label>` eksplisit di atas field, tinggi seragam, custom `<select>` (`appearance-none` + ikon chevron SVG), modal nyaman di HP (`390px`), dan tabel desktop beradaptasi menjadi tampilan card yang rapi di mobile (`zero horizontal overflow`).
  - Lengkapi dengan aset visual nyata (foto/ilustrasi produk, SVG ikon konsisten Lucide/Heroicons — bukan emoji mentah atau kotak placeholder berulang).

---

## 3. Mode Game (Web Game & Mobile Game `Flutter`/`Expo`/Canvas)
Rancang agar tampil **100% layaknya game studio berkelas di Play Store / Steam / Nintendo / Supercell**, bebas berkreasi membangun dunia, UI tematik, dan efek atmosfer sesuai tema game:
- **Title Screen:** Visual penuh panggung game + emblem/logo berkarakter + animasi hidup + CTA jelas tanpa menutup pemandangan dengan kotak form putih kantor.
- **Peta Dunia / Seleksi Stage (`World Map`):** Tampilkan eksplorasi peta/jalur berkarakter (bukan daftar `ListView` + `SearchBar` + `FilterChip` ala aplikasi admin!).
- **Toko / Koleksi / Peringkat / Pengaturan:** Setiap layar memiliki pengalaman visual khas game (showcase, galeri artwork, podium/ranking tematik, kartu terkunci pakai grayscale + opacity — jangan pakai `BlendMode.srcATop` yang menimpa gambar jadi kotak abu-abu polos!).
- **Gameplay HUD & Visual In-Game:** HUD ringkas & responsif agar arena bermain tetap lega. Karakter, musuh, bos, properti dunia, dan latar belakang menggunakan artwork/sprite PNG transparan & berkualitas hasil `image-generator` **sebanyak yang benar-benar dibutuhkan dunia game tersebut** (dilarang mengganti karakter/musuh dengan kotak `drawRect` polos).
- **Audio & Fisika Nyata:** Generate & sambungkan SFX/BGM nyata via `python3 /opt/homebrew/var/www/kantor-ai/storage/kantor-ai/tools/generate_game_audio.py --out assets/audio` (`AudioService`), terapkan non-blocking BGM di Web/Safari, serta aktifkan fisika/gravitasi/kolisi pada **seluruh musuh & bos**.

---

## 4. Standar Teknikal Mobile (`Flutter` / `Expo`)
- Theme tokens terpusat, **bundel font `.ttf` lokal di `assets/fonts/`** agar 100% aman saat offline (tanpa error `GoogleFonts`), `SafeArea`, `OrientationBuilder` / `LayoutBuilder` agar mulus di Portrait (`390x844`) & Landscape (`844x390`), 4 UI states (*Loading*, *Empty + CTA*, *Error + Retry*, *Success*), dan file terstruktur bersih (`< 450` baris/file).
- Android: `android:label="<Nama Aplikasi Resmi>"`, `mipmap-*/ic_launcher.png` penuh 100% kanvas (bukan ikon default Flutter), `INTERNET` + `usesCleartextTraffic="true"` bila memakai API lokal/HTTP.
- **Flutter Web Build Wajib:** Selalu uji dan build dengan `flutter analyze && flutter test --no-pub --timeout 30s && flutter build web --release --no-web-resources-cdn` agar CanvasKit dimuat lokal tanpa hang di `gstatic.com` pada Safari/Chrome.

---

## 5. Standar Audit Menyeluruh Adi (UI/UX + Fungsional + Performa Live)
Sebelum memberi verdict, **Adi** wajib mengaudit UI/UX keseluruhan, fungsi, dan build nyata:
- **Web / Fullstack / Flutter Web:** `node /opt/homebrew/var/www/kantor-ai/storage/kantor-ai/tools/audit_ui_fast.mjs --workspace .`
- **Mobile (`Flutter` / `Expo`):** `node /opt/homebrew/var/www/kantor-ai/storage/kantor-ai/tools/audit_mobile_fast.mjs --workspace .`
- **Inspeksi Wajib (`read_file`):** Periksa `docs/audit-ui/summary.json`, `mobile-summary.json`, **SELURUH PNG screenshot browser `docs/audit-ui/*.png`**, dan `docs/client-attachments/*`.
- **LARANGAN KERAS DI AUDIT:**
  - **DILARANG meluluskan proyek jika screenshot browser (`docs/audit-ui/*.png`) kosong, membeku di loading/shimmer, atau memanggil CDN luar yang macet!**
  - **DILARANG hanya mengecek kelengkapan file `.png` aset sambil mengabaikan tata letak layar, variasi komposisi tiap menu, tipografi, spacing, kontras, fisika gameplay, audio nyata, dan log error!**
- **Ambang Kelulusan:** Seluruh aspek (Estetika & Komposisi Keseluruhan, Kreativitas Tanpa Batasan & Tanpa Template Kaku, Fitur Lengkap, Kode Bersih, Responsivitas `390px`/`844x390`/`1024px`/`1440px`, Konsistensi Antarhalaman, & Fungsional/Zero Error Log) wajib mencapai **100% (`10.0 / 10`, `auto_visual_score === 100`, `auto_mobile_score === 100`, zero `auto_issues`, & zero cacat terbuka)**; jika SATU saja aspek belum 100% = **WAJIB `VERDICT: FAIL`** dan wajib diperbaiki hingga 100%!
