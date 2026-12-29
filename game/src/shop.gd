extends RefCounted
# What each kind of contract needs, and where it can be bought.

# factor: price against the first supplier of a kind. days: delivery. late: odds
# of two more days. honest: below 50 they write whatever invoice you like.
# owner: who really runs it. credit: days to pay for regular customers.
const SHOPS={
	"rani":{"name":"Toko Rani","quality":95,"factor":1.0,"honest":85,"credit":14},
	"hemat":{"name":"Grosir Hemat","quality":70,"factor":.62/.725,"honest":55,"credit":0},
	"karya":{"name":"Gudang Karya","quality":100,"factor":1.1,"honest":70,"credit":14},
	"kertas":{"name":"Sinar Kertas","quality":88,"factor":.95,"honest":60,"credit":14,"days":1,"late":15},
	"melati":{"name":"Konveksi Melati","quality":95,"factor":1.0,"honest":80,"credit":14},
	"garmen":{"name":"Garmen Selatan","quality":88,"factor":.94,"honest":45,"credit":21,"days":2,"late":25},
	"arena":{"name":"Arena Olahraga","quality":95,"factor":1.0,"honest":65,"credit":14},
	"jati":{"name":"Mebel Jati Arum","quality":95,"factor":1.0,"honest":80,"credit":14},
	"selaras":{"name":"Pabrik Selaras","quality":88,"factor":.95,"honest":35,"credit":21,"days":1,"late":15,"owner":"hendra"},
	"datakom":{"name":"Datakom Resmi","quality":95,"factor":1.0,"honest":75,"credit":21},
	"kompak":{"name":"Toko Kompak","quality":70,"factor":.62/.725,"honest":45,"credit":0},
	"rekondisi":{"name":"Cahaya Rekondisi","quality":86,"factor":.68,"honest":10,"credit":0,"fake":true},
	"piksel":{"name":"Studio Piksel","quality":95,"factor":1.0,"honest":75,"credit":14},
	"lepas":{"name":"Pekerja Lepas","quality":70,"factor":.62/.725,"honest":60,"credit":0},
	"kode":{"name":"Rumah Kode","quality":88,"factor":.94,"honest":40,"credit":14,"days":1,"late":30},
	"dapur":{"name":"Dapur Nusa","quality":95,"factor":1.0,"honest":70,"credit":7},
	"murah":{"name":"Katering Murah","quality":70,"factor":.62/.725,"honest":40,"credit":0},
	"warung":{"name":"Warung Ibu","quality":90,"factor":.92,"honest":100,"credit":7,"most":20000000},
	"armada":{"name":"Armada Lintas","quality":95,"factor":1.0,"honest":65,"credit":14},
	"truk":{"name":"Truk Pangkalan","quality":70,"factor":.62/.725,"honest":45,"credit":0},
	"angkutan":{"name":"Angkutan Selatan","quality":88,"factor":.94,"honest":45,"credit":14,"days":1,"late":30},
	"bakti":{"name":"Penyalur Bakti","quality":95,"factor":1.0,"honest":75,"credit":14},
	"harian":{"name":"Tenaga Harian","quality":70,"factor":.62/.725,"honest":50,"credit":0},
	"mandiri":{"name":"Jasa Mandiri","quality":88,"factor":.95,"honest":40,"credit":14,"days":1,"late":15},
	"rindang":{"name":"Kebun Rindang","quality":95,"factor":1.0,"honest":80,"credit":14},
	"kokoh":{"name":"Bangunan Kokoh","quality":95,"factor":1.0,"honest":65,"credit":21},
	"mandor":{"name":"Mandor Borongan","quality":70,"factor":.62/.725,"honest":35,"credit":0},
	"beton":{"name":"Beton Prima","quality":88,"factor":.94,"honest":30,"credit":21,"days":2,"late":20,"owner":"hendra"},
	"sendiri":{"name":"Toko sendiri","quality":95,"factor":1.0,"honest":100,"credit":0},
	"titipan":{"name":"CV Titipan","quality":80,"factor":1.3,"honest":0,"credit":0}
}
# The first is the careful choice of a bid, the second the cheap one.
const SELLERS={
	"atk":["rani","hemat","karya","kertas"],
	"percetakan":["rani","hemat","kertas"],
	"seragam":["melati","hemat","garmen"],
	"olahraga":["arena","hemat","karya"],
	"furnitur":["jati","hemat","selaras"],
	"laptop":["datakom","kompak","rekondisi"],
	"printer":["datakom","kompak","rekondisi"],
	"cctv":["datakom","kompak","rekondisi"],
	"servis":["datakom","kompak","rekondisi"],
	"jaringan":["datakom","kompak","rekondisi"],
	"web":["piksel","lepas","kode"],
	"aplikasi":["piksel","lepas","kode"],
	"katering":["dapur","murah","warung"],
	"logistik":["armada","truk","angkutan"],
	"kebersihan":["bakti","harian","mandiri"],
	"keamanan":["bakti","harian","mandiri"],
	"taman":["rindang","mandor","karya"],
	"penerangan":["kokoh","mandor","beton","karya"],
	"gedung":["kokoh","mandor","beton","karya"],
	"renovasi":["kokoh","mandor","beton","karya"]
}
# Name, share of the goods, usual price of one unit, unit.
const ITEMS={
	"atk":[["Kertas HVS",.5,55000,"rim"],["Pulpen dan spidol",.3,30000,"lusin"],["Map dan buku tulis",.2,25000,"pak"]],
	"seragam":[["Kemeja putih",.45,65000,"potong"],["Celana dan rok",.4,70000,"potong"],["Dasi, topi, sabuk",.15,30000,"set"]],
	"furnitur":[["Meja kerja",.45,1200000,"buah"],["Kursi kantor",.35,650000,"buah"],["Lemari arsip",.2,1500000,"buah"]],
	"olahraga":[["Bola",.35,180000,"buah"],["Raket dan net",.35,250000,"set"],["Matras",.3,400000,"lembar"]],
	"percetakan":[["Kertas buku",.5,60000,"rim"],["Tinta cetak",.3,220000,"kaleng"],["Penjilidan",.2,5000,"buku"]],
	"laptop":[["Laptop",.82,7500000,"unit"],["Tas dan tetikus",.08,250000,"set"],["Lisensi aplikasi",.1,900000,"lisensi"]],
	"printer":[["Printer",.6,2400000,"unit"],["Tinta dan toner",.3,350000,"botol"],["Kabel dan kertas uji",.1,75000,"set"]],
	"cctv":[["Kamera",.5,650000,"unit"],["Perekam video",.3,2200000,"unit"],["Kabel dan pipa",.2,450000,"rol"]],
	"servis":[["Suku cadang",.6,350000,"buah"],["Peranti pembersih",.15,90000,"set"],["Upah teknisi",.25,250000,"hari"]],
	"jaringan":[["Router",.4,1800000,"unit"],["Kabel serat optik",.35,900000,"rol"],["Upah teknisi",.25,250000,"hari"]],
	"web":[["Sewa server",.2,600000,"bulan"],["Upah perancang",.35,450000,"hari"],["Upah pemrogram",.45,550000,"hari"]],
	"aplikasi":[["Sewa server",.2,900000,"bulan"],["Upah pemrogram",.55,650000,"hari"],["Uji keamanan",.25,2500000,"paket"]],
	"katering":[["Beras dan lauk",.6,18000,"porsi"],["Kemasan makan",.15,2500,"buah"],["Upah juru masak",.25,200000,"hari"]],
	"logistik":[["Sewa truk",.55,1100000,"hari"],["Bahan bakar",.25,10000,"liter"],["Upah kuli angkut",.2,180000,"hari"]],
	"kebersihan":[["Upah petugas",.6,160000,"hari"],["Sabun dan cairan",.2,45000,"jeriken"],["Alat pel dan sapu",.2,85000,"set"]],
	"keamanan":[["Upah penjaga",.7,220000,"hari"],["Radio komunikasi",.18,450000,"unit"],["Rompi dan senter",.12,150000,"set"]],
	"taman":[["Tanaman hias",.45,35000,"pot"],["Tanah dan pupuk",.25,40000,"karung"],["Upah tukang kebun",.3,170000,"hari"]],
	"penerangan":[["Tiang lampu",.45,2800000,"buah"],["Lampu LED",.35,850000,"buah"],["Kabel listrik",.2,700000,"rol"]],
	"gedung":[["Cat tembok",.35,650000,"pail"],["Pipa dan keran",.25,120000,"buah"],["Upah tukang",.4,220000,"hari"]],
	"renovasi":[["Semen dan bata",.35,70000,"sak"],["Kayu dan plafon",.3,180000,"lembar"],["Upah tukang",.35,220000,"hari"]]
}

