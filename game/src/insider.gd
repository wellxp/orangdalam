extends RefCounted
# The other way to win: people inside, what they do for you, what they want
# back, the traces it leaves and who gets hurt. Everything here is a game rule
# for a fictional city. "g" is the career. Its state lives in d.inside.

const People=preload("res://src/people.gd")
const Catalog=preload("res://src/catalog.gd")
const OFFICERS={"sari":6,"agus":6,"maya":7,"irfan":7,"bayu":8,"laras":8,"wulan":4,"rizal":4}
# What each of them can do, how long they want to rest after it, how much
# suspicion they can stand, and what they ask for.
const TRAITS={
	"bayu":{"can":["markup","thin"],"rest":5,"fear":100,"asks":["cut","campaign"],"about":"Rakus dan berani. Bisa menaikkan pagu dan menutup mata soal mutu."},
	"rizal":{"can":["steer","leak"],"rest":6,"fear":60,"asks":["cut","nephew"],"about":"Memegang berkas semua dinas. Mundur kalau mulai diawasi."},
	"agus":{"can":["steer","thin"],"rest":8,"fear":45,"asks":["cut","clean"],"about":"Sebentar lagi pensiun. Penakut, dan minta namanya bersih."},
	"irfan":{"can":["leak"],"rest":4,"fear":45,"asks":["gift"],"about":"Hanya mau membocorkan harga. Imbalannya untuk puskesmas."}
}
static func nature(id:String) -> Dictionary: return TRAITS.get(id,{"can":["leak","steer","markup","thin"],"rest":5,"fear":60,"asks":["cut"],"about":""})
# In their own words. Two of each, so the phone does not repeat itself.
const VOICE={
	"bayu":{"cut":["“Paketnya sudah aman, kan? Jangan lupa bagian saya.”","“Kontraktor lain sudah antre, lho. Kamu masih mau di depan?”","“Mobil saya masuk bengkel. Pas sekali kamu baru dibayar.”"],"squeeze":["“Saya masih menyimpan semua percakapan kita. Sayang kalau sampai ada yang membaca.”","“Kita ini satu perahu. Kalau bocor, kamu yang duduk paling bawah.”"]},
	"rizal":{"cut":["“Berkasmu saya taruh paling atas. Meja saya juga perlu dirapikan.”","“Tanda tangan itu tintanya mahal, Dik.”","“Saya tidak minta. Saya cuma mengingatkan.”"],"squeeze":["“Ada map biru di laci saya. Isinya kamu semua.”","“Orang Komisi mampir tadi. Saya bilang tidak tahu. Untuk sekarang.”"]},
	"agus":{"cut":["“Maaf merepotkan. Bisa hari ini? Lewat amplop biasa saja.”","“Saya tidak bisa tidur sejak paket itu. Tolong cepat diselesaikan.”"],"squeeze":["“Kalau saya ditanya, saya tidak kuat bohong. Kamu mengerti maksud saya?”","“Istri saya menyuruh saya mengaku. Tolong yakinkan saya.”"]},
	"irfan":{"cut":["“Bukan untuk saya. Tapi tolong jangan ditunda.”"],"squeeze":["“Saya sudah menulis suratnya. Belum saya kirim.”"]}
}
const TREAT=[150000,600000,2500000]
const CLAIM=[300000,3000000,20000000]
const NEPHEW=[500000,2000000,5000000]
const COVER=[100000,400000,2000000]
# owed: the part of the contract they expect back, in percent.
# proof: always left behind. second: left with these odds. Two make a case.
const MODES={
	"leak":{"name":"Minta bocoran harga","detail":"lihat penawaran pesaing","owed":1,"proof":"Percakapan di ponsel","second":"Keterangan staf dinas","odds":30},
	"steer":{"name":"Arahkan syarat tender","detail":"pesaing gugur, nilaimu +15","owed":3,"proof":"Dokumen syarat yang janggal","second":"Protes peserta","odds":45},
	"markup":{"name":"Naikkan pagu 40%","detail":"harga lebih tinggi","owed":5,"proof":"Rincian pagu yang dinaikkan","second":"Keterangan perencana","odds":50},
	"turn":{"name":"Ikut arisan Hendra","detail":"giliranmu menang","owed":0,"proof":"Mutasi kas","second":"Catatan Hendra","odds":40},
	"flag":{"name":"Pinjam bendera CV Bina Karya","detail":"lolos syarat hari ini","owed":0,"proof":"Surat kuasa","second":"Keterangan pemilik CV","odds":35},
	"thin":{"name":"Kurangi mutu barang","detail":"biaya turun 35%","owed":3,"proof":"Foto barang","second":"Berita acara palsu","odds":45}
}
const HARM={
	"renovasi":["sari","“Atap ruang kelas SDN 3 bocor. Anak-anak belajar sambil memegang payung. Bukankah itu baru direnovasi?”"],
	"gedung":["sari","“Plafon perpustakaan jatuh tadi pagi. Untung belum ada anak yang masuk.”"],
	"penerangan":["laras","“Lampu jalan yang baru dipasang mati semua. Semalam seorang pengemudi ojek jatuh di sana.”"],
	"laptop":["sari","“Dari dua puluh laptop, tujuh mati di hari ujian. Anak-anaknya mengulang minggu depan.”"],
	"printer":["agus","“Antrean surat keterangan sampai ke jalan. Semua pencetaknya macet.”"],
	"cctv":["laras","“Ada penjambretan di pasar. Kameranya terpasang, tetapi tidak merekam apa-apa.”"],
	"servis":["maya","“Data pasien hilang setelah komputernya diservis. Kami menulis ulang dengan tangan.”"],
	"jaringan":["maya","“Internet puskesmas putus. Ambulans dipanggil lewat orang yang berlari.”"],
	"web":["wulan","“Situs layanan mati sejak pagi. Warga mengira mereka yang salah.”"],
	"aplikasi":["wulan","“Aplikasinya membocorkan nomor telepon warga. Semalam ada nenek yang tertipu.”"],
	"logistik":["maya","“Vaksinnya datang dalam keadaan hangat. Semuanya harus dibuang.”"],
	"kebersihan":["maya","“Bangsal anak belum dibersihkan tiga hari. Dua pasien terinfeksi.”"],
	"keamanan":["sari","“Gudang sekolah dibobol. Penjaganya ternyata cuma ada di kertas.”"],
	"olahraga":["sari","“Ring basketnya roboh waktu dipakai lomba. Pelatihnya patah tangan.”"],
	"percetakan":["sari","“Halaman bukunya lepas dan terbalik. Guru mengajar dari fotokopi.”"],
	"taman":["laras","“Ayunan di taman patah. Seorang anak dibawa ke puskesmas.”"],
	"katering":["maya","“Dua belas orang sakit perut setelah makan siang dari katering itu. Dua masih diinfus.”"],
	"seragam":["sari","“Jahitan seragamnya lepas dalam seminggu. Orang tua murid membeli lagi dengan uang sendiri.”"],
	"furnitur":["sari","“Bangku baru di kelas empat ambruk. Dimas kecil kakinya dijahit.”"],
	"":["ibu","“Tetangga cerita barang dari proyekmu sudah rusak. Ibu jawab apa, Nak?”"]
}
const FALLEN={"tigor":"“Kami tutup hari ini. Tiga tender kalah, padahal hitungan kami benar. Dua adikku sekarang mencari kerja harian.”","udin":"“Toko kujual, Dik. Rencananya buat anakku. Aku tidak paham kenapa syarat tendernya selalu berubah.”"}

