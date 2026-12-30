# ORANG DALAM • Prototipe 3D 0.46

## Mulai bermain di Mac

1. Ekstrak ZIP. Simpan foldernya di lokasi yang bisa ditulis, misalnya Documents.
2. Di Godot Engine standar, pilih Import dan buka game/project.godot. Versi uji 4.8. Tunggu sampai proses impor GLB selesai.
3. Tekan tombol Run Project (segitiga di kanan atas) atau F5. Pada sebagian Mac gunakan Fn + F5. Tidak perlu mengatur main scene.
4. Klik tombol MISI di kiri bawah untuk langsung ke warung, atau jalan ke kiri dan tekan E dekat pintu. Aplikasi Blender tidak perlu dibuka saat bermain.

## Panduan pendek

WASD atau tombol panah untuk jalan. Shift untuk lari. E berinteraksi, P membuka ponsel, gulir (atau + dan −) mengatur zoom, Z melihat seluruh kota, dan Esc membuka menu atau menutup panel. Tombol Ponsel menyediakan perjalanan cepat gratis. Waktu berganti saat melakukan aktivitas.

Kerja di Warung Ibu, lalu di Cetak Rani. Daftarkan usaha dengan setoran Rp500.000. Buka situs BizMarket, pilih paket ATK dan bandingkan supplier. Perhatikan kas minimum serta kualitas. Biaya pengajuan hangus saat kalah. Setelah menang, tanda tangani kontrak, belanja kebutuhan, kirim barang, lalu tunggu tiga hari dengan tidur di rumah. Pantau transaksi di Bank. Saat sudah memiliki reputasi 10 dan satu proyek lunas, coba Balai Kota. Harga lebih rendah meningkatkan skor tetapi mengurangi laba.

Tujuan pertama ialah kekayaan bersih Rp1 miliar, tujuan akhirnya Rp1 triliun. Korupsi kecil aman; di atas Rp1 miliar risiko inspeksi mulai naik. Dua putusan bersalah mengakhiri karier. Simulasi fiktif untuk hiburan.

## Baru di 0.46

- **Pesan mengikuti apa yang benar-benar kamu kerjakan dan punya.** Karto baru bicara soal retak kalau kamu pernah mengerjakan bangunan, Ibu baru menemukan uang di bawah kasur kalau uangmu memang banyak, dan Slamet baru membahas pekerjanya kalau kamu punya staf.
- **Keluhan barang rusak datang dari klien yang benar.** Proyek swasta dikeluhkan kliennya sendiri, bukan warga atau dinas. Pesannya juga menyebut penyebabnya, misalnya barang rekondisi yang dikirim sebagai barang baru.
- **Masalah proyek sesuai jenisnya.** Tidak ada lagi stok habis atau hujan pada pembuatan situs web.
- Orang yang usahanya sudah tutup tidak lagi menulis soal tokonya. Pesan lama yang tidak cocok ditarik saat permainan dimuat.

## Baru di 0.45

- **Pesan tidak lagi menyebut barang yang tidak kamu punya.** Keluhan tetangga soal "mesin bengkelmu" diganti menjadi soal kurir di depan kantor, dan hanya datang kalau kamu menyewa atau memiliki kantor. Pesan yang sudah telanjur masuk ditarik saat permainan dimuat.
- Beberapa kalimat lain yang menyebut bengkel atau kantormu ikut dibetulkan.

## Baru di 0.44

- **Amplop diserahkan di dalam rumah.** Di gerbang, pemilik rumah membukakan pagar. Masuk, temui orangnya di ruang tamu, lalu serahkan. Setelah itu pamit dan keluar lewat gerbang.
- **Pejabat tinggal di rumah sungguhan.** Tidak ada lagi rumah di apotek, bengkel, atau toko. Semua penerima suap kini punya rumah dua lantai dengan pagar, taman, balkon, dan papan nama keluarga. Kepala dinas, jaksa, hakim, dan pengusaha besar rumahnya lebih mewah.
- **Isi ruang tamu mengikuti penghuninya:** lemari piala, akuarium, dan brankas yang tidak tertutup rapat, atau rak buku dan meja kerja.
- Alamat beberapa orang pindah. Properti yang sudah kamu miliki tidak pernah dipakai sebagai rumah mereka.
- Kode: `residence.gd`, `villa` di `kampung.gd`. Tes: `game/tests/errand.gd`.

## Baru di 0.43

- **Cerita pembuka untuk karier baru, sekitar satu menit.** Sepuluh tahun lalu di percetakan Bapak, pengumuman tender di Balai Kota, celah pintu, percetakan yang disita, lalu warung Ibu hari ini. Di adegan pertama kamu sendiri yang membawakan map tender ke Bapak. Spasi melanjutkan, Esc melewati.
- **Pertanyaan Ibu:** “Kalau sudah besar nanti, kamu mau jadi seperti apa?” Ada tiga jawaban, dan masing-masing mengubah awal karier sedikit: integritas +5, Surya menghubungi lebih cepat, atau bekal Rp250.000.
- **Jawabannya diingat.** Ia muncul lagi saat suap pertama, saat perkaramu di jaksa atau hakim, dan di akhir cerita.
- **Adegan amplop terulang** pada suap pertama: pintu yang sama, tetapi kali ini kamu yang memegang amplopnya.
- Karier lama tidak berubah dan tidak melihat adegan ini.
- **Pesan di layar lebih kecil dan hilang sendiri:** pesan hijau di atas setelah 3 sampai 7 detik, petunjuk di kiri bawah setelah 14 detik. Pesan lama tetap ada di Bank > Catatan kejadian.
- Kode: `opening.gd`, `puppet.gd`. Tes: `game/tests/opening.gd`.

## Baru di 0.42

