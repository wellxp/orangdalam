extends RefCounted
# Life events outside projects. Each happens at most once in a career.
# "when" lists what the career must have reached. "fund" and "cash" are in
# rupiah for a small firm; "fund" grows with the business tier. The last choice
# is always free, so an event can never block the player. Evidence goes to audit.

const SCALE=[1,5,20,100,500]
const EVENTS={
	"hujan_warung":{"who":"ibu","when":{"day":3},"text":"“Atap warung bocor lagi. Ember sudah tiga.”","choices":[
		["Perbaiki sendiri","Atapnya rapat lagi. Ibu membungkuskan makan malam.",{"hours":2,"energy":10,"rel":8,"stress":-5}],
		["Panggil tukang","Tukang selesai sebelum sore.",{"cash":-100000,"rel":5}],
		["Nanti dulu","Ibu menggeser embernya sedikit.",{"rel":-3}]]},
	"kartu_nama":{"who":"bima","when":{"business":true},"text":"“Ada sisa kertas bagus. Mau dicetakkan kartu nama usahamu?”","choices":[
		["Cetak kartu nama","Kartu namamu mulai beredar di beberapa meja kantor.",{"fund":-50000,"rep":2,"rel":5}],
		["Belum perlu","“Oke, kertasnya kupakai untuk yang lain.”",{}]]},
	"catatan_kas":{"who":"nadia","when":{"wins":1},"text":"“Mutasi rekening usaha Anda bercampur. Mau saya tunjukkan cara memisahkannya?”","choices":[
		["Belajar mencatat","Untuk pertama kalinya kamu tahu persis ke mana uang usaha pergi.",{"hours":1,"energy":5,"integrity":5,"rel":8}],
		["Lain kali","“Baik. Jangan ditunda terlalu lama, ya.”",{}]]},
	"nasi_bungkus":{"who":"ibu","when":{"wins":1},"text":"“Petugas kebersihan jalan belum makan sejak pagi. Ibu mau kirim nasi bungkus. Kamu ikut patungan?”","choices":[
		["Ikut patungan","Mereka makan bersama di trotoar depan warung.",{"cash":-60000,"rel":5,"rep":1,"bond":{"mbakyu":8}}],
		["Ibu saja, ya","Ibu tetap berangkat membawa dua kantong.",{}]]},
	"kelebihan_bayar":{"who":"fajar","when":{"wins":2},"text":"“Ada dana masuk ke rekening Anda yang tampaknya salah kirim. Pengirimnya belum sadar.”","choices":[
		["Kembalikan sekarang","Pengirimnya, sebuah koperasi kecil, menelepon untuk berterima kasih.",{"hours":1,"energy":0,"integrity":8,"rep":3,"rel":8}],
		["Biarkan masuk kas","Uangnya terpakai. Catatan salah kirim itu tetap tersimpan di bank.",{"fund":600000,"integrity":-15,"rel":-10,"proof":["Mutasi salah kirim","Catatan bank"],"light":true}],
		["Minta bank mengurus","“Baik, saya proses. Agak lama, tapi beres.”",{"rel":2}]]},
	"kursus_karto":{"who":"karto","when":{"wins":2},"text":"“Aku mau menuang pondasi besok. Kalau mau tahu kenapa bangunan orang lain retak, datanglah.”","choices":[
		["Datang ke lokasi","Kamu pulang penuh debu, dengan satu halaman catatan.",{"hours":3,"energy":15,"rel":12}],
		["Sedang banyak pekerjaan","“Pondasinya tidak menunggu.” Karto menutup telepon.",{"rel":-3}]]},
	"ulasan_buruk":{"who":"lina","when":{"wins":3},"text":"“Ada pembaca mengeluh soal kirimanmu. Saya mau dengar versimu sebelum menulis.”","choices":[
		["Tunjukkan bukti kirim","Beritanya terbit berimbang, lengkap dengan tanggapanmu.",{"hours":2,"energy":5,"rep":4,"rel":10}],
		["Minta berita dibatalkan","“Bukan begitu cara kerjanya.” Beritanya tetap terbit.",{"rep":-4,"rel":-12}],
		["Tidak berkomentar","Beritanya terbit pendek, tanpa versimu.",{"rep":-1}]]},
	"magang":{"who":"tika","when":{"wins":3},"text":"“Dua lulusan SMK mencari tempat magang. Usaha kecil jarang mau menerima.”","choices":[
		["Terima dan beri uang saku","Mereka canggung di hari pertama dan cekatan di hari ketiga.",{"fund":-400000,"rep":4,"rel":10}],
		["Belum bisa menerima","“Tidak apa-apa. Saya coba tempat lain.”",{}]]},
	"udin_modal":{"who":"udin","when":{"wins":3},"text":"“Tokoku seret bulan ini. Bisa bayar di muka untuk kertas bulan depan? Kuberi harga lama.”","choices":[
		["Bayar di muka","Kertasnya datang sesuai janji. Udin menyelipkan satu rim tambahan.",{"fund":-150000,"rel":15}],
		["Tolak dengan sopan","“Aku paham. Namanya juga saingan.”",{"rel":-2}]]},
	"lampu_jalan":{"who":"laras","when":{"wins":4},"text":"“Lampu di gang dekat rumahmu mati. Laporan warga mempercepat perbaikan.”","choices":[
		["Buat laporan resmi","Tiga hari kemudian gang itu terang lagi.",{"hours":1,"energy":5,"rel":8,"rep":1}],
		["Biar warga lain","Gang itu tetap gelap beberapa minggu.",{}]]},
	"seragam_salah":{"who":"sari","when":{"gov":1},"text":"“Sekolah menerima barang yang salah ukuran. Itu bukan kesalahanmu, tapi muridnya menunggu.”","choices":[
		["Bantu menukar","Sekolah mengirim foto murid-murid dengan perlengkapan baru.",{"fund":-300000,"hours":2,"energy":10,"rep":5,"rel":10}],
		["Arahkan ke pemasoknya","Sari mencatat nomor pemasok itu.",{}]]},
	"map_tertinggal":{"who":"rizal","when":{"gov":1},"text":"Map berisi penawaran perusahaan lain tertinggal di kursi tunggu Balai Kota. Tidak ada yang melihat.","choices":[
		["Serahkan ke loket","Rizal terlihat lega. “Kalau orang lain yang menemukan, bisa panjang urusannya.”",{"integrity":8,"rel":10}],
		["Foto isinya","Isinya sudah usang. Kamera lorong merekam semuanya.",{"integrity":-15,"rel":-8,"proof":["Rekaman kamera lorong","Foto di ponsel"],"light":true}],
		["Biarkan di kursi","Petugas menemukannya sore itu.",{}]]},
	"kurma":{"who":"agus","when":{"gov":2},"text":"“Biasanya rekanan mengirim parsel akhir bulan. Tidak wajib. Hanya kebiasaan.”","choices":[
		["Kirim kartu ucapan saja","Agus membaca kartunya dua kali. Tidak ada yang dibahas lagi.",{"integrity":5,"rel":-3}],
		["Kirim parsel mahal","Parselnya diterima, dan tanda terimanya disimpan bagian umum.",{"fund":-700000,"integrity":-12,"rel":12,"proof":["Tanda terima parsel","Nota toko"],"light":true}],
		["Tidak menanggapi","Pembicaraan itu lewat begitu saja.",{}]]},
	"pelatihan":{"who":"arif","when":{"gov":1},"text":"“Kami mengadakan kelas antisuap untuk pelaku usaha. Pesertanya masih sedikit.”","choices":[
		["Ikut kelas","Contoh kasus ketiganya terdengar seperti cerita Bapak.",{"hours":3,"energy":10,"integrity":8,"rel":10}],
		["Tidak sempat","“Materinya saya kirim saja.”",{}]]},
	"jabatan_bayu":{"who":"bayu","when":{"gov":3,"free":true},"text":"“Saya sedang mengejar kursi kepala bidang. Dukungan kecil dari rekanan akan saya ingat.”","choices":[
		["Tolak dan akhiri","“Saya cuma bercanda.” Bayu tidak tertawa.",{"integrity":8,"rel":-12}],
		["Beri dukungan dana","Bayu menyimpan amplop itu. Sopirnya melihat.",{"fund":-1000000,"integrity":-20,"rel":20,"proof":["Keterangan sopir","Penarikan tunai"]}],
		["Alihkan pembicaraan","Kamu bertanya soal cuaca sampai dia bosan.",{"rel":-3}]]},
	"giliran":{"who":"surya","when":{"wins":5,"free":true},"text":"“Pekan depan giliran orang lain. Kamu cukup menawar tinggi, dan ada uang rokok untukmu.”","choices":[
		["Tolak","“Bapakmu juga begitu.” Pesannya terhapus sendiri.",{"integrity":8,"rel":-15}],
		["Terima uangnya","Transfer masuk tanpa keterangan.",{"fund":1500000,"integrity":-20,"rel":15,"proof":["Transfer tanpa keterangan","Pesan Surya"]}],
		["Tidak membalas","Tanda pesan terbaca tetap menyala.",{"rel":-5}]]},
	"dokumenter":{"who":"lina","when":{"wins":6,"rep":40,"clean":true},"text":"“Saya menulis tentang usaha yang tumbuh tanpa orang dalam. Bersedia diikuti sehari?”","choices":[
		["Izinkan ikut sehari","Judulnya: Anak Penjual Nasi yang Membaca Kontrak.",{"hours":3,"energy":10,"rep":6,"rel":12}],
		["Belum nyaman","“Kalau berubah pikiran, hubungi saya.”",{}]]},
	"mesin_bekas":{"who":"tigor","when":{"wins":5},"text":"“Aku mau jual mesin pemotong. Adikku butuh biaya sekolah. Harganya di bawah pasar.”","choices":[
		["Beli dengan harga pasar","“Kamu tidak menawar?” Tigor menjabat tanganmu lama sekali.",{"fund":-800000,"rep":2,"rel":20}],
		["Belum butuh mesin","Tigor memotretnya untuk dipasang di pasar loak.",{}]]},
	"server_mati":{"who":"yanto","when":{"wins":4},"text":"“Komputer puskesmas mati semua dan aku sendirian. Bisa bantu angkat dan sambung kabel?”","choices":[
		["Datang membantu","Layar terakhir menyala menjelang tutup. Yanto menjelaskan setiap kabelnya.",{"hours":3,"energy":15,"rel":14,"bond":{"irfan":6}}],
		["Kirim uang makan saja","“Lumayan, buat kopi.”",{"cash":-50000,"rel":4}],
		["Tidak bisa hari ini","Yanto lembur sampai malam.",{}]]},
	"upah_kebersihan":{"who":"mbakyu","when":{"wins":4},"text":"“Klien besar menawar jasaku sampai di bawah upah layak. Aku harus jawab apa?”","choices":[
		["Bantu menghitung biaya","Dengan angka di tangan, dia berani menolak. Kliennya kembali dengan harga wajar.",{"hours":2,"energy":5,"rel":14,"bond":{"slamet":5}}],
		["Terserah Mbak saja","“Ya sudah, aku pikirkan lagi.”",{}]]},
	"pekerja_pindah":{"who":"slamet","when":{"wins":7},"text":"“Tiga pekerjaku melamar ke tempatmu. Mereka sedang memegang kontrak rumah sakit.”","choices":[
		["Tunggu kontraknya selesai","Slamet mengangguk. “Kalau begitu, silakan. Terima kasih sudah bilang.”",{"rel":15,"rep":2}],
		["Terima sekarang","Pekerjaanmu lebih ringan. Kabarnya cepat menyebar.",{"stress":-10,"rel":-15,"rep":-3}],
		["Serahkan pada mereka","Satu bertahan, dua mencari tempat lain.",{}]]},
	"aplikasi":{"who":"kevin","when":{"wins":8},"text":"“Tim saya butuh pengguna uji untuk aplikasi stok. Gratis, asal rajin melapor.”","choices":[
		["Ikut menguji","Aplikasinya sering macet, tapi laporanmu rapi.",{"hours":2,"energy":5,"rel":10,"stress":-5}],
		["Tetap pakai buku","“Klasik,” kata Kevin.",{}]]},
	"gedung_retak":{"who":"gunawan","when":{"wins":9},"text":"“Ada retak di proyek kami. Orang saya bilang kamu tahu. Saya harap tidak perlu dibahas di luar.”","choices":[
		["Laporkan ke Pekerjaan Umum","Lantai itu dikosongkan sebelum hujan besar datang.",{"hours":1,"energy":5,"integrity":12,"rel":-20,"bond":{"laras":15}}],
		["Terima uang diam","Retaknya ditutup cat. Laras menemukan kuitansinya.",{"fund":1200000,"integrity":-25,"rel":15,"proof":["Kuitansi Graha Mandiri","Keterangan Laras"]}],
		["Minta mereka memperbaiki","“Kami urus.” Kamu tidak pernah tahu hasilnya.",{"integrity":-3}]]},
	"asosiasi":{"who":"mega","when":{"wins":8,"rep":50},"text":"“Asosiasi pengusaha memilih pengurus. Suaramu diperhitungkan sekarang.”","choices":[
		["Ajukan aturan harga wajar","Tidak semua setuju, tetapi usahamu mulai didengar.",{"hours":3,"energy":10,"rep":5,"rel":8,"bond":{"ratna":6,"udin":6}}],
		["Datang sebagai anggota","Kamu pulang dengan sekotak kue rapat.",{"rel":2}]]},
	"pelanggan_setia":{"who":"ratna","when":{"wins":7},"text":"“Pelanggan lama saya pindah kepadamu. Saya ingin tahu, apa yang kurang dari kami?”","choices":[
		["Jawab dengan jujur","Percakapan itu berakhir dengan dua gelas teh lagi.",{"hours":1,"energy":0,"rel":14}],
		["Rahasia perusahaan","“Tentu saja.” Ratna tersenyum tipis.",{"rel":-4}]]},
	"kontrak_ganda":{"who":"ayu","when":{"wins":6,"private":1},"text":"“Ada salah ketik di kontrak lama. Kami membayar Anda lebih kecil dari seharusnya.”","choices":[
		["Periksa bersama","Selisihnya dibayar hari itu juga.",{"hours":1,"energy":5,"fund":350000,"rel":10}],
		["Lupakan saja","“Anda yakin? Baik, saya tutup.”",{"rel":3}]]},
	"atasan_dimas":{"who":"dimas","when":{"wins":5,"private":1},"text":"“Atasan saya marah karena laporan pemasok hilang. Salinannya ada padamu?”","choices":[
		["Cari dan kirim","Dimas selamat dari rapat paginya.",{"hours":1,"energy":5,"rel":14}],
		["Tidak ada","Dimas menyusun ulang semuanya dari awal.",{"rel":-2}]]},
	"izin_tetangga":{"who":"reza","when":{"tier":1,"office":true},"text":"“Tetangga kantormu keberatan. Kurir barangmu sering parkir di depan pagarnya. Izin kantormu sah, tapi hubungan baik lebih murah dari sengketa.”","choices":[
		["Sewa tempat parkir kurir","Tetangga mengirim sepiring pisang goreng.",{"fund":-300000,"rep":3,"rel":8}],
		["Tunjukkan izin","Tetangga diam, dan menutup jendelanya keras-keras.",{"rep":-2}]]},
	"lelah":{"who":"ibu","when":{"stress":25},"text":"“Matamu merah. Kapan terakhir kali kamu tidur sebelum tengah malam?”","choices":[
		["Libur sore ini","Kalian menonton sungai sampai lampu jalan menyala.",{"hours":4,"energy":0,"stress":-25,"rel":6}],
		["Sebentar lagi selesai","Ibu meletakkan teh di samping berkasmu.",{"stress":-3}]]},
	"cicilan":{"who":"fajar","when":{"debt":true},"text":"“Cicilan pertama sering terlewat karena lupa. Mau saya bantu susun jadwal bayarnya?”","choices":[
		["Susun jadwal","Tanggalnya sekarang tertempel di sampul buku kasmu.",{"hours":1,"energy":5,"stress":-10,"rel":8}],
		["Saya ingat, kok","“Semoga begitu.”",{}]]},
	"puskesmas":{"who":"maya","when":{"gov":4},"text":"“Puskesmas di seberang sungai kekurangan kursi tunggu. Anggarannya baru ada tahun depan.”","choices":[
		["Sumbang secara terbuka","Sumbangannya diumumkan resmi, tanpa imbalan apa pun.",{"fund":-900000,"integrity":5,"rep":6,"rel":10}],
		["Tunggu anggaran","Maya mencatatnya untuk tahun depan.",{}]]},
	"surat_warga":{"who":"wulan","when":{"gov":5,"rep":50},"text":"“Warga bertanya bagaimana usaha kecil bisa menang tender. Mau berbagi di Balai Kota?”","choices":[
		["Berbagi pengalaman","Seorang anak muda mencatat setiap kalimatmu.",{"hours":2,"energy":10,"rep":5,"rel":12,"bond":{"tika":6}}],
		["Kirim tulisan pendek","Tulisanmu ditempel di papan pengumuman.",{"hours":1,"energy":5,"rep":2}],
		["Belum bisa","Wulan mengundang pembicara lain.",{}]]},
	"tetangga_baru":{"who":"ibu","when":{"day":70,"wins":5},"text":"“Ada orang membeli tiga ruko di seberang warung sekaligus. Katanya mau dibuat gudang. Ibu diminta pindah.”","choices":[
		["Bantu Ibu menolak","Ibu menempelkan salinan sertifikatnya di dinding warung.",{"hours":2,"energy":10,"rel":10,"stress":5}],
		["Bayar pengacara","Suratnya dua halaman. Gudang itu mundur empat meter.",{"fund":-400000,"rel":8,"rep":2}],
		["Biarkan Ibu memutuskan","“Ibu sudah di sini sebelum mereka punya uang,” katanya.",{"rel":-2}]]},
	"mogok":{"who":"slamet","when":{"day":85,"wins":6},"text":"“Pekerja lepas mau mogok sehari. Upahnya tidak naik tiga tahun. Kamu di pihak mana?”","choices":[
		["Naikkan upah lebih dulu","Mereka bekerja seperti biasa, dan bercerita ke mana-mana.",{"fund":-600000,"rep":5,"rel":12}],
		["Dengarkan tuntutannya","Kamu duduk di trotoar sampai siang. Tidak semua terjawab.",{"hours":3,"energy":10,"rel":8,"rep":1}],
		["Tunggu sampai reda","Mogoknya reda. Ingatannya tidak.",{"rep":-3}]]},
	"plagiat":{"who":"kevin","when":{"day":100,"wins":8},"text":"“Ada usaha memakai nama yang mirip punyamu. Hurufnya beda satu. Barangnya jelek.”","choices":[
		["Daftarkan merekmu","Nama itu kini milikmu, di atas kertas juga.",{"fund":-500000,"hours":1,"energy":5,"rep":3}],
		["Temui orangnya","Ia masih muda dan ketakutan. Papan namanya turun malam itu.",{"hours":2,"energy":10,"rel":5,"integrity":2}],
		["Abaikan","Dua pelanggan mengeluh ke alamat yang salah.",{"rep":-3}]]},
	"surat_lama":{"who":"ibu","when":{"day":115,"wins":9},"text":"“Ibu menemukan surat Bapak yang tidak pernah dikirim. Untukmu. Mau dibaca sekarang?”","choices":[
		["Baca bersama Ibu","“Kalau suatu hari kamu berusaha sendiri, jangan takut kalah. Takutlah kalau kamu lupa cara pulang.”",{"hours":1,"energy":0,"stress":-30,"rel":12}],
		["Simpan dulu","Suratnya kamu taruh di laci, di atas map.",{"stress":5}]]},
	"beasiswa":{"who":"sari","when":{"day":130,"wins":10},"text":"“Tiga murid diterima kuliah, tetapi tidak bisa berangkat. Kami mencari orang yang mau membantu tanpa memasang spanduk.”","choices":[
		["Biayai ketiganya","Mereka mengirim foto dari stasiun.",{"fund":-1200000,"integrity":5,"rep":5,"rel":14}],
		["Bantu satu orang","Sari memilihkan yang paling jauh rumahnya.",{"fund":-400000,"rep":2,"rel":6}],
		["Belum bisa","Sari mencoret satu nama dari daftarnya, lalu berhenti.",{}]]},
	"tawaran_beli":{"who":"mega","when":{"day":145,"tier":1},"text":"“Ada perusahaan luar kota yang mau membeli usahamu. Tawarannya bagus. Mereka minta jawaban hari ini.”","choices":[
		["Tolak","“Saya sudah menebak.” Mega tampak lega.",{"rel":8,"rep":2,"stress":-5}],
		["Minta waktu dan cari tahu","Pembelinya ternyata pesaing lama dengan nama baru.",{"hours":2,"energy":5,"rel":5,"integrity":2}],
		["Diam saja","Tawaran itu ditarik keesokan harinya.",{}]]},
	"jembatan":{"who":"laras","when":{"day":160,"gov":3},"text":"“Jembatan kecil di utara retak. Anggarannya belum turun, dan anak sekolah lewat situ setiap pagi.”","choices":[
		["Pasang penyangga sekarang","Tidak ada kontrak dan tidak ada berita. Hanya jembatan yang tetap berdiri.",{"fund":-900000,"hours":2,"energy":15,"integrity":8,"rel":15,"rep":3}],
		["Bantu mengurus surat","Anggarannya turun sepuluh hari lebih cepat.",{"hours":2,"energy":5,"rel":8}],
		["Bukan wewenangmu","Laras memasang pita kuning sendirian.",{"rel":-5}]]},
	"reuni":{"who":"rani","when":{"day":175,"wins":12},"text":"“Teman-teman lama mau berkumpul. Mereka bertanya apakah kamu masih mau duduk dengan kami.”","choices":[
		["Datang","Mereka tertawa tentang motor pinjaman itu sampai larut.",{"hours":3,"energy":5,"stress":-30,"rel":12}],
		["Kirim makanan","Makanannya habis. Kursimu tetap kosong.",{"cash":-300000,"rel":2}],
		["Terlalu sibuk","“Tidak apa-apa. Lain kali.” Rani tidak menyebut kapan.",{"rel":-8,"stress":5}]]}
}