static func fresh() -> Dictionary:
	return {"ring":{},"traces":[],"deals":{"day":0,"list":{}},"mail":[],"harm":[],"closed":[],"jailed":{},"dirty":0,"turn":0,"flag":{},"chase":0,"told":0,"whistle":false,"staff":0,
		"grief":0,"stage":0,"confessed":false,"war":{"next":0,"quiet":0,"offered":false}}

static func name_of(id:String) -> String: return People.PEOPLE[id].name
static func office(kind:String) -> int:
	for k in Catalog.SERVICES: if kind in Catalog.SERVICES[k]: return k
	return 4

# Someone of yours in the office that runs this kind of tender, or in the
# town hall, which signs for all of them.
static func helper(g,kind:String,mode="") -> String:
	var found=""
	for place in [office(kind),4]:
		for id in g.d.inside.ring:
			if OFFICERS[id]!=place or (mode!="" and not mode in nature(id).can): continue
			if mode=="" or unwilling(g,id)=="": return id
			if found=="": found=id
	return found

# Why somebody of yours will not help today, or an empty string.
static func unwilling(g,id:String) -> String:
	if heat(g)>=nature(id).fear and nature(id).fear<100: return "%s tidak berani. Kecurigaan harus di bawah %d."%[name_of(id),nature(id).fear]
	if g.d.day<g.d.inside.ring[id].get("rest",0): return "%s minta jeda sampai hari %d."%[name_of(id),g.d.inside.ring[id].rest]
	return ""

static func spare(g) -> int: return g.d.fund-g.reserved()

static func trace(g,act:String,proof:Array,who="",light=false):
	g.d.inside.traces.append({"day":g.d.day,"act":act,"proof":proof,"who":who,"light":light})

static func proofs(list:Array) -> int: return list.reduce(func(sum,item): return sum+item.proof.size(),0)

# Nobody watches a small firm. Attention grows with the contracts.
const ATTENTION=[.5,.8,1.0]
# Part of the price paid up front when the tender was arranged from inside.
const RUSH=.3
static func rushed(g,kind:String) -> bool: return modes(g,kind,true).any(func(mode): return mode in ["leak","steer","markup"])

# Chance per thousand that somebody finds the traces today.
static func danger(g) -> int: return ceili(ATTENTION[g.d.tier]*(.1 if g.Election.protected(g) else (1.4 if g.Election.clean_city(g) else 1.0))*g.d.inside.traces.reduce(func(sum,item): return sum+item.proof.size()*(.2 if item.light else .6),0.0))

# How warm it is getting, 0 to 100.
static func heat(g) -> int: return mini(100,danger(g)*10+proofs(g.d.violations)*12)

# 0 quiet, 1 watched, 2 tapped, 3 about to be raided.
const STAGES=["Tenang","Diawasi","Disadap","Siap digeledah"]
const NOTES=["Belum ada yang memperhatikan.","Saksi mulai bicara. Kejadian lama bisa mendapat bukti baru.","Setiap kecurangan baru hampir pasti meninggalkan dua bukti, dan orang dalammu ketakutan.","Penggeledahan bisa datang malam mana pun."]
static func stage(g) -> int:
	var warm=heat(g)
	return 3 if warm>=100 else (2 if warm>=60 else (1 if warm>=30 else 0))

# Chance per thousand of being found out today.
# While nobody is watching, nobody finds anything: the first warning always
# comes before the first examination.
static func found(g) -> int: return 120 if stage(g)==3 else danger(g)*[0,2,4][stage(g)]

# ---- Winning people over
static func treat(g,id:String) -> String:
	var cost=TREAT[g.d.tier]
	var person=g.known(id)
	if g.d.day<person.get("treated",0)+3: return "Baru saja kamu jamu. Coba lagi hari %d."%(person.treated+3)
	if spare(g)<cost: return "Perlu %s kas bebas."%g.money(cost)
	if not g.spend(1,0): return g.why(1,0)
	person.treated=g.d.day
	if People.PEOPLE[id].honest>=75:
		g.bond(id,-10,"Menolak jamuan")
		g.record("%s menolak. “Kopi saya bayar sendiri.”"%name_of(id))
		return ""
	g.move(g.BUSINESS,name_of(id),cost,"Jamuan")
	g.bond(id,12,"Dijamu")
	if g.roll(100)<40: trace(g,"Menjamu "+name_of(id),["Nota jamuan"],id,true)
	g.record("%s menikmati jamuanmu."%name_of(id))
	return ""

static func odds(g,id:String) -> int:
	var honest=People.PEOPLE[id].honest
	return 0 if honest>=80 else clampi((90-honest)*2+g.relation(id)-60,5,90)