- **Dua angka di layar: Total korupsi dan Risiko inspeksi.** Total adalah laba dari proyek yang dimenangkan atau dijalankan lewat suap. Selama yang belum ditutup di bawah Rp1 miliar, risikonya 0. Di atas itu, makin besar nilainya makin cepat naik. Berhenti main kotor 20 hari membuatnya turun.
- **Inspektur bisa didatangi.** Di 50% kamu tahu namanya, di 100% inspeksi dimulai. Bawa uang ke rumahnya: kalau diterima, inspeksi batal dan semua perbuatan lama ditutup. Gatot mudah, Darto ragu-ragu, Nurul tidak bisa dibeli. Wataknya bisa dicari tahu dulu. Di atas Rp100 miliar hanya ketuanya, Harsono, yang bisa menghentikan.
- **Jaksa dan hakim.** Inspeksi yang tidak selesai naik ke jaksa, lalu sidang. Keduanya bisa didatangi, dan masing-masing ada yang jujur. Bisa juga menyewa pengacara. Kalau bebas, perkara lama selesai dan usaha jalan terus. Kalau bersalah: denda 40%, reputasi −35, tender pemerintah ditutup 30 hari. Putusan bersalah kedua mengakhiri karier.
- **Saksi, merapikan pembukuan, dan nota palsu dihapus.**
- **Suap kini menguntungkan:** kalau berhasil, nilai kontrak dinaikkan diam-diam 10% atau 25%.
- **Proyek sampai Rp500 miliar:** tingkat Kontraktor nasional (Rp20 miliar) dan Konglomerat (Rp500 miliar), dengan rumah sakit, stadion, dan lampu jalan tol. Rp1 miliar menjadi tonggak, akhir barunya Rp1 triliun.
- Kontrak yang tidak bisa diselesaikan selalu bisa dibatalkan. Uang muka yang sudah terpakai menjadi tunggakan.
- Simpanan lama tetap bisa dipakai. Putusan dan pemeriksaan dari aturan lama dihapus.
- Keseimbangan: 300 karier simulasi. Rp1 miliar tercapai sekitar hari 190 dengan jalur bersih dan hari 160 dengan suap. Yang tidak pernah mengurus inspektur, jaksa, dan hakim hampir selalu berakhir di putusan kedua.
- Kode: `bureau.gd`. Tes: `game/tests/bureau.gd`.

## Baru di 0.41

- **Langsung layar penuh** saat dibuka. F11 atau Menu > Pengaturan mengubahnya ke jendela, dan pilihannya diingat. Jendelanya kini memakai 85% layar, bukan ukuran tetap 1280×720.
- **Tetap lancar di layar yang sangat rapat:** kota digambar paling banyak 3,2 juta piksel lalu diperbesar. Tulisan dan tombol tetap tajam penuh.

## Baru di 0.40

- **Penerima suap mengikuti proyeknya, tidak lagi selalu Surya.** Tender pemerintah: pilih petugas pengadaan atau kepala instansinya. Tender swasta: orang dari perusahaan itu sendiri.
  - Dinas Pendidikan: Sari atau Sutarjo. Dinas Kesehatan: Maya atau Endah. Pekerjaan Umum: Bayu atau Burhan. Balai Kota: Wulan atau Wiryo.
  - PT Arunika: Dimas. Hotel Trunojoyo: Vera. Koperasi Karya: Parno. Klinik Gunawarman: Tania. Kopi Senja: Raka. Apartemen Bumi: Samsul.
- **Kepala instansi** 60% lebih mahal, peluangnya 8 poin lebih besar, dan risikonya juga lebih besar.
- **Orang jujur bisa menolak:** uang kembali, tetapi ia membuat laporan. Peluangnya tertulis sebelum kamu memilih, dan turun kalau relasinya hangat.
- Setiap orang punya wajah, rumah, dan ucapan sendiri, serta ingat apakah kamu pernah membayar atau melaporkannya. Yang namanya ikut terbukti dalam putusan ditahan 60 hari.
- **Uang pelicin** diantar ke petugas di instansi yang menahan pembayaran.
- Surya tetap ada sebagai pemberi modal dan pembuka pintu ke orang dalam.
- Kode: `contact.gd`. Tes: `game/tests/contact.gd`.

## Baru di 0.39

- **Layar pembuka "by wellxp":** dua orang bersalaman di bawah papan KANTOR BEBAS SUAP, lalu kamera turun dan di bawah meja sebuah amplop berpindah tangan. Tombol apa saja melewatinya. Dengan pengaturan gerak tenang, langsung ke nama game.
- Kota dimuat selama pembuka berjalan. Gambar diam sebelum jendela siap: `game/splash.png`.
- Kode: `Boot.tscn` (scene utama sekarang) dan `boot.gd`. Tes: `game/tests/boot.gd`.

## Baru di 0.38

- **Zoom sampai melihat kota:** roda mouse, tombol + dan −, cubitan atau geser dua jari di trackpad, atau tombol di kanan layar. Z langsung ke pandangan kota dan kembali lagi.
- **Kota lebih luas dan rapat:** distrik baru Arunika Selatan dengan Jl. Kartini, Diponegoro, Pelita, Merdeka, dan Veteran. Ruko dan rumah berderet rapat, atapnya tidak lagi satu warna.
- **Properti:** hampir 150 ruko dan rumah bisa dibeli atau disewa dari kas usaha. Datangi pintunya dan tekan E, atau cari lewat Usaha > Properti. Batasnya 2, 6, lalu 15 bangunan menurut tingkat usaha.
- **Beri nama sendiri:** nama terpasang di papan bangunan dan terlihat di peta.
- **Hasil mingguan:** kontrakan (1,3% dari harga, tetap), kos atau laundry (2,3%), warung atau kafe (2,8%, naik turun). Sewa 0,9% per minggu, jual kembali 95%.
- **Motor baru:** skuter matik dengan bentuk utuh, dan pengendaranya memakai model orang dan helm, bukan balok lagi. Berlaku untuk motor pemain, ojek, kurir, dan motor yang diparkir.
- Kode: `lots.gd`, `scooter.gd`, deretan bangunan di `kampung.gd`. Model motor dibuat dengan `blender/motor.py`. Tes: `game/tests/lots.gd`.

