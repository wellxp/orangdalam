extends RefCounted
# Shops the player owns. They earn every week, supply the player's own
# contracts at cost, and can come to rule a whole line of trade.

# kinds: contracts this line supplies. rivals: the two shops that hold it now.
const LINES={
	"alat":{"name":"Toko Alat Tulis","kinds":["atk","percetakan"],"rivals":["kertas","rani"],"part":.7,"icon":"buku"},
	"busana":{"name":"Konveksi","kinds":["seragam","olahraga"],"rivals":["melati","garmen"],"part":.9,"icon":"toko"},
	"mebel":{"name":"Toko Mebel","kinds":["furnitur"],"rivals":["jati","selaras"],"part":1.0,"icon":"kantor"},
	"elektronik":{"name":"Toko Elektronik","kinds":["laptop","printer","cctv","servis","jaringan"],"rivals":["datakom","kompak"],"part":1.4,"icon":"ponsel"},
	"digital":{"name":"Studio Digital","kinds":["web","aplikasi"],"rivals":["piksel","kode"],"part":.9,"icon":"cepat"},
	"dapur":{"name":"Dapur Katering","kinds":["katering"],"rivals":["dapur","murah"],"part":.7,"icon":"makan"},
	"armada":{"name":"Armada Angkutan","kinds":["logistik"],"rivals":["armada","angkutan"],"part":1.2,"icon":"kirim"},
	"tenaga":{"name":"Penyalur Tenaga","kinds":["kebersihan","keamanan"],"rivals":["bakti","mandiri"],"part":.8,"icon":"staf"},
	"bangunan":{"name":"Toko Bangunan","kinds":["gedung","renovasi","penerangan","taman"],"rivals":["kokoh","beton"],"part":1.5,"icon":"rumah"}
}
# power: pull on customers, a rival has 3. rate: own price against the usual
# supplier. stock: goods the shop can hand to the player's projects.
const LEVELS=[
	{"name":"Belum punya","price":0,"power":0.0,"rate":1.0,"quality":0,"stock":0,"tier":0},
	{"name":"Kios","price":15000000,"power":1.0,"rate":.88,"quality":90,"stock":15000000,"tier":1},
	{"name":"Toko","price":60000000,"power":2.5,"rate":.82,"quality":95,"stock":80000000,"tier":1},
	{"name":"Grosir","price":250000000,"power":6.0,"rate":.76,"quality":100,"stock":700000000,"tier":2}
]
const RIVAL=3.0
const TAKEOVER=50000000
const RULE=60
const POLICY=[{"name":"Harga biasa","pull":1.0,"gain":1.0},{"name":"Harga murah","pull":1.5,"gain":.55},{"name":"Harga tinggi","pull":.65,"gain":1.5}]
const GREED=1.9
# Weekly profit against what the shop cost: a base, and more with every customer.
const YIELD=.14
const PULL=.28

static func fresh() -> Dictionary: return {"own":{},"bought":[],"smear":{},"warned":0}

static func line_of(kind:String) -> String:
	for id in LINES: if kind in LINES[id].kinds: return id
	return ""

static func level(g,line:String) -> int: return g.d.retail.own[line].level if g.d.retail.own.has(line) else 0
static func count(g) -> int: return g.d.retail.own.size()
static func price(line:String,step:int) -> int: return roundi(LEVELS[step].price*LINES[line].part)
static func upgrade_price(g,line:String) -> int: return price(line,level(g,line)+1)-price(line,level(g,line))

static func takeover_price(line:String,id:String) -> int:
	return roundi(TAKEOVER*LINES[line].part*(1.4 if Shops().SHOPS[id].get("owner","")=="hendra" else 1.0))

static func Shops(): return load("res://src/shop.gd")

# Share of the customers in one line, in percent.
static func share(g,line:String,plain=false) -> int:
	var step=level(g,line)
	if step==0: return 0
	var mine=LEVELS[step].power
	var others=1.0
	for id in LINES[line].rivals:
		if id in g.d.retail.bought: mine+=2.5
		else: others+=RIVAL*(.35 if g.d.retail.smear.get(id,0)>g.d.day else 1.0)
	if plain: return roundi(100*mine/(mine+others))
	var policy=g.d.retail.own[line].policy
	# Once nobody else is left, high prices no longer drive people away.
	if policy!=2 or share(g,line,true)<RULE: mine*=POLICY[policy].pull
	return roundi(100*mine/(mine+others))

