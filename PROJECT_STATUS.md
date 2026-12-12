# PROJECT STATUS — TANAH TERKUTUK
Terakhir diperbarui: 12 Desember 2026.

## Milestone
- [x] M1 Fondasi + Blockout Wanasetra — struktur folder GDD 11.1, third-person controller, kamera yaw/pitch, joystick virtual + tombol LARI/PERIKSA, 5 bangunan, hutan kecil, collision, HUD. Uji otomatis lulus.
- [x] M2 Build APK Android — toolchain (JDK 17, Android SDK, template Godot 4.7.2), APK debug arm64, landscape terverifikasi di manifest, tanda tangan valid.
- [x] Visual Overhaul tahap 1 — tekstur PBR CC0 Poly Haven, Arka model manusia rigged CC0 Quaternius (24 animasi), langit senja, kabut, tonemap/glow, audio ambience malam prosedural, detail bangunan, papan nama, interior warung, kerusakan Rumah Kosong. Profiling: shadow caster 443 -> 24, MSAA mati.
- [ ] Uji di Redmi 13 fisik (FPS asli, kenyamanan kontrol) — menunggu pemilik.
- [x] M3 Sistem inti — investigasi 6 titik bukti, dialog NPC Satria, inventory, jurnal, quest, save/load terintegrasi dan teruji (23/23 + 27/27). Papan investigasi belum.
- [ ] M4 Konten Prototype 0.1 — 3 NPC, 1 kasus, 10 bukti, 1 encounter supernatural, penutup chapter, save/load.
- [ ] M5 Optimasi & preset grafis Low/Medium/High setelah uji perangkat.

## Keputusan terkunci
Godot 4.x/GDScript, Android dulu, third-person, single-player, region-based open world, bahasa Indonesia, 30 FPS, landscape paksa, perangkat target Redmi 13, bangunan kelima Wanasetra = Puskesmas Tua, encounter Wanasetra Kuntilanak/Genderuwo (Kuyang=Kalimantan, Leak=Bali).

## TBD
Monetisasi, demo gratis vs berbayar, offline penuh saat rilis, ukuran final Wanasetra, daftar folklore final, model karakter final realistis.
- Milestone B interim diterima Supervisor; final menunggu GLB Meshy dari Project Owner. Pipeline intake+validator siap dan teruji. Milestone A belum dimulai.
- GLB validator QA per kategori selesai dan teruji (PASS Arka CC0, FAIL fixture rusak/tanpa mesh); menunggu GLB Meshy Project Owner untuk Milestone B final.
- GLB validator final hardening selesai teruji; intake kosong dilaporkan INTAKE EMPTY, menunggu GLB Meshy Project Owner.