## Baru di 0.37

- **Layar judul:** Lanjutkan, Karier baru, Muat dari slot, Pengaturan, Kredit dan lisensi, Keluar. Kota tetap bergerak di belakangnya, waktu karier tidak. Karier baru selalu meminta konfirmasi kalau ada progres.
- **Senja dan malam:** langit menjadi oranye sekitar 17.45 dan malam penuh mulai 19.00. Lampu jalan, jendela, etalase, dan lampu mobil menyala. Di dalam ruangan tetap terang.
- **Penerima amplop membuka pintu** di bawah lampu teras. Halaman bergeser ke kanan supaya adegannya terlihat. Kalau ada saksi, tetangga itu berdiri di jalan.
- **Semua tokoh punya wajah:** 18 model baru dari paket Characters PSX, termasuk Surya, Hendra, Gunawan, Ibu, para pesaing, dan calon wali kota.
- Kode: `front.gd`, `dusk.gd`, `host.gd`, daftar wajah di `portrait.gd`. Model baru dibuat dengan `blender/staff.py`. Tes: `game/tests/stage.gd`.

## Baru di 0.36

- **Tidur hanya di rumah**, di dalam atau di depan pintunya. Tombol tidur di tempat lain berubah menjadi ajakan pulang. Kalau pukul 23.00 kamu masih di luar, energi besok hanya 80 dan stres +5.
- **Modal dari Surya:** Rp4 juta, Rp40 juta, atau Rp200 juta sesuai ukuran usaha, dan pejabat langsung lebih akrab. Dalam 35 hari kembali 130%. Buku catatannya bisa jatuh ke Komisi.
- **Tender yang diatur orang dalam** mencairkan uang muka 30%, jadi kontraknya bisa lebih besar. Usaha kecil lebih jarang diawasi, perhatian naik bersama ukuran usaha.
- **Pemeriksaan tidak lagi datang tiba-tiba.** Suap ke Surya, uang pelicin, dan hadiah kini meninggalkan jejak yang menaikkan kecurigaan. Di bawah 30 tidak ada yang mencari, dan angkanya tertulis sebelum kamu menyuap.
- **Petugas pemeriksa bisa disuap, juga saat penggeledahan.** Tarif usaha kecil mulai Rp150.000. Saat digeledah tarifnya dua kali lipat dan peluangnya turun 20 poin. Kalau ditolak, langsung putusan berat.
- **Tampilan PC dirapikan:** kolom harga dengan tombol −5%, −1%, +1%, +5%, titik ribuan otomatis, dan laba yang langsung terlihat. Layar penuh lewat F11 atau Pengaturan. Gambar mengisi layar 16:10 dan ultrawide tanpa bilah hitam.
- **Laporan malam:** hasil hari itu, jarak ke target berikutnya, dan satu kabar untuk besok.
- **Nyaris menang:** setelah kalah, terlihat selisih poin dan satu saran. Setelah tiga kekalahan beruntun nilaimu bertambah sampai menang lagi.
- **Kota bergerak mulai hari 40:** 8 musim yang mengubah laba, dan pesaing naik daun yang harus dikalahkan dua kali. Ada 22 target antara dan 8 peristiwa baru.
- **17 prestasi dan 10 akhir cerita**, tersimpan di perangkat lintas karier (`user://prestasi.cfg`). Mulai Rp250 juta kamu boleh memilih berhenti.
- Kode: `patron.gd`, `town.gd`, `goals.gd`, `evening.gd`, `records.gd` di `game/src`. Tes: `game/tests/pace.gd`.

## Baru di 0.35

- **Suap diantar tunai ke rumah penerima.** Uangnya disisihkan dulu, lalu ikuti titik kuning di jalan dan tekan E di depan rumahnya.
- **Penerima harus ada di rumah.** Pejabat baru ada setelah jam pulangnya, Surya ada sepanjang hari.
- **Tetangga bisa melihat:** 12% malam hari, 30% sore, 45% siang. Kendaraan di depan rumah +15%, ojek +10%, dan kecurigaan menambah lagi. Kalau terlihat, muncul bukti keterangan tetangga.
- Bisa diurungkan kapan saja sebelum diserahkan. Satu amplop sekali jalan.
- Kode: `game/src/errand.gd` (aturan) dan `game/src/trail.gd` (titik jalan). Tes: `game/tests/errand.gd`.

## Baru di 0.34

- **15 dilema di antara tender:** amplop tanpa nama, retak di proyek lama, uang di bawah kasur, dan lainnya. Masing-masing muncul sekali saja.
- **Akibat susulan:** pilihanmu bisa kembali beberapa hari kemudian, baik atau buruk.
- **Jalur bersih dan kotor mendapat dilema berbeda.** Diam saja tidak pernah dihitung sebagai pilihan curang.
- **Gunawan** mengambil alih permusuhan setelah Hendra diperiksa.

## Baru di 0.33

- **Kecurigaan bertahap:** 30 diawasi (saksi mulai bicara), 60 disadap (kecurangan baru hampir pasti meninggalkan dua bukti), 100 penggeledahan mendadak dalam hitungan hari.
- **Kesempatan terakhir:** saat kecurigaan mencapai 100, Ratih menawari pengakuan. Hanya sekali.
- **Satu tender, satu cara:** bocoran, syarat, pagu, mutu, atau arisan. Tidak bisa ditumpuk.
- **Orang dalam punya watak:** Bayu, Rizal, Agus, dan Irfan beda kemampuan, keberanian, jeda, dan permintaan.
- **Keluhan warga digabung** menjadi satu pesan yang makin berat kalau diabaikan.
- **Hendra menyerang balik:** merebut orang dalammu, membuka berkasmu, atau menawari persekutuan.
- **Bermain rapi berguna:** merapikan pembukuan lebih aman, dan jatuhnya wali kota tidak selalu menyeretmu.

