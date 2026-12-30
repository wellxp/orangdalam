extends RefCounted
# Teaches the game while it is played. d.coach remembers what was explained.

static func fresh() -> Dictionary: return {"on":true,"seen":{},"met":"","warned":false,"lost":0}

# One line at a time, until the first project is paid. Empty when nothing is needed.
static func step(d:Dictionary) -> String:
	if not d.coach.on or d.end!="" or d.wins>0 or d.name=="": return ""
	if not d.jobs&1:
		if not d.coach.seen.has("jalan"): return "Jalan dengan tombol W A S D atau panah. Tahan Shift untuk lari."
		return "Ikuti tanda ! ke Warung Ibu, lalu tekan E untuk mulai bekerja."
	if not d.jobs&2: return "Bekerja memakai jam dan energi, lihat di kiri atas. Sekarang ke tempat Rani. Tekan G untuk peta."
	if not d.business: return "Tabunganmu sudah cukup. Buka Usaha di kanan atas untuk mendaftarkan usahamu sendiri."
	match d.project.get("stage",""):
		"": return "Buka Tender di kanan atas, lalu pilih Paket ATK."
		"offer": return "Penawaranmu masuk, tetapi ada pesan. Buka Tender dan putuskan jawabanmu."
		"review": return "Hasilnya keluar besok. Pulang dan tidur."
		"sign": return "Kamu menang. Buka Tender dan tanda tangani kontraknya."
		"lost": return "Belum menang tidak apa-apa. Buka Tender, baca alasannya, lalu coba lagi besok."
		"ship": return "Belanja barangnya, lalu kirim sebelum tenggat."
		"fix": return "Mutunya di bawah syarat. Perbaiki sebelum tenggat."
		"wait": return "Pekerjaan selesai, tetapi uangnya belum masuk. Kerja harian atau tidur sampai hari pelunasan."
	return ""

# Shown once, on the page where it first matters: [speaker, text].
const CARDS={
	"tender":["Rani","“Pagu itu batas harga tertinggi. Makin murah tawaranmu, makin besar peluang menang, tapi labanya makin tipis.”"],
	"tinjau":["Rani","“Laba adalah harga dikurangi biaya. Lihat juga kas setelah kirim. Kalau minus, kamu tidak bisa belanja.”"],
	"menang":["Rani","“Kamu menang karena nilai gabunganmu paling tinggi, bukan cuma karena murah.”"],
	"kalah":["Rani","“Lihat pembeda terbesarnya. Itu yang perlu kamu perbaiki di tender berikutnya.”"],
	"belanja":["Rani","“Yang murah menambah laba, tapi mutunya turun. Jangan sampai di bawah syarat kontrak.”"],
	"pemerintah":["Wulan","“Di sini dokumen dan tenaga kerja ikut dinilai. Lengkapi dokumennya dulu sebelum mengajukan harga.”"],
	"usaha":["Rani","“Naik tingkat membuka proyek lebih besar dan slot lebih banyak. Kejar jumlah proyek dan reputasi.”"],
	"bank":["Rani","“Uang pribadi untuk hidup, kas usaha untuk proyek. Pindahkan lewat sini.”"],
	"pejabat":["Surya","“Orang yang suka dijamu bisa diajak kerja sama kalau relasinya 60. Yang jujur malah melapor.”"],
	"belakang":["Surya","“Satu tender, satu cara. Tiap orang punya batas, dan semuanya menagih belakangan.”"],
	"jejak":["Surya","“Di bawah satu miliar, tidak ada yang peduli. Di atas itu, temui inspekturnya sebelum angkanya seratus.”"],
	"toko":["Rani","“Tokomu memberi laba tiap minggu dan memasok proyekmu dengan harga modal. Mulai dari yang paling sering kamu kerjakan.”"],
	"monopoli":["Mega","“Beli pesaingmu satu per satu, nanti kamu yang menentukan harga. Tapi jangan serakah, orang mencatat.”"],
	"pemasok":["Rani","“Tiga kali belanja di tempat yang sama, biasanya boleh bayar belakangan. Bayar tepat waktu, ya.”"],
	"pemilihan":["Lina","“Sumbangan resmi diumumkan dan ada batasnya. Uang tanpa catatan lebih kuat, dan itu yang kami cari.”"],
	"diperiksa":["Ratih","“Setelah inspeksi ada jaksa, lalu hakim. Mengaku sekarang jauh lebih ringan. Dua putusan bersalah menutup usahamu.”"]
}

