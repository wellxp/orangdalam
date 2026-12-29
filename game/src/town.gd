extends RefCounted
# The town moves on its own: seasons that change what work is worth, and one
# firm at a time that rises and has to be beaten.

const TYPES=["kota"]
const START=40
const LENGTH=10
# ease: how much of the limit the work costs less (or more, when negative).
const EVENTS={
	"sekolah":{"name":"Tahun ajaran baru","kinds":["seragam","furnitur","olahraga","percetakan"],"ease":.05,"text":"“Sekolah belanja serentak minggu ini. Pagunya longgar, gudangnya kosong.”"},
	"banjir":{"name":"Banjir di tepi sungai","kinds":["logistik","kebersihan","gedung","penerangan"],"ease":.05,"text":"“Air sudah turun, lumpurnya belum. Kota butuh orang yang bisa bekerja hari ini juga.”"},
	"festival":{"name":"Festival Arunika","kinds":["katering","percetakan","keamanan","taman"],"ease":.05,"text":"“Festivalnya dimajukan. Panitia panik, dan orang panik jarang menawar.”"},
	"digital":{"name":"Layanan kota pindah ke daring","kinds":["laptop","jaringan","web","aplikasi","servis"],"ease":.05,"text":"“Semua dinas harus daring sebelum akhir bulan. Mereka belum punya komputernya.”"},
	"besi":{"name":"Harga bahan bangunan naik","kinds":["renovasi","gedung","taman","penerangan"],"ease":-.04,"text":"“Harga semen naik lagi. Kontrak lama jadi rugi, kontrak baru jadi tipis.”"},
	"hemat":{"name":"Anggaran kota dipotong","kinds":["seragam","furnitur","logistik","laptop","kebersihan"],"ease":-.03,"text":"“Balai Kota memotong belanja. Paketnya tetap ada, untungnya yang hilang.”"},
	"pabrik":{"name":"Pabrik baru dibuka","kinds":["atk","katering","keamanan","cctv","logistik"],"ease":.05,"text":"“Pabrik di utara mulai beroperasi. Mereka butuh semuanya, dari pulpen sampai penjaga.”"},
	"akhir":{"name":"Penyerapan akhir anggaran","kinds":["furnitur","printer","cctv","renovasi","taman"],"ease":.06,"text":"“Sisa anggaran harus habis minggu depan. Jangan tanya saya kenapa selalu begini.”"}
}
# A rising firm needs this many defeats before it falls back.
const ROUNDS=2
const REIGN=30

static func fresh() -> Dictionary: return {"id":"","until":0,"next":0,"past":[],"star":"","rest":0,"left":0,"end":0,"fallen":0}

static func tick(g):
	var d=g.d
	var t=d.town
	if d.end!="" or not d.business or d.wins<3: return
	if t.id!="" and d.day>t.until: t.id=""
	if t.star!="" and (d.day>t.end or t.star in d.inside.closed):
		if not t.star in d.inside.closed: g.record("%s tidak lagi memimpin pasar."%t.star)
		dim(d,20)
	if d.day<START or not d.inside.mail.is_empty() or not d.case.is_empty(): return
	if t.id=="" and d.day>=t.next:
		var pool=EVENTS.keys().filter(func(id): return not id in t.past)
		if pool.is_empty():
			t.past=[t.past[-1]]
			pool=EVENTS.keys().filter(func(id): return not id in t.past)
		t.id=pool[posmod(hash([d.seed,d.day,"kota"]),pool.size())]
		t.past.append(t.id)
		t.until=d.day+LENGTH
		t.next=d.day+LENGTH+6+posmod(hash([d.seed,d.day,"musim"]),7)
		g.known("lina")
		g.Insider.mail(g,{"type":"kota","id":t.id})
	elif t.star=="" and d.day>=maxi(START+15,t.rest):
		var firms=g.Catalog.FIRMS.keys().filter(func(firm): return not firm in d.inside.closed and g.Catalog.FIRMS[firm].cash>=500000000 and not (firm=="CV Cakrawala" and d.wins>=12))
		if firms.is_empty(): return
		t.star=firms[posmod(hash([d.seed,d.day,"bintang"]),firms.size())]
		t.left=ROUNDS
		t.end=d.day+REIGN
		g.known("lina")
		g.Insider.mail(g,{"type":"kota","star":t.star})

static func dim(d:Dictionary,pause:int):
	d.town.star=""
	d.town.left=0
	d.town.rest=d.day+pause

static func ease_of(g,kind:String) -> float:
	var t=g.d.town
	return EVENTS[t.id].ease if t.id!="" and g.d.day<=t.until and kind in EVENTS[t.id].kinds else 0.0

# Each new one is a little better than the last.
static func edge(g) -> int: return mini(3+g.d.town.fallen,7)

static func names(kinds:Array,catalog) -> String: return ", ".join(kinds.map(func(kind): return catalog.JOBS[kind].title.to_lower()))

static func letter(g,m:Dictionary) -> Array:
	if m.has("star"): return ["lina","“%s menang di mana-mana bulan ini. Orang mulai bertanya siapa yang berani melawan.”\n\nMutunya naik %d dan harganya lebih tajam di bidang %s. Menang %d kali darinya untuk menghentikannya."%[m.star,edge(g),g.Catalog.FIELDS[g.Catalog.FIRMS[m.star].field].to_lower(),ROUNDS],[["Lanjut",null]]]
	var event=EVENTS[m.id]
	return ["lina",event.text+"\n\n%s sampai hari %d. Laba %s %s."%[event.name,g.d.town.until,"lebih besar untuk" if event.ease>0 else "lebih tipis untuk",names(event.kinds,g.Catalog)],[["Lanjut",null]]]

static func answer(g,m:Dictionary,_index:int) -> String:
	g.d.inside.mail.erase(m)
	return ""

# Called once for every tender the player wins.
static func beaten(g,q:Dictionary):
	var t=g.d.town
	if t.star=="" or not q.get("rivals",[]).any(func(rival): return rival.name==t.star): return
	t.left-=1
	if t.left>0:
		g.record("Kamu mengalahkan %s. Sekali lagi, dan masa jayanya selesai."%t.star)
		return
	t.fallen+=1
	g.d.rep=mini(100,g.d.rep+4)
	g.strain(-15)
	g.record("%s tumbang. Koran menulis namamu di halaman depan. Reputasi +4."%t.star)
	dim(g.d,20)

# One line for the tender page, or an empty string.
static func note(g,kind:String) -> String:
	var ease_now=ease_of(g,kind)
	return "" if ease_now==0 else EVENTS[g.d.town.id].name+": "+("labanya lebih besar" if ease_now>0 else "labanya lebih tipis")+" sampai hari %d."%g.d.town.until