## Baru di 0.32

- **Peta lebih luas:** distrik Pasar Baru di timur, dengan jalan, kendaraan, dan pengunjung sendiri.
- **12 toko baru yang bisa dimasuki:** makanan, obat, pakaian, perabot, elektronik, emas, dan lainnya. Barang yang dibeli punya manfaat.
- **Toko milikmu:** sembilan bidang, dari kios sampai grosir. Laba masuk tiap tujuh hari, dan proyek mengambil barang dari toko sendiri.
- **Monopoli:** beli pesaing sampai menguasai 60% pasar. Harga tinggi melipatgandakan laba, tetapi mengundang denda.

## Baru di 0.31

- **Petunjuk di layar:** satu langkah setiap kali, sampai proyek pertama lunas. Bisa dilewati.
- **Penjelasan sekali pakai:** Rani, Surya, Wulan, Lina, dan Ratih menjelaskan halaman baru saat pertama dibuka.
- **Surya menghubungi** setelah kamu kalah tender pemerintah, lalu Ratih memberi peringatan.
- **Buku Panduan:** sepuluh topik di ponsel dan menu.
- **Tujuan lebih beragam:** naik tingkat, mendekati Bayu, mengurus jejak, dan pemilihan.

## Baru di 0.30

- **Pemilihan wali kota:** mulai muncul setelah 5 proyek dan naik ke Usaha berkembang. Buka dari ponsel.
- **Tiga calon fiktif:** sumbangan resmi dibatasi, dana tunai lebih kuat tetapi berjejak. Hendra ikut membiayai calon.
- **Wali kota milikmu:** proyek dua kali lebih besar tanpa tender dan kasus ditahan. Ia menagih setoran, dan semua terbuka saat ia jatuh.
- **Kubu lawan:** sebagian tender sudah diatur. Kalau kalah, ajukan sanggahan.

## Baru di 0.29

- **Pemasok sesuai bidang:** 28 pemasok dengan harga, mutu, dan waktu kirim berbeda.
- **Hubungan dagang:** tawar harga, diskon langganan, dan bayar tempo.
- **Sisi gelap:** pemasok titipan pejabat, nota dilebihkan, dan barang rekondisi.

## Baru di 0.28

- **Orang dalam:** pejabat bisa dijamu, didekati, dan diajak kerja sama. Yang jujur menolak dan melapor.
- **Jalan belakang:** bocoran harga, syarat diarahkan, pagu dinaikkan, arisan Hendra, pinjam bendera, dan mutu dikurangi.
- **Utang budi:** orang dalam menagih setoran, titipan keponakan, dan dana jabatan. Menolak bisa berujung pengkhianatan.
- **Jejak:** lihat di Usaha. Pembukuan bisa dirapikan, saksi bisa dibujuk atau ditekan, dengan risiko gagal.
- **Penyelidikan bertahap:** gosip, berita Lina, lalu panggilan atau penggeledahan.
- **Korban:** kerusakan terlihat di kota dan pesaing jujur bisa tutup.
- **Akhir cerita:** Miliarder Arunika, Kaya tapi Terjerat, Surya Berikutnya, Saksi Pelapor, dan Harga Sebuah Keputusan.

## Baru di 0.27

Aturan uang mengikuti praktik di Indonesia, dengan jangka waktu dipersingkat. Angkanya ada di game/src/terms.gd. Proyek pertama tetap tanpa pajak sebagai latihan.

- Tender pemerintah tidak memungut biaya daftar. Situs swasta tetap berbiaya.
- Pajak penghasilan 0,5% dari nilai proyek. Klien pemerintah memotongnya langsung, sisanya ditagih tiap tanggal 15 bulan berikutnya (satu bulan = 30 hari). Setelah omzet setahun lewat Rp4,8 miliar, pajak dihitung dari laba dan PPN 11% dari klien swasta masuk sebagai titipan yang wajib disetor. PPN masukan tidak dihitung.
- Uang muka pemerintah: tidak ada di bawah Rp50 juta, 50% sampai Rp200 juta, 30% di atasnya. Pekerjaan dua hari atau lebih di atas Rp200 juta mendapat satu termin.
- Kontrak pemerintah di atas Rp200 juta memerlukan jaminan pelaksanaan 5%, kembali saat serah terima dan hangus kalau kontrak dibatalkan. Pekerjaan bangunan pemerintah menahan retensi 5% selama 30 hari. Mutu rendah berisiko memotong separuhnya.
- Mulai proyek kelima, pembayaran bisa molor. Pilihannya menunggu, mendatangi, memberi potongan (swasta) atau uang pelicin (pemerintah, melanggar hukum).

Dasar: Perpres 16/2018 jo. Perpres 46/2025 dan PP 20/2026. Ini penyederhanaan untuk permainan, bukan panduan pajak.

## Baru di 0.26

- Pilihan yang melanggar hukum ditandai merah dan meminta konfirmasi. Pelanggaran ringan (memfoto map, parsel mahal, membiarkan salah transfer) dihukum separuh dan menutup tender pemerintah 3 hari, tetapi tidak dihitung menuju akhir karier. Mengaku tetap dihitung menurut berat perkaranya. Dua putusan berat mengakhiri karier.
- Mobil dan motor pemain bersuara mesin yang naik bersama kecepatan. Pengemudi yang terlalu lama terhalang pemain membunyikan klakson.
- Lalu lintas memuat dua angkot dan lima pengendara motor. Gerobak makanan berdiri di tepi jalan.
- Mushola, lapangan bola, sawah dan rumah kampung mengisi lahan kosong.
- Kalender menampilkan empat minggu dengan ikon. Percakapan memakai potret dan balon ucapan.

## Progres dan pengembangan

Satu autosave dan cadangan lokal di user://karier.sav dan user://karier.bak. Pilih Project → Open User Data Folder di editor untuk melihatnya. Mulai Baru akan mengganti progres aktif setelah konfirmasi. Save HTML sebelumnya tidak kompatibel.

