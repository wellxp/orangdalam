extends RefCounted
# Twenty kinds of work and ten competing firms.

const FIELDS={"barang":"Pengadaan barang","teknologi":"Teknologi","jasa":"Jasa","bangunan":"Bangunan"}
const RISKS={"stock":"stok habis","discount":"barang murah","rain":"hujan","spec":"perubahan spesifikasi","sick":"pekerja sakit","permit":"izin terlambat"}
# Work that has goods to run out of, a delivery that can get wet, or a site that
# needs a permit. Anything can be changed on the way, and anybody can fall ill.
const SUITS={
	"stock":["atk","seragam","furnitur","olahraga","percetakan","laptop","printer","cctv","jaringan","taman","penerangan","gedung","renovasi"],
	"discount":["atk","seragam","furnitur","olahraga","percetakan","laptop","printer","cctv","jaringan","taman","penerangan","gedung","renovasi"],
	"rain":["atk","seragam","furnitur","olahraga","percetakan","laptop","printer","cctv","jaringan","katering","logistik","taman","penerangan","gedung","renovasi"],
	"permit":["cctv","jaringan","kebersihan","keamanan","taman","penerangan","gedung","renovasi"]
}
static func suits(risk:String,job:String) -> bool: return not SUITS.has(risk) or job in SUITS[risk]

# ratio: cost at quality 95 against the limit. need: added to the quality
# requirement. work: days between delivery and inspection. xp: finished
# projects in the same field before the tender opens. chance: event percentage.
const JOBS={
	"atk":{"title":"Paket ATK","field":"barang","ratio":.725,"need":0,"work":0,"xp":0,"risk":"stock","chance":35},
	"seragam":{"title":"Seragam sekolah","field":"barang","ratio":.725,"need":0,"work":0,"xp":0,"risk":"stock","chance":45},
	"furnitur":{"title":"Furnitur kantor","field":"barang","ratio":.7,"need":5,"work":1,"xp":0,"risk":"stock","chance":50},
	"olahraga":{"title":"Alat olahraga","field":"barang","ratio":.72,"need":0,"work":0,"xp":0,"risk":"discount","chance":45},
	"percetakan":{"title":"Cetak buku","field":"barang","ratio":.695,"need":0,"work":1,"xp":0,"risk":"spec","chance":50},
	"laptop":{"title":"Laptop kantor","field":"teknologi","ratio":.74,"need":0,"work":0,"xp":0,"risk":"stock","chance":40},
	"printer":{"title":"Printer dan tinta","field":"teknologi","ratio":.735,"need":0,"work":0,"xp":0,"risk":"discount","chance":35},
	"cctv":{"title":"Pemasangan CCTV","field":"teknologi","ratio":.7,"need":5,"work":1,"xp":0,"risk":"permit","chance":45},
	"servis":{"title":"Servis komputer","field":"teknologi","ratio":.69,"need":0,"work":1,"xp":0,"risk":"sick","chance":45},
	"jaringan":{"title":"Jaringan internet","field":"teknologi","ratio":.68,"need":5,"work":2,"xp":1,"risk":"permit","chance":50},
	"web":{"title":"Situs web","field":"teknologi","ratio":.67,"need":5,"work":2,"xp":2,"risk":"spec","chance":60},
	"aplikasi":{"title":"Aplikasi layanan","field":"teknologi","ratio":.64,"need":10,"work":4,"xp":3,"risk":"spec","chance":70},
	"katering":{"title":"Katering kantor","field":"jasa","ratio":.73,"need":0,"work":0,"xp":0,"risk":"sick","chance":40},
	"logistik":{"title":"Pengiriman logistik","field":"jasa","ratio":.715,"need":0,"work":0,"xp":0,"risk":"rain","chance":60},
	"kebersihan":{"title":"Jasa kebersihan","field":"jasa","ratio":.695,"need":0,"work":1,"xp":0,"risk":"sick","chance":50},
	"keamanan":{"title":"Jasa keamanan","field":"jasa","ratio":.68,"need":5,"work":2,"xp":1,"risk":"sick","chance":50},
	"taman":{"title":"Penataan taman","field":"bangunan","ratio":.695,"need":0,"work":1,"xp":0,"risk":"rain","chance":55},
	"penerangan":{"title":"Lampu jalan","field":"bangunan","ratio":.69,"need":5,"work":2,"xp":0,"risk":"permit","chance":55},
	"gedung":{"title":"Perawatan gedung","field":"bangunan","ratio":.68,"need":5,"work":2,"xp":1,"risk":"sick","chance":50},
	"renovasi":{"title":"Renovasi kantor","field":"bangunan","ratio":.65,"need":10,"work":4,"xp":3,"risk":"rain","chance":65}
}
# Kinds that only one of the two markets publishes.
const PUBLIC_ONLY=["seragam","penerangan"]
const PRIVATE_ONLY=["atk"]
const SERVICES={6:["seragam","furnitur","olahraga","laptop"],7:["kebersihan","logistik","katering","printer"],8:["penerangan","taman","gedung","renovasi"]}

# skill shifts quality. cash limits the contracts a firm can carry. cap: jobs at once.
const FIRMS={
	"CV Cakrawala":{"field":"barang","skill":2,"cash":3000000000,"cap":3},
	"PT Mega Niaga":{"field":"barang","skill":1,"cash":2000000000,"cap":3},
	"CV Tiga Saudara":{"field":"bangunan","skill":-1,"cash":60000000,"cap":1},
	"PT Sumber Rejeki":{"field":"jasa","skill":1,"cash":1500000000,"cap":2},
	"UD Makmur Jaya":{"field":"barang","skill":-2,"cash":40000000,"cap":1},
	"CV Bina Karya":{"field":"bangunan","skill":0,"cash":900000000,"cap":2},
	"PT Nusa Digital":{"field":"teknologi","skill":2,"cash":1200000000,"cap":2},
	"CV Solusi Prima":{"field":"teknologi","skill":0,"cash":120000000,"cap":2},
	"PT Bersih Sentosa":{"field":"jasa","skill":-1,"cash":150000000,"cap":1},
	"PT Graha Mandiri":{"field":"bangunan","skill":2,"cash":1800000000,"cap":3}
}

# The same trades, for the whole country.
const LARGE={"renovasi":["Renovasi rumah sakit","Pembangunan rumah sakit"],"gedung":["Gedung pemerintahan","Stadion kota"],"penerangan":["Lampu jalan provinsi","Lampu jalan tol"],"taman":["Kawasan taman kota","Kawasan olahraga kota"],"jaringan":["Jaringan provinsi","Pusat data nasional"]}
static func title(kind:String,base:int) -> String:
	if base<=2000000000: return JOBS[kind].title
	var step=0 if base<=20000000000 else 1
	return LARGE[kind][step] if LARGE.has(kind) else JOBS[kind].title+[" provinsi"," nasional"][step]

static func kinds(public_job:bool) -> Array:
	return JOBS.keys().filter(func(kind): return not kind in (PRIVATE_ONLY if public_job else PUBLIC_ONLY))

static func market() -> Dictionary:
	var result={}
	for firm in FIRMS: result[firm]={"cash":FIRMS[firm].cash,"jobs":[]}
	return result
