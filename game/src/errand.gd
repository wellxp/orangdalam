extends RefCounted
# Bribes are not sent from a phone: the player carries the cash to someone's
# home. The errand holds the promise, the money stays reserved until the door.

const STOP=102
const NIGHT=19
# People without a commute on the timetable, and where in town they live.
const LODGERS={
	"surya":{"name":"Surya","near":Vector2(-48,24),"always":true},
	"hendra":{"name":"Hendra","near":Vector2(92,18)},
	"gunawan":{"name":"Gunawan","near":Vector2(146,24)},
	"petugas":{"name":"petugas","near":Vector2(62,6)},
	"wali":{"name":"wali kota","near":Vector2(6,-60)},
	"sutarjo":{"name":"Sutarjo","near":Vector2(-60,84)},
	"endah":{"name":"Endah","near":Vector2(40,60)},
	"burhan":{"name":"Burhan","near":Vector2(120,64)},
	"wiryo":{"name":"Wiryo","near":Vector2(-70,-25)},
	"vera":{"name":"Vera","near":Vector2(-32,-18)},
	"parno":{"name":"Parno","near":Vector2(60,86)},
	"tania":{"name":"Tania","near":Vector2(64,-30)},
	"raka":{"name":"Raka","near":Vector2(-10,86)},
	"samsul":{"name":"Samsul","near":Vector2(120,104)},
	"gatot":{"name":"Gatot","near":Vector2(20,-60)},
	"darto":{"name":"Darto","near":Vector2(-76,64)},
	"nurul":{"name":"Nurul","near":Vector2(-60,-60)},
	"harsono":{"name":"Harsono","near":Vector2(150,70)},
	"marwan":{"name":"Marwan","near":Vector2(90,60)},
	"yulia":{"name":"Yulia","near":Vector2(66,62)},
	"subagyo":{"name":"Subagyo","near":Vector2(60,-62)},
	"retno":{"name":"Retno","near":Vector2(-80,20)}
}
# Heads of offices, the court and the big names live larger than their staff.
const GRAND=["surya","hendra","gunawan","wali","sutarjo","endah","burhan","wiryo","harsono","marwan","yulia","subagyo","retno"]
const EVENING=17*60
const MORNING=8*60
const GREETINGS={
	"rizal":"“Cepat duduk. Sepatumu tidak kamu tinggal di teras, kan?”",
	"bayu":"“Nah, begini baru serius. Duduk dulu, atau langsung saja?”",
	"agus":"“Pelan-pelan, istri saya baru tidur. Taruh di bawah koran saja.”",
	"irfan":"“Saya tidak suka ini di rumah. Tolong jangan lama.”",
	"surya":"“Akhirnya masuk juga. Saya kira kamu berubah pikiran di depan pagar.”",
	"hendra":"“Bapakmu dulu juga berdiri di situ. Bedanya, dia tidak membawa apa-apa.”",
	"gunawan":"“Lihat-lihat rumahnya dulu, baru kita bicara angka.”",
	"petugas":"“Kamu tahu saya bisa menahanmu hanya karena berdiri di sini?”",
	"gatot":"“Saya kira kamu tidak akan datang. Duduk, duduk.”",
	"darto":"“Matikan ponselmu dulu. Taruh di luar.”",
	"nurul":"“Kalau isinya uang, sebaiknya kamu pulang sekarang.”",
	"harsono":"“Anak buah saya kurang sopan, ya? Sini, bicara dengan saya.”",
	"marwan":"“Berkasmu tebal. Berat sekali dibawa ke pengadilan.”",
	"yulia":"“Saya tidak menerima tamu perkara di rumah.”",
	"subagyo":"“Di sini tidak ada palu. Jadi santai saja.”",
	"retno":"“Kita bertemu di ruang sidang, bukan di sini.”",
	"sari":"“Saya tidak menyangka kamu datang ke rumah. Bicara cepat.”",
	"maya":"“Ini rumah saya, bukan loket. Ada apa?”",
	"wulan":"“Kalau soal tender, papan pengumumannya di Balai Kota.”",
	"sutarjo":"“Lepas sepatunya. Karpetnya baru, sumbangan rekanan.”",
	"endah":"“Taruh di dekat undangan wisuda itu saja.”",
	"burhan":"“Kamu telat. Yang lain sudah dari kemarin.”",
	"wiryo":"“Duduk. Saya selesaikan teh dulu, baru urusanmu.”",
	"dimas":"“Jangan sebut nama kantor di sini. Dinding rumah ini tipis.”",
	"vera":"“Hotel tidak perlu tahu soal ini, ya.”",
	"parno":"“Tirainya saya tutup dulu. Tetangga saya semua anggota koperasi.”",
	"tania":"“Sebentar saja. Saya jaga malam.”",
	"raka":"“Mau kopi? Gratis. Yang lain tidak.”",
	"samsul":"“Nah, ini baru namanya iuran.”",
	"wali":"“Tamu selalu diterima di sini. Ajudan saya sedang keluar sebentar.”"
}

static func fresh() -> Dictionary: return {}
static func active(g) -> bool: return not g.d.errand.is_empty()

static func who_is(e:Dictionary) -> String: return e.get("label","")

static func home_name(e:Dictionary) -> String: return "Rumah "+who_is(e)