- game/Main.tscn berisi dunia, karakter, kamera, matahari dan HUD. Collider tambahan, NPC serta UI dibuat saat game dijalankan.
- game/src/main.gd menangani kontrol, kamera, animasi bagian tubuh, UI dan suara klik.
- game/src/career.gd menghitung ekonomi, tender, laporan dan penyimpanan. Semua harga memakai rupiah bulat.
- game/src/district.gd menempatkan kendaraan, tanaman dan perlengkapan jalan dengan MultiMesh. Aset pakai ada di game/assets/district.
- blender/district.py, frontage.py dan planter.py mengolah salinan aset untuk Godot. Jalankan dari folder utama proyek. Jangan jalankan blender/build.py untuk memperbarui versi ini karena skrip lama itu menimpa aset asli.
- Karakter memakai Skeleton3D dan animasi jalan untuk pemain dan lima NPC. Nama animasi di Godot adalah Armature.

Dari direktori game, gunakan Godot CLI untuk uji otomatis. Di Mac, ganti godot dengan /Applications/Godot.app/Contents/MacOS/Godot bila belum ada di PATH.

```sh
godot --headless --import
godot --headless --quit-after 120 --script tests/check.gd
```

Pastikan hasil menampilkan 170 checks, 0 failures. Uji menyimpan progres terpisah di user://test.sav. Uji headless mencakup impor, collider, gerakan, ukuran HUD, aksi tombol pertama, skor, tenggat, pembayaran tertunda, audit, save/load serta jalur bersih hingga akhir. Hasil uji render Apple M1 ada di reports/street-life.md. Input fisik belum diuji.

## Batas versi

Ini adalah proyek sumber Godot desktop. Satu kota eksterior dengan 14 tujuan, lima NPC yang berjalan dan dua jenis tender. Ada simpanan otomatis dan tiga slot manual. Belum ada rilis mobile. Belum ada aplikasi macOS yang ditandatangani.

## Jalan dan lalu lintas

NPC berjalan di sekitar lokasi masing-masing. Tekan E di dekat NPC atau pintu untuk berinteraksi. Mobil mengerem saat pemain menyeberang. Saat panel terbuka, NPC dan mobil berhenti. Kamera berubah sudut di belakang gedung dan bagian pemain yang terhalang diberi warna emas.

Dari folder game, jalankan `godot --headless --script tests/street.gd` untuk 71 pemeriksaan tambahan. Jalankan `godot --script tests/map_fps.gd` dengan tampilan grafis untuk mengukur FPS. Tambahkan `-- --edges` untuk menguji ulang dua titik di jalan selatan.

## Peta Kota Arunika

Tekan **G** atau pilih **Peta** di HUD. Klik nomor pada peta atau pilih nama di daftar, lalu pilih **Naik ojek gratis**. Tekan G atau Esc untuk menutup peta. Saat berjalan kaki, tekan **E** di depan kantor. Titik biru menandai posisi pemain. Nama jalan terdekat muncul di kanan bawah.

Kota Arunika adalah kota fiktif. Nama jalan, jarak, kantor dan layanan disesuaikan untuk permainan. Komisi Integritas menampilkan integritas dan menerima laporan saat ada tawaran aktif. Dinas Pendidikan, Kesehatan dan Pekerjaan Umum menyediakan paket pemerintah setelah satu proyek lunas dan reputasi mencapai 10. Bank Arunika menyediakan layanan bank dan Dinas Perizinan membuka menu usaha.

- game/src/city.gd menyimpan koordinat, gedung, taman, kanal dan jaringan jalan. game/src/atlas.gd menampilkan peta dengan data yang sama.
- blender/city.py mengolah salinan frontage dan aset MegaKit. blender/street_tree.py mengekstrak pohon yang sudah ada. Jalankan dari folder utama proyek menggunakan Blender dalam mode background.
- Dari game, jalankan `godot --headless --script tests/city.gd` untuk 81 pemeriksaan tambahan atau `godot --script tests/map_fps.gd -- --city` untuk pengukuran area baru. Hasil pengujian disimpan di reports/performance/city.

## Masuk kantor dan menemui pegawai

Tekan E di depan kantor atau pilih tujuan di peta dan naik ojek. Klik Masuk pada panel tujuan. Gunakan WASD atau panah menuju meja sampai nama pegawai muncul di petunjuk bawah, kemudian tekan E. Untuk keluar, berdiri di ujung karpet bertanda KELUAR dan tekan E. Peta dan ponsel tetap dapat digunakan di dalam. Jika disimpan di kantor, permainan dilanjutkan dari karpet masuk kantor tersebut. Warung Ibu juga dapat dimasuki. Menu kerja tetap tersedia di depan warung.

Cetak Rani, PT Arunika, Balai Kota, Komisi Integritas, Dinas Pendidikan, Dinas Kesehatan, Dinas Pekerjaan Umum, Bank Arunika dan Dinas Perizinan memiliki dua pegawai per lokasi. Setiap pegawai memakai model yang berbeda dari Characters_psx. Pegawai mengetik, berdiri, berjalan ke area penerimaan, dan kembali ke kursi masing-masing. Dekati pegawai atau loketnya lalu tekan E untuk berbicara. Aturan karier dan syarat tender tetap berlaku.

Tata ruang dan penempatan perabot diatur di game/src/office.gd. Hanya satu interior dimuat pada satu waktu. Dari folder game, jalankan `godot --headless --script tests/offices.gd` untuk 159 pemeriksaan interior dan `godot --script tests/office_render.gd` untuk menyimpan tangkapan layar di user://.

## Animasi pegawai

Jalankan `godot --headless --script tests/staff.gd` dari game/ untuk memeriksa siklus gerak, jarak antarkarakter, posisi tangan, kursi dan interaksi. Daftar karakter dan sumber FBX ada di reports/staff/pegawai.csv. Untuk membuat ulang GLB pegawai, jalankan Blender dalam mode latar dari folder utama dengan skrip blender/staff.py lalu impor ulang di Godot. Semua sumber asli tetap disimpan di 3D assets/Characters_psx.

