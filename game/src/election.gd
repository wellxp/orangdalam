extends RefCounted
# Who runs the city, and who paid for it. Every candidate is fictional.
# "g" is the career. The state lives in d.election.

const PEOPLE={
	"wening":{"name":"Wening Larasati","trait":"bersih, kurang dikenal","start":31,"honest":true},
	"galih":{"name":"Galih Santosa","trait":"populer, suka uang","start":32,"honest":false},
	"broto":{"name":"Broto Kusumo","trait":"petahana, jaringan kuat","start":34,"honest":false}
}
const TYPES=["election","vote","grant","levy","downfall"]
const WINS=5
const CAMPAIGN=20
const TERM=100
# Percent of what you own: the open limit, and one envelope.
const OFFICIAL=4
const DARK=4
const PUSH=[5,4,3,2,1]
# What a mayor asks for, in percent of what you own.
const ASK=3

static func fresh() -> Dictionary:
	return {"stage":"","start":0,"vote":0,"poll":{},"dark":{},"given":0,"official":{},"hendra":"","dug":false,"mayor":"broto","mine":false,"foe":false,"until":0,"grant":0,"levy":0,"round":0}

static func name_of(id:String) -> String: return PEOPLE[id].name
# Days decide by themselves, so other chances keep their order.
static func chance(g,what:String,count:int) -> int: return absi(hash([g.d.seed,g.d.day,what]))%count

static func protected(g) -> bool: return g.d.election.mine
static func clean_city(g) -> bool: return g.d.election.stage=="term" and PEOPLE[g.d.election.mayor].honest

static func open(g):
	var e=g.d.election
	e.merge({"stage":"campaign","start":g.d.day,"vote":g.d.day+CAMPAIGN,"poll":{},"dark":{},"given":0,"official":{},"dug":false,"round":e.round+1},true)
	for id in PEOPLE: e.poll[id]=float(PEOPLE[id].start+chance(g,id,5)-2)
	# Hendra never bets on an honest candidate.
	e.hendra="" if g.reachable("hendra")!="" else ["galih","broto"][chance(g,"hendra",2)]
	g.Insider.mail(g,{"type":"election"})

static func share(g,id:String) -> int:
	var total=0.0
	for key in g.d.election.poll: total+=g.d.election.poll[key]
	return roundi(100*g.d.election.poll[id]/total)

static func push(g,id:String,points:float): g.d.election.poll[id]=maxf(3,g.d.election.poll[id]+points)

static func part(g,percent:int,least:int) -> int: return maxi(least,roundi(g.wealth()*percent/100000.0)*1000)
static func gift(g) -> int: return part(g,OFFICIAL,1000000)/2
static func envelope(g) -> int: return part(g,DARK,500000)
static func official_left(g) -> int: return 2-g.d.election.given

# Money everybody may see: capped and slow.
static func donate(g,id:String) -> String:
	var e=g.d.election
	if e.stage!="campaign": return "Tidak ada kampanye."
	var amount=gift(g)
	if official_left(g)<=0: return "Batas sumbangan resmi sudah tercapai."
	if g.Insider.spare(g)<amount: return "Perlu %s kas bebas."%g.money(amount)
	g.move(g.BUSINESS,"Tim "+name_of(id),amount,"Sumbangan kampanye resmi")
	e.given+=1
	e.official[id]=e.official.get(id,0)+1
	push(g,id,3)
	g.record("Sumbanganmu untuk %s diumumkan."%name_of(id))
	return ""

static func bankroll(g,id:String,agreed=0) -> String:
	var e=g.d.election
	if e.stage!="campaign": return "Tidak ada kampanye."
	if PEOPLE[id].honest:
		g.Insider.trace(g,"Menawarkan dana gelap kepada "+name_of(id),["Laporan "+name_of(id)])
		g.d.integrity=clampi(g.d.integrity-8,0,100)
		g.record("%s mengembalikan amplopnya dan mencatat namamu."%name_of(id))
		return ""
	var amount=agreed if agreed>0 else envelope(g)
	if g.Insider.spare(g)<amount: return "Perlu %s kas bebas."%g.money(amount)
	var times=e.dark.get(id,0)
	g.move(g.BUSINESS,"Tim "+name_of(id),amount,"Dana kampanye tunai")
	e.dark[id]=times+1
	push(g,id,PUSH[mini(times,PUSH.size()-1)])
	# One campaign is one story, however many envelopes it took.
	var act="Dana gelap kampanye "+name_of(id)
	var noted=["Catatan tim sukses"] if g.roll(100)<25 else []
	var same=g.d.inside.traces.filter(func(item): return item.act==act)
	if same.is_empty(): g.Insider.trace(g,act,["Mutasi kas"]+noted)
	else: for proof in noted: if not proof in same[0].proof: same[0].proof.append(proof)
	g.d.story.bribes+=1
	g.d.integrity=clampi(g.d.integrity-10,0,100)
	g.strain(5)
	g.record("%s tidak akan lupa. Begitu katanya."%name_of(id))
	return ""

