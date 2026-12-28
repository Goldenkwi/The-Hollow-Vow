# The Hollow Vow — Kota Bedah

Game aksi 3D dunia terbuka bergaya PS1 low-poly. Jelajahi sekolah bedah tiga lantai dan halaman beku sebagai kesatria kerangka yang bisa memasang bagian tubuh monster.

## Mulai

1. Pasang Godot **4.8 Standard** dan Git LFS. Jalankan `git lfs install` sebelum clone.
2. Clone `https://github.com/Goldenkwi/The-Hollow-Vow.git`.
3. Buka `project.godot` di Godot dan tekan **F5**. Pilih **Jelajahi Sekolah Bedah** atau **Lanjutkan Perjalanan** jika ada simpanan.

Kode dan aset Kota Bedah ada di `versi/3d-kota-bedah/`.

## Tes

```sh
godot --headless --editor --path . --import
godot --headless --path . --script res://tests/run_tests.gd
```