static func recruit(g,id:String) -> String:
	if g.relation(id)<60: return "Perlu relasi 60."
	if g.d.inside.ring.has(id): return "Kalian sudah bekerja sama."
	if not g.spend(1,0): return g.why(1,0)
	g.d.integrity=clampi(g.d.integrity-10,0,100)
	if g.roll(100)<odds(g,id):
		g.d.inside.ring[id]={"owed":0,"next":g.d.day+5,"nephew":false,"wage":0}
		g.bond(id,5,"Setuju membantu dari dalam")
		g.record("“Kita saling bantu saja.” %s sekarang orang dalammu."%name_of(id))
		return ""
	g.bond(id,-30,"Menolak ajakan kotor")
	if People.PEOPLE[id].honest>=80:
		trace(g,"Mengajak %s mengatur tender"%name_of(id),["Laporan "+name_of(id)],"")
		g.record("%s berdiri. “Ini saya laporkan.”"%name_of(id))
	else: g.record("%s menggeleng. “Jangan bicara begitu di sini.”"%name_of(id))
	return ""

static func price_of_leaving(g) -> int: return CLAIM[g.d.tier]*3
static func leave(g,id:String,agreed=0) -> String:
	var cost=agreed if agreed>0 else price_of_leaving(g)
	if spare(g)<cost: return "Perlu %s kas bebas."%g.money(cost)
	g.move(g.BUSINESS,name_of(id),cost,"Uang pisah")
	trace(g,"Uang pisah untuk "+name_of(id),["Mutasi kas"],id)
	if g.roll(100)<30: betray(g,id)
	else:
		drop(g,id)
		g.record("%s menerima uangnya. Kerja sama berakhir."%name_of(id))
	return ""

# ---- Ways to bend a tender
static func key(kind:String,gov:bool) -> String: return kind+("+" if gov else "-")
static func modes(g,kind:String,gov:bool) -> Array:
	var deals=g.d.inside.deals
	return deals.list.get(key(kind,gov),[]) if deals.day==g.d.day else []

static func fee(g,mode:String,job:Dictionary) -> int:
	return {"turn":maxi(100000,roundi(job.base*.05/1000)*1000),"flag":maxi(100000,roundi(job.base*.03/1000)*1000)}.get(mode,0)

static func refused(g,mode:String,job:Dictionary) -> String:
	if mode in modes(g,job.kind,job.gov): return "Sudah diatur untuk paket ini."
	if mode!="flag" and modes(g,job.kind,job.gov).any(func(used): return used!="flag"): return "Satu tender, satu cara. Lebih dari itu terlalu mencolok."
	if mode in ["leak","steer","markup"]:
		if not job.gov or helper(g,job.kind)=="": return "Tidak ada orang dalam di kantor ini."
		var id=helper(g,job.kind,mode)
		if id=="": return "%s tidak bisa membantu dengan cara ini."%name_of(helper(g,job.kind))
		if unwilling(g,id)!="": return unwilling(g,id)
	if mode=="turn":
		if g.reachable("hendra")!="": return g.reachable("hendra")
		if g.d.wins<5 or (g.d.story.told.get("hendra",0)!=1 and g.relation("hendra")<40): return "Hendra belum percaya kepadamu."
		if g.d.day<g.d.inside.turn: return "Giliranmu berikutnya hari %d."%g.d.inside.turn
	if fee(g,mode,job)>spare(g): return "Perlu %s kas bebas."%g.money(fee(g,mode,job))
	return ""

static func use(g,mode:String,job:Dictionary) -> String:
	var error=refused(g,mode,job)
	if error!="": return error
	var d=g.d
	var info=MODES[mode]
	var id=helper(g,job.kind,mode) if mode in ["leak","steer","markup"] else ("hendra" if mode=="turn" else "hadi")
	if d.inside.deals.day!=d.day: d.inside.deals={"day":d.day,"list":{}}
	var list=d.inside.deals.list
	if not list.has(key(job.kind,job.gov)): list[key(job.kind,job.gov)]=[]
	list[key(job.kind,job.gov)].append(mode)
	g.move(g.BUSINESS,name_of(id),fee(g,mode,job),info.name)
	if mode=="turn": d.inside.turn=d.day+20
	if mode=="flag": d.inside.flag={"day":d.day,"kind":job.kind}
	stain(g,mode,job.title,id,job.base)
	return ""

static func stain(g,mode:String,title:String,id:String,value:int):
	var info=MODES[mode]
	trace(g,"%s, %s"%[info.name,title],[info.proof]+([info.second] if g.roll(100)<info.odds+(45 if stage(g)>=2 else 0) else []),id)
	g.d.story.bribes+=1
	g.d.integrity=clampi(g.d.integrity-8,0,100)
	g.strain(6)
	if g.d.inside.ring.has(id):
		var tie=g.d.inside.ring[id]
		if tie.owed==0: tie.next=g.d.day+8+g.roll(7)
		tie.rest=g.d.day+nature(id).rest
		tie.owed+=maxi(50000,roundi(value*info.owed/100000.0)*1000)
	g.record("%s  •  %s"%[info.name,name_of(id)])

# Changes a published tender according to what was arranged today.
static func bend(g,job:Dictionary):
	var list=modes(g,job.kind,job.gov)
	if list.is_empty(): return
	job.modes=list.duplicate()
	job.rivals=job.rivals.duplicate(true)
	if "markup" in list:
		job.markup=1.4
		for rival in job.rivals: rival.price=int(rival.price*1.4)
	if "steer" in list:
		job.rivals.sort_custom(func(a,b): return a.quality<b.quality)
		job.rivals=job.rivals.slice(0,1)
		job.rivals[0].docs-=30
	if "turn" in list:
		for rival in job.rivals:
			rival.price=int(limit(job)*.99)
			rival.quality=mini(rival.quality,62)

static func limit(job:Dictionary) -> int: return int(job.base*job.get("markup",1.0))

# What the leak is worth: every offer, and the highest price that still wins.
static func whisper(g,job:Dictionary) -> String:
	var lines=job.rivals.map(func(rival): return "%s  %s"%[rival.name,g.money(rival.price)])
	var best=0
	for step in range(100,59,-1):
		var price=int(limit(job)*step/100.0)
		if g.evaluate(g.estimate(job,price,95)).win:
			best=price
			break
	return "\n".join(lines)+("\nDengan mutu 95, harga tertinggi yang masih menang: %s."%g.money(best) if best>0 else "\nDengan mutu 95 pun kamu masih kalah. Lengkapi dokumen dahulu.")