# The card for a page, or an empty array. It is only given once.
static func card(d:Dictionary,id:String) -> Array:
	if not d.coach.on or d.coach.seen.has(id): return []
	d.coach.seen[id]=true
	return CARDS[id]

# ---- The two people who show that there is another way, and what it costs.
const TYPES=["surya","ratih"]

static func lost(g,q:Dictionary):
	if q.gov: g.d.coach.lost+=1

static func tick(g):
	var c=g.d.coach
	if g.d.end!="" or not g.d.business: return
	# Nobody needs an introduction to a door they already opened.
	if c.met=="" and (not g.d.inside.ring.is_empty() or g.d.inside.dirty>0): c.met="self"
	if c.met=="" and g.d.wins>0 and (c.lost>=1 or g.d.story.gov>=3 or g.d.story.get("vow",-1)==1) and g.reachable("surya")=="" and not g.Insider.waits(g,"surya") and g.d.case.is_empty():
		g.known("surya")
		g.Insider.mail(g,{"type":"surya"})
	elif c.met!="" and not c.warned:
		c.warned=true
		g.known("ratih")
		g.Insider.mail(g,{"type":"ratih"})

static func letter(_g,m:Dictionary) -> Array:
	if m.type=="surya": return ["surya","“Tender pemerintah tidak cuma soal hitungan. Yang sering menang biasanya kenal orang di dalam.”\n\n“Bayu di Pekerjaan Umum orangnya enak diajak bicara. Mau kukenalkan?”",[["Minta dikenalkan dengan Bayu",null],["Tidak, aku pakai cara biasa  •  integritas +3",null]]]
	return ["ratih","“Banyak pengusaha baru dihubungi perantara. Awalnya cuma perkenalan.”\n\n“Uang kecil jarang kami urus. Tapi begitu jumlahnya besar, namamu pindah ke meja saya. Kalau ada yang memaksa, laporkan.”",[["Lanjut",null]]]

static func answer(g,m:Dictionary,index:int) -> String:
	if m.type=="surya":
		g.d.coach.met="yes" if index==0 else "no"
		if index==0:
			g.bond("bayu",15,"Dikenalkan Surya")
			g.record("Bayu kini ada di ChatKita. Dekati dia, atau biarkan saja.")
		else:
			g.d.integrity=clampi(g.d.integrity+3,0,100)
			g.record("Surya mengangkat bahu. “Nomorku masih sama.”")
	g.d.inside.mail.erase(m)
	return ""

