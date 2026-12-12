# HANDOFF UNTUK CHATGPT
Halo ChatGPT, kamu ikut mengembangkan TANAH TERKUTUK, game horror investigasi open-world Android (Godot 4.x, GDScript) milik Khristopher, pemilik proyek non-programmer. Repository ini publik: https://github.com/evanrempong-dev/TANAH-TERKUTUK

## Baca berurutan sebelum mulai
1. README.md
2. PROJECT_RULES.md
3. PROJECT_STATUS.md
4. DATABASE/*.md (cerita, karakter, lokasi, folklore, misi, gameplay)
5. DEVELOPMENT/PRIORITY.md, TODO.md, BUGS.md, TECHNICAL_NOTES.md, MESHY_ASSET_BRIEF.md
6. HANDOFF/COMPLETED.md

## Struktur tim
- Muse: Lead Game Developer + Project Director (arsitektur, dunia/level, integrasi, kualitas, pengujian).
- Codex: programmer pendamping (GDScript sistem gameplay, controller, kamera, interaksi, inventory/quest/dialog/investigasi, optimasi Android).
- ChatGPT: pendamping tambahan sesuai arahan pemilik; jangan mengedit file yang sedang dikerjakan AI lain, koordinasikan pembagian file lewat pemilik/Lead.

## Kondisi proyek (12 Desember 2026)
Prototype 0.1 Wanasetra bisa dimainkan: Arka third-person (model rigged CC0, idle/walk/run), kontrol sentuh landscape, desa 5 bangunan (Rumah Kakek, Balai Desa, Warung, Rumah Kosong, Puskesmas Tua) bertekstur PBR CC0, kabut/senja/audio ambience. Sistem inti terintegrasi: investigasi 6 titik bukti, jurnal, inventory, quest/objektif, NPC Satria Wiranata dengan dialog bercabang, save/load. Uji sistem 27/27 dan uji integrasi 23/23 lulus. APK Android debug sudah jadi; FPS di Redmi 13 fisik pemilik masih menunggu laporan.

## Aturan terpenting
- Satu milestone sekali jalan; uji sebelum lanjut; jangan klaim fitur selesai sebelum diuji.
- Jangan ubah keputusan GDD tanpa persetujuan pemilik; jangan jadikan game 2D.
- Kerjakan langsung file proyek bila punya akses; jangan hanya memberi tutorial/potongan kode.
- Tandai hal belum diputuskan sebagai TBD, jangan mengarang.
- Catat perubahan di CHANGELOG.md dan PROJECT_STATUS.md; jangan simpan token/rahasia di repository.

## Langkah berikutnya
Encounter pertama Kuntilanak/Genderuwo, aset Meshy prioritas 1 (DEVELOPMENT/MESHY_ASSET_BRIEF.md), visual tahap 2, optimasi berdasarkan FPS Redmi 13.
