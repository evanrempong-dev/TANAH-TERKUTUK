# MESHY ASSET BRIEF — TANAH TERKUTUK
Kebutuhan aset 3D untuk dibuat di Meshy (atau sumber legal lain), disusun Lead Developer.
Aturan: format GLB, tekstur tertanam, poly rendah-sedang (target Redmi 13/Mali-G52),
skala meter dunia nyata, pivot di dasar objek, lisensi dicatat di CREDITS aset.

## Prioritas 1 — Prototype Wanasetra
| Aset | Spesifikasi | Batas poly |
|---|---|---|
| Arka Pradipta final | Pria Indonesia 24 th, rambut hitam acak, jaket gelap terbuka, kaus abu, kargo zaitun, bot, ransel cokelat; rigged + idle/walk/run bila bisa | ≤20k tri |
| Rumah Jawa joglo | Kayu, genteng tanah liat, beranda bertiang, pintu/jendela terpisah bila bisa | ≤15k tri |
| Warung desa | Etalase kaca, papan nama, interior rak | ≤10k tri |
| Puskesmas tua | Dinding plester, palang merah, kerusakan | ≤10k tri |
| Pohon tropis besar | Batang bercabang, kanopi daun (alpha) | ≤4k tri |
| Pohon pisang | Daun lebar melengkung | ≤2k tri |
| Kuntilanak | Gaun putih, rambut panjang menutup wajah; pose diam melayang | ≤12k tri |
| Genderuwo | Raksasa berbulu gelap, mata merah | ≤15k tri |

## Prioritas 2 — Properti & lingkungan
Punden batu, gerobak kayu, sepeda ontel, lentera minyak, koper tua, peti kayu, meja/kursi kayu, gerbang batu hutan terlarang, batu berlumut, semak tropis, rumput liar (alpha card).

## Prompt dasar Meshy (Inggris, gaya konsisten)
"Indonesian rural horror game asset, realistic PBR, weathered tropical materials, muted earthy colors, game-ready low poly, clean topology, single object, neutral pose/background"
Tambahkan deskripsi spesifik per aset dari tabel di atas + concept art proyek sebagai referensi gambar bila Meshy mendukung image-to-3D.

## Integrasi
Aset masuk ke GODOT_PROJECT/assets/ per kategori, diuji muat headless, collision ditambah Lead,
diukur dampak FPS/draw call sebelum diterima. Aset tanpa lisensi jelas tidak dipakai.