## Rutinitas harian

Tekan **J** atau buka **Ponsel → Jadwal pegawai**. Klik **Kantor berikutnya** untuk melihat tiga kantor lain. Jam berangkat dihitung dari rumah. Waktu tiba tergantung panjang rute. Tombol tunggu memajukan waktu pada hari yang sama tanpa mengisi energi.

Satu menit game berlangsung satu detik pada 1×. Tekan T atau tombol di bilah atas untuk 2× dan 4×. Menu dan peta menjeda jam. Aktivitas tetap memajukan waktu sesuai durasinya. Jam berhenti pukul 23.00 sampai pemain tidur di rumah dan bangun pukul 07.00.

Pegawai berangkat pukul 07.01–07.52 dan pulang pukul 16.00–17.25. Mereka makan bergiliran selama 24 menit di Warung Ibu. Coba tunggu sampai 12.25 lalu masuk warung dan tekan E di dekat meja untuk menyapa. Di loket kosong, tekan E untuk melihat waktu kembali atau memakai layanan cepat.

Uji jadwal dengan `godot --headless --script tests/schedules.gd` dari folder game.

## Cerita

Cerita berjalan dalam lima bab dan muncul di sela aktivitas. Buka **Ponsel → Cerita** untuk melihat bab, tujuan dan keputusanmu. Keputusan yang ditutup dengan X atau Esc bisa dilanjutkan dari sana, atau muncul lagi keesokan harinya. Pilihan memengaruhi kas, reputasi, integritas, audit dan epilog. Save lama tetap bisa dipakai dan dilanjutkan dari bab yang sesuai.

- game/src/story.gd menyimpan semua teks, syarat kemunculan dan akibat pilihan.
- game/src/ground.gd membuat rumput, pelataran gedung, sungai, tanggul, jembatan dan pohon. Bentuk sungai diatur oleh canal_x di city.gd.
- Jalankan `godot --headless --script tests/story.gd` dari game/ untuk menguji tiga jalur cerita sampai tamat.
- Semua skrip GDScript memakai indentasi tab.

## Aturan 0.9

- Tiap tender punya tiga pesaing dengan harga dan mutu yang dikunci saat tender terbit. Hasilnya menampilkan semua skor dan dua pembeda terbesar.
- Barang diinspeksi saat tiba. Mutu di bawah syarat perlu perbaikan berbayar. Terlambat kena denda 0,1% per hari (paling banyak 5%) dan reputasi −5.
- Peristiwa: stok habis, tawaran diskon, hujan deras dan pembayaran terlambat. Proyek pertama selalu bebas gangguan.
- Stres naik karena kerja, pengiriman, kalah tender dan keputusan berisiko. Mulai 80, kerja butuh energi 25% lebih banyak. Tidur menguranginya 20.
- Pemeriksaan memberi kesempatan menanggapi. Pelanggaran terbukti jika ada dua bukti untuk kejadian yang sama atau pemain mengaku. Sanksinya reputasi turun dan tender pemerintah ditutup 7 hari.
- Simpanan rusak disimpan sebagai .rusak dan cadangannya dipulihkan.
- Dari folder game, jalankan `godot --headless --script tests/rules.gd` untuk 79 pemeriksaan aturan dan `tests/simulate.gd` untuk 100 karier selama 365 hari.

## Keuangan 0.10

- Tingkat usaha: awal (kontrak hingga Rp5 juta), berkembang (Rp100 juta; 3 proyek, reputasi 25, ekuitas Rp2 juta) dan perusahaan besar (Rp2 miliar; 10 proyek, reputasi 60, ekuitas Rp50 juta). Naikkan lewat menu Usaha.
- Pinjaman tersedia di Bank setelah satu proyek lunas. Plafon Rp1 juta, Rp25 juta atau Rp500 juta sesuai tingkat, empat angsuran mingguan, bunga 2% dari pinjaman per angsuran.
- Angsuran yang tidak terbayar menjadi tunggakan, mengurangi reputasi 5 dan menutup tender serta belanja usaha. Bayar sebagian, setor uang pribadi, kerja harian atau jadwal ulang sekali.
- Setelah 14 hari menunggak dengan ekuitas negatif, usaha boleh dilikuidasi. Akhir "Mulai Lagi" mempertahankan tabungan pribadi, nama, cerita dan pengalaman.
- Setelah akhir "Miliarder Arunika", karier bisa dilanjutkan.
- Dari folder game, jalankan `godot --headless --script tests/finance.gd` untuk 58 pemeriksaan keuangan.

## Staf dan proyek 0.11

- Slot proyek: 1, 2 atau 3 sesuai tingkat usaha. Pemain mengurus satu proyek, setiap slot tambahan butuh staf operasional. Tender → daftar proyek menampilkan status, kas yang dicadangkan dan tagihan 7 hari ke depan.
- Rekrut lewat Usaha → Staf mulai Usaha berkembang. Staf tender menaikkan skor, pembelian menurunkan biaya barang, operasional mengirim tanpa waktu dan energi pemain. Skill, kapasitas dan gaji ada di CREW pada game/src/career.gd.
- Gaji dibayar tiap 30 hari sejak bergabung. Gaji yang tidak terbayar menjadi tunggakan seperti angsuran.
- Saat punya lebih dari satu slot, halaman tender bisa memakai seluruh, separuh atau sepertiga modal bebas.
- Dari folder game, jalankan `godot --headless --script tests/crew.gd` untuk 51 pemeriksaan staf dan proyek paralel.

## Tender dan pesaing 0.12

