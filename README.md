# TANAH TERKUTUK
Indonesian Cinematic Open-World Horror Game — Godot 4.x — Android.

Game horror investigasi open-world single-player berlatar Nusantara. Pemain adalah Arka Pradipta, peneliti 24 tahun yang mewarisi koper kakeknya berisi 43 buku catatan, 126 foto, 17 surat, peta Indonesia bertanda merah, dan buku *Catatan Tanah Terlarang*.

Tagline: "Setiap tanah menyimpan sejarah. Setiap sejarah menyimpan dosa."

## Status
Prototype 0.1: Wanasetra — fondasi, blockout desa, visual overhaul tahap 1, dan APK debug Android sudah dibuat dan teruji otomatis (lihat PROJECT_STATUS.md dan DEVELOPMENT/TEST_RESULTS.md). Belum rilis; belum diuji FPS di perangkat fisik target (Redmi 13).

## Struktur
- `GODOT_PROJECT/` — proyek Godot 4.7.2 (GDScript, Mobile renderer, landscape paksa, FPS dikunci 30)
- `DATABASE/` — cerita, karakter, lokasi, folklore, misi, gameplay
- `DEVELOPMENT/` — TODO, bug, catatan teknis, hasil uji
- `HANDOFF/` — serah-terima antar AI/developer (Muse, Claude)

## Menjalankan
Buka `GODOT_PROJECT/project.godot` di Godot 4.x, atau uji otomatis:
```
godot --headless --path GODOT_PROJECT -s res://tests/run_tests.gd
```
Export Android: preset "Android" di `GODOT_PROJECT/export_presets.cfg` (arm64-v8a, package `com.tanahterkutuk.prototype`).

## Aset pihak ketiga
Tekstur PBR CC0 Poly Haven dan model karakter CC0 Quaternius — kredit di `GODOT_PROJECT/assets/textures/pbr/CREDITS.md` dan `GODOT_PROJECT/assets/characters/arka/CREDITS.md`.