static func plan(quality:int,kind="atk") -> String: return SELLERS[kind][0 if quality==95 else 1]
static func kind_of(q:Dictionary) -> String: return q.get("kind","seragam" if q.get("gov",false) else "atk")

# ---- Dealing with suppliers. "g" is the career, its state lives in d.suppliers.
static func fresh() -> Dictionary: return {"known":{},"owed":[]}

static func account(g,id:String) -> Dictionary:
	if not g.d.suppliers.known.has(id): g.d.suppliers.known[id]={"buys":0,"blocked":false,"nota":0,"next":0}
	return g.d.suppliers.known[id]

static func sellers(g,q:Dictionary) -> Array:
	var list=SELLERS[kind_of(q)].filter(func(id): return q.base<=SHOPS[id].get("most",q.base))
	if g.Retail.level(g,g.Retail.line_of(kind_of(q)))>0: list.append("sendiri")
	if q.has("imposed"): list.append("titipan")
	return list

# Regulars pay less, prices move every week, and Hendra remembers his friends.
static func mood(g,q:Dictionary,id:String) -> float:
	if id=="sendiri": return g.Retail.rate(g,kind_of(q))
	var buys=account(g,id).buys
	var rate=1.0-(.04 if buys>=15 else (.02 if buys>=6 else 0.0))
	if not id in SELLERS[kind_of(q)].slice(0,2) and id!="karya": rate*=1+(posmod(hash([g.d.seed,int(g.d.day/7.0),id]),9)-4)/100.0
	if SHOPS[id].get("owner","")=="hendra" and g.d.wins>=5: rate*=.92 if g.d.story.told.get("hendra",0)==1 else 1.1
	if id in g.d.retail.bought: rate*=.85
	return rate*q.get("deal",{}).get(id,1.0)