# ---- The book on the phone.
const BOOK=[
	["Tujuan","misi","Kumpulkan kekayaan bersih Rp1 miliar, lalu kejar Rp1 triliun. Jalannya boleh bersih atau kotor, dan akhir ceritanya mengikuti pilihanmu.\n\nTombol kuning di kiri bawah selalu menunjukkan langkah berikutnya."],
	["Kota yang bergerak","suara","Mulai hari 40 kota punya musim. Tahun ajaran baru atau festival membuat labanya lebih besar, kenaikan harga bahan membuatnya tipis. Musimnya tertulis di halaman tender.\n\nSesekali satu pesaing naik daun dan jadi lebih kuat. Menang dua kali darinya untuk menghentikannya."],
	["Kalah tender","tender","Halaman hasil menunjukkan selisih poin dan satu perubahan yang bisa membuatmu menang. Setelah tiga kekalahan berturut-turut, pengalamanmu menambah nilai sedikit demi sedikit sampai kamu menang."],
	["Modal dari Surya","audit","Surya menawarkan uang besar tanpa syarat bank dan mengenalkanmu pada pejabat. Dalam 35 hari kamu mengembalikan 30% lebih banyak. Bukunya menyimpan namamu, dan ia tidak selalu bebas."],
	["Hari dan energi","jam","Bekerja, mengobrol, dan mengurus dokumen memakai jam serta energi. Tidur hanya bisa di rumah, di dalam atau di depan pintunya. Kalau pukul 23.00 kamu masih di luar, kamu pulang kemalaman: energi besok hanya 80 dan stres +5.\n\nSetelah tidur ada laporan: hasil hari itu, jarak ke target berikutnya, dan kabar untuk besok.\n\nStres 80 ke atas membuat semua pekerjaan lebih melelahkan."],
	["Dua kantong uang","uang","Uang pribadi dipakai untuk makan, rumah, dan kendaraan. Kas usaha dipakai untuk belanja proyek, gaji, dan pajak.\n\nKeduanya dipindahkan lewat Bank. Kalau kas usaha habis, tagihan bisa menunggak."],
	["Memenangkan tender","tender","Swasta menilai harga 40%, mutu 35%, dan ketepatan waktu 25%.\n\nPemerintah menilai harga 30%, mutu 20%, pengalaman 15%, dokumen 15%, reputasi 10%, dan kapasitas 10%. Lengkapi dokumen sebelum menawar."],
	["Mengerjakan proyek","usaha","Tanda tangan, belanja, kirim, lalu tunggu pelunasan. Mutu di bawah syarat harus diperbaiki, dan terlambat kena denda.\n\nSisakan kas, karena pembayaran bisa molor."],
	["Pemasok","staf","Harga, mutu, dan waktu kirim tiap pemasok berbeda. Harga bisa ditawar satu kali per kontrak.\n\nLangganan mendapat potongan dan boleh membayar tempo."],
	["Toko dan monopoli","toko","Buka toko di Arunika Properti. Laba masuk tiap tujuh hari, dan proyekmu mengambil barang dari toko sendiri dengan harga modal.\n\nPangsa pasar 60% berarti monopoli: pesaing tender membeli darimu. Harga tinggi mengundang denda."],
	["Belanja pribadi","jamtangan","Toko di Pasar Baru menjual makanan, obat, pakaian, perabot, dan emas. Barang tetap memberi manfaat setiap hari.\n\nHadiah untuk pejabat adalah pelanggaran."],
	["Orang dalam","suara","Jamu pejabat sampai relasinya 60, lalu ajak kerja sama. Watak menentukan jawabannya.\n\nTiap orang punya cara, batas, dan permintaan sendiri. Satu tender hanya bisa memakai satu cara."],
	["Mengantar amplop","uang","Uang suap dibawa tunai ke rumah penerimanya. Ikuti titik kuning di jalan, lalu tekan E di depan rumahnya.\n\nPejabat baru ada setelah jam pulang. Malam lebih sepi, dan kendaraan di depan rumah mudah diingat tetangga."],
	["Risiko inspeksi","audit","Total korupsi adalah laba dari proyek yang kamu menangkan atau jalankan lewat suap. Selama di bawah Rp1 miliar, tidak ada yang memeriksa.\n\nDi atas itu risiko naik tiap hari, makin besar totalnya makin cepat. Di 50% kamu tahu siapa inspekturnya dan bisa mendatangi rumahnya. Di 100% inspeksi dimulai. Berhenti main kotor 20 hari membuatnya turun.\n\nInspektur yang dibayar menutup semua perbuatan lama. Setelah itu hanya laba baru yang dihitung."],
	["Jaksa dan hakim","buku","Inspeksi yang tidak selesai naik ke jaksa, lalu ke sidang. Keduanya bisa didatangi di rumah, tetapi yang jujur akan menolak. Cari tahu wataknya dulu.\n\nPengacara menurunkan peluang bersalah. Kalau bersalah kamu membayar denda dan tender pemerintah ditutup sementara, tetapi usahamu tetap jalan. Putusan bersalah kedua mengakhiri karier."],
	["Reputasi dan integritas","reputasi","Reputasi naik dari proyek yang selesai baik. Reputasi membuka tingkat usaha dan menambah nilai tender.\n\nIntegritas mencatat caramu berbisnis."],
	["Pemilihan dan sanggahan","kantor","Wali kota yang kamu biayai memberi proyek dan menahan kasusmu, sampai ia pergi.\n\nKalau kubu lawan berkuasa, sebagian tender sudah diatur. Kalah tanpa alasan jelas? Ajukan sanggahan."]
]