static func can_thin(g,q:Dictionary) -> bool:
	return q.get("stage","")=="ship" and q.gov and q.get("event","")=="" and not q.has("thin") and q.get("paid",0)==0 and not q.get("modes",[]).any(func(used): return used!="flag") and helper(g,q.get("kind",""),"thin")!="" and unwilling(g,helper(g,q.kind,"thin"))==""

const THIN=.35
static func thin(g) -> String:
	var q=g.d.project
	if not can_thin(g,q): return "Tidak bisa dilakukan sekarang."
	var saved=roundi(q.cost*THIN)
	q.cost-=saved
	q.profit+=saved
	q.quality=maxi(0,q.quality-25)
	q.promise=q.quality
	q.erase("basket")
	q.thin=true
	stain(g,"thin",q.title,helper(g,q.kind,"thin"),q.price)
	return ""

# A bent win: honest competitors lose more than one tender.
static func won(g):
	var s=g.d.inside
	s.dirty+=1
	for step in [[3,"tigor"],[7,"udin"]]:
		if s.dirty==step[0]:
			s.closed.append(People.PEOPLE[step[1]].firm)
			g.known(step[1])
			mail(g,{"type":"fall","who":step[1],"amount":CLAIM[g.d.tier]})

static func delivered(g,q:Dictionary):
	g.d.inside.harm.append({"day":g.d.day+8+g.roll(8),"kind":q.kind,"title":q.title,"cost":roundi(q.price*.08),"place":office(q.kind),"state":"wait"})

# ---- Messages that want an answer
static func mail(g,item:Dictionary):
	item.until=g.d.day+4
	g.d.inside.mail.append(item)

static func waits(g,type:String) -> bool: return g.d.inside.mail.any(func(item): return item.type==type)

# [speaker, text, [[button, proof or null], ...]]
static func letter(g,m:Dictionary) -> Array:
	var money=g.money(m.get("amount",0))
	if m.type in g.Election.TYPES: return g.Election.letter(g,m)
	if m.type in g.Coach.TYPES: return g.Coach.letter(g,m)
	if m.type in g.Retail.TYPES: return g.Retail.letter(g,m)
	if m.type in g.Dilemma.TYPES: return g.Dilemma.letter(g,m)
	if m.type in g.Patron.TYPES: return g.Patron.letter(g,m)
	if m.type in g.Town.TYPES: return g.Town.letter(g,m)
	match m.type:
		"gossip": return ["ibu","“Tadi ada yang bertanya-tanya soal tendermu di warung. Bukan orang sini. Kamu tidak apa-apa, Nak?”\n\nAda yang mulai memperhatikanmu. Jejakmu masih bisa diurus sebelum ada panggilan.",[["Lanjut",null]]]
		"press": return ["lina","“Saya memegang cerita tentang tender yang kamu menangkan. Besok lusa terbit. Mau memberi tanggapan?”",[["Beri keterangan  •  1 jam  •  reputasi −3",null],["Pasang iklan besar  •  %s  •  berita ditunda"%money,["Kontrak iklan"]],["Tolak berkomentar  •  reputasi −6",null]]]
		"betray": return [m.who,"“Maaf. Mereka menawarkan keringanan kalau saya bicara lebih dulu.”\n\n%s menyerahkan semua yang ia tahu tentangmu."%name_of(m.who),[["Lanjut",null]]]
		"fall": return [m.who,FALLEN[m.who],[["Bantu modal  •  "+money,null],["Diam saja  •  stres +10",null]]]
		"harm":
			var list=scars_of(g,m)
			var scar=list[0]
			var talk=HARM.get(scar.kind,HARM[""])
			var more="" if list.size()==1 else " %d pekerjaan lain juga rusak."%(list.size()-1)
			var ignored=g.d.inside.harm.filter(func(old): return old.state=="left").size()
			if ignored>=5: more+=" Warga berkumpul di depan balai kota membawa namamu."
			elif ignored>=2: more+=" Warga mulai mengumpulkan tanda tangan."
			return [talk[0],talk[1]+"\n\nIni %s, proyek yang mutunya kamu kurangi.%s"%[scar.title.to_lower(),more],[["Perbaiki dengan uangmu  •  "+g.money(bill_of(list)),null],["Bilang itu bukan salahmu  •  stres +15",null]]]
		"vendor": return ["","“Nota yang dulu masih saya simpan. Usaha saya sedang sepi. Kamu pasti paham.”\n\nIa meminta %s."%money,[["Bayar  •  "+money,["Mutasi kas"]],["Tolak  •  bisa melapor",null]],g.Shop.SHOPS[m.shop].name+"  /  Pemasok"]
		"staff": return ["","“Saya menemukan nota yang tidak cocok. Saya punya anak, saya tidak mau ikut terseret.”",[["Beri bonus  •  "+money,["Mutasi kas"]],["Minta tolong diam saja",null],["Berhentikan",null]]]
		"claim":
			if m.kind=="clean": return [m.who,"“Dua tahun lagi saya pensiun. Tolong bereskan semua yang menyebut nama saya.”\n\nIa minta kamu membayar juru buku %s."%money,[["Bereskan  •  "+money,null],["Tolak  •  bisa berkhianat",null]]]
			if m.kind=="gift": return [m.who,"“Puskesmas kekurangan alat tensi dan kasur. Sumbangkan, lalu kita impas.”\n\nNilainya %s."%money,[["Sumbangkan  •  "+money,null],["Tolak  •  bisa berkhianat",null]]]
			var text={"cut":say(g,m,"cut"),"nephew":"“Keponakan saya baru lulus. Taruh saja di kantormu. Tidak perlu masuk tiap hari.”","campaign":"“Kursi kepala bidang sebentar lagi kosong. Saya perlu biaya, dan kamu perlu saya di sana.”","squeeze":say(g,m,"squeeze")}[m.kind]
			if m.kind=="nephew": return [m.who,text,[["Terima  •  %s / 30 hari"%g.money(NEPHEW[g.d.tier]),["Daftar gaji"]],["Tolak  •  bisa berkhianat",null]]]
			return [m.who,text+"\n\nIa meminta %s."%money,[["Bayar  •  "+money,["Mutasi kas","Kuitansi "+name_of(m.who)]]]+([] if m.get("haggled",false) else [["Tawar separuh  •  1 jam",null]])+[["Tolak  •  bisa berkhianat",null]]]
		"stage": return ["nadia","“Ada yang meminta salinan mutasi rekeningmu. Saya tidak boleh bilang siapa.”\n\nKamu mulai diawasi. Kejadian lama bisa mendapat saksi baru.",[["Lanjut",null]]] if m.level==1 else ["dimas","“Teleponku berbunyi aneh tiap kita bicara. Jangan bahas apa pun di ponsel.”\n\nPonselmu disadap. Kecurangan baru hampir pasti meninggalkan dua bukti.",[["Lanjut",null]]]
		"plea": return ["ratih","“Berkasmu sudah setebal dua jari. Kalau kamu datang sendiri malam ini, saya masih bisa menulisnya sebagai pengakuan.”\n\nMengaku hanya bisa sekali. Putusannya ringan, tetapi kamu mengembalikan %s."%money,[["Datang dan mengaku  •  "+money,null],["Abaikan",null]]]
		"war":
			var foe=m.get("foe","hendra")
			if m.kind=="poach": return [foe,taunt(g,m)%name_of(m.who),[["Bayar lebih  •  "+money,["Mutasi kas"]],["Biarkan pergi  •  ia tahu banyak tentangmu",null]]]
			if m.kind=="file": return [foe,taunt(g,m),[["Bongkar rahasianya lebih dulu  •  1 jam  •  peluang 55%",null],["Diam saja  •  berkasnya sampai ke Komisi",null]]]
			if foe!="hendra": return [foe,"“Hendra bermain kecil. Saya tidak. Kota ini cukup untuk dua orang, asal keduanya tahu batas.”",[["Terima  •  "+money,["Mutasi kas","Catatan Gunawan"]],["Tolak  •  integritas +3",null]]]
			return ["hendra","“Daripada saling gigit, lebih baik saling jaga. Kamu ikut arisan, saya berhenti mengganggu.”",[["Terima  •  "+money,["Mutasi kas","Catatan Hendra"]],["Tolak  •  integritas +3",null]]]
	return []

