extends RefCounted
# Two numbers decide everything: how much was earned with bribes, and how close
# an inspection is. After it come a prosecutor and a judge. Each of them may be
# visited at home. Fictional people, abstract rules. "g" is the career.

const People=preload("res://src/people.gd")
# Below this nobody cares.
const SAFE=1000000000
# Above this an ordinary inspector cannot make it go away.
const GIANT=100000000000
const NEAR=50.0
# Days without anything crooked before people start to forget.
const QUIET=20
const INSPECTORS=["gatot","darto","nurul"]
const BOSS="harsono"
const PROSECUTORS=["marwan","yulia"]
const JUDGES=["subagyo","retno"]
const TYPES=["inspektur","kasus"]
# The part of the open total each of them wants.
const PART={"inspektur":.05,"atasan":.07,"jaksa":.10,"hakim":.20}
const NAMES={"exam":"Inspeksi","jaksa":"Di meja jaksa","sidang":"Sidang"}
const DAYS={"exam":4,"jaksa":5,"sidang":6}
const LAWYER=30
const FINE=.4
const BAN=30

# total: everything earned with bribes. settled: the part somebody closed.
static func fresh() -> Dictionary: return {"total":0,"settled":0,"risk":0.0,"last":0,"who":"","paid":0,"known":{},"tried":[],"round":0}

static func all() -> Array: return INSPECTORS+[BOSS]+PROSECUTORS+JUDGES
static func open(g) -> int: return maxi(0,g.d.bureau.total-g.d.bureau.settled)
static func safe(g) -> bool: return open(g)<SAFE
static func risk(g) -> int: return floori(g.d.bureau.risk)
static func scale(g) -> float: return maxf(0,log(maxf(1,open(g)/float(SAFE)))/log(10))
static func weight(g) -> float: return .1 if g.Election.protected(g) else (1.4 if g.Election.clean_city(g) else 1.0)

static func gain(g,amount:int): g.d.bureau.total+=maxi(0,amount)

# Something happened that people talk about. Small fish are left alone.
static func raise(g,points:float):
	if safe(g) or not g.d.case.is_empty(): return
	g.d.bureau.risk=clampf(g.d.bureau.risk+points*weight(g),0,100)

static func calm(g,points:float): g.d.bureau.risk=maxf(0,g.d.bureau.risk-points)

# One crooked deed: the larger the total, the more it stands out.
static func deed(g):
	g.d.bureau.last=g.d.day
	raise(g,2+2*scale(g))

# What the number moves by on an ordinary day.
static func drift(g) -> float:
	if safe(g) or g.d.day-g.d.bureau.last>QUIET: return -1.0
	return (.5+.6*scale(g))*weight(g)

# ---- Who may be visited, and what it takes
static func reachable(g) -> Array:
	var b=g.d.bureau
	match g.d.case.get("stage",""):
		"jaksa","sidang": return [g.d.case.who]
		"exam": return [BOSS] if g.d.bureau.total>=GIANT or b.who=="" else [b.who,BOSS]
	if risk(g)<NEAR or b.who=="": return []
	return [BOSS] if g.d.bureau.total>=GIANT else [b.who,BOSS]

static func role(g,id:String) -> String: return "atasan" if id==BOSS else ("jaksa" if id in PROSECUTORS else ("hakim" if id in JUDGES else "inspektur"))

static func tried(g,id:String) -> bool: return id in (g.d.bureau.tried if g.d.case.is_empty() else g.d.case.tried)

static func price(g,id:String,double=false) -> int:
	var part=PART[role(g,id)]*(2.0 if g.d.case.get("stage","")=="exam" else 1.0)*(1+.1*mini(5,g.d.bureau.paid))
	var sum=clampi(roundi(open(g)*part),g.Insider.CLAIM[g.d.tier],maxi(g.Insider.CLAIM[g.d.tier],roundi(g.wealth()*.4)))
	return roundi(sum*(2 if double else 1)/1000.0)*1000

static func honest(id:String) -> bool: return People.PEOPLE[id].honest>=80

static func odds(_g,id:String,double=false) -> int:
	return 0 if honest(id) else mini(95,115-People.PEOPLE[id].honest+(20 if double else 0))

