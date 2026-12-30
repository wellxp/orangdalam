extends RefCounted
# Steps between the first contract and the first trillion, so there is always
# something close enough to reach.

const STEPS=[
	["kaya",3000000,"Kekayaan Rp3 juta","Ibu mengganti kompor warung. Yang lama disimpan, katanya untuk kenang-kenangan."],
	["lunas",3,"3 proyek lunas","Rani mencetakkan kop surat dengan nama usahamu."],
	["kaya",5000000,"Kekayaan Rp5 juta","Fajar menawarimu kopi di bank. Dulu kamu disuruh menunggu di luar."],
	["lunas",6,"6 proyek lunas","Seseorang di pasar menyebut nama usahamu tanpa tahu kamu mendengar."],
	["kaya",10000000,"Kekayaan Rp10 juta","Kamu menghitungnya dua kali. Lalu sekali lagi."],
	["lunas",10,"10 proyek lunas","Sepuluh map berjajar di rak. Rak itu mulai melengkung."],
	["kaya",20000000,"Kekayaan Rp20 juta","Ibu berhenti bertanya apakah kamu sudah makan. Sekarang ia bertanya siapa yang makan bersamamu."],
	["lunas",15,"15 proyek lunas","Anak magang meminta tanda tanganmu untuk laporan sekolah."],
	["kaya",35000000,"Kekayaan Rp35 juta","Dealer mobil mengirim brosur. Kamu belum pernah memberi mereka alamatmu."],
	["lunas",20,"20 proyek lunas","Pemasok menelepon lebih dulu, bukan sebaliknya."],
	["kaya",50000000,"Kekayaan Rp50 juta","Koran memuat namamu, ejaannya benar."],
	["kaya",75000000,"Kekayaan Rp75 juta","Orang yang dulu tidak membalas pesanmu mengirim ucapan selamat."],
	["lunas",30,"30 proyek lunas","Kamu lupa nama klien pertamamu, lalu ingat, dan lega."],
	["kaya",100000000,"Kekayaan Rp100 juta","Seratus juta. Bapak tidak pernah sampai ke angka ini."],
	["kaya",175000000,"Kekayaan Rp175 juta","Asosiasi pengusaha menyiapkan kursi dengan namamu."],
	["lunas",45,"45 proyek lunas","Separuh gedung di kota ini pernah kamu masuki lewat pintu belakang, membawa barang."],
	["kaya",250000000,"Kekayaan Rp250 juta","Kamu bisa berhenti di sini, dan tidak ada yang akan menyalahkanmu."],
	["kaya",400000000,"Kekayaan Rp400 juta","Ada yang menamai anaknya dengan namamu. Atau begitulah kata Ibu."],
	["lunas",60,"60 proyek lunas","Rak lama akhirnya patah. Kamu membeli lemari."],
	["kaya",600000000,"Kekayaan Rp600 juta","Kota terlihat lebih kecil dari lantai atas."],
	["kaya",800000000,"Kekayaan Rp800 juta","Rani mengirim foto motor pinjaman yang dulu kamu pakai mengantar nasi."],
	["kaya",1000000000,"Kekayaan Rp1 miliar",""],
	["kaya",3000000000,"Kekayaan Rp3 miliar","Bank mengirim orang untuk menemuimu. Kamu tidak perlu antre lagi."],
	["lunas",80,"80 proyek lunas","Kamu menandatangani kontrak sambil menelepon. Isinya sudah hafal."],
	["kaya",10000000000,"Kekayaan Rp10 miliar","Namamu dipakai sebagai satuan ukur di pasar. “Sekaya itu, ya?”"],
	["kaya",30000000000,"Kekayaan Rp30 miliar","Ibu masih menghitung kembalian lima ratus rupiah."],
	["kaya",100000000000,"Kekayaan Rp100 miliar","Orang mulai berdiri saat kamu masuk ruangan."],
	["kaya",300000000000,"Kekayaan Rp300 miliar","Dari puncak menara kota, hampir semua yang terlihat pernah kamu kerjakan."],
	["kaya",1000000000000,"Kekayaan Rp1 triliun",""]
]

static func fresh() -> Dictionary: return {"done":[],"ready":false}

static func value(g,kind:String) -> int: return g.wealth() if kind=="kaya" else g.d.wins

# Steps passed today, with their small reward. A career from before this
# version starts from where it already is.
static func tick(g) -> Array:
	var s=g.d.goals
	var passed=[]
	for step in STEPS:
		if step[2] in s.done or value(g,step[0])<step[1]: continue
		s.done.append(step[2])
		if not s.ready and (g.d.wins>0 or g.d.day>5): continue
		g.d.rep=mini(100,g.d.rep+1)
		g.strain(-8)
		passed.append(step)
	s.ready=true
	return passed

# The nearest open step: the one with the largest part already done.
static func next(g) -> Array:
	var best=[]
	var most=-1.0
	for kind in ["kaya","lunas"]:
		for step in STEPS:
			if step[0]!=kind or step[2] in g.d.goals.done: continue
			var part=clampf(float(value(g,kind))/step[1],0,1)
			if part>most:
				most=part
				best=step
			break
	return best

static func gap(g,step:Array) -> String:
	var rest=maxi(0,step[1]-value(g,step[0]))
	return "kurang Rp"+g.Portal.short(rest) if step[0]=="kaya" else "%d lagi"%rest
