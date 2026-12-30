extends RefCounted
const News=preload("res://src/news.gd")

# Story beats in the order they can happen. "when" reads the career, and each
# beat is told once. A beat with "choices" waits for an answer:
# [button, result text, effects]. Effects: fund, integrity, rep, evidence.
const CHAPTERS=["Bab 1  •  Uang Jalan dari Ibu","Bab 2  •  Penawaran Pertama","Bab 3  •  Pintu Balai Kota","Bab 4  •  Orang Dalam","Bab 5  •  Harga Sebuah Nama"]
const BEATS=[
	{"id":"prolog","who":"Ibu","text":"“Dulu Bapakmu punya percetakan. Satu tender kalah karena sudah diatur orang dalam, lalu semuanya habis. Tinggal warung ini.”\n\n“{nama}, kamu sudah 18 tahun. Tabunganmu Rp500.000. Mulai dari yang kecil dulu: antar nasi ini ke tempat Rani.”"},
	{"id":"rani","who":"Rani","text":"“Kamu {nama}, anaknya Pak Hasan? Aku belajar mencetak dari beliau. Alat di sini juga bekas percetakan Bapakmu.”\n\n“Bantu aku mengemas pesanan, ya. Nanti kuajari cara menghitung biaya sebelum menyebut harga.”"},
	{"id":"usaha","who":"Rani","text":"“Kerjamu rapi. Kalau mau maju, jangan selamanya jadi tenaga harian. Daftarkan usahamu sendiri.”\n\n“Pisahkan uang usaha dari uang pribadi. Bapakmu jatuh karena keduanya tercampur waktu pelanggan telat membayar.”"},
	{"id":"nama","who":"Ibu","text":"“Jadi usahamu sudah terdaftar? Bapakmu pasti bangga.”\n\nRani mengirim pesan: “PT Arunika sedang mencari pemasok ATK. Aku bisa jadi supliermu. Ingat, menang tender belum berarti uangnya sudah masuk.”"},
	{"id":"map","who":"Ibu","text":"“Proyek pertamamu lunas! Ibu menyimpan ini sampai kamu siap.”\n\nIsinya map tua milik Bapak: berkas tender sepuluh tahun lalu. Di halaman terakhir ada dua nama, Surya sebagai koordinator dan Hendra dari CV Cakrawala sebagai pemenang.\n\nSurya. Orang yang mengirimimu pesan saat tender pertamamu."},
	{"id":"pajak","who":"Rani","text":"“Mulai sekarang ada pajak. Usaha kecil seperti kita kena 0,5% dari nilai proyek, disetor tiap tanggal 15. Kalau kliennya pemerintah, langsung dipotong dari pembayaran.”\n\n“Tender pemerintah tidak memungut biaya daftar. Kalau ada yang minta uang pendaftaran, itu bukan panitia.”"},
	{"id":"seret","who":"Rani","text":"“Makin besar usahamu, makin sering pembayaran molor. Untungmu ada di kertas, tapi gaji dan sewa minta uang tunai.”\n\n“Kontrak pemerintah di atas Rp200 juta minta jaminan 5%. Pekerjaan bangunan menahan 5% lagi selama masa pemeliharaan. Sisakan kas, jangan dihabiskan semua.”"},
	{"id":"mesin","who":"Rani","text":"“Aku tidak enak bilang ini. Mesin cetakku rusak, dan pesanan sekolah harus selesai minggu ini. Aku butuh Rp750.000.”","choices":[
		["Bantu Rani  •  Rp750.000","“Terima kasih. Aku tidak akan lupa.” Rani menceritakan kebaikanmu kepada pelanggannya.",{"fund":-750000,"rep":5,"bond":{"rani":15}}],
		["Kas belum memungkinkan","“Tidak apa-apa, aku mengerti.” Rani meminjam ke tempat lain dan kehilangan satu pelanggan.",{}]]},
	{"id":"hendra","who":"Hendra, CV Cakrawala","text":"“Kamu mirip Hasan. Dia juga keras kepala.”\n\n“Di kota ini pemenang tender bergiliran. Surya yang mengatur, saya yang membayar. Ikut saja, dan giliranmu datang tanpa perlu bersaing.”","choices":[
		["Tolak tawarannya","“Bapakmu juga menjawab begitu.” Hendra pergi tanpa menjabat tanganmu.",{"integrity":10,"bond":{"hendra":-15}}],
		["Terima uang muka  •  +Rp2.000.000","Uangnya masuk hari itu juga. Namamu kini tercatat di buku Hendra, dan auditor bisa menemukannya.",{"fund":2000000,"integrity":-25,"evidence":1,"bond":{"hendra":20}}]]},
	{"id":"saksi","who":"Ratih, Komisi Integritas","text":"“Kami membuka lagi perkara tender sepuluh tahun lalu. Surya hanya perantara. Kami perlu berkas yang menghubungkannya dengan Hendra.”\n\nMap milik Bapak ada di tasmu.","choices":[
		["Bersaksi dengan namamu","Beritanya menyebar. Sebagian klien menjauh, tetapi kesaksianmu tercatat resmi.",{"integrity":15,"rep":-5,"bond":{"ratih":20}}],
		["Serahkan berkas tanpa nama","Ratih menerima map itu. “Ini membantu, walau akan lebih lama.”",{"integrity":5,"bond":{"ratih":10}}],
		["Diam saja","“Saya mengerti. Kalau berubah pikiran, Anda tahu tempatnya.” Map itu kembali ke laci.",{"integrity":-10}]]},
	{"id":"kabar","who":"Ratih, Komisi Integritas","text":""},
	{"id":"pekerja","who":"Ibu","text":"“CV Cakrawala tutup. Empat puluh pekerjanya datang ke warung, bertanya apakah kamu membuka lowongan.”\n\n“Mereka tidak ikut mengatur tender, Nak. Mereka seperti Bapakmu dulu.”","choices":[
		["Terima mereka  •  Rp20.000.000","Empat puluh orang punya pekerjaan lagi. Seorang operator tua bercerita pernah dilatih Pak Hasan.",{"fund":-20000000,"integrity":5,"rep":10}],
		["Belum sanggup menampung","Ibu mengangguk, lalu membagikan nasi bungkus kepada mereka sebelum pulang.",{}]]},
	{"id":"ujung","who":"Rani","text":"“Dulu kamu ke sini naik motor pinjaman, membawa nasi bungkus. Sekarang orang menyebut nama usahamu tanpa perlu dijelaskan.”\n\n“Apa pun angkanya nanti, orang akan mengingat caramu sampai ke sana.”"},
	{"id":"peringatan","who":"Rani","text":"“Putusan pengadilanmu ada di koran. Beberapa klien sudah bertanya kepadaku.”\n\n“Kamu masih bisa memperbaikinya. Tapi satu putusan bersalah lagi, usahamu dibekukan. Jangan sampai berakhir seperti orang yang menjatuhkan Bapakmu.”"}
]

