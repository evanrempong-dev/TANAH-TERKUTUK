# TECHNICAL NOTES
- Engine Godot 4.7.2 stable, GDScript, Mobile renderer (Compatibility cadangan bila uji perangkat bermasalah).
- Perangkat target Redmi 13: Helio G91 Ultra, Mali-G52 MC2, RAM 8 GB, FHD+ 2460x1080. FPS dikunci 30, landscape paksa (terverifikasi screenOrientation=landscape di manifest APK).
- Optimasi: MSAA mati, shadow atlas positional 1024, directional shadow 2048, occlusion culling aktif, shadow caster dibatasi objek besar (443 -> 24), tekstur ETC2/ASTC, normal/roughness PBR diturunkan ke 512.
- Struktur folder mengikuti GDD 11.1 di dalam GODOT_PROJECT/.
- Aset prosedural: tekstur awal + audio ambience malam dibuat dengan skrip; tekstur PBR final CC0 Poly Haven; karakter CC0 Quaternius.
- Export Android non-Gradle template prebuilt, arm64-v8a saja, package com.tanahterkutuk.prototype, minSdk 24.
- Region streaming: belum diimplementasikan; jangan mulai sebelum satu area kecil stabil (GDD 11.3).