static func say(g,m:Dictionary,kind:String) -> String:
	var lines=VOICE.get(m.who,VOICE.bayu)[kind]
	return lines[posmod(hash([g.d.seed,m.get("until",0),m.who]),lines.size())]

const TAUNTS={
	"hendra":{"poach":["“%s sekarang makan siang dengan saya. Orang seperti itu setia kepada yang membayar lebih.”","“Kamu pikir %s temanmu? Dia teman siapa saja yang sedang menang.”"],
		"file":["“Saya menemukan berkas menarik tentang tendermu. Kira-kira siapa yang mau membacanya?”","“Bapakmu dulu juga ceroboh soal kertas. Kamu mirip sekali dengannya.”"]},
	"gunawan":{"poach":["“%s akan pindah ke gedung baru saya. Ada pemandangannya. Kamu punya apa?”","“Saya tidak merebut %s. Saya cuma membuka pintu, dan dia masuk sendiri.”","“%s sudah tanda tangan. Kamu masih sempat menawar, sampai makan siang.”"],
		"file":["“Pengacara saya menyusun map tentangmu. Tebalnya sudah melebihi proposal gedung saya.”","“Hendra meninggalkan satu lemari penuh catatan. Laci ketiga semuanya namamu.”","“Saya tidak suka ribut. Saya kirim saja kertasnya, biar orang lain yang ribut.”"]}
}
static func taunt(g,m:Dictionary) -> String:
	var lines=TAUNTS[m.get("foe","hendra")][m.kind]
	return lines[posmod(hash([g.d.seed,m.get("until",0)]),lines.size())]

static func scars_of(g,m:Dictionary) -> Array: return m.get("list",[m.index]).map(func(i): return g.d.inside.harm[i])
static func bill_of(list:Array) -> int: return list.reduce(func(sum,scar): return sum+scar.cost,0)

static func pay(g,to:String,amount:int,what:String) -> String:
	if spare(g)<amount: return "Perlu %s kas bebas."%g.money(amount)
	g.move(g.BUSINESS,to,amount,what)
	return ""