static func grade(g,q:Dictionary,id:String) -> int: return g.Retail.quality(g,kind_of(q)) if id=="sendiri" else SHOPS[id].quality

static func debts(g) -> int: return g.d.suppliers.owed.reduce(func(sum,item): return sum+item.amount,0)
static func credit_limit(g) -> int: return int(g.TIERS[g.d.tier].credit/4.0)

# Why a supplier does not wait for its money, or an empty string.
static func no_credit(g,id:String) -> String:
	if SHOPS[id].credit==0: return "hanya tunai"
	if account(g,id).blocked: return "lunasi dulu yang lama"
	if account(g,id).buys<3: return "setelah 3 kali belanja"
	return ""

static func on_credit(g,q:Dictionary,id:String,price:int) -> bool:
	return id in q.get("tempo",[]) and no_credit(g,id)=="" and debts(g)+price<=credit_limit(g)

static func haggle(g,q:Dictionary,id:String) -> String:
	if q.get("deal",{}).has(id): return "Harga untuk kontrak ini sudah dibicarakan."
	if not g.spend(1,0): return g.why(1,0)
	if not q.has("deal"): q.deal={}
	var won=g.roll(100)<mini(75,35+account(g,id).buys*4)
	q.deal[id]=.95 if won else 1.0
	g.record("%s menurunkan harga 5%%."%SHOPS[id].name if won else "%s tidak mau turun."%SHOPS[id].name)
	return ""

# After goods were bought: loyalty, delivery time and what the goods really are.
static func bought(g,q:Dictionary,id:String,price:int,tempo:bool):
	var place=SHOPS[id]
	account(g,id).buys+=1
	if tempo: g.d.suppliers.owed.append({"shop":id,"amount":price,"due":g.d.day+place.credit,"title":q.title})
	if place.get("days",0)>0:
		var wait=place.days+(2 if g.roll(100)<place.late else 0)
		q.arrive=maxi(q.get("arrive",0),g.d.day+wait)
	if place.get("fake",false) and not q.has("fake"):
		q.fake=true
		g.Insider.trace(g,"Barang rekondisi dijual baru, "+q.title,["Nomor seri"]+(["Keterangan gudang"] if g.roll(100)<35 else []))
		g.d.integrity=clampi(g.d.integrity-8,0,100)
	if id=="titipan" and not q.imposed.get("paid",false):
		q.imposed.paid=true
		g.Insider.trace(g,"Belanja di CV Titipan, "+q.title,["Kuitansi CV Titipan"],q.imposed.who,true)
		if g.d.inside.ring.has(q.imposed.who): g.d.inside.ring[q.imposed.who].owed=0
		g.bond(q.imposed.who,5,"Pemasok titipannya dipakai")