# What the player told Ibu before leaving: the answer, what she says to it, and
# how it comes back at the first bribe, in court and at the end.
const VOWS=[
	["Membuktikan Bapak benar.","“Kalau begitu, menanglah dengan cara yang bisa kamu ceritakan ke Ibu.”",
		"Kamu pernah berjanji kepada Ibu untuk membuktikan Bapak benar.","“Kamu bilang mau membuktikan Bapak benar. Sekarang Ibu yang harus menjelaskan namamu kepada tetangga.”",
		["Ibu menaruh foto Bapak di samping kontrak terakhirmu. “Kamu sudah membuktikannya.”","Kamu dulu ingin membuktikan Bapak benar. Yang terbukti, kamu belajar dari orang yang mengalahkannya."]],
	["Tidak mau kalah lagi, apa pun caranya.","“Hati-hati dengan kata ‘apa pun’, Nak. Orang yang mengalahkan Bapakmu juga bilang begitu.”",
		"Kamu pernah bilang kepada Ibu: apa pun caranya. Sekarang kamu tahu artinya.","“Apa pun caranya, katamu dulu. Ini juga termasuk caranya, Nak?”",
		["Kamu dulu bilang apa pun caranya. Ternyata kamu tidak pernah membutuhkannya.","Kamu menang dengan cara yang dulu mengalahkan Bapak. Ibu tidak pernah bertanya."]],
	["Yang penting Ibu tidak susah lagi.","“Ibu tidak susah selama kamu pulang.” Ibu menyelipkan Rp250.000 dari laci warung ke tanganmu.",
		"Kamu melakukan ini supaya Ibu tidak susah lagi. Ibu tidak tahu, dan kamu tidak berniat bercerita.","“Ibu bisa hidup dari warung ini. Yang tidak bisa Ibu tanggung, kamu tidak pulang.”",
		["Ibu masih membuka warungnya tiap pagi, karena senang, bukan karena harus.","Ibu tidak kekurangan apa pun lagi, kecuali jawaban dari mana semuanya berasal."]]
]
const GIFT=250000

