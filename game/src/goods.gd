extends RefCounted
# Everything that can be bought for daily life, and what it does.
# "eat" and "use" are gone at once. "keep" stays. "gift" is given to somebody.
# calm: less stress every night. lift: percent less energy per job.
# charm: people warm up faster.
const GOODS={
	"kopi":{"name":"Kopi susu","price":18000,"kind":"eat","energy":15,"stress":4},
	"kue":{"name":"Kue tart","price":35000,"kind":"eat","energy":10,"stress":12},
	"padang":{"name":"Nasi rendang","price":38000,"kind":"eat","energy":50,"stress":6},
	"prasmanan":{"name":"Prasmanan keluarga","price":150000,"kind":"eat","energy":70,"stress":20},
	"buah":{"name":"Buah segar","price":25000,"kind":"eat","energy":20,"stress":3},
	"mi":{"name":"Mi instan","price":4000,"kind":"eat","energy":12,"stress":0},
	"vitamin":{"name":"Vitamin","price":45000,"kind":"use","energy":25,"stress":0},
	"tehherbal":{"name":"Teh herbal","price":30000,"kind":"use","energy":0,"stress":15},
	"pijat":{"name":"Koyo dan minyak urut","price":20000,"kind":"use","energy":10,"stress":6},
	"parsel":{"name":"Parsel","price":250000,"kind":"gift","bond":8},
	"bunga":{"name":"Buket bunga","price":120000,"kind":"gift","bond":5},
	"kamus":{"name":"Buku strategi bisnis","price":150000,"kind":"keep","lift":2},
	"agenda":{"name":"Agenda kulit","price":200000,"kind":"keep","lift":2},
	"kemeja":{"name":"Kemeja rapi","price":250000,"kind":"keep","charm":1},
	"sepatu":{"name":"Sepatu nyaman","price":450000,"kind":"keep","lift":3},
	"jas":{"name":"Jas setelan","price":2500000,"kind":"keep","charm":2},
	"kasur":{"name":"Kasur empuk","price":3500000,"kind":"keep","calm":4},
	"sofa":{"name":"Sofa","price":5500000,"kind":"keep","calm":3},
	"lukisan":{"name":"Lukisan","price":8000000,"kind":"keep","calm":2,"charm":1},
	"hp":{"name":"Ponsel baru","price":4500000,"kind":"keep","charm":1},
	"laptopku":{"name":"Laptop pribadi","price":9500000,"kind":"keep","lift":4},
	"tv":{"name":"Televisi besar","price":7000000,"kind":"keep","calm":3},
	"kulkas":{"name":"Kulkas","price":4000000,"kind":"keep","calm":2},
	"ac":{"name":"Penyejuk udara","price":4800000,"kind":"keep","calm":4},
	"cat":{"name":"Cat rumah baru","price":1200000,"kind":"keep","calm":1},
	"pompa":{"name":"Pompa air","price":1800000,"kind":"keep","calm":2},
	"sepeda":{"name":"Sepeda","price":3200000,"kind":"keep","lift":2,"calm":1},
	"treadmill":{"name":"Treadmill","price":7500000,"kind":"keep","lift":4},
	"raket":{"name":"Raket","price":600000,"kind":"keep","calm":1},
	"tanaman":{"name":"Tanaman hias","price":350000,"kind":"keep","calm":1},
	"akuarium":{"name":"Akuarium","price":2200000,"kind":"keep","calm":2},
	"cincin":{"name":"Cincin emas","price":6000000,"kind":"keep","charm":1},
	"arloji":{"name":"Arloji mewah","price":35000000,"kind":"keep","charm":2},
	"emas":{"name":"Emas batangan 10 gram","price":15000000,"kind":"gold"}
}
# Stop on the map -> goods, and the supplier whose door it is.
const STORES={
	14:["kamus","agenda"],15:["kemeja","sepatu","jas"],16:["kasur","sofa","lukisan"],
	17:["hp","laptopku","tv","kulkas","ac"],18:["cat","pompa"],19:["raket","sepeda","treadmill"],
	20:["padang","prasmanan"],21:["bunga","tanaman","akuarium"],22:["mi","buah","parsel"],
	23:["vitamin","tehherbal","pijat"],24:["emas","cincin","arloji"],25:["kopi","kue"]
}
const SUPPLIER={14:"kertas",15:"melati",16:"jati",17:"datakom",18:"kokoh",19:"arena",20:"dapur",21:"rindang"}
const ABOUT={
	14:"Kertas, buku, dan alat tulis sampai ke langit-langit.",15:"Mesin jahit tidak berhenti sejak pagi.",16:"Bau kayu jati dan pelitur.",
	17:"Layar menyala di semua dinding.",18:"Cat, pipa, dan semen untuk segala urusan.",19:"Bola menggelinding ke kakimu.",
	20:"Dapur besar dengan meja panjang di depan.",21:"Hijau dan sejuk, langsung dari kebun.",22:"Semua kebutuhan rumah ada di sini.",
	23:"Apoteker siap memberi saran.",24:"Harga emas berubah setiap hari.",25:"Lampu hangat, musik pelan."}
