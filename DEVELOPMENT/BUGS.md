# BUGS
## Terbuka
- FPS di perangkat fisik belum diketahui (angka 1-3 FPS di screenshot adalah render software CPU mesin kerja, bukan HP).
- Vegetasi/pohon masih primitif; karakter masih low-poly stylized, belum realistis sinematik.
- Label papan nama bisa terpotong pada sudut tertentu.
## Sudah diperbaiki
- 2026-12-12: prompt interaksi HUD nil (label belum dibuat) menyebabkan error berulang — diperbaiki, uji 13/13 lulus.
- 2026-12-12: nama class VirtualJoystick bentrok kelas native Godot 4.7 — diganti TanahJoystick.
- 2026-12-12: grup bangunan hanya berisi 1 node — add_to_group dipindah ke root bangunan.
- 2026-12-12: arah hadap badan player terbalik terhadap kamera — rumus yaw diperbaiki.
