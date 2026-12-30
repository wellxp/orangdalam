extends RefCounted
# Houses and shop houses around the city that the business buys or leases,
# puts to use and names. A lot is a building described by kampung.gd.

# rent: per week, setup: once, luck: how far one week can stray from the usual.
const USES={
	"":{"name":"Kosong","note":"belum menghasilkan","rent":0.0,"setup":0.0,"luck":0.0,"kinds":["rumah","ruko"]},
	"sewa":{"name":"Dikontrakkan","note":"hasil kecil, selalu tetap","rent":.013,"setup":0.0,"luck":0.0,"kinds":["rumah","ruko"]},
	"kos":{"name":"Kos-kosan","note":"cukup stabil","rent":.023,"setup":.1,"luck":.2,"kinds":["rumah"]},
	"warung":{"name":"Warung makan","note":"ramai atau sepi","rent":.028,"setup":.12,"luck":.7,"kinds":["rumah"]},
	"laundry":{"name":"Laundry","note":"cukup stabil","rent":.023,"setup":.1,"luck":.2,"kinds":["ruko"]},
	"kafe":{"name":"Kafe","note":"ramai atau sepi","rent":.028,"setup":.12,"luck":.7,"kinds":["ruko"]}
}
const LIMIT=[2,6,15,25,40]
const LEASE=.009
const RESALE=.95
const AREA={"Pusat Kota":1.35,"Pasar Baru":1.25,"Pasar Lama":1.15,"Arunika Selatan":.85,"Kawasan Industri":.75}
const LETTERS=20

static func round_to(value:float,step:int) -> int: return roundi(value/step)*step
static func price(kind:String,area:float,floors:int,quarter:String) -> int:
	return round_to(area*(850000 if kind=="ruko" else 650000)*(1+.35*(floors-1))*AREA.get(quarter,1.0),1000000)
static func rent(cost:int) -> int: return round_to(cost*LEASE,10000)
static func setup(lot:Dictionary,use:String) -> int: return round_to(lot.price*USES[use].setup,10000)
static func resale(lot:Dictionary) -> int: return round_to(lot.price*RESALE,1000) if lot.own else 0

static func count(g) -> int: return g.d.lots.size()
static func room(g) -> int: return LIMIT[g.d.tier]-count(g)
static func weekly(lot:Dictionary) -> int: return round_to(lot.price*USES[lot.use].rent,1000)

static func value(g) -> int:
	var sum=0
	for id in g.d.lots: sum+=resale(g.d.lots[id])
	return sum

# Rent that falls due until a day.
static func dues(g,until:int) -> int:
	var sum=0
	for lot in g.d.lots.values(): if not lot.own and lot.due<=until: sum+=lot.rent
	return sum

static func short_of(g,cost:int) -> String:
	var free=maxi(0,g.d.fund-g.reserved())
	return "" if free>=cost else "Perlu %s kas bebas. Sekarang %s."%[g.money(cost),g.money(free)]

static func closed(g) -> String:
	if not g.d.business: return "Perlu usaha terdaftar."
	if g.d.arrears>0: return "Lunasi tunggakan dahulu."
	if room(g)<=0: return "%s boleh memegang %d properti. Naikkan tingkat usahamu atau lepaskan satu."%[g.TIERS[g.d.tier].name,LIMIT[g.d.tier]]
	return ""

# plan: id, kind, price, address, x and z of a building that is still free.
static func take(g,plan:Dictionary,buy:bool) -> String:
	if g.d.lots.has(plan.id): return "Sudah kamu pegang."
	var error=closed(g)
	if error=="": error=short_of(g,plan.price if buy else rent(plan.price))
	if error!="": return error
	if not g.spend(1,5): return g.why(1,5)
	var lot={"kind":plan.kind,"own":buy,"price":plan.price,"rent":rent(plan.price),"due":0 if buy else g.d.day+7,"use":"","name":"","address":plan.address,"x":plan.x,"z":plan.z,"last":0,"since":g.d.day}
	g.d.lots[plan.id]=lot
	g.move(g.BUSINESS,"Pemilik lama" if buy else "Pemilik properti",plan.price if buy else lot.rent,("Beli " if buy else "Sewa ")+title(lot))
	g.record("%s di %s kini %s."%[title(lot).capitalize(),plan.address,"milik usahamu" if buy else "kamu sewa"])
	return ""

static func buy_leased(g,id:String) -> String:
	var lot=g.d.lots[id]
	if lot.own: return "Sudah milikmu."
	if g.d.arrears>0: return "Lunasi tunggakan dahulu."
	var error=short_of(g,lot.price)
	if error!="": return error
	g.move(g.BUSINESS,"Pemilik properti",lot.price,"Beli "+title(lot))
	lot.own=true
	lot.due=0
	g.record(title(lot)+" kini milik usahamu.")
	return ""

# Selling an own building, or handing back the keys of a leased one.
static func leave(g,id:String) -> String:
	if not g.d.lots.has(id): return "Bukan milikmu."
	var lot=g.d.lots[id]
	if lot.own: g.move("Pembeli properti",g.BUSINESS,resale(lot),"Jual "+title(lot))
	g.record(title(lot)+(" dijual." if lot.own else " dikembalikan."))
	g.d.lots.erase(id)
	return ""

static func put_to_use(g,id:String,use:String) -> String:
	var lot=g.d.lots[id]
	if use==lot.use: return ""
	if not lot.kind in USES[use].kinds: return "Bangunan ini tidak cocok."
	if use=="sewa" and not lot.own: return "Bangunan sewaan tidak boleh disewakan lagi."
	var cost=setup(lot,use)
	var error=short_of(g,cost)
	if error!="": return error
	if use!="" and not g.spend(1,5): return g.why(1,5)
	g.move(g.BUSINESS,"Tukang",cost,"Siapkan "+USES[use].name.to_lower())
	lot.use=use
	g.record(title(lot)+": "+USES[use].name.to_lower()+".")
	return ""

static func christen(g,id:String,value:String): g.d.lots[id].name=" ".join(value.strip_edges().split(" ",false)).left(LETTERS)

static func title(lot:Dictionary) -> String: return lot.name if lot.name!="" else {"rumah":"rumah","ruko":"ruko"}[lot.kind]

static func tick(g):
	for id in g.d.lots.keys():
		var lot=g.d.lots[id]
		if lot.own or g.d.day<lot.due: continue
		if g.d.fund<lot.rent:
			g.d.lots.erase(id)
			g.record("Uang sewa %s tidak cukup. Bangunannya diambil kembali."%title(lot))
			continue
		g.move(g.BUSINESS,"Pemilik properti",lot.rent,"Sewa "+title(lot))
		lot.due+=7
	if g.d.day%7!=0: return
	var sum=0
	for id in g.d.lots:
		var lot=g.d.lots[id]
		var usual=weekly(lot)
		if usual==0: continue
		var luck=USES[lot.use].luck
		# The first week counts only the days the place was open.
		var part=minf(1.0,(g.d.day-lot.since)/7.0)
		lot.last=round_to(usual*part*(1-luck+2*luck*posmod(hash([g.d.seed,g.d.day,id]),101)/100.0),1000)
		if lot.last<=0: continue
		g.move("Penyewa" if lot.use in ["sewa","kos"] else "Pelanggan",g.BUSINESS,lot.last,"Hasil "+title(lot))
		sum+=lot.last
	if sum>0: g.record("Hasil properti minggu ini +"+g.money(sum))
