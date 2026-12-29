# Ikut mengembangkan Orang Dalam

Semua orang boleh ikut: kode, ide, laporan bug, tulisan dialog, terjemahan, atau model buatan sendiri.

## Menjalankan proyek

Repo ini tidak memuat model 3D dari pihak lain (alasannya di [ASET.md](ASET.md)). Kamu mengambilnya dari game yang sudah dirilis, untuk dipakai di komputermu saja.

1. Pasang [Godot 4.8](https://godotengine.org/download) versi standar.
2. Fork repo ini, lalu clone.
3. Unduh game dari [Releases](../../releases/latest) dan ekstrak.
4. Buat berkas asetnya. Jalankan dari folder repo, dan pakai alamat lengkap:

   Windows (PowerShell):
   ```powershell
   & "C:\alamat\godot.exe" --headless --main-pack "C:\alamat\Orang Dalam.exe" --script "$PWD\alat\siapkan.gd" -- "$PWD\game\aset.pck"
   ```

   Mac:
   ```sh
   /Applications/Godot.app/Contents/MacOS/Godot --headless --main-pack "/Applications/Orang Dalam.app/Contents/Resources/Orang Dalam.pck" --script "$PWD/alat/siapkan.gd" -- "$PWD/game/aset.pck"
   ```

5. Impor proyek sekali: `godot --headless --path game --import`
6. Buka `game/project.godot` di Godot, lalu tekan F5.

Editor bisa menampilkan error merah karena model tidak ada di folder proyek. Itu wajar selama game berjalan saat F5. Jangan unggah `aset.pck`; berkas itu sudah diabaikan Git.

## Tes

Jalankan dari folder `game`:

```sh
godot --headless --script tests/contact.gd
```

Setiap berkas di `game/tests` berdiri sendiri. Jalankan yang berkaitan dengan perubahanmu, dan tambahkan tes untuk aturan baru.

## Mengirim perubahan

1. Buat branch dari `main`.
2. Satu pull request untuk satu perubahan. Jelaskan apa yang berubah dan cara mencobanya. Sertakan gambar kalau tampilannya berubah.
3. Untuk perubahan besar, buka Issue dulu supaya bisa dibahas.

Dengan mengirim perubahan, kamu setuju karyamu dirilis dengan lisensi MIT.

## Pegangan

- Teks di dalam game berbahasa Indonesia, singkat dan jelas.
- Indentasi memakai satu tab. Angka dan aturan ada di `career.gd` dan modulnya, tampilan ada di `main.gd`.
- Uang hanya berpindah lewat `move()`, supaya buku kas selalu cocok.
- Save lama harus tetap bisa dibuka.
- Semua orang, lembaga, dan perusahaan harus fiktif. Jangan memakai nama pejabat, partai, atau kasus nyata.
- Mekanik korupsi tetap abstrak, bukan panduan nyata, dan selalu ada akibatnya. Bermain bersih harus tetap bisa menang.
- Hanya kirim aset buatan sendiri atau yang lisensinya mengizinkan. Sebutkan asalnya.
- Hormati sesama kontributor.
