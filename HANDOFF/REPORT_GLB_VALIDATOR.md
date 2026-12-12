# LAPORAN UPGRADE GLB VALIDATOR — TANAH TERKUTUK
Lead Developer, 12 Desember 2026. Milestone A/encounter tidak dimulai; gameplay/GDD tidak diubah; placeholder dipertahankan.

## Yang dibangun
- `GODOT_PROJECT/tests/validate_glb.gd` menjadi validator QA per kategori: karakter, makhluk, bangunan, vegetasi, umum (kategori dari pola nama file).
- Konfigurasi terpisah `GODOT_PROJECT/data/validation/glb_rules.json`: wajib mesh/material/skeleton, animasi wajib, rentang tinggi/lebar, toleransi alas per kategori.
- Laporan per file: nama, kategori, mesh, material, tulang, daftar animasi, dimensi X/Y/Z, alas_y, PASS/FAIL, alasan gagal, rekomendasi perbaikan.
- Kegagalan satu aset tidak menghentikan aset lain; kode keluar 1 bila ada FAIL.

## Batas validasi & asumsi (terdokumentasi di konfigurasi)
Skala meter dunia nyata. Karakter tinggi 1,4-2,2 m, skeleton wajib, animasi Idle/Walk/Run wajib, alas ±0,15 m. Makhluk 1,2-3,4 m, alas ±0,6 m (Kuntilanak melayang), skeleton/animasi tidak wajib. Bangunan 2,5-12 m, lebar ≤30 m, alas ±0,25 m. Vegetasi 0,3-15 m, lebar ≤12 m, alas ±0,25 m. Rentang awal ini dapat disesuaikan Supervisor/Owner di JSON tanpa mengubah kode.

## Hasil pengujian (dijalankan nyata)
Contoh PASS:
`[PASS] hoodie_character.glb | kategori=karakter mesh=4 material=7 tulang=62 animasi=24 [...] | dimensi=1.68 x 1.87 x 0.38 m | alas_y=-0.00`
Contoh FAIL (fixture `tests/fixtures/arka_rusak.glb`, file bukan GLB):
`[FAIL] arka_rusak.glb | kategori=karakter mesh=0 ... ALASAN GAGAL: file tidak dapat dimuat sebagai scene GLB; REKOMENDASI: ekspor ulang dari Meshy sebagai GLB...`
Contoh FAIL (fixture `tests/fixtures/pohon_tanpa_mesh.glb`, GLB valid tanpa mesh):
`[FAIL] pohon_tanpa_mesh.glb | kategori=vegetasi ... ALASAN GAGAL: tidak ada mesh; tidak ada material`
Ketiganya diperiksa dalam satu jalan: `RINGKASAN VALIDASI GLB: 1/3 PASS` — membuktikan kegagalan tidak menghentikan pemeriksaan lain.
Regresi: uji integrasi SEMUA UJI LULUS (23/23), uji sistem SEMUA UJI SISTEM LULUS (27/27).

## Kendala
- Intake masih kosong: GLB Meshy asli menunggu Project Owner.
- Fixture rusak memunculkan error loader Godot di log sebelum laporan FAIL (perilaku mesin, laporan tetap jelas).
- Validasi tekstur sebatas keberadaan material; resolusi/kompresi tekstur diperiksa saat integrasi.

## Final Hardening (review Supervisor atas 5d5582f)
1. INTAKE EMPTY dibedakan dari ALL PASS (kode keluar 2, teks eksplisit bukan keberhasilan).
2. Geometri dihitung dari MeshInstance3D yang benar-benar memiliki Mesh bersurface; laporan kegagalan menyebut node vs bergeometri.
3. Rig diverifikasi: Skeleton3D + skin + skeleton path mesh; Arka CC0: RIG 4/4 mesh terhubung.
4. Rules hilang/rusak/tidak lengkap = ERROR KONFIGURASI jelas (kode keluar 3), teruji file hilang dan kategori hilang.
5. Fixture baru: pohon_root_mesh.glb (root MeshInstance3D, PASS) dan pohon_mesh_tanpa_geometri.glb (FAIL node=1 bergeometri=0).
6. Satu jalan 5 file: 2/5 PASS, kegagalan tidak menghentikan aset berikutnya.
7. Regresi ulang: integrasi 23/23 dan sistem 27/27 SEMUA LULUS.