# Asking around first, so a refusal is never bad luck.
static func study_cost(g) -> int: return roundi(g.Insider.CLAIM[g.d.tier]*.2/1000)*1000
static func study(g,id:String) -> String:
	if g.d.bureau.known.has(id): return "Kamu sudah tahu wataknya."
	if g.Insider.spare(g)<study_cost(g): return "Perlu %s kas bebas."%g.money(study_cost(g))
	if not g.spend(1,0): return g.why(1,0)
	g.move(g.BUSINESS,"Kenalan lama",study_cost(g),"Cari tahu")
	g.d.bureau.known[id]=true
	g.record("%s: %s"%[People.PEOPLE[id].name,nature(id)])
	return ""

static func nature(id:String) -> String:
	if honest(id): return "tidak bisa dibeli. Uangmu hanya akan jadi masalah baru."
	if People.PEOPLE[id].honest<=40: return "gampang diajak bicara, asal angkanya pantas."
	return "mau, tetapi hati-hati. Uang lebih besar membuatnya lebih berani."

# The envelope arrives. A refusal costs no money, only trouble.
static func bribe(g,id:String,double=false,agreed=0) -> String:
	if not id in reachable(g): return "Ia tidak lagi memegang urusanmu."
	if tried(g,id): return "Ia sudah menolak. Jangan datang lagi."
	var d=g.d
	var b=d.bureau
	var fee=agreed if agreed>0 else price(g,id,double)
	var purse=g.BUSINESS if d.business and g.Insider.spare(g)>=fee else g.PERSONAL
	if purse==g.PERSONAL and d.cash<fee: return "Perlu %s di kas bebas atau uang pribadi."%g.money(fee)
	var name=People.PEOPLE[id].name
	var stage=d.case.get("stage","")
	g.known(id)
	d.story.bribes+=1
	d.integrity=clampi(d.integrity-15,0,100)
	g.strain(10)
	if g.roll(100)>=odds(g,id,double):
		if stage=="":
			b.tried.append(id)
			raise(g,20)
		else:
			d.case.tried.append(id)
			d.case.extra+=1
		g.bond(id,-20,"Menolak uangmu")
		g.record("%s mendorong amplopnya kembali. %s"%[name,"Risiko inspeksi naik." if stage=="" else "Percobaan ini masuk berkas perkaramu."])
		return ""
	g.move(purse,name,fee,"Pemberian uang")
	g.bond(id,10,"Menerima uangmu")
	b.paid+=1
	d.case={}
	b.tried=[]
	b.who=""
	b.risk=0.0
	# Whatever was in the file is closed. Only new profit can be used against you.
	b.settled=b.total
	match stage:
		"": g.record("%s menutup mapmu. Inspeksi batal, dan perbuatan lama tidak dibuka lagi."%name)
		"exam": g.record("%s menulis “tidak ada temuan”. Inspeksi selesai."%name)
		"jaksa": g.record("%s menghentikan penyidikan. Usahamu jalan lagi."%name)
		"sidang":
			g.record("“Tidak terbukti.” %s mengetuk palu. Kamu bebas, dan perkara lama ini tidak bisa dibuka lagi."%name)
	return ""

# ---- The case itself: an inspection, a prosecutor, a judge
static func begin(g):
	var d=g.d
	if d.bureau.who=="": assign(g)
	d.bureau.tried=[]
	d.case={"stage":"exam","due":d.day+DAYS.exam,"extra":0,"tried":[],"items":evidence(g)}
	d.inside.mail=d.inside.mail.filter(func(m): return not m.type in TYPES)
	g.record("Komisi Integritas datang memeriksa usahamu.")

# The latest serious deeds, for the file and for the epilogue.
static func evidence(g) -> Array: return g.d.inside.traces.filter(func(item): return not item.light).slice(-4).duplicate(true)

static func pick(g,list:Array) -> String:
	g.d.bureau.round+=1
	return list[posmod(hash([g.d.seed,g.d.bureau.round,list.size()]),list.size())]

static func assign(g):
	g.d.bureau.who=pick(g,INSPECTORS)
	g.d.bureau.tried=[]
	g.known(g.d.bureau.who)

# Chance in percent that the judge finds you guilty.
static func guilt(g) -> int:
	var c=g.d.case
	return clampi(80+10*c.get("extra",0)-(10 if c.get("reply",1)==0 else 0)-(LAWYER if c.get("lawyer",false) else 0),10,95)