static func rules(g,line:String) -> bool: return line!="" and share(g,line)>=RULE
static func greedy(g,line:String) -> bool: return rules(g,line) and g.d.retail.own[line].policy==2

# What the shop brings in per week, before the luck of that week.
static func weekly(g,line:String) -> int:
	var step=level(g,line)
	if step==0: return 0
	var worth=price(line,step)
	for id in LINES[line].rivals: if id in g.d.retail.bought: worth+=takeover_price(line,id)
	var gain=GREED if greedy(g,line) else POLICY[g.d.retail.own[line].policy].gain
	return roundi(worth*(YIELD+PULL*share(g,line)/100.0)*gain/1000)*1000

static func value(g) -> int:
	var sum=0
	for line in g.d.retail.own: sum+=resale(g,line)
	return sum

static func resale(g,line:String) -> int:
	var sum=price(line,level(g,line))
	for id in LINES[line].rivals: if id in g.d.retail.bought: sum+=takeover_price(line,id)
	return roundi(sum*.9)

static func closed(g,line:String) -> String:
	var step=level(g,line)
	if step+1>=LEVELS.size(): return "Sudah yang terbesar."
	if g.d.tier<LEVELS[step+1].tier: return "Perlu %s."%g.TIERS[LEVELS[step+1].tier].name.to_lower()
	return ""

static func open(g,line:String) -> String:
	if not g.d.business: return "Perlu usaha terdaftar."
	var error=closed(g,line)
	if error!="": return error
	var cost=upgrade_price(g,line)
	if g.d.fund-g.reserved()<cost: return "Perlu %s kas bebas. Sekarang %s."%[g.money(cost),g.money(maxi(0,g.d.fund-g.reserved()))]
	if not g.spend(2,10): return g.why(2,10)
	var step=level(g,line)+1
	g.move(g.BUSINESS,"Arunika Properti",cost,("Buka " if step==1 else "Perbesar ")+LINES[line].name.to_lower())
	if step==1: g.d.retail.own[line]={"level":1,"stock":LEVELS[1].stock,"policy":0,"last":0}
	else:
		g.d.retail.own[line].level=step
		g.d.retail.own[line].stock=LEVELS[step].stock
	g.record("%s: %s dibuka."%[LINES[line].name,LEVELS[step].name] if step==1 else "%s kini sebesar %s."%[LINES[line].name,LEVELS[step].name.to_lower()])
	return ""

static func sell(g,line:String) -> String:
	if level(g,line)==0: return "Toko ini bukan milikmu."
	g.move("Pembeli toko",g.BUSINESS,resale(g,line),"Jual "+LINES[line].name.to_lower())
	for id in LINES[line].rivals: g.d.retail.bought.erase(id)
	g.d.retail.own.erase(line)
	g.record(LINES[line].name+" dijual.")
	return ""

static func set_policy(g,line:String,index:int): g.d.retail.own[line].policy=index

# ---- Rivals
static func not_for_sale(g,line:String,id:String) -> String:
	if id=="rani": return "“Tokoku tidak dijual. Bersaing saja yang sehat, ya.”"
	if level(g,line)<2: return "Perbesar tokomu dahulu."
	return ""

static func acquire(g,line:String,id:String) -> String:
	if id in g.d.retail.bought: return "Sudah milikmu."
	var error=not_for_sale(g,line,id)
	if error!="": return error
	var cost=takeover_price(line,id)
	if g.d.fund-g.reserved()<cost: return "Perlu %s kas bebas."%g.money(cost)
	if not g.spend(2,10): return g.why(2,10)
	var name=Shops().SHOPS[id].name
	g.move(g.BUSINESS,name,cost,"Membeli usaha pesaing")
	g.d.retail.bought.append(id)
	g.d.retail.smear.erase(id)
	g.record(name+" sekarang milikmu.")
	return ""

static func smear_cost(line:String) -> int: return roundi(8000000*LINES[line].part)

