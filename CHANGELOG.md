# CHANGELOG
## 2026-12-12
- GDD & PRD v1.1 diterima sebagai dokumen utama.
- Prototype 0.1 Wanasetra: fondasi Godot 4.7.2, controller third-person, kontrol sentuh, blockout 5 bangunan (Rumah Kakek, Balai Desa, Warung, Rumah Kosong, Puskesmas Tua), hutan kecil, koper Kakek interaktif pertama.
- APK debug Android pertama (arm64, landscape paksa, 27,2 MB).
- Major Visual Overhaul tahap 1: PBR CC0, karakter rigged CC0, atmosfer kabut/senja, audio ambience, optimasi shadow/MSAA. APK overhaul 38 MB.
- Repository lokal TANAH-TERKUTUK disusun (dokumentasi + GODOT_PROJECT) untuk diunggah ke GitHub private.

## 12 Desember 2026 — Sistem inti terintegrasi
- Codex: EvidenceLog, Inventory, QuestLog, DialogueRunner, SaveSystem + data kasus/dialog/item, uji sistem 27/27 lulus.
- Lead: GameState autoload, HUD jurnal/inventory/objektif/dialog, tombol SIMPAN/MUAT, NPC Satria Wiranata, 6 titik bukti investigasi, quest kasus Wanasetra.
- Uji integrasi 23/23 lulus; APK sistem inti 38 MB terbuild.

## 12 Desember 2026 — Audit untuk Project Supervisor
- Audit aktual repository vs dokumentasi; laporan di HANDOFF/REPORT_TO_CHATGPT.md. PROJECT_STATUS M3 diperbarui sesuai implementasi.

## 12 Desember 2026 — Milestone B (Meshy Prioritas 1, tahap interim)
- Atap joglo bertingkat Rumah Kakek, vegetasi tropis kelapa+pakis, siluet persiapan Kuntilanak (bukan encounter).
- Paket prompt Meshy siap tempel di DEVELOPMENT/MESHY_PROMPTS.md; akun Meshy belum login, aset GLB asli menunggu akses pemilik.
- Uji 23/23 + 27/27 lulus; profil 1218 node/836 mesh/30 shadow caster. Laporan: HANDOFF/REPORT_MILESTONE_B.md.

## 12 Desember 2026 — Persiapan integrasi GLB Meshy (Milestone B final)
- Folder intake assets/intake_meshy/ + validator tests/validate_glb.gd (muat, AABB/skala, mesh/material/tulang/animasi), teruji pada model Arka CC0: 4 mesh, 7 material, 62 tulang, 24 animasi, 1.87 m.
- Menunggu GLB Meshy asli dari Project Owner; placeholder dipertahankan, encounter tidak dimulai.

## 12 Desember 2026 — Upgrade GLB validator QA
- Validator per kategori (karakter/makhluk/bangunan/vegetasi/umum) dengan konfigurasi data/validation/glb_rules.json, laporan PASS/FAIL + alasan + rekomendasi, kegagalan tidak menghentikan aset lain.
- Teruji: Arka CC0 PASS; fixture rusak dan tanpa-mesh FAIL dengan alasan jelas (1/3 PASS satu jalan). Regresi 23/23 + 27/27 lulus. Laporan: HANDOFF/REPORT_GLB_VALIDATOR.md.

## 12 Desember 2026 — Final hardening GLB validator
- INTAKE EMPTY ≠ ALL PASS; hitung geometri nyata; verifikasi rig mesh-skeleton; ERROR konfigurasi untuk rules hilang/rusak/tidak lengkap; fixture root-mesh dan mesh-tanpa-geometri. Teruji 2/5 PASS satu jalan + regresi 23/23 dan 27/27.