# Bought or rented.
static func has_office(d:Dictionary) -> bool: return d.premises>0 or d.rents.has("office")

# A shop that had to close no longer writes about its business.
static func shut(who:String,d:Dictionary) -> bool: return preload("res://src/people.gd").PEOPLE[who].get("firm","-") in d.inside.closed

static func ready(id:String,d:Dictionary) -> bool:
	return not d.news.seen.has(id) and fits(id,d)

# Does this message make sense in this career?
static func fits(id:String,d:Dictionary) -> bool:
	if shut(EVENTS[id].who,d): return false
	var when=EVENTS[id].when
	for key in when:
		match key:
			"day","wins","rep","tier","stress":
				if d[key]<when[key]: return false
			"gov":
				if d.story.gov<when.gov: return false
			"office":
				if not has_office(d): return false
			# Finished work for a private client.
			"private":
				if d.wins-d.story.gov<when["private"]: return false
			"clean":
				if d.inside.dirty>0 or d.story.bribes>0: return false
			"business":
				if not d.business: return false
			"debt":
				if d.debt<=0: return false
			# Surya and Hendra are arrested; nobody runs the scheme afterwards.
			"free":
				if d.story.told.has("kabar"): return false
	return true

# The day decides, not the shared dice, so other results stay the same.
static func pick(d:Dictionary) -> String:
	if d.news.id!="" or d.day<d.news.next or d.end!="" or not d.case.is_empty(): return ""
	var pool=EVENTS.keys().filter(func(id): return ready(id,d))
	return "" if pool.is_empty() else pool[absi(hash([d.seed,"news",d.day]))%pool.size()]

static func amount(effect:Dictionary,d:Dictionary) -> int: return effect.get("fund",0)*SCALE[d.tier]