static func answered(d:Dictionary) -> int: return d.story.get("vow",-1)

# Minus one: the player left the scene without an answer.
static func vow(game,index:int):
	var d=game.d
	if d.story.has("vow"): return
	d.story.vow=index
	if index<0: return
	if index==0: d.integrity=clampi(d.integrity+5,0,100)
	if index==2: game.move("Ibu",game.PERSONAL,GIFT,"Bekal dari Ibu")
	game.record("Kepada Ibu  •  "+VOWS[index][0])

# moment 2: the first bribe, 3: in court.
static func recall(d:Dictionary,moment:int) -> String:
	return "" if answered(d)<0 else VOWS[answered(d)][moment]

static func fresh() -> Dictionary:
	return {"told":{},"reports":0,"bribes":0,"gov":0}

static func ready(id:String,d:Dictionary) -> bool:
	match id:
		"prolog": return true
		"rani": return d.jobs&1!=0
		"usaha": return d.jobs&3==3 and not d.business
		"nama": return d.business
		"map": return d.wins>=1
		"pajak": return d.wins>=1
		"seret": return d.wins>=4
		"mesin": return d.wins>=3 and (d.fund>=1200000 or d.wins>=5)
		"hendra": return d.wins>=5
		"saksi": return d.wins>=8
		"kabar": return d.wins>=10
		"pekerja": return d.wins>=12
		"ujung": return d.wins>=17
		"peringatan": return d.cases==1
	return false

static func next(d:Dictionary):
	if d.end!="": return null
	for beat in BEATS:
		if not d.story.told.has(beat.id) and ready(beat.id,d): return beat
	return null

# Older saves start from their present chapter, not from the prologue.
static func migrate(d:Dictionary):
	d.story=fresh()
	for beat in BEATS:
		if ready(beat.id,d) and not beat.has("choices") and beat.id!="kabar": d.story.told[beat.id]=0

static func body(beat:Dictionary,d:Dictionary) -> String:
	if beat.id=="prolog" and answered(d)>=0: return VOWS[answered(d)][1]+"\n\n“Mulai dari yang kecil dulu: antar nasi ini ke tempat Rani.”"
	if beat.id=="map" and d.story.get("door",false): return beat.text.replace("Surya. Orang yang mengirimimu pesan saat tender pertamamu.","Dua orang di balik celah pintu itu kini punya nama. Dan Surya pernah mengirimimu pesan.")
	if beat.id!="kabar": return beat.text.replace("{nama}",d.name if d.name!="" else "Nak")
	match d.story.told.get("saksi",2):
		0: return "“Berkat kesaksian Anda, Surya mengaku. Hendra ditahan pagi ini.”\n\n“Putusan tender sepuluh tahun lalu dibatalkan. Nama Pak Hasan dipulihkan.”"
		1: return "“Berkas tanpa nama itu cukup untuk menahan Surya. Hendra masih diperiksa.”\n\nDi koran, nama Bapak disebut dalam satu kalimat pendek: korban tender yang diatur."
	return "“Kami menemukan bukti lain. Surya dan Hendra akhirnya diperiksa, tetapi berkas perkara lama belum lengkap.”\n\nDi laci rumah, map Bapak masih tersimpan."