# Letters that ask for money by hand.
static func by_hand(m:Dictionary) -> bool:
	return (m.type=="claim" and m.kind in ["cut","squeeze","campaign"]) or (m.type=="war" and m.kind!="file") or m.type=="levy" or (m.type=="tagih" and m.get("hand",false))

static func for_letter(g,m:Dictionary) -> Dictionary:
	var who="surya" if m.type=="tagih" else "wali" if m.type=="levy" else (m.who if m.type=="claim" or m.kind=="poach" else m.get("foe","hendra"))
	return {"kind":"mail","who":who,"label":g.Election.name_of(g.d.election.mayor) if who=="wali" else g.People.PEOPLE[who].name,"amount":m.amount,"until":m.until,
		"mail":[m.type,m.until,m.get("kind",""),m.get("who","")]}

static func letter_of(g,e:Dictionary):
	if e.get("kind","")!="mail": return null
	for m in g.d.inside.mail:
		if [m.type,m.get("until",0),m.get("kind",""),m.get("who","")]==e.mail: return m
	return null

static func project_of(g,e:Dictionary):
	for q in g.active():
		if e.kind=="offer" and q.stage=="offer": return q
		if e.kind=="grease" and q.get("event","")=="papers" and q.get("no","")==e.no: return q
	return null

# Is there still a reason to go?
static func valid(g) -> bool:
	var e=g.d.errand
	if e.is_empty(): return true
	if g.d.end!="" or g.d.day>e.until: return false
	if g.People.PEOPLE.has(e.who) and g.reachable(e.who)!="": return false
	match e.kind:
		"mail": return letter_of(g,e)!=null
		"offer","grease": return project_of(g,e)!=null
		"law": return e.who in g.Bureau.reachable(g) and not g.Bureau.tried(g,e.who)
		"leave": return g.d.inside.ring.has(e.who)
		"fund": return g.d.election.stage=="campaign"
	return true

static func start(g,e:Dictionary) -> String:
	if active(g): return "Kamu masih membawa amplop untuk %s."%who_is(g.d.errand)
	e.purse=g.BUSINESS
	if g.Insider.spare(g)<e.amount:
		if e.kind!="law" or g.d.cash<e.amount: return "Perlu %s kas bebas."%g.money(e.amount)
		e.purse=g.PERSONAL
	e.ride=false
	g.d.errand=e
	g.record("%s tunai disisihkan untuk %s."%[g.money(e.amount),who_is(e)])
	return ""

static func drop(g):
	if not active(g): return
	var who=who_is(g.d.errand)
	g.d.errand={}
	g.record("Amplop untuk %s batal diantar. Uangnya kembali."%who)

static func held(g) -> int:
	return g.d.errand.amount if active(g) and g.d.errand.purse==g.BUSINESS else 0

# Chance that somebody in the street remembers the visit.
static func risk(g,parked:bool) -> int:
	var odds=12 if g.d.hour>=NIGHT else (30 if g.d.hour>=17 else 45)
	return clampi(odds+(15 if parked else 0)+(10 if g.d.errand.get("ride",false) else 0)+[0,10,25,25][mini(3,g.Insider.stage(g))],5,90)

static func reasons(g,parked:bool) -> String:
	var why=["Jalan sudah sepi" if g.d.hour>=NIGHT else ("Tetangga masih di teras" if g.d.hour>=17 else "Hari masih terang")]
	if parked: why.append("kendaraanmu terparkir dekat rumahnya")
	if g.d.errand.get("ride",false): why.append("pengemudi ojek tahu alamat ini")
	if g.Insider.stage(g)>0: why.append("namamu sudah di tangan inspektur")
	return ", ".join(why)+"."

# Hands it over. Leaves the outcome in g.message, and tells who saw it.
static func hand_over(g,parked:bool) -> Dictionary:
	var e=g.d.errand
	if not valid(g):
		drop(g)
		return {"error":"Urusan ini sudah selesai. Uangmu tetap utuh."}
	var odds=risk(g,parked)
	var traces=g.d.inside.traces.size()
	var money=g.d.fund+g.d.cash
	# The money is free again for the payment itself.
	g.d.errand={}
	var error=""
	match e.kind:
		"mail": error=g.Insider.answer(g,letter_of(g,e),0)
		"leave": error=g.Insider.leave(g,e.who,e.amount)
		"turn": error=g.Insider.use(g,"turn",g.published(e.gov,e.share,e.job))
		"fund": error=g.Election.bankroll(g,e.id,e.amount)
		"law": error=g.Bureau.bribe(g,e.who,e.level>0,e.amount)
		"offer":
			g.focus(project_of(g,e))
			error=g.decide(2,e.level,e.who)
		"grease":
			g.focus(project_of(g,e))
			error=g.respond(2)
	if error!="": return {"error":error}
	var told=g.message
	var item=null
	if g.d.inside.traces.size()>traces: item=g.d.inside.traces[-1]
	elif e.kind=="fund" and not g.d.inside.traces.is_empty(): item=g.d.inside.traces[-1]
	var seen=(item!=null or e.kind=="law") and g.roll(100)<odds
	if seen:
		if item!=null and not "Keterangan tetangga" in item.proof: item.proof.append("Keterangan tetangga")
		g.Bureau.raise(g,5)
	g.message=told
	var end=("returned" if g.d.fund+g.d.cash==money else "paid")
	return {"error":"","seen":seen,"kind":e.kind,"end":end}

static func tick(g):
	if not valid(g): drop(g)