# Answers a message. The result text is left in g.message.
static func answer(g,m:Dictionary,index:int) -> String:
	var d=g.d
	var error=""
	if m.type in g.Election.TYPES: return g.Election.answer(g,m,index)
	if m.type in g.Coach.TYPES: return g.Coach.answer(g,m,index)
	if m.type in g.Retail.TYPES: return g.Retail.answer(g,m,index)
	if m.type in g.Dilemma.TYPES: return g.Dilemma.answer(g,m,index)
	if m.type in g.Patron.TYPES: return g.Patron.answer(g,m,index)
	if m.type in g.Town.TYPES: return g.Town.answer(g,m,index)
	match m.type:
		"press":
			if index==0:
				if not g.spend(1,0): return g.why(1,0)
				d.rep=maxi(0,d.rep-3)
				g.bond("lina",5,"Memberi keterangan")
				g.record("Beritanya berimbang. Reputasi −3.")
			elif index==1:
				error=pay(g,"Kabar Arunika",m.amount,"Iklan")
				if error!="": return error
				trace(g,"Membeli iklan supaya berita ditunda",["Kontrak iklan"],"",true)
				if d.audit>0: d.audit+=4
				g.record("Beritanya ditunda, begitu juga pemanggilan. Lina mencatat siapa yang meminta.")
			else:
				d.rep=maxi(0,d.rep-6)
				g.record("“Yang bersangkutan menolak berkomentar.” Reputasi −6.")
		"fall":
			if index==0:
				error=pay(g,name_of(m.who),m.amount,"Bantuan modal")
				if error!="": return error
				d.integrity=clampi(d.integrity+5,0,100)
				g.bond(m.who,15,"Dibantu setelah tutup")
				g.record("%s menerima. Ia tidak tahu kenapa ia kalah."%name_of(m.who))
			else:
				g.strain(10)
				g.record("Pesan itu kamu biarkan terbaca.")
		"harm":
			var list=scars_of(g,m)
			if index==0:
				error=pay(g,"Tukang",bill_of(list),"Perbaikan warga")
				if error!="": return error
				for scar in list: scar.state="fixed"
				d.integrity=clampi(d.integrity+8,0,100)
				g.record("Kerusakan diperbaiki. Tidak ada yang bertanya siapa yang membayar.")
			else:
				for scar in list: scar.state="left"
				g.strain(15)
				d.integrity=clampi(d.integrity-10,0,100)
				trace(g,"Mengurangi mutu, "+list[0].title,["Keluhan warga"]+(["Liputan Kabar Arunika"] if list.size()>2 else []),"")
				g.record("Kerusakannya dibiarkan. Warga mulai mengeluh.")
		"plea":
			if index==0:
				error=pay(g,"Kas kota",m.amount,"Pengembalian uang negara")
				if error!="": return error
				d.inside.confessed=true
				expose(g)
				for item in d.violations: item.light=true
				d.audit=d.day+1
				d.inside.told=2
				d.integrity=clampi(d.integrity+10,0,100)
				g.record("Kamu datang sendiri. Ratih menulis semuanya sebagai pengakuan.")
			else: g.record("Kamu mematikan ponsel.")
		"war":
			error=fight(g,m,index)
			if error!="": return error
		"staff":
			if index==0:
				error=pay(g,g.CREW[m.staff].name,m.amount,"Bonus diam")
				if error!="": return error
				trace(g,"Bonus diam untuk "+g.CREW[m.staff].name,["Mutasi kas"],"")
				g.record(g.CREW[m.staff].name+" menerima bonusnya tanpa menatapmu.")
			else:
				if index==2 and g.hired(m.staff):
					error=g.dismiss(m.staff)
					if error!="": return error
				if g.roll(100)<50:
					expose(g,"Keterangan "+g.CREW[m.staff].name)
					g.record(g.CREW[m.staff].name+" pergi ke Komisi Integritas.")
				else: g.record(g.CREW[m.staff].name+" tidak membicarakannya lagi.")
		"vendor":
			var seller=g.Shop.SHOPS[m.shop].name
			if index==0:
				error=pay(g,seller,m.amount,"Uang diam")
				if error!="": return error
				trace(g,"Uang diam untuk "+seller,["Mutasi kas"],"",true)
				g.record(seller+" menyimpan notanya lagi.")
			else:
				g.Shop.account(g,m.shop).nota=0
				if g.roll(100)<40:
					trace(g,"Nota dilebihkan",["Nota "+seller])
					expose(g,"Keterangan "+seller)
					g.record(seller+" menyerahkan notanya ke Komisi Integritas.")
				else: g.record(seller+" hanya menggertak.")
		"claim":
			if d.inside.ring.has(m.who):
				error=settle(g,m,index)
				if error!="": return error
				if m.get("again",false):
					m.again=false
					return ""
	d.inside.mail.erase(m)
	return ""

static func settle(g,m:Dictionary,index:int) -> String:
	var tie=g.d.inside.ring[m.who]
	var who=name_of(m.who)
	if m.kind=="nephew":
		if index==0:
			tie.nephew=true
			tie.wage=g.d.day+30
			tie.owed=0
			trace(g,"Menggaji titipan "+who,["Daftar gaji"],m.who)
			g.record("Keponakan %s masuk daftar gaji."%who)
			return ""
		return deny(g,m.who)
	if m.kind in ["clean","gift"]:
		if index>0: return deny(g,m.who)
		var problem=pay(g,"Juru buku" if m.kind=="clean" else "Puskesmas",m.amount,"Jasa pembukuan" if m.kind=="clean" else "Sumbangan alat")
		if problem!="": return problem
		tie.owed=0
		tie.next=g.d.day+25
		g.bond(m.who,8,"Permintaannya dipenuhi")
		if m.kind=="clean":
			for item in g.d.inside.traces: if item.who==m.who and item.proof.size()>0: item.proof.pop_back()
			g.d.inside.traces=g.d.inside.traces.filter(func(item): return not item.proof.is_empty())
			g.record("Sebagian jejak yang menyebut %s hilang."%who)
		else:
			g.d.integrity=clampi(g.d.integrity+2,0,100)
			g.record("Alatnya sampai di puskesmas. %s menganggap utangmu lunas."%who)
		return ""
	if index==1 and not m.get("haggled",false):
		if not g.spend(1,0): return g.why(1,0)
		m.haggled=true
		m.again=true
		if g.roll(100)<30+g.relation(m.who)/2.0:
			m.amount=roundi(m.amount*.5/1000)*1000
			g.record("“Baiklah, segitu saja.” %s menurunkan permintaannya."%who)
		else:
			g.bond(m.who,-10,"Tersinggung ditawar")
			g.record("“Saya bukan penjual sayur.” %s tersinggung."%who)
		return ""
	if index==0:
		var error=pay(g,who,m.amount,"Setoran")
		if error!="": return error
		tie.owed=0
		tie.next=g.d.day+(35 if m.kind=="squeeze" else 25)
		g.bond(m.who,5,"Menerima setoran")
		trace(g,"Setoran untuk "+who,["Mutasi kas"]+(["Kuitansi "+who] if g.roll(100)<35 else []),m.who,true)
		g.d.story.bribes+=1
		g.record("%s menerima setorannya."%who)
		return ""
	return deny(g,m.who)

static func deny(g,id:String) -> String:
	g.bond(id,-20,"Permintaannya ditolak")
	g.strain(5)
	if g.roll(100)<40: betray(g,id)
	else:
		if g.d.inside.ring.has(id): g.d.inside.ring[id].next=g.d.day+6
		g.record("“Baik. Saya ingat ini.” %s menutup telepon."%name_of(id))
	return ""

# ---- Hendra does not like a newcomer who plays his game.
# Once he is under investigation, Gunawan takes over his table.
static func rival(g) -> String: return "gunawan" if g.d.story.told.has("kabar") else "hendra"