static func choose(game,beat:Dictionary,index:int) -> String:
	var d=game.d
	if d.story.told.has(beat.id): return "Sudah diputuskan."
	var effect=beat.choices[index][2]
	if d.fund+effect.get("fund",0)<0: return "Kas usaha belum cukup."
	# Borrowed money cannot be given away either.
	if effect.get("fund",0)<0 and d.debt>0 and d.fund+effect.fund<d.debt: return "Sisa kas harus cukup menutup utang "+game.money(d.debt)+". Lunasi pinjaman dahulu atau putuskan nanti."
	# Money reserved for signed work cannot be given away.
	if effect.get("fund",0)<0 and d.fund+effect.fund<game.reserved(): return "Kas diperlukan untuk proyek yang sedang berjalan."
	game.move(beat.who.get_slice(",",0),game.BUSINESS,effect.get("fund",0),beat.choices[index][0].get_slice("  •  ",0))
	d.integrity=clampi(d.integrity+effect.get("integrity",0),0,100)
	d.rep=clampi(d.rep+effect.get("rep",0),0,100)
	for id in effect.get("bond",{}): game.bond(id,effect.bond[id],beat.choices[index][0].get_slice("  •  ",0))
	if effect.has("evidence"):
		game.Insider.trace(game,"Menerima uang muka dari Hendra",["Transfer dari Hendra","Buku catatan Hendra"],"hendra")
	d.story.told[beat.id]=index
	game.record(beat.who+"  •  "+beat.choices[index][0])
	return ""

static func chapter(d:Dictionary) -> int:
	if not d.business: return 0
	if d.wins<1: return 1
	if d.wins<5: return 2
	return 3 if d.wins<12 else 4

static func aim(d:Dictionary) -> String:
	return ["Kumpulkan modal dari Ibu dan Rani, lalu daftarkan usaha.","Menangkan dan selesaikan satu proyek swasta.","Bangun reputasi dan coba tender pemerintah. Cari tahu siapa Surya.","Tentukan sikapmu terhadap Surya dan Hendra.","Capai kekayaan bersih Rp1 miliar, lalu Rp1 triliun, tanpa dua putusan bersalah."][chapter(d)]

static func shop(k:int,d:Dictionary) -> String:
	if k==0:
		if not d.jobs&1: return "Ibu   “Nak, tolong antar nasi ke tempat Rani. Uang jalannya buat kamu tabung.”"
		if d.wins>=12: return "Ibu   “Sudah sebesar ini usahamu, masih mau mengantar nasi? Ibu senang.”"
		if d.wins>=1: return "Ibu   “Makan dulu sebelum mengurus tender. Ada pesanan yang bisa sekalian kamu antar.”"
		return "Ibu   “Masih ada pesanan yang harus diantar. Hati-hati di jalan, ya.”"
	if not d.jobs&2: return "Rani   “Bantu aku kemas barang, ya. Kalau sudah punya usaha, coba tender di PT Arunika.”"
	if d.story.told.get("mesin",-1)==0: return "Rani   “Mesin yang kamu bantu perbaiki masih jalan terus. Mau bantu mengemas?”"
	return "Rani   “Selalu ada pesanan yang harus dikemas. Uang kecil juga menjaga kas.”"