# An official may name the shop where the money has to go.
static func impose(g,q:Dictionary):
	var who=g.Insider.helper(g,kind_of(q)) if q.get("gov",false) else ""
	if who!="" and g.roll(100)<25:
		q.imposed={"who":who}
		g.record("%s: “Belanjanya di CV Titipan saja, ya.”"%g.People.PEOPLE[who].name)

static func snubbed(g,q:Dictionary):
	if not q.has("imposed") or q.imposed.get("paid",false): return
	var who=q.imposed.who
	g.bond(who,-15,"Pemasok titipannya dilewati")
	if g.d.inside.ring.has(who):
		g.d.inside.ring[who].owed+=roundi(q.price*.015/1000)*1000
		g.d.inside.ring[who].next=g.d.day+2

# A padded invoice explains where bribe money went. The supplier now knows.
static func hidden(g) -> int: return g.Insider.open_items(g).filter(func(item): return "Mutasi kas" in item.proof).size()

static func nota(g,q:Dictionary,id:String) -> String:
	var spent=0
	for item in g.basket(q): if item.shop==id: spent+=item.price
	if spent==0 or not SHOPS.has(id): return "Belanja dahulu di sini."
	if hidden(g)==0: return "Tidak ada mutasi kas yang perlu ditutupi."
	if q.has("nota"): return "Kontrak ini sudah punya nota tambahan."
	var fee=maxi(50000,roundi(spent*.1/1000)*1000)
	if g.d.fund-g.reserved()<fee: return "Perlu %s kas bebas."%g.money(fee)
	if not g.spend(1,0): return g.why(1,0)
	q.nota=true
	g.d.integrity=clampi(g.d.integrity-8,0,100)
	if SHOPS[id].honest>=50:
		account(g,id).buys=0
		if g.roll(100)<30: g.Insider.trace(g,"Meminta nota palsu di "+SHOPS[id].name,["Laporan "+SHOPS[id].name])
		g.record("%s menolak. “Nota saya sesuai barangnya.”"%SHOPS[id].name)
		return ""
	g.move(g.BUSINESS,SHOPS[id].name,fee,"Nota tambahan",q)
	q.cost+=fee
	q.profit-=fee
	q.paid=q.get("paid",0)+fee
	for item in g.Insider.open_items(g): item.proof.erase("Mutasi kas")
	g.d.inside.traces=g.d.inside.traces.filter(func(item): return not item.proof.is_empty())
	g.Insider.trace(g,"Nota dilebihkan, "+q.title,["Nota "+SHOPS[id].name])
	var book=account(g,id)
	book.nota+=1
	if book.next<=g.d.day: book.next=g.d.day+15+g.roll(15)
	g.record("%s menulis nota yang kamu minta."%SHOPS[id].name)
	return ""

# Every morning: bills fall due, and accomplices think of their own future.
static func tick(g):
	var s=g.d.suppliers
	for item in s.owed.duplicate():
		if g.d.day<item.due: continue
		if g.d.fund>=item.amount:
			g.move(g.BUSINESS,SHOPS[item.shop].name,item.amount,"Bayar tempo")
			s.owed.erase(item)
			if not s.owed.any(func(rest): return rest.shop==item.shop and rest.due<=g.d.day): account(g,item.shop).blocked=false
		elif not account(g,item.shop).blocked:
			account(g,item.shop).blocked=true
			account(g,item.shop).buys=0
			g.record("%s belum dibayar dan berhenti melayanimu."%SHOPS[item.shop].name)
	for id in s.known:
		var book=s.known[id]
		if book.nota>0 and g.d.day>=book.next and g.d.case.is_empty() and not g.Insider.waits(g,"vendor"):
			book.next=g.d.day+40
			g.Insider.mail(g,{"type":"vendor","shop":id,"amount":g.Insider.CLAIM[g.d.tier]})
