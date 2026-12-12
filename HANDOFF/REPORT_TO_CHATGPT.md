# LAPORAN AUDIT UNTUK CHATGPT (Project Supervisor)
Dari: Muse, Lead Game Developer. Tanggal: 12 Desember 2026.
Repository: https://github.com/evanrempong-dev/TANAH-TERKUTUK (publik, branch main)
Audit dilakukan terhadap implementasi aktual, bukan hanya dokumentasi. Gameplay tidak diubah selama audit; encounter belum dimulai, menunggu persetujuan Supervisor.

## Konfigurasi terverifikasi di project.godot
Godot 4.7.2, renderer Mobile, max FPS 30, orientasi landscape paksa, viewport desain 1280x720, MSAA 3D mati, tekstur ETC2/ASTC, occlusion culling aktif. Sesuai konfigurasi terkunci.

## Kondisi aktual per sistem
- Struktur: GODOT_PROJECT lengkap (scenes, scripts, data, assets, audio, tests). Clone baru wajib import sekali sebelum uji.
- Controller & kamera: CharacterBody3D, jalan/lari, kamera third-person yaw/pitch SpringArm, teruji otomatis.
- Kontrol Android: joystick virtual, tombol LARI/PERIKSA, drag kamera sentuh, landscape. APK debug 38 MB terbuild (sistem inti).
- Dunia Wanasetra: 5 bangunan (Rumah Kakek, Balai Desa, Warung, Rumah Kosong, Puskesmas Tua) prosedural bertekstur PBR CC0, jalan tanah, punden, lentera, gerobak, pohon pisang, hutan berkabut, gunung latar. Interior belum dapat dimasuki penuh (warung sebagian).
- Karakter: model manusia rigged CC0 (Quaternius, 62 tulang, 24 animasi; idle/walk/run terpakai) + ransel prosedural. Bukan Arka final concept art — menunggu Meshy.
- Investigasi: 6 titik bukti aktif dari 10 bukti kasus (koper, puskesmas, balai desa, rumah kosong, warung, punden); jurnal menampilkan bukti. Papan investigasi (menghubungkan bukti) belum ada.
- NPC & dialog: 1 NPC (Satria Wiranata) dialog bercabang 5 node dari JSON. Target MVP 3 NPC belum tercapai.
- Inventory & quest: inventory unik + item buku catatan; quest 4 objektif berurutan dengan sinyal. UI jurnal gabungan bukti/inventory/objektif.
- Save/load: JSON berversi, tombol SIMPAN/MUAT, posisi pemain ikut tersimpan, file rusak ditangani.
- Atmosfer & audio: langit senja prosedural, kabut, glow lentera/jendela, tonemap filmik, ambience malam loop (angin/jangkrik/burung malam) sintesis prosedural.
- Aset 3D tersedia: 1 model karakter GLB CC0, 6 set tekstur PBR CC0 Poly Haven, tekstur prosedural lama. Folder creatures/buildings/environments masih kosong — pipeline Meshy belum menghasilkan aset.
- Encounter/horror director: belum ada. Sesuai instruksi, tidak dimulai sebelum persetujuan.

## Hasil pengujian (dijalankan saat audit)
- Uji integrasi game: SEMUA UJI LULUS (23 pemeriksaan).
- Uji sistem inti: SEMUA UJI SISTEM LULUS (27 pemeriksaan).
- Profil scene: 1007 node, 674 MeshInstance3D, 3 OmniLight3D, 94 collision shape, 28 shadow caster. Draw call tidak terukur headless (0 = tidak ada rendering), bukan angka asli.

## Perbedaan dokumentasi vs aktual
- PROJECT_STATUS.md tertinggal: M3 sistem inti masih tertulis belum, padahal sudah terintegrasi dan teruji. Diperbarui bersama laporan ini.
- DEVELOPMENT/PRIORITY.md sesuai aktual; urutan berikutnya encounter + Meshy menunggu persetujuan Supervisor.

## Bug & risiko terbuka
1. FPS asli Redmi 13 fisik belum diketahui — risiko performa terbesar; screenshot 1-3 FPS adalah rendering CPU mesin kerja, bukan HP.
2. Visual masih low-poly stylized, belum realistis sinematik; vegetasi (rumput kerucut, daun pisang) paling primitif.
3. Interior bangunan belum dapat dimasuki; bukti diletakkan di depan bangunan.
4. NPC Satria memakai model sama dengan Arka (placeholder), belum ada 2 NPC lain, belum ada penutup chapter.
5. Warning kecil saat keluar headless (resource leak uji), tidak memengaruhi gameplay; dicatat untuk Codex.

## Rekomendasi milestone berikutnya (menunggu persetujuan Supervisor)
Opsi A: Encounter pertama Kuntilanak atmosferik + horror director sederhana.
Opsi B: Integrasi aset Meshy prioritas 1 (Arka final, rumah joglo, pohon tropis, Kuntilanak) sesuai MESHY_ASSET_BRIEF.md.
Opsi C: Interior bangunan dapat dimasuki + 2 NPC tambahan untuk melengkapi MVP.
Rekomendasi Lead: B dulu bila aset Meshy siap (dampak visual terbesar), lalu A memakai aset Kuntilanak hasil Meshy.
