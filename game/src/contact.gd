extends RefCounted
# Who decides about a contract. Every office and every private client has its
# own people, with a price, a temper and a home of their own.

const Portal=preload("res://src/portal.gd")
const People=preload("res://src/people.gd")
# The purchasing desk first, then the head of the office.
const OFFICES={6:["sari","sutarjo"],7:["maya","endah"],8:["bayu","burhan"],4:["wulan","wiryo"]}
const FIRMS={"PT Arunika":["dimas"],"Hotel Trunojoyo":["vera"],"Koperasi Karya":["parno"],"Klinik Gunawarman":["tania"],"Kopi Senja":["raka"],"Apartemen Bumi":["samsul"]}
# Who lets a payment lie on the desk.
const CASHIERS={6:"agus",7:"endah",8:"bayu",4:"rizal"}
const HEADS=["sutarjo","endah","burhan","wiryo"]
# A head costs more and changes more, and more people are watching.
const HEAD_PRICE=1.6
const HEAD_WIN=8
const HEAD_SEEN=8

const ASK={
	"sari":"“Berkasmu sudah saya baca. Rapi. Yang lain juga rapi.”",
	"sutarjo":"“Sekolah-sekolah itu saya yang pegang. Kamu serius mau masuk, atau cuma coba-coba?”",
	"maya":"“Penawaranmu masuk. Kalau ada yang mau disampaikan, lewat jam kantor saja.”",
	"endah":"“Anak saya wisuda bulan depan. Biaya gedungnya mahal sekali, ya.”",
	"bayu":"“Yang menawar banyak, lho. Yang datang ke rumah baru dua.”",
	"burhan":"“Di sini paket besar tidak menang karena hitungan. Kamu sudah tahu itu, kan?”",
	"wulan":"“Semua penawaran saya umumkan di papan. Termasuk punyamu.”",
	"wiryo":"“Tanda tangan terakhir ada di meja saya. Meja saya sering penuh.”",
	"dimas":"“Atasan saya cuma lihat dua nama. Mau saya taruh namamu di salah satunya?”",
	"vera":"“Pemasok lama kami tahu caranya berterima kasih. Kamu bagaimana?”",
	"parno":"“Anggota koperasi percaya pilihan saya. Pilihan saya bisa dibantu.”",
	"tania":"“Dokter-dokter di sini tidak peduli siapa pemasoknya. Saya yang peduli.”",
	"raka":"“Kedai saya baru buka cabang. Lagi butuh teman yang pengertian.”",
	"samsul":"“Penghuni apartemen bayar iuran, saya yang belanja. Paham maksud saya?”"
}
const AGAIN=["“Yang kemarin lancar, kan? Kali ini sama saja.”","“Kamu lagi. Senang berurusan dengan orang yang mengerti.”","“Rumah saya masih di tempat yang sama.”"]
const TOLD=["“Saya tahu siapa yang melapor. Masih mau menang di sini?”","“Komisi sempat duduk di kursi itu gara-gara kamu. Silakan, mau bilang apa lagi?”"]

static func agency(g,q:Dictionary) -> String:
	return Portal.entry(g.d.seed,q.get("day",g.d.day),q.get("gov",false),q.get("kind","seragam" if q.get("gov",false) else "atk")).agency

static func office(g,q:Dictionary) -> int: return Portal.AGENCIES.find_key(agency(g,q))

# Everybody behind this contract who can be reached today.
static func behind(g,q:Dictionary) -> Array:
	var ids=OFFICES[office(g,q)] if q.get("gov",false) else FIRMS[agency(g,q)]
	return ids.filter(func(id): return g.reachable(id)=="")

# The one who writes first cares least about the rules.
static func speaker(g,q:Dictionary) -> String:
	var ids=behind(g,q)
	ids.sort_custom(func(a,b): return People.PEOPLE[a].honest<People.PEOPLE[b].honest)
	return "" if ids.is_empty() else ids[0]

static func all() -> Array:
	var ids=[]
	for list in OFFICES.values()+FIRMS.values(): ids.append_array(list)
	return ids

static func cost(amount:int,who:String) -> int: return roundi(amount*HEAD_PRICE/1000)*1000 if who in HEADS else amount
static func win(base:int,who:String) -> int: return mini(90,base+(HEAD_WIN if who in HEADS else 0))
static func seen(base:int,who:String) -> int: return mini(95,base+(HEAD_SEEN if who in HEADS else 0))

# Chance in percent that the envelope comes back, with a report to follow.
static func refusal(g,who:String) -> int:
	if who=="" or g.d.inside.ring.has(who): return 0
	var person=People.PEOPLE[who]
	if person.honest<=65: return 0
	return clampi((person.honest-65)*2-int(maxi(0,g.relation(who)-person.start)/2.0),5,80)

static func title(id:String) -> String: return People.PEOPLE[id].name+"  /  "+People.PEOPLE[id].job

# What arrives after a bid: who, and in which words.
static func request(g,q:Dictionary) -> Array:
	var who=speaker(g,q)
	if who=="": return ["",agency(g,q),"Penawaranmu sedang dinilai. Orang yang biasa dihubungi di sini sedang ditahan."]
	var past=g.d.people.get(who,{})
	var pick=absi(hash([g.d.seed,q.get("no",""),who]))
	var text=ASK[who]
	if past.get("told",0)>past.get("paid",0): text=TOLD[pick%TOLD.size()]
	elif past.get("paid",0)>0: text=AGAIN[pick%AGAIN.size()]
	return [who,title(who),text]

static func remember(g,who:String,what:String):
	if who=="" or not People.PEOPLE.has(who): return
	var person=g.known(who)
	person[what]=person.get(what,0)+1

static func cashier(g,q:Dictionary) -> String:
	if not q.get("gov",false): return ""
	var who=CASHIERS[office(g,q)]
	return who if g.reachable(who)=="" else ""