- Ada 20 jenis proyek dalam empat bidang: barang, teknologi, jasa dan bangunan. Biaya, syarat mutu, lama pengerjaan, risiko dan pengalaman yang dibutuhkan berbeda. Semua angkanya ada di game/src/catalog.gd.
- Setiap hari PT Arunika, Balai Kota dan tiap dinas menerbitkan hingga tiga tender. Satu tender hanya bisa diikuti sekali.
- Pengalaman dihitung per bidang. Proyek lanjutan seperti aplikasi dan renovasi terbuka setelah tiga proyek di bidangnya.
- Sepuluh perusahaan pesaing punya bidang, kemampuan, kas dan kapasitas. Pesaing yang sibuk atau kekurangan kas tidak ikut tender.
- Peristiwa baru: perubahan spesifikasi, pekerja sakit dan izin terlambat.
- Dari folder game, jalankan `godot --headless --script tests/catalog.gd` untuk 344 pemeriksaan katalog.

## Rumah, kendaraan dan pengaturan 0.13

- Bank → Tarik laba memindahkan kas usaha ke uang pribadi. Kas untuk kontrak dan utang tidak bisa ditarik.
- Rumah dan kendaraan dibeli dengan uang pribadi lewat Rumah atau Ponsel. Harga dan efeknya ada di HOMES dan VEHICLES pada game/src/career.gd. Nilai jual kembali dihitung dalam kekayaan bersih.
- Tampak depan rumah berubah sesuai tingkatnya dan mobil diparkir di belakang rumah (game/src/homestead.gd). Kendaraan belum bisa dikemudikan.
- Menu → Simpan ke slot / Muat dari slot. Simpanan manual lama menjadi slot 1.
- Menu → Pengaturan: ukuran teks 100, 125 atau 150%, volume, gerakan kamera dan tampilan karakter. Tulisan di peta kota belum ikut membesar.
- Dari folder game, jalankan `godot --headless --script tests/property.gd` untuk 199 pemeriksaan.

## Kontak dan peristiwa 0.14

- Ponsel → ChatKita memuat hingga 34 tokoh dengan relasi, watak, kepentingan dan riwayat (game/src/people.gd). Mengobrol memakai satu jam dan bisa diulang setelah dua hari.
- Relasi 60 membuka kabar tender atau kesibukan pesaing. Relasi 70 membuka pelajaran dari Rani, Karto, Yanto dan Mbak Yu. Relasi tidak memengaruhi nilai tender.
- 32 peristiwa kehidupan (game/src/news.gd), 7 peristiwa proyek dan 12 adegan cerita. Peristiwa kehidupan masing-masing muncul paling banyak sekali, berjarak minimal tiga hari.
- Pilihan yang melanggar meninggalkan bukti dan dapat membuka pemeriksaan lima hari kemudian.
- Dari folder game, jalankan `godot --headless --script tests/people.gd`.

## Suara dan buku kas 0.15

- Tiga musik (kota, kantor, malam), dua suasana (siang, jangkrik) dan 12 efek. Semuanya dibuat dari rumus oleh audio/suara.py, tanpa rekaman atau aset pihak lain.
- Membuat ulang suara: `python3 audio/suara.py <folder WAV>`, lalu `godot --headless --path game --script "$PWD/audio/pasang.gd" -- <folder WAV>`.
- Pengaturan → Volume suara mengatur semuanya, Musik hanya mengatur musik.
- Bank → Buku kas mencatat setiap perpindahan uang: nomor, hari, asal, tujuan, jumlah, keperluan, proyek dan saldo sesudahnya. Uang hanya boleh diubah lewat `move()` di game/src/career.gd.
- Simpanan lama mulai dicatat dari saldo saat pertama dibuka di versi ini.
- Dari folder game, jalankan `godot --headless --script tests/ledger.gd`.

## Penyesuaian PRD 0.16

- Kontak awal hanya Ibu dan Rani. Tokoh lain masuk ChatKita setelah ditemui di kantor, menjadi pesaing tender, atau mengirim pesan.
- Beranda Ponsel berisi ChatKita, e-Proyek, BizMarket, BankKu, CompanyOS dan Kalender. Perjalanan cepat pindah ke Ojek Arunika.
- Kartu tender menampilkan jam tutup dan jadwal pembayaran.
- Akhir "Harga Sebuah Keputusan" merinci pelanggaran, bukti, tanggapan dan kerugian. Epilog Miliarder memperhitungkan semua pilihan yang meninggalkan bukti.
- Dari folder game, jalankan `godot --headless --script tests/prd.gd`.

## Kawasan industri 0.17

- Tiga zona: Pasar Lama, Pusat Kota dan Kawasan Industri di barat daya. Nama zona tampil di samping nama jalan.
- Bangunan industri dibuat dari bentuk sederhana oleh game/src/industry.gd, tanpa aset luar.
- Gudang Karya (tujuan 12): angkut barang 4 jam, ambil stok yang habis tanpa biaya tambahan, serta bertemu Karto dan Hadi.
- Pengukuran jendela 1920 × 1080 (render 2880 × 1620) di Apple M1 ada di reports/performance/1080p. Dari 333 sudut, 330 berjalan sekitar 60 FPS atau lebih. Tiga sudut mengalami jeda panjang saat menunggu sistem dan tidak berulang di titik yang sama dengan pola tetap.
- Dari folder game, jalankan `godot --headless --script tests/industry.gd`.

## Aset

Asal dan izin setiap paket ada di CATATAN-ASET.md. Aset tidak boleh diunggah ke repositori publik.

## Aturan PRD 0.18

- Pukul 23.00 pemain pulang dan beristirahat otomatis, setelah aksi terakhir selesai.
- Tender pemerintah: tiga dari lima dokumen sudah siap. Dua lainnya disiapkan sendiri (1 jam, 5 energi per dokumen) atau oleh staf tender.
- Kapasitas = tenaga yang tidak memegang proyek dibanding kebutuhan: 1 orang hingga Rp5 juta, 2 hingga Rp100 juta, 3 di atasnya. Pemilik dihitung satu, staf operasional menambah sesuai kapasitasnya.
- Bangunan yang menutupi pemain memudar (game/src/veil.gd). Sudut kamera kini tetap.
- Dari folder game, jalankan `godot --headless --script tests/night.gd`.