const CAPS={"calm":15,"lift":15,"charm":4}

static func fresh() -> Dictionary: return {"have":{},"used":{}}

static func total(g,what:String) -> int:
	var sum=0
	for id in g.d.goods.have: sum+=GOODS[id].get(what,0)
	return mini(CAPS[what],sum)

static func price(g,id:String) -> int:
	if id!="emas": return GOODS[id].price
	var wave=.05*sin(g.d.day/11.0+posmod(g.d.seed,7))+(posmod(hash([g.d.seed,g.d.day,"emas"]),41)-20)/1000.0
	return roundi(GOODS.emas.price*(1+.0006*g.d.day+wave)/10000)*10000

static func resale(g,id:String) -> int:
	if GOODS[id].kind=="gift": return 0
	return roundi(price(g,id)*(.97 if id=="emas" else .5)/1000)*1000

static func value(g) -> int:
	var sum=0
	for id in g.d.goods.have: sum+=resale(g,id)*g.d.goods.have[id]
	return sum

static func describe(id:String) -> String:
	var item=GOODS[id]
	var parts=[]
	if item.get("energy",0)>0: parts.append("energi +%d"%item.energy)
	if item.get("stress",0)>0: parts.append("stres −%d"%item.stress)
	if item.has("calm"): parts.append("stres −%d tiap malam"%item.calm)
	if item.has("lift"): parts.append("hemat energi %d%%"%item.lift)
	if item.has("charm"): parts.append("relasi lebih cepat +%d"%item.charm)
	if item.kind=="gift": parts.append("hadiah, relasi +%d"%item.bond)
	if item.kind=="gold": parts.append("simpanan")
	return ", ".join(parts)

static func buy(g,id:String,shop:String) -> String:
	var item=GOODS[id]
	var cost=price(g,id)
	var used=g.d.goods.used
	if item.kind=="keep" and g.d.goods.have.has(id): return "Kamu sudah punya %s."%item.name.to_lower()
	if item.kind=="eat" and g.eaten()>=3: return "Kamu sudah kenyang. Makan lagi besok."
	if item.kind=="use" and used.get(id,0)==g.d.day: return "Cukup satu kali sehari."
	if g.d.cash<cost: return "Perlu %s uang pribadi, sekarang %s."%[g.money(cost),g.money(g.d.cash)]
	g.move(g.PERSONAL,shop,cost,"Beli "+item.name.to_lower())
	if item.kind in ["eat","use"]:
		g.d.energy=mini(100,g.d.energy+item.get("energy",0))
		g.strain(-item.get("stress",0))
		if item.kind=="eat": g.d.meals={"day":g.d.day,"n":g.eaten()+1}
		else: used[id]=g.d.day
	else: g.d.goods.have[id]=g.d.goods.have.get(id,0)+1
	g.record("%s −%s"%[item.name,g.money(cost)])
	return ""

static func sell(g,id:String) -> String:
	if not g.d.goods.have.has(id): return "Barang ini tidak ada."
	g.move("Pembeli barang",g.PERSONAL,resale(g,id),"Jual "+GOODS[id].name.to_lower())
	lose(g,id)
	return ""

static func lose(g,id:String):
	g.d.goods.have[id]-=1
	if g.d.goods.have[id]<=0: g.d.goods.have.erase(id)

# A present is kind among friends, and a violation at a public office.
static func give(g,id:String,who:String) -> String:
	if not g.d.goods.have.has(id): return "Kamu tidak membawa hadiah."
	var error=g.reachable(who)
	if error!="": return error
	if g.d.day<g.known(who).get("gifted",0)+7: return "Hadiah berikutnya paling cepat hari %d."%(g.known(who).gifted+7)
	lose(g,id)
	g.known(who).gifted=g.d.day
	if g.People.PEOPLE[who].group==2:
		g.d.integrity=clampi(g.d.integrity-5,0,100)
		if g.People.PEOPLE[who].honest>=75:
			g.bond(who,-8,"Menolak "+GOODS[id].name.to_lower())
			g.Insider.trace(g,"Hadiah untuk "+g.People.PEOPLE[who].name,["Laporan "+g.People.PEOPLE[who].name],who,true)
			g.record("Hadiahmu ditolak dan dicatat.")
			return ""
		g.Insider.trace(g,"Hadiah untuk "+g.People.PEOPLE[who].name,["Nota pembelian"],who,true)
	g.bond(who,GOODS[id].bond,"Menerima "+GOODS[id].name.to_lower())
	return ""