# The honest way to hurt a dirty campaign: give Lina something to print.
static func dig(g) -> String:
	var e=g.d.election
	if e.stage!="campaign": return "Tidak ada kampanye."
	if e.dug: return "Bahanmu sudah diserahkan kepada Lina."
	if e.hendra=="": return "Tidak ada yang bisa dibongkar."
	if not g.spend(3,20): return g.why(3,20)
	e.dug=true
	if g.roll(100)<45+g.relation("lina")/2.0:
		push(g,e.hendra,-8)
		g.d.rep=mini(100,g.d.rep+3)
		g.d.integrity=clampi(g.d.integrity+5,0,100)
		g.bond("lina",8,"Memberi bahan berita")
		g.bond("hendra",-20,"Dananya dibongkar")
		g.record("Lina memuat dana Hendra untuk %s. Reputasi +3."%name_of(e.hendra))
	else: g.record("Bahannya belum cukup untuk dimuat.")
	return ""

static func count_votes(g):
	var e=g.d.election
	var best=""
	var top=-1.0
	for id in PEOPLE:
		var votes=e.poll[id]+chance(g,"suara "+id,9)-4
		if votes>top:
			top=votes
			best=id
	var bought=e.dark.keys().size()>=2 and chance(g,"dua kaki",100)<45
	e.mayor=best
	e.stage="term"
	e.until=g.d.day+TERM
	e.mine=e.dark.get(best,0)>0 and not bought
	# Whoever paid for the other side is remembered.
	e.foe=not e.mine and not PEOPLE[best].honest and (e.hendra==best or not e.dark.is_empty())
	e.grant=g.d.day+4
	e.levy=g.d.day+15
	g.Insider.mail(g,{"type":"vote","two":bought})

static func fall(g):
	var e=g.d.election
	e.mine=false
	e.foe=false
	e.until=mini(e.until,g.d.day+15)
	# His aide only remembers those who left enough lying around.
	var tidy=g.Insider.proofs(g.d.inside.traces.filter(func(item): return not item.light))<3
	g.Insider.trace(g,"Membiayai "+name_of(e.mayor),["Buku catatan wali kota"]+([] if tidy else ["Keterangan ajudan"]))
	g.Insider.expose(g)
	g.Insider.mail(g,{"type":"downfall"})

static func tick(g):
	var d=g.d
	var e=d.election
	if d.end!="" or not d.business: return
	match e.stage:
		"":
			if d.wins>=WINS and d.tier>=1 and d.case.is_empty(): open(g)
		"campaign":
			for id in PEOPLE: push(g,id,(chance(g,"arah "+id,5)-2)*.5)
			if e.hendra!="" and (d.day-e.start)%4==0: push(g,e.hendra,2)
			if d.day>=e.vote: count_votes(g)
		"term":
			if d.day>=e.until: return open(g)
			if not e.mine or not d.case.is_empty(): return
			if d.day>=e.grant and not g.Insider.waits(g,"grant"):
				e.grant=d.day+14
				var kinds=["gedung","renovasi","penerangan","taman","seragam","laptop"].filter(func(kind): return g.locked(kind)=="")
				if not kinds.is_empty(): g.Insider.mail(g,{"type":"grant","kind":kinds[chance(g,"paket",kinds.size())]})
			elif d.day>=e.levy and not g.Insider.waits(g,"levy"):
				e.levy=d.day+20
				g.Insider.mail(g,{"type":"levy","amount":part(g,ASK*(1 if d.day<e.until-50 else 2),500000)})
			elif chance(g,"skandal",1000)<4: fall(g)

# In a city that belongs to the other camp some tenders are decided beforehand.
static func fix(g,job:Dictionary):
	if not g.d.election.foe or not job.gov or job.rivals.is_empty() or absi(hash([g.d.seed,g.d.day,job.kind,"diatur"]))%5>=2: return
	job.rigged=true
	var friend=job.rivals[0]
	friend.price=int(job.base*.82)
	for part in ["quality","docs","exp","rep","cap"]: friend[part]=maxi(friend[part],96)

static func can_protest(q:Dictionary) -> bool: return q.get("stage","")=="lost" and q.get("gov",false) and not q.has("protest")

# A formal objection. It only works when something was really wrong.
static func protest(g) -> String:
	var q=g.d.project
	if not can_protest(q): return "Tidak ada hasil yang bisa disanggah."
	if not g.spend(2,10): return g.why(2,10)
	q.protest=true
	if q.has("rigged") and g.roll(100)<30+roundi(q.docs*.4):
		q.stage="sign"
		q.report="Sanggahan diterima. Nilai pesaing ternyata diatur, dan kontraknya kini milikmu."
		g.d.rep=mini(100,g.d.rep+2)
		g.record("Sanggahan diterima.")
	else: g.record("Sanggahan ditolak. Panitia menilai prosesnya sah.")
	return ""

