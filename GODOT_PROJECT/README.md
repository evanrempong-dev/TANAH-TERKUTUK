# TANAH TERKUTUK — Prototype 0.1: Wanasetra

Game horror investigasi open-world single-player berlatar Nusantara.
Patokan utama: GDD & PRD v1.1 (12 Desember 2026). Engine Godot 4.7.2, GDScript, target Android (Mobile renderer).

## Status milestone
- [x] Milestone 1 — Fondasi + Blockout Wanasetra (12 Des 2026, teruji otomatis)
  - Struktur folder sesuai GDD 11.1, project settings Android landscape, Mobile renderer
  - Arka third-person: jalan/lari, kamera yaw+pitch (drag), joystick virtual, tombol LARI & PERIKSA
  - Blockout: jalan utama + gang, 5 bangunan berlabel (Rumah Kakek, Balai Desa, Warung,
    Rumah Kosong, Puskesmas Tua), hutan kecil, batas area, collision semua bangunan/pohon
  - HUD minimal + indikator FPS
  - Upgrade 3D prosedural: Arka berjaket/ransel + ayunan limbs, tekstur kayu/genteng/tanah/plester/rumput buatan sendiri, beranda, jendela menyala, punden, lentera bercahaya, gerobak, pohon pisang, koper Kakek interaktif pertama (uji 13/13)
- [x] Milestone 2 — Build APK uji Android (12 Des 2026: APK debug 27,2 MiB, arm64, landscape terverifikasi di manifest, tanda tangan valid; belum diuji di Redmi 13 fisik)
- [ ] Milestone 3 — Sistem inti: interaksi/bukti, dialog NPC, inventory, jurnal (FR-04..FR-08)
- [ ] Milestone 4 — Save/load (FR-09), 3 NPC, 1 kasus, 10 bukti, 1 encounter atmosferik
- [ ] Milestone 5 — Optimasi & uji perangkat (target 30 FPS)

## Cara uji otomatis
```
godot --headless --path . -s res://tests/run_tests.gd
```
Kode keluar 0 dan tulisan "SEMUA UJI LULUS" berarti fondasi sehat.

## Kontrol
- Android: joystick kiri bawah untuk jalan, tahan LARI, geser sisi kanan layar untuk kamera, PERIKSA untuk interaksi.
- Desktop uji: WASD jalan, Shift lari, tahan klik kanan + geser untuk kamera, E interaksi.

Catatan: model Arka dan bangunan masih placeholder blockout, bukan aset final.

## Perangkat target (diputuskan 12 Des 2026)
Redmi 13 milik pemilik proyek: Helio G91 Ultra, GPU Mali-G52 MC2, RAM 8 GB (varian Indonesia),
layar 6,79" FHD+ 2460x1080 90 Hz, Android 14/HyperOS, eMMC 5.1.
Anggaran performa mengikuti perangkat ini: FPS dikunci 30 (stabil di atas mulus),
Mobile renderer, lampu dinamis & bayangan real-time dibatasi, tekstur dikompres ETC2/ASTC,
area per region dibatasi agar loading dari eMMC tetap ringan. Preset Low/Medium/High menyusul
setelah uji di perangkat asli.