# "paid": a bribe was given. "secret": another choice that left evidence.
static func conscience(d:Dictionary) -> String:
	if d.story.bribes>0: return "paid"
	var result="secret" if d.story.told.get("hendra",0)==1 else "clean"
	for id in d.news.seen:
		if not News.EVENTS[id].choices[d.news.seen[id]][2].has("proof"): continue
		if id in ["kurma","jabatan_bayu"]: return "paid"
		result="secret"
	return result

# The same goal is reached by very different people.
static func headline(d:Dictionary) -> String:
	if d.end!="Miliarder Arunika": return d.end
	var s=d.get("inside",{})
	if s.get("whistle",false): return "Saksi Pelapor"
	if d.get("election",{}).get("mine",false): return "Pemilik Kota"
	if s.get("ring",{}).size()>=2: return "Surya Berikutnya"
	if s.get("dirty",0)>0 or not s.get("ring",{}).is_empty() or conscience(d)=="paid": return "Kaya, tapi Terjerat"
	if d.get("patron",{}).get("taken",0)>0: return "Kaya, tapi Terjerat"
	if d.story.told.get("saksi",2)==0: return "Nama Baik Pak Hasan"
	if d.get("retail",{}).get("own",{}).size()>=3: return "Juragan Arunika"
	return d.end

static func epilogue(d:Dictionary) -> String:
	var told=d.story.told
	if d.end=="Harga Sebuah Keputusan": return "Usahamu dibekukan karena pelanggaran berulang. Di warung, Ibu menyimpan map Bapak di laci yang sama. Kali ini ada namamu di dalamnya."
	if d.end=="Mulai Lagi": return "Papan nama usahamu diturunkan sore itu. Ibu menaruh sepiring nasi di meja. “Bapakmu berhenti di titik ini. Kamu tidak harus.” Bank menutup sisa utang dari aset usaha. Tabungan pribadi, nama dan pengalamanmu tetap milikmu."
	var lines=["Dari warung Ibu, kini kamu seorang miliarder."]
	if d.end=="Triliuner Arunika": lines=["Satu triliun. Ibu bertanya berapa nolnya, lalu tertawa karena kamu juga harus menghitungnya."]
	if d.end=="Cukup Sampai Sini": lines=["Kamu menutup buku sebelum angkanya sampai satu miliar. Sore itu kamu membantu Ibu menutup warung, dan tidak ada telepon yang harus diangkat."]
	if d.get("patron",{}).get("taken",0)>0: lines.append("Modal besarmu yang pertama datang dari tas Surya.")
	if d.get("town",{}).get("fallen",0)>=2: lines.append("%d pesaing yang pernah merajai kota ini kalah di tanganmu."%d.town.fallen)
	lines.append({0:"Kesaksianmu memulihkan nama Pak Hasan.",1:"Berkas Bapak membuka perkara lama, walau namamu tidak pernah disebut."}.get(told.get("saksi",2),"Map Bapak masih tersimpan di laci, belum pernah dibuka orang lain."))
	if told.get("mesin",-1)==0: lines.append("Rani kini memimpin percetakan yang memakai nama Hasan.")
	if told.get("pekerja",-1)==0: lines.append("Empat puluh keluarga kembali bekerja.")
	lines.append({"clean":"Kamu sampai di sini tanpa pernah membayar orang dalam.","paid":"Hanya kamu yang tahu berapa yang pernah kamu bayar kepada orang dalam.","secret":"Kamu tidak pernah membayar orang dalam, tetapi ada keputusan yang tidak pernah kamu ceritakan kepada Ibu."}[conscience(d)])
	if answered(d)>=0: lines.append(VOWS[answered(d)][4][0 if conscience(d)=="clean" and d.get("inside",{}).get("dirty",0)==0 else 1])
	lines.append_array(preload("res://src/insider.gd").epilogue(d))
	var ruler=preload("res://src/election.gd").epilogue(d)
	if ruler!="": lines.append(ruler)
	return " ".join(lines)
