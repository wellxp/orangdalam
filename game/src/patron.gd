extends RefCounted
# Surya's money: a large sum early and without questions. The bill comes later,
# and his notebook outlives him.

const TYPES=["modal","tagih","buku"]
const LOAN=[4000000,40000000,200000000,2000000000,15000000000]
const DAYS=35
const MARGIN=.3
const FRIENDS=["rizal","bayu","agus"]

# asked: tiers already offered. taken: how often the money was accepted.
static func fresh() -> Dictionary: return {"debt":0,"due":0,"asked":[],"taken":0,"late":0,"read":false,"ledger":false,"settled":0}

static func gone(g) -> bool: return g.d.story.told.has("kabar")
static func speaker(g) -> String: return "Orang suruhan  /  Pewaris buku Surya" if gone(g) else "Surya  /  Perantara"

static func tick(g):
	var d=g.d
	var p=d.patron
	if d.end!="" or not d.business: return
	for m in d.inside.mail: if m.type=="tagih": m.hand=not gone(g)
	# Hendra keeps a book as well, and it is read on the day he is arrested.
	if gone(g) and d.story.told.get("hendra",0)==1 and not p.get("ledger",false):
		p.ledger=true
		d.inside.traces=d.inside.traces.filter(func(item): return item.who!="hendra" or not item.act.begins_with("Menerima uang muka"))
		g.Insider.trace(g,"Menerima uang muka dari Hendra",["Buku catatan Hendra"])
		g.Bureau.raise(g,15)
		g.Insider.mail(g,{"type":"buku","owner":"Hendra"})
	if gone(g) and p.taken>0 and not p.read:
		p.read=true
		g.Insider.trace(g,"Menerima modal dari Surya",["Buku catatan Surya","Mutasi kas"])
		g.Insider.mail(g,{"type":"buku"})
	if p.debt>0 and d.day>=p.due and not g.Insider.waits(g,"tagih"):
		g.Insider.mail(g,{"type":"tagih","amount":p.debt,"hand":not gone(g)})
	if d.wins<1 or gone(g) or p.debt>0 or d.tier in p.asked or not d.case.is_empty() or not d.inside.mail.is_empty(): return
	p.asked.append(d.tier)
	g.known("surya")
	g.Insider.mail(g,{"type":"modal","amount":LOAN[d.tier]})

static func owed(amount:int) -> int: return roundi(amount*(1+MARGIN)/1000)*1000
# What he takes himself never exceeds half of the free cash.
static func seizure(g) -> int: return mini(g.d.patron.debt,floori(maxi(0,g.Insider.spare(g))/2000.0)*1000)

static func letter(g,m:Dictionary) -> Array:
	var money=g.money(m.get("amount",0))
	match m.type:
		"modal": return ["surya","“Bank menyuruhmu menunggu. Saya tidak. Ada %s di tas ini, dan beberapa nomor yang mau mengangkat teleponmu.”\n\nKembalikan %s dalam %d hari. Rizal, Bayu, dan Agus langsung lebih akrab denganmu."%[money,g.money(owed(m.amount)),DAYS],[["Ambil uangnya  •  +"+money,["Catatan Surya"]],["Tolak  •  integritas +3",null]],speaker(g)]
		"buku": return ["nadia","“Komisi menyita buku catatan %s. Namamu ada di halaman tengah, lengkap dengan jumlahnya.”\n\n%s"%[m.get("owner","Surya"),"Jumlahnya terlalu kecil untuk diurus." if g.Bureau.safe(g) else "Risiko inspeksi naik."],[["Lanjut",null]]]
	var last=g.d.patron.late>=2
	return ["surya","“Saya tidak pernah menagih dua kali kepada orang yang sama. Kepadamu sudah %d kali.”\n\nUtangmu %s."%[g.d.patron.late+1,money] if last else "“Tiga puluh lima hari cepat, ya? Saya tunggu di rumah. Tidak perlu lewat bank.”\n\nUtangmu %s."%money,
		[["Bayar  •  "+money,["Mutasi kas"]],["Pinjamkan nama usahamu  •  utang lunas",["Surat kuasa palsu","Keterangan notaris"]],
		["Tolak  •  ia mengambil sendiri dan membuka bukunya",null] if last else ["Minta waktu 10 hari  •  utang +20%",null]],speaker(g)]

static func answer(g,m:Dictionary,index:int) -> String:
	var d=g.d
	var p=d.patron
	match m.type:
		"modal":
			if index==0:
				g.move("Surya",g.BUSINESS,m.amount,"Modal dari Surya")
				p.debt=owed(m.amount)
				p.due=d.day+DAYS
				p.late=0
				p.taken+=1
				d.integrity=clampi(d.integrity-10,0,100)
				for id in FRIENDS: g.bond(id,25,"Dikenalkan Surya")
				g.Insider.trace(g,"Menerima modal dari Surya",["Catatan Surya"],"",true)
				g.record("Kas bertambah %s. Surya menulis sesuatu di bukunya."%g.money(m.amount))
			else:
				d.integrity=clampi(d.integrity+3,0,100)
				g.record("“Pintunya tetap terbuka.” Surya menutup tasnya.")
		"tagih":
			if index==0:
				var error=g.Insider.pay(g,"Surya",m.amount,"Melunasi Surya")
				if error!="": return error
				g.Insider.trace(g,"Melunasi Surya",["Mutasi kas"],"",true)
				clear(p)
				p.settled+=1
				g.record("Utangmu lunas. Namamu tetap ada di bukunya.")
			elif index==1:
				g.Insider.trace(g,"Meminjamkan nama usaha kepada Surya",["Surat kuasa palsu","Keterangan notaris"])
				d.integrity=clampi(d.integrity-12,0,100)
				g.strain(10)
				clear(p)
				g.record("Usahamu kini punya proyek yang tidak pernah kamu lihat. Utangmu lunas.")
			elif p.late<2:
				p.late+=1
				p.debt=roundi(p.debt*1.2/1000)*1000
				p.due=d.day+10
				g.strain(5)
				g.record("Surya memberi sepuluh hari. Utangmu menjadi %s."%g.money(p.debt))
			else:
				var taken=seizure(g)
				g.move(g.BUSINESS,"Surya",taken,"Diambil Surya")
				g.Insider.trace(g,"Menerima modal dari Surya",["Buku catatan Surya","Keterangan Surya"])
				g.Insider.expose(g)
				p.read=true
				clear(p)
				g.strain(20)
				g.record("%s hilang dari kasmu, dan salinan bukunya sampai ke Komisi Integritas."%g.money(taken))
	d.inside.mail.erase(m)
	return ""

static func clear(p:Dictionary):
	p.debt=0
	p.late=0
	p.due=0