# Rumours keep customers away from a rival for two months, and leave a trail.
static func smear(g,line:String,id:String) -> String:
	if level(g,line)==0: return "Buka tokomu dahulu."
	if g.d.retail.smear.get(id,0)>g.d.day: return "Kabarnya masih beredar sampai hari %d."%g.d.retail.smear[id]
	if g.d.fund-g.reserved()<smear_cost(line): return "Perlu %s kas bebas."%g.money(smear_cost(line))
	if not g.spend(1,0): return g.why(1,0)
	var name=Shops().SHOPS[id].name
	g.move(g.BUSINESS,"Perantara",smear_cost(line),"Jasa promosi")
	g.d.retail.smear[id]=g.d.day+60
	g.d.integrity=clampi(g.d.integrity-12,0,100)
	g.Insider.trace(g,"Kabar bohong tentang "+name,["Mutasi kas","Keterangan pemilik "+name])
	g.record("Pelanggan %s mulai menjauh."%name)
	return ""

# ---- Contracts
static func rate(g,kind:String) -> float: return LEVELS[level(g,line_of(kind))].rate
static func quality(g,kind:String) -> int: return LEVELS[level(g,line_of(kind))].quality
static func stock(g,kind:String) -> int: return g.d.retail.own[line_of(kind)].stock
static func take(g,kind:String,amount:int): g.d.retail.own[line_of(kind)].stock-=amount

# Points in an evaluation for having the goods at hand.
static func edge(g,kind:String) -> float: return 2.5*level(g,line_of(kind))

# Competitors buy from whoever rules the line, so their bids go up.
static func press(g,kind:String,base:int,list:Array):
	var line=line_of(kind)
	if not rules(g,line): return
	for rival in list: rival.price=mini(base,int(rival.price*(1.14 if greedy(g,line) else 1.08)/1000)*1000)

# ---- Time
static func tick(g):
	var own=g.d.retail.own
	for line in own:
		var full=LEVELS[own[line].level].stock
		own[line].stock=mini(full,own[line].stock+roundi(full*.2))
	if own.is_empty() or g.d.day%7!=0: return
	var sum=0
	for line in own:
		var luck=.75+posmod(hash([g.d.seed,g.d.day,line]),51)/100.0
		own[line].last=roundi(weekly(g,line)*luck/1000)*1000
		g.move("Pelanggan toko",g.BUSINESS,own[line].last,"Laba "+LINES[line].name.to_lower())
		sum+=own[line].last
	g.record("Laba toko minggu ini +"+g.money(sum))
	for line in own:
		if greedy(g,line) and posmod(hash([g.d.seed,g.d.day,line,"harga"]),100)<30 and not g.Insider.waits(g,"harga"):
			g.known("arif")
			g.Insider.mail(g,{"type":"harga","line":line,"amount":fine(g,line)})
			return

static func fine(g,line:String) -> int: return maxi(2000000,roundi(resale(g,line)*.06/1000)*1000)

const TYPES=["harga"]

static func letter(g,m:Dictionary) -> Array:
	return ["arif","“Warga mengeluh harga %s naik terus, dan hampir tidak ada toko lain. Itu termasuk penyalahgunaan monopoli.”\n\n“Turunkan harganya, atau kami jatuhkan denda %s.”"%[LINES[m.line].name.to_lower(),g.money(m.amount)],[
		["Bayar denda %s  •  reputasi −4"%g.money(m.amount),null],
		["Beri amplop %s"%g.money(roundi(m.amount*.3/1000)*1000),["Mutasi kas","Keterangan saksi"]],
		["Turunkan ke harga biasa  •  integritas +3",null]]]

static func answer(g,m:Dictionary,index:int) -> String:
	var small=roundi(m.amount*.3/1000)*1000
	if index<2 and g.d.fund<(m.amount if index==0 else small): return "Kas usaha belum cukup."
	match index:
		2:
			if g.d.retail.own.has(m.line): g.d.retail.own[m.line].policy=0
			g.d.integrity=clampi(g.d.integrity+3,0,100)
			g.record("Harga diturunkan. Pemeriksaan harga selesai.")
		0:
			g.move(g.BUSINESS,"Komisi Integritas",m.amount,"Denda monopoli")
			g.d.rep=maxi(0,g.d.rep-4)
			g.record("Denda dibayar. Reputasi −4.")
		1:
			g.move(g.BUSINESS,"Pemeriksa harga",small,"Biaya konsultasi")
			g.d.integrity=clampi(g.d.integrity-12,0,100)
			g.Insider.trace(g,"Menyuap pemeriksa harga",["Mutasi kas"]+(["Keterangan saksi"] if g.roll(100)<50 else []))
			g.record("Laporannya hilang dari meja.")
	g.d.inside.mail.erase(m)
	return ""