static func fight(g,m:Dictionary,index:int) -> String:
	var s=g.d.inside
	var foe=m.get("foe","hendra")
	var boss=name_of(foe)
	if m.kind=="poach":
		if not s.ring.has(m.who): return ""
		if index==0:
			var error=pay(g,name_of(m.who),m.amount,"Uang setia")
			if error!="": return error
			trace(g,"Uang setia untuk "+name_of(m.who),["Mutasi kas"],m.who,true)
			g.bond(m.who,5,"Bertahan di pihakmu")
			g.record("%s tetap di pihakmu. %s mencatatnya."%[name_of(m.who),boss])
		else:
			drop(g,m.who)
			for item in s.traces: if item.who==m.who and not item.proof.has("Berkas dari "+boss): item.proof.append("Berkas dari "+boss); break
			g.record("%s kini bekerja untuk %s."%[name_of(m.who),boss])
	elif m.kind=="file":
		if index==0:
			if not g.spend(1,0): return g.why(1,0)
			if g.roll(100)<55:
				s.war.quiet=g.d.day+60
				g.d.rep=mini(100,g.d.rep+2)
				g.record("Lina lebih tertarik pada buku %s. Ia diam untuk sementara. Reputasi +2."%boss)
				return ""
		if s.traces.is_empty(): g.record("Berkasnya kosong. Tidak ada jejakmu yang tersisa.")
		else:
			s.traces[-1].proof.append("Berkas dari "+boss)
			s.traces[-1].light=false
			g.record("Berkas %s sampai ke Komisi Integritas."%boss)
	else:
		if index==0:
			var error=pay(g,boss,m.amount,"Iuran arisan" if foe=="hendra" else "Uang damai")
			if error!="": return error
			trace(g,"Bersekutu dengan "+boss,["Mutasi kas","Catatan "+boss],foe)
			g.bond(foe,maxi(0,45-g.relation(foe)),"Sekutu")
			s.war.quiet=g.d.day+120
			g.d.integrity=clampi(g.d.integrity-10,0,100)
			g.record("Hendra menjabat tanganmu. Giliranmu akan datang." if foe=="hendra" else "Gunawan menuang teh. “Sekarang kita tetangga.”")
		else:
			g.d.integrity=clampi(g.d.integrity+3,0,100)
			g.bond(foe,-10,"Tawarannya ditolak")
			g.record("“Sayang sekali.” %s menutup telepon."%boss)
	return ""

static func strike(g):
	var d=g.d
	var war=d.inside.war
	var foe=rival(g)
	if war.get("foe","hendra")!=foe: war.merge({"foe":foe,"next":d.day+10,"quiet":0,"hits":0,"offered":false},true)
	if d.wins<3 or d.inside.dirty<2 or d.day<maxi(war.next,war.quiet) or not d.case.is_empty() or g.reachable(foe)!="" or (foe=="hendra" and d.story.told.get("hendra",0)==1) or waits(g,"war"): return
	if war.next==0:
		war.next=d.day+4
		return
	war.next=d.day+(8 if foe=="hendra" else 32)+posmod(hash([d.seed,d.day,"perang"]),6 if foe=="hendra" else 17)
	g.known(foe)
	war.hits=war.get("hits",0)+1
	if not war.offered and war.hits>=2:
		war.offered=true
		mail(g,{"type":"war","foe":foe,"kind":"offer","amount":CLAIM[d.tier]*2})
	elif d.inside.ring.size()>0 and posmod(hash([d.seed,d.day,"siapa"]),2)==0: mail(g,{"type":"war","foe":foe,"kind":"poach","who":d.inside.ring.keys()[0],"amount":CLAIM[d.tier]*2})
	else: mail(g,{"type":"war","foe":foe,"kind":"file"})

static func drop(g,id:String):
	g.d.inside.ring.erase(id)
	g.d.inside.mail=g.d.inside.mail.filter(func(item): return not item.type in ["claim","war"] or item.get("who","")!=id)

static func betray(g,id:String):
	drop(g,id)
	for item in g.d.inside.traces: if item.who==id: item.proof.append("Kesaksian "+name_of(id))
	expose(g)
	mail(g,{"type":"betray","who":id})
	g.record("%s bicara kepada Komisi Integritas."%name_of(id))

# Hidden traces become violations, and the hunt begins.
static func expose(g,extra=""):
	var list=g.d.inside.traces
	g.d.inside.traces=[]
	if extra!="" and not list.is_empty(): list[-1].proof.append(extra)
	for item in list:
		g.violate(item.proof,2,item.act,item.light)
		g.d.violations[-1].who=item.who

# ---- Covering up
static func witness(proof:String) -> bool:
	return ["Keterangan","Kesaksian","Laporan","Protes","Keluhan","Percakapan"].any(func(word): return proof.begins_with(word))

static func open_items(g) -> Array: return g.d.inside.traces+(g.d.violations if g.d.case.is_empty() else [])

static func cover_cost(g,how:int) -> int: return [COVER[g.d.tier],COVER[g.d.tier]*2,0][how]
const COVER_ODDS=[85,70,45]

# how: 0 tidy the books, 1 persuade a witness, 2 pressure a witness.
static func cover(g,item:Dictionary,how:int) -> String:
	var found=item.proof.filter(func(proof): return witness(proof)==(how>0))
	if found.is_empty(): return "Tidak ada jejak seperti itu."
	if spare(g)<cover_cost(g,how): return "Perlu %s kas bebas."%g.money(cover_cost(g,how))
	if not g.spend(1,0): return g.why(1,0)
	g.move(g.BUSINESS,["Juru buku","Saksi",""][how],cover_cost(g,how),["Jasa pembukuan","Uang tutup mulut",""][how])
	g.d.integrity=clampi(g.d.integrity-[5,8,15][how],0,100)
	if g.roll(100)<COVER_ODDS[how]:
		for proof in (found if how==0 else found.slice(0,1)): item.proof.erase(proof)
		g.record("%s tidak bisa dipakai lagi sebagai bukti."%(", ".join(found) if how==0 else found[0]))
	elif how==0 and (item.proof.size()<2 or stage(g)<2): g.record("Juru bukunya ragu. Uangmu hangus, buktinya tetap ada.")
	elif how==0:
		item.proof.append("Nota palsu")
		item.light=false
		g.record("Notanya tidak rapi. Sekarang ada bukti baru: nota palsu.")
	elif how==1: g.record("Saksi menolak uangmu.")
	else:
		item.proof.append("Laporan ancaman")
		item.light=false
		expose(g)
		g.record("Saksi melaporkan ancamanmu. Penyelidikan dimulai.")
	g.d.inside.traces=g.d.inside.traces.filter(func(entry): return not entry.proof.is_empty())
	return ""

