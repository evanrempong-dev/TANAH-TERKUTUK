# DAFTAR PEKERJAAN PRIORITAS — Lead Developer
Disusun 12 Desember 2026 setelah audit repository.

## Audit ringkas
- Repository publik, 70 file, branch main. GODOT_PROJECT lengkap; clone baru wajib `--import` sekali sebelum uji (cache .godot tidak ikut repo).
- Uji otomatis 13/13 lulus setelah import. Sistem yang sudah jalan: controller, kamera, kontrol sentuh, interaksi dasar, atmosfer, audio ambience.
- Folder sistem masih kosong: investigation, inventory, dialogue, save_system, horror, world.
- Belum ada: NPC, dialog, inventory, jurnal, quest, save/load, encounter, interior dapat dimasuki.

## Urutan kerja
1. [Codex] Sistem inti mandiri: EvidenceLog, Inventory, QuestLog, DialogueRunner, SaveSystem + data kasus/dialog/item + uji unit.
2. [Lead] Integrasi sistem ke game: GameState, HUD jurnal/inventory, objektif, NPC Satria + dialog, bukti tersebar di desa, save/load dari menu.
3. [Lead] Encounter pertama Kuntilanak/Genderuwo (atmosferik, bukan jumpscare) + horror director sederhana.
4. [Meshy] Aset prioritas 1 sesuai MESHY_ASSET_BRIEF.md; integrasi + ukur performa.
5. [Lead+Codex] Optimasi Android: LOD, jarak render, preset grafis; uji Redmi 13 fisik (FPS).
6. Penutup chapter Prototype 0.1 + APK baru + push repository.

Pembagian file: Codex hanya scripts sistem + data + tests/test_systems.gd; Lead memegang scenes, player, HUD, dunia, integrasi. Tidak ada dua AI mengedit file yang sama bersamaan.
