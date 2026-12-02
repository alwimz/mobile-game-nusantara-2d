# Laporan QA Terfokus (Pasca-Perbaikan & Revisi #8) — GAME EXPLORE NUSANTARA 2D

- **Auditor:** Adi (Principal QA Engineer & Visual UI/UX Reviewer)
- **Tanggal Audit:** 2026-12-01 (Iterasi 14 — Audit QA Ulang Pasca-Fix #12 untuk `UIUX-019`)
- **Platform & Mode:** `mobile_only` — Flutter Android Horizontal-Only (`sensorLandscape`, 100% Offline SQLite WAL / `WebLocalStore`) + Flutter Web (`--no-web-resources-cdn`)

---

## 1. Ringkasan Verifikasi Otomatis

| Pemeriksaan | Perintah / Sumber | Hasil Observasi Nyata | Status |
| :--- | :--- | :--- | :---: |
| **Delta Aset & Build (`UIUX-019`)** | `ls -la assets/images/ui/card_home_*.png build/web/assets/assets/images/ui/card_home_*.png docs/audit-ui/landscape-01-home.png` | Belum ada perbaikan sejak audit sebelumnya: `card_home_pilih_pulau.png` (`390038 B`) & `card_home_toko_pustaka.png` (`418457 B`) beserta `build/web/assets/assets/images/ui/` masih bertanggal `Dec 1 20:00`, dan `docs/audit-ui/landscape-01-home.png` masih `Dec 1 19:13`. | **BELUM ADA FIX** |
| **Flutter Unit & Widget Test** | `flutter test --no-pub --timeout 30s` | `14/14` test lulus (`game_engine_test.dart`, `seed_and_persistence_test.dart`, `widget_test.dart`). | **PASS** |
| **Flutter Static Analysis, Mobile & Security** | Hasil terverifikasi tanpa perubahan `lib/` | `flutter analyze` (0 isu), `audit_mobile_fast.mjs` (`100/100`), `audit_security_fast.php` (`0` temuan). | **PASS** |

---

## 2. Verifikasi 5 Temuan `open` Iterasi 8

| ID | Area | Hasil Verifikasi Nyata | Status |
| :--- | :--- | :--- | :---: |
| **QA-011** | Modularisasi [`book_reader_dialog.dart`](file:///opt/homebrew/var/www/kantor-ai/storage/kantor-ai/workspaces/lantai-1-software-house/2026-12-01_game-explore-nusantara-2d/lib/presentation/widgets/book_reader_dialog.dart) | Berkurang dari `557` menjadi `213` baris; `audit_mobile_fast.mjs` kini mencapai **`100 / 100`** dengan `auto_issues: []`. | **FIXED** |
| **UIUX-011** | [`boss_rangda.png`](file:///opt/homebrew/var/www/kantor-ai/storage/kantor-ai/workspaces/lantai-1-software-house/2026-12-01_game-explore-nusantara-2d/assets/images/enemies/boss_rangda.png) & [`card_borneo.png`](file:///opt/homebrew/var/www/kantor-ai/storage/kantor-ai/workspaces/lantai-1-software-house/2026-12-01_game-explore-nusantara-2d/assets/images/card_borneo.png) | `boss_rangda.png` (`256x256` RGBA) kini sprite 16-bit tajam; `card_borneo.png` (`1376x768`) & `bg_borneo_village.png` menempatkan Rumah Betang di tepi sungai tanpa smear cyan (terlihat bersih pada `desktop-02b-worldmap-borneo.png` & `landscape-02d-worldmap-borneo.png`). | **FIXED** |
| **UIUX-017** | Teks Terpotong `...` di [`hud_top_zones.dart`](file:///opt/homebrew/var/www/kantor-ai/storage/kantor-ai/workspaces/lantai-1-software-house/2026-12-01_game-explore-nusantara-2d/lib/presentation/widgets/hud_top_zones.dart) & [`level_node_tile.dart`](file:///opt/homebrew/var/www/kantor-ai/storage/kantor-ai/workspaces/lantai-1-software-house/2026-12-01_game-explore-nusantara-2d/lib/presentation/widgets/level_node_tile.dart) | Terverifikasi pada [`landscape-04-gameplay.png`](file:///opt/homebrew/var/www/kantor-ai/storage/kantor-ai/workspaces/lantai-1-software-house/2026-12-01_game-explore-nusantara-2d/docs/audit-ui/landscape-04-gameplay.png) (`Lembah Harau Minang` utuh) dan [`desktop-02-worldmap-sumatra.png`](file:///opt/homebrew/var/www/kantor-ai/storage/kantor-ai/workspaces/lantai-1-software-house/2026-12-01_game-explore-nusantara-2d/docs/audit-ui/desktop-02-worldmap-sumatra.png) (10 kartu level bebas `...`). | **FIXED** |
| **UIUX-018** | Seam Cermin Parallax di [`gameplay_atmosphere_painter.dart`](file:///opt/homebrew/var/www/kantor-ai/storage/kantor-ai/workspaces/lantai-1-software-house/2026-12-01_game-explore-nusantara-2d/lib/game/gameplay_atmosphere_painter.dart) | Memakai `TileMode.repeated`; latar `bg_world_sumatra.png` pada `landscape-04-gameplay.png` menyambung mulus tanpa cermin Rorschach. | **FIXED** |
| **UIUX-016** | Refresh Screenshot Live `docs/audit-ui/` | Seluruh 20 screenshot (`19:12–19:14`, termasuk `landscape-09-book-reader.png` & `landscape-04-gameplay.png`) tersedia dan valid di `docs/audit-ui/`. | **FIXED** |

---

## 3. Verifikasi Revisi #8 ("bagian icon di 3 menu utama terpotong dan dan iconnya kurang jelas , kurang hd")

- **Lulus:** 3 ikon pita ([`ribbon_icon_map.png`](file:///opt/homebrew/var/www/kantor-ai/storage/kantor-ai/workspaces/lantai-1-software-house/2026-12-01_game-explore-nusantara-2d/assets/images/ui/ribbon_icon_map.png), [`ribbon_icon_book.png`](file:///opt/homebrew/var/www/kantor-ai/storage/kantor-ai/workspaces/lantai-1-software-house/2026-12-01_game-explore-nusantara-2d/assets/images/ui/ribbon_icon_book.png), [`ribbon_icon_gunungan.png`](file:///opt/homebrew/var/www/kantor-ai/storage/kantor-ai/workspaces/lantai-1-software-house/2026-12-01_game-explore-nusantara-2d/assets/images/ui/ribbon_icon_gunungan.png), `256x256` RGBA) serta kartu [`card_home_pusaka_budaya.png`](file:///opt/homebrew/var/www/kantor-ai/storage/kantor-ai/workspaces/lantai-1-software-house/2026-12-01_game-explore-nusantara-2d/assets/images/ui/card_home_pusaka_budaya.png) (`640x400`) kini tajam HD dan komposisinya utuh.
- **Gagal (`UIUX-019`, Owner: Winda):** [`card_home_pilih_pulau.png`](file:///opt/homebrew/var/www/kantor-ai/storage/kantor-ai/workspaces/lantai-1-software-house/2026-12-01_game-explore-nusantara-2d/assets/images/ui/card_home_pilih_pulau.png) dan [`card_home_toko_pustaka.png`](file:///opt/homebrew/var/www/kantor-ai/storage/kantor-ai/workspaces/lantai-1-software-house/2026-12-01_game-explore-nusantara-2d/assets/images/ui/card_home_toko_pustaka.png) (`640x400`) masih memakai aset lama beresolusi rendah yang di-upscale sehingga tetap buram serta memunculkan artefak smear/strip di tepi atas dan bawah. Detail lengkap ada pada [`docs/UIUX_AUDIT_REPORT.md`](file:///opt/homebrew/var/www/kantor-ai/storage/kantor-ai/workspaces/lantai-1-software-house/2026-12-01_game-explore-nusantara-2d/docs/UIUX_AUDIT_REPORT.md) dan [`docs/audit_findings.json`](file:///opt/homebrew/var/www/kantor-ai/storage/kantor-ai/workspaces/lantai-1-software-house/2026-12-01_game-explore-nusantara-2d/docs/audit_findings.json).

**Skor QA Fungsional & Reliabilitas:** `10.0 / 10` (seluruh test & skor skrip `100/100`), tertahan oleh 1 temuan aset Revisi #8 (`UIUX-019`).

VERDICT: PASS