static func lawyer_cost(g) -> int: return maxi(g.Insider.CLAIM[g.d.tier],roundi(mini(roundi(open(g)*.03),roundi(g.wealth()*.1))/1000.0)*1000)
static func lawyer(g) -> String:
	if not g.d.case.get("stage","") in ["jaksa","sidang"] or g.d.case.get("lawyer",false): return "Tidak diperlukan sekarang."
	if g.Insider.spare(g)<lawyer_cost(g): return "Perlu %s kas bebas."%g.money(lawyer_cost(g))
	g.move(g.BUSINESS,"Kantor pengacara",lawyer_cost(g),"Pengacara")
	g.d.case.lawyer=true
	g.record("Pengacaramu mulai bekerja. Peluang dinyatakan bersalah turun %d poin."%LAWYER)
	return ""

static func advance(g,stage:String):
	var c=g.d.case
	c.stage=stage
	c.due=g.d.day+DAYS[stage]
	c.who=pick(g,PROSECUTORS if stage=="jaksa" else JUDGES)
	g.known(c.who)
	g.Insider.mail(g,{"type":"kasus","stage":stage,"who":c.who})
	g.record("Berkasmu diserahkan ke jaksa." if stage=="jaksa" else "Perkaramu masuk sidang.")

# light: confessed, or everybody was named.
static func punish(g,light:bool,free=false):
	var d=g.d
	var due=0 if free else roundi(open(g)*(FINE*.6 if light else FINE)/1000.0)*1000
	var left=due
	if d.business:
		var part=mini(left,maxi(0,g.Insider.spare(g)))
		g.move(g.BUSINESS,"Kas negara",part,"Denda dan uang pengganti")
		left-=part
	var own=mini(left,d.cash)
	g.move(g.PERSONAL,"Kas negara",own,"Denda dan uang pengganti")
	left-=own
	var loss=mini(15 if light else 35,d.rep)
	d.rep-=loss
	d.ban=d.day+(7 if light else BAN)
	if not light: d.cases+=1
	d.verdicts.append({"day":d.day,"items":d.case.get("items",[]),"reply":d.case.get("reply",1),"loss":loss,"light":light,"fine":due-left})
	for id in People.PEOPLE:
		if id!="ibu" and g.acquainted(id) and honest(id): g.bond(id,-15,"Mendengar putusanmu")
	if not light:
		for item in d.case.get("items",[]): g.Insider.jail(g,item.get("who",""))
	d.bureau.settled=d.bureau.total
	d.bureau.risk=0.0
	d.bureau.who=""
	d.case={}
	g.record("%s Denda %s, reputasi −%d, tender pemerintah ditutup %d hari. Usahamu tetap jalan."%["Pengakuanmu diterima." if light else "Kamu dinyatakan bersalah.",g.money(due-left),loss,7 if light else BAN])
	if d.cases>=2: d.end="Harga Sebuah Keputusan"

static func rule(g):
	if g.roll(100)<guilt(g): return punish(g,false)
	var b=g.d.bureau
	b.settled=b.total
	b.risk=0.0
	b.who=""
	g.d.case={}
	g.record("Hakim menyatakan kamu tidak terbukti bersalah. Perkara ini selesai.")

# ---- Every morning
static func tick(g):
	var d=g.d
	var b=d.bureau
	if d.end!="": return
	if not d.case.is_empty():
		if d.day<d.case.due: return
		match d.case.stage:
			"exam": g.reply(1)
			"jaksa": advance(g,"sidang")
			_: rule(g)
		return
	if not d.business: return
	b.risk=clampf(b.risk+drift(g),0,100)
	if b.risk<30:
		b.who=""
		b.tried=[]
	elif b.risk>=NEAR and b.who=="":
		assign(g)
		g.Insider.mail(g,{"type":"inspektur","who":b.who})
	# A mayor who owes you keeps the file in a drawer, until he is gone.
	if b.risk>=100 and not g.Election.protected(g): begin(g)

static func letter(g,m:Dictionary) -> Array:
	if m.type=="inspektur": return [m.who,"“Nama usahamu ada di daftar saya. Belum saya buka. Belum.”\n\nRisiko inspeksi sudah %d%%. Kamu bisa mendatanginya sebelum mencapai 100%%, atau berhenti main kotor %d hari supaya turun sendiri."%[risk(g),QUIET],[["Lanjut",null]]]
	if m.stage=="jaksa": return [m.who,"“Berkas dari Komisi sudah di meja saya. Dalam %d hari saya putuskan: lanjut ke sidang, atau tidak.”"%DAYS.jaksa,[["Lanjut",null]]]
	return [m.who,"“Sidangmu saya pimpin. Putusan %d hari lagi. Siapkan pembelaanmu.”"%DAYS.sidang,[["Lanjut",null]]]

static func answer(g,m:Dictionary,_index:int) -> String:
	g.d.inside.mail.erase(m)
	return ""