static func appoint(g,kind:String) -> String:
	# His own crews help, so one job more than usual fits.
	if g.active().size()>g.slots(): return "Semua slot proyek terpakai."
	var job=g.contract(true,1.0,kind)
	job.markup=1.15
	job.base*=2
	var q=g.estimate(job,int(job.base*1.12/1000)*1000,95)
	q.dp=int(q.price*.5)
	if g.d.fund-g.reserved()+q.dp<q.cost+q.get("bond",0): return "Modalmu belum cukup untuk paket ini."
	g.d.ledger.projects+=1
	q.no="P%03d %s"%[g.d.ledger.projects,q.title]
	q.stage="sign"
	q.final="sign"
	q.protest=true
	q.report="Penunjukan langsung dari %s. Tidak ada peserta lain."%name_of(g.d.election.mayor)
	if not g.d.project.is_empty(): g.d.parked.append(g.d.project)
	g.d.project=q
	g.Insider.trace(g,"Penunjukan langsung, "+q.title,["Surat penunjukan"]+(["Keterangan panitia"] if g.roll(100)<30 else []))
	g.Insider.won(g)
	g.record("Penunjukan langsung: "+q.title)
	return ""

# Same shape as the letters in insider.gd, with the sender as fourth entry.
static func letter(g,m:Dictionary) -> Array:
	var e=g.d.election
	var mayor=name_of(e.mayor)
	var money=g.money(m.get("amount",0))
	match m.type:
		"election": return ["lina","“Dalam %d hari Arunika memilih wali kota. Pengusaha mulai memilih kubu. Kamu di mana?”\n\nHalaman Pemilihan kini ada di ponselmu."%CAMPAIGN,[["Lanjut",null]]]
		"vote":
			var after="Kantornya kini terbuka untukmu." if e.mine else ("Ia tahu kamu juga membayar lawannya." if m.get("two",false) else ("Tender pemerintah diawasi lebih ketat, dan pembayaran lebih cepat." if PEOPLE[e.mayor].honest else ("Kubu lawan berkuasa. Sebagian tender bisa sudah diatur untuk mereka." if e.foe else "Kota berjalan seperti biasa.")))
			return ["lina","“%s terpilih menjadi wali kota.”\n\n%s"%[mayor,after],[["Lanjut",null]]]
		"grant": return ["","“Ada paket %s. Tidak perlu tender, uang muka separuh. Kamu siap, kan?”\n\nNilainya dua kali proyekmu yang biasa."%g.Catalog.JOBS[m.kind].title.to_lower(),[["Terima penunjukan langsung",["Surat penunjukan","Keterangan panitia"]],["Tolak",null]],mayor+"  /  Wali kota"]
		"levy": return ["","“Pembangunan butuh partisipasi. Teman lama pasti mengerti.”\n\nIa meminta %s."%money,[["Bayar  •  "+money,["Mutasi kas","Keterangan ajudan"]],["Tolak  •  perlindungan hilang",null]],mayor+"  /  Wali kota"]
		"downfall": return ["lina","“%s ditangkap semalam. Penyidik membawa buku catatannya, dan namamu ada di dalamnya.”\n\nPerlindunganmu hilang dan semua jejak kini dibuka. Makin rapi kamu, makin sedikit yang bisa mereka buktikan."%mayor,[["Lanjut",null]]]
	return []

static func answer(g,m:Dictionary,index:int) -> String:
	var e=g.d.election
	var error=""
	match m.type:
		"grant":
			if index==0:
				error=appoint(g,m.kind)
				if error!="": return error
			else: g.record("Paketnya diberikan kepada orang lain.")
		"levy":
			if index==0:
				error=g.Insider.pay(g,name_of(e.mayor),m.amount,"Setoran")
				if error!="": return error
				g.Insider.trace(g,"Setoran untuk "+name_of(e.mayor),["Mutasi kas"]+(["Keterangan ajudan"] if g.roll(100)<35 else []))
				g.d.story.bribes+=1
				g.record("%s menerima partisipasimu."%name_of(e.mayor))
			else:
				e.mine=false
				e.foe=true
				if g.roll(100)<35: g.Insider.expose(g,"Keterangan ajudan")
				g.record("%s mencoret namamu dari daftar teman."%name_of(e.mayor))
	g.d.inside.mail.erase(m)
	return ""

static func epilogue(d:Dictionary) -> String:
	var e=d.get("election",{})
	if e.is_empty() or e.round==0: return ""
	if e.mine: return "%s memimpin kota dengan uangmu."%name_of(e.mayor)
	if e.official.has(e.mayor) and PEOPLE[e.mayor].honest: return "%s menang tanpa berutang kepada siapa pun, termasuk kamu."%name_of(e.mayor)
	return ""
