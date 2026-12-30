extends RefCounted
# What this player has ever achieved on this device. It outlives a career, so
# a new one starts with something left to find.

const FILE="user://prestasi.cfg"
const LIST={
	"awal":["Kontrak pertama","Selesaikan satu proyek"],
	"bersih":["Tanpa amplop","10 proyek lunas tanpa suap"],
	"besar":["Pemain besar","Capai tingkat usaha tertinggi"],
	"raksasa":["Raksasa tumbang","Kalahkan pesaing yang sedang naik"],
	"pemburu":["Pemburu raksasa","Kalahkan tiga pesaing yang sedang naik"],
	"juragan":["Juragan pasar","Miliki tiga lini toko"],
	"lingkar":["Lingkar dalam","Punya tiga orang dalam sekaligus"],
	"kota":["Orang di balik kursi","Biayai wali kota yang menang"],
	"lunas":["Lepas dari Surya","Lunasi modal dari Surya"],
	"lolos":["Satu nyawa tersisa","Bertahan setelah putusan berat"],
	"bangkit":["Bangkit lagi","Capai Rp100 juta setelah likuidasi"],
	"istana":["Pulang ke rumah besar","Miliki rumah terbaik"],
	"miliar":["Miliarder","Capai Rp1 miliar"],
	"murni":["Miliarder bersih","Capai Rp1 miliar tanpa suap"],
	"kilat":["Kilat","Capai Rp1 miliar sebelum hari 200"],
	"keras":["Kota yang keras","Capai Rp1 miliar di tingkat Sulit"],
	"triliun":["Triliuner","Capai Rp1 triliun"],
	"raja":["Kebal hukum","Bebas dari sidang dengan total korupsi di atas Rp10 miliar"],
	"cukup":["Tahu kapan berhenti","Berhenti sebelum Rp1 miliar"]
}
const ENDINGS=["Saksi Pelapor","Nama Baik Pak Hasan","Miliarder Arunika","Triliuner Arunika","Juragan Arunika","Kaya, tapi Terjerat","Surya Berikutnya","Pemilik Kota","Cukup Sampai Sini","Mulai Lagi","Harga Sebuah Keputusan"]

var keep=true
var found={}
var endings={}
var best=0

func load_file():
	var config=ConfigFile.new()
	if config.load(FILE)!=OK: return
	found=config.get_value("prestasi","found",{})
	endings=config.get_value("prestasi","endings",{})
	best=int(config.get_value("prestasi","best",0))

func save_file():
	if not keep: return
	var config=ConfigFile.new()
	config.set_value("prestasi","found",found)
	config.set_value("prestasi","endings",endings)
	config.set_value("prestasi","best",best)
	config.save(FILE)

static func clean(d:Dictionary) -> bool:
	return d.story.bribes==0 and d.inside.dirty==0 and d.inside.ring.is_empty() and d.patron.taken==0 and preload("res://src/story.gd").conscience(d)=="clean"

static func earned(g,id:String) -> bool:
	var d=g.d
	var rich=d.end=="Miliarder Arunika"
	match id:
		"awal": return d.wins>=1
		"bersih": return d.wins>=10 and clean(d)
		"besar": return d.tier>=2
		"raksasa": return d.town.fallen>=1
		"pemburu": return d.town.fallen>=3
		"juragan": return d.retail.own.size()>=3
		"lingkar": return d.inside.ring.size()>=3
		"kota": return d.election.mine
		"lunas": return d.patron.settled>0
		"lolos": return d.cases==1 and d.end=="" and d.case.is_empty()
		"bangkit": return d.restarts>0 and g.wealth()>=100000000
		"istana": return d.home==g.HOMES.size()-1
		"miliar": return rich
		"murni": return rich and clean(d)
		"kilat": return rich and d.day<200
		"keras": return rich and d.level==2
		"triliun": return d.end=="Triliuner Arunika"
		"raja": return d.bureau.settled>=10000000000 and d.cases==0 and d.verdicts.is_empty()
		"cukup": return d.end=="Cukup Sampai Sini"
	return false

# Names of what is new, so the page can say so.
func check(g) -> Array:
	var fresh=[]
	for id in LIST:
		if found.has(id) or not earned(g,id): continue
		found[id]=g.d.day
		fresh.append(LIST[id][0])
	if not fresh.is_empty(): save_file()
	return fresh

# Counts one ending. Returns true the first time it is seen.
func finish(g,headline:String) -> bool:
	var first=not endings.has(headline)
	endings[headline]=endings.get(headline,0)+1
	if g.d.end=="Miliarder Arunika" and (best==0 or g.d.day<best): best=g.d.day
	save_file()
	return first