## Gerakan bicara 0.19

- Warga, pegawai, tamu makan siang, Karto, Hadi dan pemain memakai satu pengatur gerakan: game/src/talk.gd. Saat halaman percakapan terbuka, pemain dan lawan bicara bergantian.
- Pengukuran 1920 × 1080 (render 2880 × 1620) di Apple M1, RAM 8 GB, ada di reports/performance/1080p-019: 222 sudut, terendah 51,6 FPS, bingkai terlama 44 ms, 3 dari 3.552 bingkai lebih lama dari 33 ms.
- Dari folder game, jalankan `godot --headless --script tests/talk.gd`.

## Situs tender, belanja, suap, sewa dan makan 0.20

- Daftar tender dibuka lewat dua situs dalam game: e-Proyek (pemerintah) dan BizMarket (swasta). Ada tab, filter jenis dan instansi, pencarian, dan urutan kolom. Semua nama fiktif. Paket berstatus selesai hanya riwayat hiasan. Kode ada di game/src/web.gd dan portal.gd.
- Setelah kontrak ditandatangani, kebutuhan dibeli per barang di Toko Rani (mutu 95), Grosir Hemat (70) atau Gudang Karya (100). Mengikuti rencana awal menghasilkan biaya yang sama persis dengan perhitungan penawaran. Daftar barang ada di game/src/shop.gd.
- Suap tender punya tiga jumlah dengan peluang 17%, 45% dan 80% untuk membalik kekalahan. Risiko terbukti 67%, 73% dan 83%. Suap petugas pemeriksa diterima 30%, 55% atau 80%. Tidak ada yang pasti.
- Rumah, kendaraan dan kantor bisa dibeli atau disewa. Sewa dibayar di muka setiap 7 hari. Sewa yang tidak terbayar berakhir tanpa menjadi utang. Setiap meja kantor menambah satu slot proyek, sebatas tingkat usaha.
- Makan di Warung Ibu memulihkan energi dan mengurangi stres, paling banyak tiga kali sehari.
- Dari folder game, jalankan `godot --headless --script tests/portal.gd`.

## Toko, dealer dan kantor usaha 0.21

- Dua tujuan baru di peta: Grosir Hemat (nomor 13) dan Arunika Motor (nomor 14). Keduanya bisa dimasuki.
- Kebutuhan proyek bisa dibeli langsung di Grosir Hemat, Cetak Rani (barang Toko Rani) dan Gudang Karya. Harganya sama dengan halaman Belanja kebutuhan.
- Di Arunika Motor, dekati mobil lalu tekan E untuk membeli atau menyewa. Kendaraan diantar ke rumah.
- Kantor usaha punya ruangan. Dua staf pertama yang direkrut duduk di sana. Buka lewat Usaha → Kantor → Pergi ke kantor, atau datangi pintunya.
- Nilai HPS dikunci sejak daftar tender pertama dibuka pada hari itu sampai pagi berikutnya.
- Dari folder game, jalankan `godot --headless --script tests/store.gd`. Kode ruangan ada di game/src/store.gd.

## Layar utama dan toko 0.22

- Status di kiri atas memakai ikon: hari, jam, energi, stres, uang pribadi dan kas usaha. Arahkan tetikus untuk melihat penjelasan dan jumlah lengkap. Bar menjadi merah saat energi di bawah 25 atau stres mencapai 80.
- Tombol di kanan atas: Peta, Tender, Usaha, Bank, Ponsel dan Menu. Tanda merah berarti ada yang perlu dilihat. Angka di Tender adalah jumlah proyek aktif.
- Petunjuk E hanya muncul di dekat sesuatu yang bisa dipakai. Petunjuk tombol gerak hanya tampil pada hari pertama.
- Belanja kebutuhan proyek langsung di toko mendapat potongan 3%. Kendaraan hanya dibeli atau disewa di Arunika Motor.
- Ikon digambar di game/src/hud_icon.gd.

## Halaman berikon 0.23

- Bank, Usaha, Rumah, Rumah dan kendaraan, Kantor usaha dan daftar kendaraan di Arunika Motor memakai kartu angka, ikon dan baris pilihan dengan keterangan di kanan.
- Bank menampilkan empat transaksi terakhir. Keputusan dan peristiwa lain ada di Bank → Catatan kejadian.
- Untuk halaman baru, pakai facts(), choice(), grid() dan tile() di game/src/main.gd.

## Ikon di semua halaman 0.24

- option() di game/src/main.gd memberi ikon menurut kata pertama judul (daftar SIGNS) dan memindahkan teks setelah "  •  " ke kanan. Teks lengkap tombol tersimpan di meta "full", yang dipakai tes.
- Halaman proyek, tender, belanja, staf, pinjaman, buku kas, makan, penawaran rumah dan kendaraan, ponsel dan menu memakai kartu angka.

## Kampung, kendaraan dan kesulitan 0.25

- `src/kampung.gd`: rumah bergenteng, gang, ruko, atap limasan, tiang dan kabel listrik. Semua bentuk dibuat dari kode, tanpa aset baru. Blok ruko diatur di `RUKO` dalam `src/city.gd`, sisanya kampung.
- `src/drive.gd`: tombol **F** untuk naik dan turun. Motor pinjaman ada di depan rumah, mobil di belakang rumah. Kendaraan tetap di tempat turun, lalu kembali ke rumah saat ganti hari, naik ojek atau memuat simpanan.
- `src/store.gd`: isi rumah tiga tahap (`HOUSE`) dan kantor yang menampilkan semua staf.
- Waktu berhenti saat jendela diperkecil atau aplikasi lain dipakai.
- Kesulitan (`LEVELS` di `src/career.gd`): Santai, Normal, Sulit. Karier baru mulai di Normal, simpanan lama tetap Santai. Tender pertama sama di semua tingkat.
- Tes baru: `tests/kampung.gd`.