# ---- Every morning
static func tick(g):
	var d=g.d
	var s=d.inside
	for m in s.mail.duplicate():
		if d.day<=m.until or not m in s.mail: continue
		# Silence is an answer too: the last one, except that nobody is fired.
		var last=letter(g,m)[2].size()-1
		answer(g,m,1 if m.type=="staff" else last)
		s.mail.erase(m)
	for id in s.ring.keys():
		var tie=s.ring.get(id)
		if tie==null: continue
		if tie.nephew and d.day>=tie.wage:
			tie.wage+=30
			if d.fund>=NEPHEW[d.tier]: g.move(g.BUSINESS,"Titipan "+name_of(id),NEPHEW[d.tier],"Gaji titipan")
			else: g.bond(id,-15,"Titipannya tidak digaji")
		if d.day<tie.next or waits(g,"claim") or not d.case.is_empty(): continue
		var known=s.traces.filter(func(item): return item.who==id and not item.light).size()
		if tie.owed>0:
			var kinds=nature(id).asks.filter(func(ask): return ask!="nephew" or not tie.nephew)
			var kind=kinds[g.roll(kinds.size())]
			mail(g,{"type":"claim","who":id,"kind":kind,"amount":COVER[d.tier]*3 if kind=="clean" else roundi(tie.owed*(1.5 if kind=="campaign" else 1.0))})
		elif known>=3: mail(g,{"type":"claim","who":id,"kind":"squeeze","amount":CLAIM[d.tier]*2})
		else: tie.next=d.day+5
	# Complaints are heard together, not one by one.
	if d.day>=s.grief and not waits(g,"harm"):
		var due=range(s.harm.size()).filter(func(i): return s.harm[i].state=="wait" and d.day>=s.harm[i].day)
		if not due.is_empty():
			for i in due: s.harm[i].state="seen"
			due.reverse()
			s.grief=d.day+15
			mail(g,{"type":"harm","index":due[0],"list":due})
	s.traces=s.traces.filter(func(item): return d.day-item.day<60)
	for id in s.jailed.keys():
		if d.day<s.jailed[id]: continue
		s.jailed.erase(id)
		g.record("%s bebas dan kembali ke mejanya."%name_of(id))
	if not d.crew.is_empty() and s.traces.size()>=3 and d.day>=s.staff and g.roll(100)<8:
		s.staff=d.day+30
		var member=d.crew[g.roll(d.crew.size())].id
		mail(g,{"type":"staff","staff":member,"amount":g.CREW[member].wage})
	strike(g)
	press_on(g)
	hunt(g)

# Suspicion has steps, and every step costs something.
static func press_on(g):
	var d=g.d
	var s=d.inside
	if d.audit>0 or not d.case.is_empty(): return
	var step=stage(g)
	if heat(g)<20: s.stage=0
	elif step>s.stage:
		s.stage=step
		if step<3:
			g.known("nadia" if step==1 else "dimas")
			mail(g,{"type":"stage","level":step})
		elif not s.confessed:
			g.known("ratih")
			mail(g,{"type":"plea","amount":maxi(CLAIM[d.tier],roundi(d.fund*.12/1000)*1000)})
			return
	if step>=1 and posmod(hash([d.seed,d.day,"saksi"]),100)<8:
		for item in s.traces:
			if item.light or item.proof.has("Keterangan saksi"): continue
			item.proof.append("Keterangan saksi")
			g.record("Seorang saksi mulai bicara tentang “%s”."%item.act.get_slice(",",0).to_lower())
			break
	if s.traces.is_empty() or g.roll(1000)>=found(g): return
	expose(g)
	if step==3:
		# No gossip, no warning.
		d.audit=d.day+1
		s.told=2
		s.mail=s.mail.filter(func(m): return m.type!="plea")

# Gossip first, then the press, then a summons or a raid.
static func hunt(g):
	var d=g.d
	var s=d.inside
	if d.audit==0 or not d.case.is_empty() or s.chase==0 or g.Election.protected(g): return
	var span=float(d.audit-s.chase)
	if s.told<1 and d.day>=s.chase+ceili(span/3):
		s.told=1
		d.rep=maxi(0,d.rep-2)
		mail(g,{"type":"gossip"})
	if s.told<2 and d.day>=s.chase+ceili(span*2/3):
		s.told=2
		g.known("lina")
		mail(g,{"type":"press","amount":CLAIM[d.tier]*2})

const RAID=6
# The case file. With enough on the table they come without an appointment.
static func summons(g) -> Dictionary:
	var d=g.d
	var s=d.inside
	var file={"stage":"exam","items":d.violations}
	if proofs(d.violations.filter(func(item): return not item.get("light",false)))>=RAID:
		file.raid=true
		for item in s.traces: file.items.append(item)
		s.traces=[]
		# What they carry out of the office only settles the serious things.
		for item in file.items: if item.proof.size()>0 and not item.get("light",false): item.proof.append("Barang sitaan")
	s.chase=0
	s.told=0
	s.mail=s.mail.filter(func(m): return not m.type in ["gossip","press"])
	return file

const HELD=60
static func jail(g,id:String):
	if not (OFFICERS.has(id) or id in g.Contact.all()) or id in g.d.inside.jailed: return
	drop(g,id)
	g.d.inside.jailed[id]=g.d.day+HELD

static func can_talk(g) -> bool: return not g.d.inside.ring.is_empty() and not g.d.inside.whistle

# Naming everyone: the way out, open once.
static func blow_whistle(g):
	var d=g.d
	for id in d.inside.ring.keys(): jail(g,id)
	d.inside.whistle=true
	d.inside.traces=[]
	for item in d.case.items: item.light=true
	if d.case.items.is_empty(): d.case.items.append({"day":d.day,"act":"Mengatur tender","proof":[],"light":true})
	g.bond("ratih",20,"Menjadi saksi pelapor")

static func epilogue(d:Dictionary) -> Array:
	var s=d.get("inside",{})
	var lines=[]
	if s.is_empty(): return lines
	if s.whistle: lines.append("Kamu pernah membuka semua nama, termasuk namamu sendiri.")
	elif s.ring.size()>=2: lines.append("Malam itu kamu mengirim pesan ke nomor pengusaha muda yang baru kalah tender: “Mau dibantu?” Sekarang kamulah Surya.")
	var left=s.harm.filter(func(scar): return scar.state in ["seen","left"]).size()
	if left>0: lines.append("%d pekerjaan rusak masih menunggu diperbaiki."%left)
	if not s.closed.is_empty(): lines.append("%s tutup karena tender yang kamu atur."%" dan ".join(s.closed))
	return lines
