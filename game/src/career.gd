extends RefCounted

const Story=preload("res://src/story.gd")
const Catalog=preload("res://src/catalog.gd")
const Terms=preload("res://src/terms.gd")
const Insider=preload("res://src/insider.gd")
const Election=preload("res://src/election.gd")
const Coach=preload("res://src/coach.gd")
const Retail=preload("res://src/retail.gd")
const Goods=preload("res://src/goods.gd")
const Dilemma=preload("res://src/dilemma.gd")
const Errand=preload("res://src/errand.gd")
const FILE = "user://karier"
var d = {
	"day":1,"hour":7,"minute":0,"energy":100,"cash":500000,"fund":0,"jobs":0,
	"business":false,"rep":0,"integrity":80,"wins":0,"gift":false,
	"history":[],"project":{},"audit":0,"cases":0,"retry":0,
	# Violations keep their own proof. "case" is the examination in progress.
	"violations":[],"case":{},"ban":0,"done":0,"late":0,"last_event":"",
	"name":"","seed":randi(),"rolls":0,
	"end":"","pos":Vector3(0,0.15,-0.47),"debt":0,"staff":false,"stress":0,
	# debt = principal not yet due + arrears. Interest joins it only when overdue.
	# 0 relaxed, 1 normal, 2 hard. Careers from before 0.25 stay relaxed.
	"level":0,"living":0,
	"tier":0,"loan":{},"arrears":0,"overdue":0,"crowned":false,"restarts":0,
	# "project" is the one on screen. Other active projects wait in "parked".
	"parked":[],"crew":[],"home":0,"vehicle":"","look":"01",
	"people":{},"news":{"id":"","seen":{},"next":3},
	# Every movement of money. "open" holds the balances before the first row.
	"verdicts":[],
	"ledger":{"open":[500000,0],"rows":[],"projects":0},
	# Finished projects per field, tenders already entered today, competitors.
	"skills":{"barang":0,"teknologi":0,"jasa":0,"bangunan":0},"tried":{},"papers":{},
	# Leases by kind, the company office that was bought, meals eaten today.
	# Taxes owed until the due day, turnover of this year, money held back by clients.
	"tax":{"due":0,"income":0,"vat":0},"turnover":0,"year":0,"large":false,"retained":[],
	"rents":{},"premises":0,"meals":{},"budget":{},"market":Catalog.market(),
	"story":Story.fresh(),"inside":Insider.fresh(),"suppliers":Shop.fresh(),"election":Election.fresh(),"coach":Coach.fresh(),"retail":Retail.fresh(),"goods":Goods.fresh(),"dilemma":Dilemma.fresh(),"errand":Errand.fresh(),
	# Losses in a row, and the wealth this day started with.
	"patron":Patron.fresh(),"town":Town.fresh(),"goals":Goals.fresh(),"lost":0,"dawn":{},
	# Buildings of the business, by the place they stand.
	"lots":{}
}
var message = ""

func record(line):
	message = line
	d.history.push_front("H%d   %s" % [d.day,line])
	if d.history.size()>50:
		d.history.pop_back()

static func money(value):
	var raw = str(abs(int(value)))
	var out = ""
	while raw.length()>3:
		out = "."+raw.right(3)+out
		raw = raw.left(-3)
	return ("−" if value<0 else "")+"Rp"+raw+out

const PERSONAL="Uang pribadi"
const BUSINESS="Kas usaha"
enum {NUMBER,DAY,FROM,TO,AMOUNT,WHAT,PROJECT,CASH,FUND}

# The only place where personal or business money changes.
# A row: number, day, from, to, amount, purpose, project, both balances after.
func move(from:String,to:String,amount:int,what:String,q:Dictionary={}):
	if amount==0: return
	if amount<0: return move(to,from,-amount,what,q)
	if from==PERSONAL: d.cash-=amount
	if from==BUSINESS: d.fund-=amount
	if to==PERSONAL: d.cash+=amount
	if to==BUSINESS: d.fund+=amount
	var rows=d.ledger.rows
	rows.append([rows.size()+1,d.day,from,to,amount,what,q.get("no",""),d.cash,d.fund])

static func client(q:Dictionary) -> String: return "Pemerintah kota" if q.get("gov",false) else "Klien swasta"

# Money in and out of one account. Transfers between own accounts are no income.
func totals(account:String,since=0) -> Dictionary:
	var sum={"in":0,"out":0,"moved":0}
	for row in d.ledger.rows:
		if row[DAY]<since or not account in [row[FROM],row[TO]]: continue
		if row[FROM] in [PERSONAL,BUSINESS] and row[TO] in [PERSONAL,BUSINESS]: sum.moved+=row[AMOUNT] if row[TO]==account else -row[AMOUNT]
		elif row[TO]==account: sum.in+=row[AMOUNT]
		else: sum.out+=row[AMOUNT]
	return sum

# Replays the book. Returns "" when it explains the present balances.
func audit_book() -> String:
	var cash=d.ledger.open[0]
	var fund=d.ledger.open[1]
	for i in d.ledger.rows.size():
		var row=d.ledger.rows[i]
		if row[NUMBER]!=i+1: return "nomor %d"%(i+1)
		if row[AMOUNT]<=0: return "jumlah %d"%(i+1)
		cash+=(row[AMOUNT] if row[TO]==PERSONAL else 0)-(row[AMOUNT] if row[FROM]==PERSONAL else 0)
		fund+=(row[AMOUNT] if row[TO]==BUSINESS else 0)-(row[AMOUNT] if row[FROM]==BUSINESS else 0)
		if cash!=row[CASH] or fund!=row[FUND]: return "saldo %d"%(i+1)
	return "" if cash==d.cash and fund==d.fund else "saldo akhir"

func read(file:String):
	var f=FileAccess.open(file,FileAccess.READ)
	if not f: return null
	var saved=f.get_var(false)
	if not saved is Dictionary or saved.get("version")!=1 or not saved.get("data") is Dictionary: return null
	if not saved.data.has_all(["day","hour","energy","cash","fund","jobs","business","rep","wins","project","history","end","pos"]): return null
	return saved.data

func save_game(path=FILE):
	var f = FileAccess.open(path+".tmp",FileAccess.WRITE)
	if not f: return false
	f.store_var({"version":1,"data":d})
	f.close()
	# Never replace a good save with a file that cannot be read back.
	if read(path+".tmp")==null: return false
	var dir = DirAccess.open("user://")
	if FileAccess.file_exists(path+".sav"):
		if dir.rename(path+".sav",path+".bak")!=OK: return false
	return dir.rename(path+".tmp",path+".sav")==OK

func load_game(path=FILE):
	for ext in [".sav",".bak"]:
		if not FileAccess.file_exists(path+ext): continue
		var saved=read(path+ext)
		if saved==null:
			# Keep the damaged original, and keep it from displacing the backup.
			DirAccess.open("user://").rename(path+ext,path+ext+".rusak")
			continue
		d=upgrade(saved)
		if ext==".bak": message="Simpanan rusak diamankan. Cadangan dipulihkan."
		return true
	return false

# Fill in fields added since the save was written.
func upgrade(saved:Dictionary) -> Dictionary:
	if not saved.has("story"):
		saved.merge({"cases":0})
		Story.migrate(saved)
	if not saved.has("done"):
		saved.done=saved.wins
		if saved.get("evidence",0)>0: saved.violations=[{"day":saved.day,"proof":["Catatan lama","Keterangan saksi"]}]
		if not saved.project.is_empty(): saved.project.merge({"delayed":true,"deadline":saved.day+3})
	# Careers from before business tiers keep the contracts they already had.
	if not saved.has("tier"): saved.tier=2 if saved.wins>=10 else (1 if saved.wins>=3 else 0)
	# Older saves counted experience for all work together.
	if not saved.has("skills"): saved.skills={"barang":saved.wins,"teknologi":saved.wins,"jasa":saved.wins,"bangunan":saved.wins}
	# Older saves have no book: it opens with the present balances.
	if not saved.has("ledger"): saved.ledger={"open":[saved.cash,saved.fund],"rows":[],"projects":0}
	# The company office and the home had other numbers before Pasar Baru.
	if not saved.has("retail"): saved.office={20:100,21:101}.get(int(saved.get("office",-1)),saved.get("office",-1))
	saved.erase("evidence")
	saved.merge(d)
	for part in ["inside","coach"]: saved[part].merge(d[part])
	return saved

# Every roll is derived from the saved seed, so reloading cannot change it.
func roll(count:int) -> int:
	d.rolls+=1
	return absi(hash([d.seed,d.rolls]))%count

func effort(energy:int) -> int:
	if Goods.total(self,"lift")>0: energy=ceili(energy*(100-Goods.total(self,"lift"))/100.0)
	return ceili(energy*1.25) if d.stress>=80 else energy

func spend(hours,energy):
	energy=effort(energy)
	if d.hour+hours>23 or d.energy<energy: return false
	d.hour+=hours
	if d.hour==23: d.minute=0
	d.energy-=energy
	return true

func why(hours:int,energy:int) -> String:
	if d.hour+hours>23: return "Perlu %d jam, tetapi hari berakhir pukul 23.00. Lanjutkan besok."%hours
	return "Perlu %d energi, sekarang %d. Istirahat dahulu di rumah."%[effort(energy),d.energy]

func strain(value:int):
	d.stress=clampi(d.stress+value,0,100)

# Collect missing stock in person: no surcharge, but it costs time.
func fetch_stock() -> String:
	var q=seek_event("stock")
	if q.is_empty(): return "Tidak ada proyek yang kehabisan stok."
	if not spend(2,10): return why(2,10)
	strain(6)
	q.event=""
	record("Stok "+q.title+" didapat dari Gudang Karya.")
	return ""

func seek_event(kind:String) -> Dictionary:
	for q in active():
		if q.get("event","")==kind: return q
	return {}

func work(n,lesson=true):
	if not spend(n*2,n*15): return why(n*2,n*15)
	move("Pemberi kerja",PERSONAL,75000*n,"Upah harian")
	if lesson: d.jobs|=n
	strain(6*n)
	record("Upah +"+money(n*75000))
	return ""

func establish(capital):
	if d.business or capital<0 or d.cash<capital+50000: return "Periksa saldo dan biaya administrasi."
	if not spend(1,5): return why(1,5)
	move(PERSONAL,"Dinas Perizinan",50000,"Biaya pembukaan")
	move(PERSONAL,BUSINESS,capital,"Modal awal")
	d.business=true
	record("Usaha dibuka. Modal "+money(capital))
	return ""

func transfer(amount):
	if not d.business or amount<=0 or d.cash<amount: return "Saldo tidak cukup."
	move(PERSONAL,BUSINESS,amount,"Setoran")
	record("Setoran "+money(amount))
	return ""

func wealth():
	var value=d.cash+d.fund-d.debt+(80000 if d.gift else 0)+estate()+office_value(d.premises)+Retail.value(self)+Lots.value(self)-taxes()
	value-=Shop.debts(self)+d.patron.debt
	for item in d.retained: value+=item.amount
	for q in active():
		value+=q.get("held",0)
		if q.stage=="wait": value+=q.price-q.dp-q.get("penalty",0)-q.get("tax",0)
		# Goods already bought are stock.
		if q.stage=="ship": value+=q.get("paid",0)-q.dp
		if q.stage in ["fix","work"]: value+=q.cost-q.dp
	return value

func taxes() -> int: return d.tax.income+d.tax.vat

# What still arrives when a contract is paid out. Agencies withhold the tax.
func incoming(q:Dictionary) -> int:
	return q.price-q.dp-q.get("penalty",0)-q.get("retain",0)-(q.get("tax",0) if q.gov else 0)

func active() -> Array:
	return ([] if d.project.is_empty() else [d.project])+d.parked

# Bring a project to the front.
func focus(q:Dictionary):
	if is_same(q,d.project): return
	for i in d.parked.size():
		if is_same(d.parked[i],q):
			d.parked.remove_at(i)
			if not d.project.is_empty(): d.parked.append(d.project)
			d.project=q
			return

# After the front project closes, show the next one.
func gather():
	if d.project.is_empty() and not d.parked.is_empty(): d.project=d.parked.pop_front()

func seek(stage:String) -> bool:
	for q in active():
		if q.stage==stage:
			focus(q)
			return true
	return false

static func waiting(q:Dictionary) -> bool:
	return q.stage in ["review","wait","work"] and q.get("event","")==""

# The first project that needs a decision, or null.
func urgent():
	for q in active():
		if not waiting(q): return q
	return null

# The owner runs one project. Each further one needs operations staff or a desk
# in the company office.
func slots() -> int:
	return mini(TIERS[d.tier].slots,1+capacity("ops")+desks())

# Business cash promised to contracts that are not delivered yet.
func reserved() -> int:
	var total=Shop.debts(self)+Errand.held(self)
	for q in active():
		match q.stage:
			"offer","review","sign": total+=q.cost-q.dp+q.get("bond",0)
			"ship": total+=q.cost-q.get("paid",0)
			"fix": total+=roundi(q.base*.1)
			"work": total+=roundi(q.base*.1) if q.quality<q.need and not q.has("thin") else 0
	return total

const CREW={
	"mira":{"name":"Mira","role":"bid","skill":60,"wage":2400000,"cap":1},
	"joko":{"name":"Joko","role":"bid","skill":85,"wage":6000000,"cap":2},
	"putri":{"name":"Putri","role":"buy","skill":60,"wage":2400000,"cap":1},
	"yusuf":{"name":"Yusuf","role":"buy","skill":85,"wage":6000000,"cap":2},
	"dedi":{"name":"Dedi","role":"ops","skill":60,"wage":2700000,"cap":1},
	"wati":{"name":"Wati","role":"ops","skill":85,"wage":6500000,"cap":2}
}
const ROLES={"bid":"Tender","buy":"Pembelian","ops":"Operasional"}
# Stages in which each role is busy with a project.
const DUTY={"bid":["offer","review"],"buy":["offer","review","sign","ship"],"ops":["ship","work","fix","wait"]}

func hired(id:String) -> bool:
	return d.crew.any(func(member): return member.id==id)

func workload(id:String) -> int:
	var role=CREW[id].role
	var count=0
	for q in active():
		if q.get(role,"")==id and q.stage in DUTY[role]: count+=1
	return count

func capacity(role:String) -> int:
	var total=0
	for member in d.crew:
		if CREW[member.id].role==role: total+=CREW[member.id].cap
	return total

# The most skilled member of a role with room for another project, or "".
func available(role:String) -> String:
	var best=""
	for member in d.crew:
		var who=CREW[member.id]
		if who.role==role and workload(member.id)<who.cap and (best=="" or who.skill>CREW[best].skill): best=member.id
	return best

static func effect(id:String) -> String:
	var who=CREW[id]
	match who.role:
		"bid": return "Skor tender +%.1f"%(who.skill/15.0)
		"buy": return "Biaya barang −%.1f%%"%(who.skill/20.0)
	return "Mengirim tanpa waktu dan energimu, dan membuka %d slot proyek"%who.cap

func hire(id:String) -> String:
	if d.tier<1: return "Perekrutan dibuka mulai Usaha berkembang."
	if hired(id): return "Sudah bekerja untukmu."
	if d.arrears>0: return "Lunasi tunggakan dahulu."
	if d.fund-reserved()<CREW[id].wage: return "Sediakan kas bebas untuk satu bulan gaji, "+money(CREW[id].wage)+"."
	if not spend(1,0): return why(1,0)
	d.crew.append({"id":id,"due":d.day+30})
	record(CREW[id].name+" bergabung. Gaji "+money(CREW[id].wage)+" per 30 hari.")
	return ""

# Wages earned since the last payday.
func earned(member:Dictionary) -> int:
	return ceili(CREW[member.id].wage*(30-(member.due-d.day))/30.0)

func dismiss(id:String) -> String:
	for member in d.crew:
		if member.id!=id: continue
		if workload(id)>0: return CREW[id].name+" masih menangani proyek."
		var pay=earned(member)
		if d.fund-reserved()<pay: return "Gaji berjalan "+money(pay)+" harus dibayar dahulu."
		move(BUSINESS,CREW[id].name,pay,"Gaji berjalan")
		d.crew.erase(member)
		record(CREW[id].name+" berhenti. Gaji berjalan −"+money(pay))
		return ""
	return "Bukan stafmu."

func pay_wages():
	for member in d.crew:
		if d.day<member.due: continue
		member.due+=30
		var wage=CREW[member.id].wage
		if d.fund>=wage:
			move(BUSINESS,CREW[member.id].name,wage,"Gaji")
			record("Gaji "+CREW[member.id].name+" −"+money(wage))
		else:
			d.debt+=wage
			owe(wage,"Gaji "+CREW[member.id].name)

# Loan installments and wages that fall due up to and including a day.
func bills(until:int) -> int:
	var total=0
	if not d.loan.is_empty() and d.loan.left>0:
		var rest=d.loan.rest
		for i in d.loan.left:
			if d.loan.due+7*i>until: break
			var part=rest if i==d.loan.left-1 else d.loan.part
			rest-=part
			total+=part+d.loan.interest
	for member in d.crew:
		if member.due<=until: total+=CREW[member.id].wage
	if taxes()>0 and d.tax.due<=until: total+=taxes()
	for item in d.suppliers.owed: if item.due<=until: total+=item.amount
	if d.rents.has("office") and d.rents.office.due<=until: total+=OFFICES[d.rents.office.id].rent
	return total+Lots.dues(self,until)

# What the business is worth on its own, without the owner's money.
func equity() -> int:
	return wealth()-d.cash-(80000 if d.gift else 0)-estate()

# Relations. Only what differs from the starting value is stored.
const People=preload("res://src/people.gd")
const Contact=preload("res://src/contact.gd")
const Lots=preload("res://src/lots.gd")
const Patron=preload("res://src/patron.gd")
const Town=preload("res://src/town.gd")
const Goals=preload("res://src/goals.gd")
const Evening=preload("res://src/evening.gd")
const News=preload("res://src/news.gd")

func known(id:String) -> Dictionary:
	if not d.people.has(id): d.people[id]={"rel":People.PEOPLE[id].start,"met":0,"taught":0,"log":[]}
	return d.people[id]

# The phone starts with two numbers. Others are added when paths cross.
func acquainted(id:String) -> bool: return id in ["ibu","rani"] or d.people.has(id)

func relation(id:String) -> int: return d.people[id].rel if d.people.has(id) else People.PEOPLE[id].start

func bond(id:String,value:int,note=""):
	var person=known(id)
	person.rel=clampi(person.rel+value,0,100)
	if note!="":
		person.log.push_front("H%d   %s"%[d.day,note])
		if person.log.size()>5: person.log.pop_back()

func reachable(id:String) -> String:
	if id in ["surya","hendra"] and d.story.told.has("kabar"): return "%s sedang diperiksa dan tidak bisa dihubungi."%People.PEOPLE[id].name
	if id in d.inside.jailed: return "%s ditahan Komisi Integritas sampai hari %d."%[People.PEOPLE[id].name,d.inside.jailed[id]]
	return ""

# People warm up more slowly to someone with very different principles.
func meet(id:String) -> String:
	var error=reachable(id)
	if error!="": return error
	var person=known(id)
	if person.met>0 and d.day<person.met+2: return "Kalian baru saja bicara. Coba lagi hari %d."%(person.met+2)
	if not spend(1,0): return why(1,0)
	person.met=d.day
	bond(id,(3 if absi(d.integrity-People.PEOPLE[id].honest)>40 else 6)+Goods.total(self,"charm"),"Mengobrol")
	return ""

# News for people who are trusted: public facts, a day early.
func tip(id:String) -> String:
	var person=People.PEOPLE[id]
	if relation(id)<60: return "Perlu relasi 60."
	if person.has("firm"):
		var jobs=d.market[person.firm].jobs.filter(func(job): return job[1]>d.day)
		if jobs.size()<Catalog.FIRMS[person.firm].cap: return "“Kami masih punya regu kosong. Sampai jumpa di tender berikutnya.”"
		var free=jobs[0][1]
		for job in jobs: free=mini(free,job[1])
		return "“Regu kami penuh sampai hari %d. Kami tidak ikut tender dulu.”"%free
	var open=person.news=="public"
	d.day+=1
	var kinds=board(open)
	d.day-=1
	return "“Besok rencananya dibuka: %s.”\n\nDaftarnya bisa berubah kalau pengalamanmu bertambah hari ini."%", ".join(kinds.map(func(kind): return Catalog.JOBS[kind].title))

func lesson(id:String) -> String:
	var field=People.PEOPLE[id].teach
	if relation(id)<70: return "Perlu relasi 70."
	if d.skills[field]>=3: return "“Kamu sudah bisa. Sisanya hanya dipelajari di proyek.”"
	var person=known(id)
	if person.taught>0 and d.day<person.taught+7: return "Pelajaran berikutnya hari %d."%(person.taught+7)
	if not spend(2,10): return why(2,10)
	person.taught=d.day
	d.skills[field]+=1
	bond(id,2,"Belajar "+Catalog.FIELDS[field].to_lower())
	return ""

func news_label(id:String,index:int) -> String:
	var choice=News.EVENTS[id].choices[index]
	var effect=choice[2]
	var words=[choice[0]]
	if News.amount(effect,d)!=0: words.append(("+" if effect.fund>0 else "")+money(News.amount(effect,d)))
	if effect.get("cash",0)!=0: words.append(money(effect.cash)+" pribadi")
	if effect.has("hours"): words.append("%d jam"%effect.hours+(" • %d energi"%effort(effect.energy) if effect.energy>0 else ""))
	return "  •  ".join(words)

# Answers an event once. What changed is returned in "changes".
func react(id:String,index:int,changes:Array=[]) -> String:
	if d.news.id!=id or d.news.seen.has(id): return "Sudah diputuskan."
	var event=News.EVENTS[id]
	var effect=event.choices[index][2]
	var fund=News.amount(effect,d)
	if fund<0:
		if not d.business or d.fund+fund<reserved(): return "Kas usaha belum cukup, atau diperlukan untuk proyek yang sedang berjalan."
		if d.debt>0 and d.fund+fund<d.debt: return "Sisa kas harus cukup menutup utang "+money(d.debt)+"."
	if d.cash+effect.get("cash",0)<0: return "Uang pribadi belum cukup."
	if effect.has("hours") and not spend(effect.hours,effect.energy): return why(effect.hours,effect.energy)
	move(People.PEOPLE[event.who].name,BUSINESS,fund,event.choices[index][0])
	move(People.PEOPLE[event.who].name,PERSONAL,effect.get("cash",0),event.choices[index][0])
	for item in [["rep","Reputasi"],["integrity","Integritas"],["stress","Stres"]]:
		var before=d[item[0]]
		d[item[0]]=clampi(before+effect.get(item[0],0),0,100)
		if d[item[0]]!=before: changes.append("%s %+d"%[item[1],d[item[0]]-before])
	var bonds=effect.get("bond",{}).duplicate()
	bonds[event.who]=effect.get("rel",0)
	for who in bonds:
		var before=relation(who)
		bond(who,bonds[who],event.choices[index][0])
		if relation(who)!=before: changes.append("Relasi %s %+d"%[People.PEOPLE[who].name,relation(who)-before])
	if effect.has("proof"):
		Insider.trace(self,event.choices[index][0]+", "+People.PEOPLE[event.who].name,effect.proof.duplicate(),"",effect.get("light",false))
		changes.append("Meninggalkan bukti")
	d.news.seen[id]=index
	d.news.id=""
	d.news.next=d.day+3
	record(People.PEOPLE[event.who].name+"  •  "+event.choices[index][0])
	return ""

# Personal property. It counts at what it would sell for, never as profit.
const HOMES=[
	{"name":"Kontrakan Ibu","price":0,"rent":0,"calm":20,"rest":20},
	{"name":"Rumah sendiri","price":75000000,"rent":600000,"calm":30,"rest":30},
	{"name":"Rumah impian","price":350000000,"rent":2500000,"calm":40,"rest":40}
]
const VEHICLES={
	"":{"name":"Motor pinjaman","price":0,"rent":0,"model":"","hours":2,"energy":15},
	"motor":{"name":"Motor niaga","price":15000000,"rent":150000,"model":"","hours":2,"energy":10},
	"mobil":{"name":"Mobil keluarga","price":120000000,"rent":900000,"model":"NormalCar2","hours":1,"energy":10},
	"suv":{"name":"SUV","price":400000000,"rent":2800000,"model":"SUV","hours":1,"energy":5}
}

static func home_value(level:int) -> int: return roundi(HOMES[level].price*.95)
static func vehicle_value(id:String) -> int: return roundi(VEHICLES[id].price*.8)
func estate() -> int: return home_value(d.home)+vehicle_value(d.vehicle)+Goods.value(self)

# The company office belongs to the business. Every desk lets one more person work.
const OFFICES=[
	{"name":"Meja di rumah","price":0,"rent":0,"desks":0},
	{"name":"Ruko kecil","price":60000000,"rent":500000,"desks":1},
	{"name":"Kantor dua lantai","price":280000000,"rent":2200000,"desks":2}
]
static func office_value(level:int) -> int: return roundi(OFFICES[level].price*.95)

# What is in use now: owned or rented, whichever is better.
func home_level() -> int: return maxi(d.home,d.rents.home.id if d.rents.has("home") else 0)
func office_level() -> int: return maxi(d.premises,d.rents.office.id if d.rents.has("office") else 0)
func desks() -> int: return OFFICES[office_level()].desks
func ride() -> String:
	var rented=d.rents.vehicle.id if d.rents.has("vehicle") else ""
	return rented if VEHICLES[rented].price>VEHICLES[d.vehicle].price else d.vehicle

const LANDLORDS={"home":"Pemilik rumah","vehicle":"Rental kendaraan","office":"Pemilik ruko"}
static func offer(kind:String,id) -> Dictionary: return {"home":HOMES,"vehicle":VEHICLES,"office":OFFICES}[kind][id]

# Leases are paid a week ahead. Homes and vehicles are private, the office is not.
func rent(kind:String,id) -> String:
	var item=offer(kind,id)
	if kind=="office" and not d.business: return "Perlu usaha terdaftar."
	if d.rents.has(kind) and d.rents[kind].id==id: return "Kamu sudah menyewa ini."
	if item.price<=offer(kind,{"home":d.home,"vehicle":d.vehicle,"office":d.premises}[kind]).price: return "Yang kamu miliki sudah setara atau lebih baik."
	if kind=="office":
		if d.arrears>0: return "Lunasi tunggakan dahulu."
		if d.fund-reserved()<item.rent: return "Perlu %s kas bebas untuk minggu pertama."%money(item.rent)
	elif d.cash<item.rent: return "Perlu %s uang pribadi untuk minggu pertama, sekarang %s."%[money(item.rent),money(d.cash)]
	move(BUSINESS if kind=="office" else PERSONAL,LANDLORDS[kind],item.rent,"Sewa "+item.name.to_lower())
	d.rents[kind]={"id":id,"due":d.day+7}
	record("Sewa %s −%s per minggu"%[item.name.to_lower(),money(item.rent)])
	return ""

func end_rent(kind:String) -> String:
	if not d.rents.has(kind): return "Tidak ada sewa berjalan."
	record("Sewa %s dihentikan."%offer(kind,d.rents[kind].id).name.to_lower())
	d.rents.erase(kind)
	return ""

# A lease that cannot be paid ends. It never becomes a debt.
func pay_rents():
	for kind in d.rents.keys():
		if d.day<d.rents[kind].due: continue
		var item=offer(kind,d.rents[kind].id)
		if (d.fund if kind=="office" else d.cash)<item.rent:
			d.rents.erase(kind)
			record("Uang sewa %s tidak cukup. Sewa berakhir."%item.name.to_lower())
			continue
		move(BUSINESS if kind=="office" else PERSONAL,LANDLORDS[kind],item.rent,"Sewa "+item.name.to_lower())
		d.rents[kind].due+=7
		record("Sewa %s −%s"%[item.name.to_lower(),money(item.rent)])

# A purchase makes a lease of the same or a lesser thing pointless.
func settle_lease(kind:String,price:int):
	if d.rents.has(kind) and offer(kind,d.rents[kind].id).price<=price: d.rents.erase(kind)

func buy_office(level:int) -> String:
	if not d.business: return "Perlu usaha terdaftar."
	if level<=d.premises: return "Usahamu sudah punya kantor ini atau yang lebih baik."
	if d.arrears>0: return "Lunasi tunggakan dahulu."
	var cost=OFFICES[level].price-office_value(d.premises)
	if d.fund-reserved()<cost: return "Perlu %s kas bebas, sekarang %s."%[money(cost),money(maxi(0,d.fund-reserved()))]
	move(BUSINESS,"Penjual kantor",cost,"Beli "+OFFICES[level].name.to_lower())
	d.premises=level
	settle_lease("office",OFFICES[level].price)
	record("Beli %s −%s"%[OFFICES[level].name.to_lower(),money(cost)])
	return ""

func sell_office() -> String:
	if d.premises==0: return "Usahamu belum punya kantor."
	var value=office_value(d.premises)
	move("Pembeli kantor",BUSINESS,value,"Jual kantor")
	d.premises=0
	record("Kantor dijual +"+money(value))
	return ""

# Food at Warung Ibu. Three meals a day are enough for anyone.
const MEALS=[
	{"name":"Gorengan dan teh","price":10000,"energy":10,"stress":2,"hours":0},
	{"name":"Nasi rames","price":25000,"energy":40,"stress":5,"hours":1},
	{"name":"Ikan bakar","price":60000,"energy":60,"stress":12,"hours":1}
]
func eaten() -> int: return d.meals.get("n",0) if d.meals.get("day",0)==d.day else 0

func eat(index:int) -> String:
	var meal=MEALS[index]
	if eaten()>=3: return "Kamu sudah kenyang. Makan lagi besok."
	if d.energy>=100 and d.stress==0: return "Kamu belum lapar. Energimu masih penuh."
	if d.cash<meal.price: return "Uang pribadi belum cukup."
	if not spend(meal.hours,0): return why(meal.hours,0)
	move(PERSONAL,"Warung Ibu",meal.price,"Makan")
	d.energy=mini(100,d.energy+meal.energy)
	strain(-meal.stress)
	d.meals={"day":d.day,"n":eaten()+1}
	record("%s −%s"%[meal.name,money(meal.price)])
	return ""

# The present home or vehicle is traded in at its resale value.
func buy_home(level:int) -> String:
	if level<=d.home: return "Kamu sudah punya rumah ini atau yang lebih baik."
	var cost=HOMES[level].price-home_value(d.home)
	if d.cash<cost: return "Perlu %s uang pribadi, sekarang %s. Tarik laba usaha melalui Bank."%[money(cost),money(d.cash)]
	move(PERSONAL,"Penjual rumah",cost,"Beli "+HOMES[level].name.to_lower())
	d.home=level
	settle_lease("home",HOMES[level].price)
	record("Beli %s −%s"%[HOMES[level].name.to_lower(),money(cost)])
	return ""

func buy_vehicle(id:String) -> String:
	if id==d.vehicle or VEHICLES[id].price<=VEHICLES[d.vehicle].price: return "Kamu sudah punya kendaraan ini atau yang lebih baik."
	var cost=VEHICLES[id].price-vehicle_value(d.vehicle)
	if d.cash<cost: return "Perlu %s uang pribadi, sekarang %s. Tarik laba usaha melalui Bank."%[money(cost),money(d.cash)]
	move(PERSONAL,"Penjual kendaraan",cost,"Beli "+VEHICLES[id].name)
	d.vehicle=id
	settle_lease("vehicle",VEHICLES[id].price)
	record("Beli %s −%s"%[VEHICLES[id].name,money(cost)])
	return ""

func sell_home() -> String:
	if d.home==0: return "Rumah ini masih kontrakan."
	var value=home_value(d.home)
	move("Pembeli rumah",PERSONAL,value,"Jual rumah")
	d.home=0
	record("Rumah dijual +"+money(value))
	return ""

func sell_vehicle() -> String:
	if d.vehicle=="": return "Motor ini pinjaman."
	var value=vehicle_value(d.vehicle)
	move("Pembeli kendaraan",PERSONAL,value,"Jual kendaraan")
	d.vehicle=""
	record("Kendaraan dijual +"+money(value))
	return ""

# Profit the owner may take out: never money that is promised or borrowed.
func spare() -> int:
	if not d.business or d.arrears>0: return 0
	return maxi(0,d.fund-reserved()-d.debt)

func withdraw(amount:int) -> String:
	if not d.business: return "Perlu usaha terdaftar."
	if d.arrears>0: return "Lunasi tunggakan sebelum menarik laba."
	if amount<=0 or amount>spare(): return "Paling banyak %s. Kas untuk kontrak dan utang tidak bisa ditarik."%money(spare())
	move(BUSINESS,PERSONAL,amount,"Tarik laba")
	record("Tarik laba "+money(amount))
	return ""

const TIERS=[
	{"name":"Usaha awal","cap":5000000,"credit":1000000,"slots":1,"wins":0,"rep":0,"equity":0},
	{"name":"Usaha berkembang","cap":100000000,"credit":25000000,"slots":2,"wins":3,"rep":25,"equity":2000000},
	{"name":"Perusahaan besar","cap":2000000000,"credit":500000000,"slots":3,"wins":10,"rep":60,"equity":50000000}
]

# Why the next tier is closed, or an empty string when it is open.
func hurdle() -> String:
	if not d.business: return "Perlu usaha terdaftar."
	if d.tier+1>=TIERS.size(): return "Sudah di tingkat tertinggi."
	var need=TIERS[d.tier+1]
	if d.arrears>0: return "Lunasi tunggakan dahulu."
	if d.wins<need.wins or d.rep<need.rep or equity()<need.equity:
		return "Proyek %d/%d  •  Reputasi %d/%d  •  Ekuitas %s/%s"%[d.wins,need.wins,d.rep,need.rep,money(equity()),money(need.equity)]
	return ""

func promote() -> String:
	if hurdle()!="": return hurdle()
	if not spend(1,0): return why(1,0)
	d.tier+=1
	record("Naik tingkat: "+TIERS[d.tier].name)
	return ""

# Why the bank refuses a new loan, or an empty string.
func refusal() -> String:
	if not d.business: return "Perlu usaha terdaftar."
	if d.wins<1: return "Bank perlu melihat satu proyek lunas."
	if d.arrears>0: return "Lunasi tunggakan dahulu."
	if not d.loan.is_empty(): return "Lunasi pinjaman berjalan dahulu."
	return ""

const INSTALLMENTS=4
const RATE=2

# Terms are complete before signing: four weekly installments, flat interest.
static func terms(principal:int,today:int,rate=RATE) -> Dictionary:
	var interest=floori(principal*rate/100.0)
	return {"principal":principal,"rest":principal,"part":floori(principal/float(INSTALLMENTS)),"interest":interest,"left":INSTALLMENTS,"due":today+7,"total":principal+interest*INSTALLMENTS,"revised":false}

func borrow(principal:int) -> String:
	if refusal()!="": return refusal()
	if principal<=0 or principal>TIERS[d.tier].credit: return "Plafon tingkat ini "+money(TIERS[d.tier].credit)+"."
	if not spend(1,0): return why(1,0)
	d.loan=terms(principal,d.day)
	move("Bank Arunika",BUSINESS,principal,"Pinjaman cair")
	d.debt+=principal
	record("Pinjaman cair +"+money(principal))
	return ""

# Principal and interest of the next installment. The last one takes the remainder.
func installment() -> int:
	if d.loan.is_empty() or d.loan.left<=0: return 0
	return (d.loan.rest if d.loan.left==1 else d.loan.part)+d.loan.interest

func collect():
	if d.loan.is_empty() or d.loan.left<=0 or d.day<d.loan.due: return
	var bill=installment()
	d.loan.rest-=bill-d.loan.interest
	d.loan.left-=1
	d.loan.due+=7
	if d.fund>=bill:
		move(BUSINESS,"Bank Arunika",bill-d.loan.interest,"Angsuran pokok")
		move(BUSINESS,"Bank Arunika",d.loan.interest,"Bunga")
		d.debt-=bill-d.loan.interest
		record("Angsuran −"+money(bill))
	else:
		d.debt+=d.loan.interest
		owe(bill,"Angsuran")
	close_loan()

# A compulsory bill that could not be paid. The caller has added it to the debt.
func owe(amount:int,what:String):
	d.arrears+=amount
	if d.overdue==0: d.overdue=d.day
	d.rep=maxi(0,d.rep-5)
	strain(10)
	record(what+" "+money(amount)+" menunggak. Reputasi −5.")

func close_loan():
	if d.arrears==0: d.overdue=0
	if d.debt==0: d.loan={}

func pay_arrears() -> String:
	if d.arrears<=0: return "Tidak ada tunggakan."
	var paid=mini(d.arrears,d.fund)
	if paid<=0: return "Kas usaha kosong. Setor dana melalui Bank atau ambil kerja harian."
	move(BUSINESS,"Penagih",paid,"Bayar tunggakan")
	d.debt-=paid
	d.arrears-=paid
	record("Bayar tunggakan −"+money(paid))
	close_loan()
	return ""

func repay() -> String:
	if d.loan.is_empty(): return "Tidak ada pinjaman."
	if d.fund<d.debt: return "Perlu "+money(d.debt)+" di kas usaha."
	move(BUSINESS,"Bank Arunika",d.debt,"Pelunasan pinjaman")
	record("Pinjaman lunas −"+money(d.debt))
	d.debt=0
	d.arrears=0
	close_loan()
	return ""

# One new schedule per loan, at a higher rate.
func restructure() -> String:
	if d.arrears<=0: return "Tidak ada tunggakan."
	if d.loan.get("revised",false): return "Pinjaman ini sudah pernah dijadwal ulang."
	if not spend(1,0): return why(1,0)
	d.loan=terms(d.debt,d.day,RATE+1)
	d.loan.revised=true
	d.arrears=0
	d.overdue=0
	d.rep=maxi(0,d.rep-10)
	record("Pinjaman dijadwal ulang. Reputasi −10.")
	return ""

func bankrupt() -> bool:
	return d.business and d.end=="" and d.arrears>0 and d.day-d.overdue>=14 and equity()<0

func liquidate() -> String:
	if not bankrupt(): return "Likuidasi hanya untuk usaha yang gagal bayar."
	d.end="Mulai Lagi"
	record("Usaha dilikuidasi.")
	return ""

# Start another business as the same person: name, story, record and savings stay.
func reopen():
	if d.end!="Mulai Lagi": return
	d.patron.debt=0
	d.lost=0
	if d.premises>0: sell_office()
	for id in d.lots.keys(): Lots.leave(self,id)
	d.rents.erase("office")
	move(BUSINESS,"Kreditur",d.fund,"Likuidasi")
	d.suppliers.owed=[]
	d.merge({"end":"","retail":Retail.fresh(),"business":false,"fund":0,"debt":0,"arrears":0,"overdue":0,"loan":{},"project":{},"parked":[],"crew":[],"tier":0,"rep":0,"tax":{"due":0,"income":0,"vat":0},"turnover":0,"large":false,"retained":[],"staff":false,"retry":0,"restarts":d.restarts+1},true)
	record("Lembaran baru. Pengalamanmu tetap tersimpan.")

func proceed():
	if not d.end in ["Miliarder Arunika",ENOUGH]: return
	if d.end!=ENOUGH: d.crowned=true
	record("Karier berlanjut setelah Rp1 miliar." if d.end!=ENOUGH else "Kamu berubah pikiran. Karier berlanjut.")
	d.end=""

# Stopping early is an ending of its own, for those who are out of trouble.
const ENOUGH="Cukup Sampai Sini"
func can_stop() -> bool: return d.end=="" and d.business and not d.crowned and wealth()>=250000000 and d.case.is_empty() and d.audit==0 and d.arrears==0 and d.patron.debt==0
func stop() -> String:
	if not can_stop(): return "Selesaikan dulu urusan yang masih terbuka."
	d.end=ENOUGH
	record("Kamu berhenti di %s."%money(wealth()))
	return ""

# share: part of the free capital to commit, so more than one contract fits.
# Packages keep the value they were announced with until the next morning.
func published(public_job,share=1.0,kind=""):
	if d.budget.get("day",0)!=d.day: d.budget={"day":d.day,"free":d.fund-reserved(),"wins":d.wins,"tier":d.tier}
	var job=contract(public_job,share,kind,d.budget)
	if public_job: Election.fix(self,job)
	Insider.bend(self,job)
	return job

func contract(public_job,share=1.0,kind="",budget={}):
	if kind=="": kind="seragam" if public_job else "atk"
	var job=Catalog.JOBS[kind]
	var limit=int(min(TIERS[budget.get("tier",d.tier)].cap,800000*pow(2,min(12,budget.get("wins",d.wins)))))
	# Leave room for the costliest event, even at a price 20% below the limit.
	var ratio=job.ratio-Town.ease_of(self,kind)
	# Someone inside has the first part paid at once, so the same cash carries a larger contract.
	var quick=public_job and Insider.rushed(self,kind)
	var room=ratio+(.135 if public_job else -.145)-(Insider.RUSH if quick else 0.0)
	var base=max(800000,min(limit,int(budget.get("free",d.fund-reserved())*share/room/100000)*100000))
	return {"kind":kind,"field":job.field,"title":job.title,"ratio":ratio,"rush":quick,"work":job.work,"gov":public_job,"base":base,"fee":0 if public_job else int(base/80),"day":d.day,"need":(80 if public_job else 70)+job.need,"days":(5 if public_job else 3)+job.work,"rivals":rivals(public_job,base,kind)}

# Why a kind of work is still closed, or an empty string.
func locked(kind:String) -> String:
	var job=Catalog.JOBS[kind]
	if d.skills[job.field]>=job.xp: return ""
	return "butuh %d proyek %s"%[job.xp,Catalog.FIELDS[job.field].to_lower()]

# A borrowed company name opens one kind of work for a day.
func entry_lock(kind:String) -> String:
	return "" if borrowed() and d.inside.flag.kind==kind else locked(kind)

func borrowed() -> bool: return d.inside.flag.get("day",0)==d.day

func taken(kind:String,public_job:bool) -> bool:
	return d.tried.get("day",0)==d.day and [kind,public_job] in d.tried.list

# Today's tenders: two the player can enter and one more, stable all day.
func board(public_job:bool,pool:Array=[]) -> Array:
	if d.wins==0 and not public_job: return ["atk"].filter(func(kind): return not taken(kind,false))
	var rng=RandomNumberGenerator.new()
	rng.seed=hash([d.seed,d.day,public_job,pool])
	var rest=(pool if not pool.is_empty() else Catalog.kinds(public_job)).duplicate()
	var picks=[]
	for i in 3:
		var open=rest.filter(func(kind): return i==2 or locked(kind)=="")
		if open.is_empty(): continue
		var kind=open[rng.randi_range(0,open.size()-1)]
		picks.append(kind)
		rest.erase(kind)
	return picks.filter(func(kind): return not taken(kind,public_job))

# Firms sit out while their crews are busy or the contract is too big for them.
func bidders(base:int) -> Array:
	var result=[]
	for firm in Catalog.FIRMS:
		if firm=="CV Cakrawala" and d.wins>=12 or firm in d.inside.closed: continue
		var state=d.market[firm]
		var busy=state.jobs.filter(func(job): return job[0]<=d.day and d.day<job[1]).size()
		if d.wins>0 and (busy>=Catalog.FIRMS[firm].cap or state.cash<base*.25): continue
		result.append(firm)
	if result.is_empty(): result.append("PT Mega Niaga")
	return result

# Bids are fixed when a tender is published. Reopening the page on the same
# day gives the same competitors.
func rivals(public_job:bool,base:int,kind:String) -> Array:
	var rng=RandomNumberGenerator.new()
	rng.seed=hash([d.seed,d.day,public_job,d.wins,kind])
	var pool=bidders(base)
	# The first tender is a lesson. After it, private rivals are established firms.
	var growth=mini(ceili(d.wins*.8),10) if public_job else (0 if d.wins==0 else mini(7+floori(d.wins/3.0),10))
	var result=[]
	var star=d.town.star
	for i in mini(3,pool.size()):
		var turn=rng.randi_range(0,pool.size()-1)
		# The rising firm never misses work in its own field.
		if i==0 and star in pool and Catalog.FIRMS[star].field==Catalog.JOBS[kind].field: turn=pool.find(star)
		var firm=pool.pop_at(turn)
		var expert=d.wins>0 and Catalog.FIRMS[firm].field==Catalog.JOBS[kind].field
		var bonus=0 if d.wins==0 else Catalog.FIRMS[firm].skill+(2 if expert else -2)
		# Experienced players meet sharper prices and better work.
		var edge=LEVELS[d.level] if d.wins>0 else LEVELS[0]
		bonus+=edge.quality
		var price=int(base*(rng.randf_range(.9-.005*growth,1.0-.005*growth)-(.015 if expert else 0.0)-edge.price)/1000)*1000
		if i==0: price=int(base*(.9-edge.price)/1000)*1000 if edge.price>0 else int(base*9/10)
		if public_job: result.append({"name":firm,"price":price,"quality":mini(100,rng.randi_range(64,76)+growth*2+bonus),"exp":mini(100,rng.randi_range(15,35)+growth*(6 if expert else 4)),"docs":rng.randi_range(75,90)+growth,"rep":rng.randi_range(15,35)+growth*6,"cap":rng.randi_range(65,80)+growth*2})
		else: result.append({"name":firm,"price":price,"quality":mini(100,rng.randi_range(62,74)+growth*2+bonus),"timely":rng.randi_range(58,70)+growth*3})
	Retail.press(self,kind,base,result)
	for rival in result:
		if rival.name!=d.town.star: continue
		rival.quality=mini(100,rival.quality+Town.edge(self))
		rival.price=int(rival.price*.985/1000)*1000
	return result

# Competitors win other work, finish it and grow, whether the player bids or not.
func trade():
	for firm in d.market:
		var state=d.market[firm]
		for job in state.jobs.duplicate():
			if job[1]<=d.day:
				state.cash+=job[2]
				state.jobs.erase(job)
		var rng=RandomNumberGenerator.new()
		rng.seed=hash([d.seed,d.day,firm])
		if state.jobs.size()<Catalog.FIRMS[firm].cap and rng.randf()<.2:
			state.jobs.append([d.day,d.day+rng.randi_range(3,8),roundi(state.cash*.01)])

func punctual() -> float:
	return 70.0 if d.done==0 else 100.0*(d.done-d.late)/d.done

# Weighted score parts. Their sum is the final score.
static func parts(entry:Dictionary,public_job:bool,lowest:int) -> Dictionary:
	if public_job: return {"harga":30.0*lowest/entry.price,"mutu":.2*entry.quality,"pengalaman":.15*entry.exp,"dokumen":.15*entry.docs,"reputasi":.1*entry.rep,"kapasitas":.1*entry.cap}
	return {"harga":40.0*lowest/entry.price,"mutu":.35*entry.quality,"ketepatan waktu":.25*entry.timely}

# The evaluation checklist of a public tender. The first three come with the
# offer and the business itself. The rest takes work, or a tender officer.
const PAPERS=["Surat penawaran","Izin usaha","Laporan kas","Rencana kerja","Jaminan mutu"]
const READY=3

func papers(kind:String) -> int:
	if available("bid")!="": return PAPERS.size()
	return READY+(d.papers.list.get(kind,0) if d.papers.get("day",0)==d.day else 0)

func prepare(kind:String) -> String:
	if papers(kind)>=PAPERS.size(): return "Dokumen sudah lengkap."
	if not spend(1,5): return why(1,5)
	if d.papers.get("day",0)!=d.day: d.papers={"day":d.day,"list":{}}
	d.papers.list[kind]=d.papers.list.get(kind,0)+1
	return ""

# People a contract needs, and people without a project. The owner counts too.
static func needed(base:int) -> int:
	for i in TIERS.size():
		if base<=TIERS[i].cap: return i+1
	return TIERS.size()

func hands() -> int:
	return maxi(0,1+capacity("ops")+desks()-active().size())

func evaluate(q:Dictionary) -> Dictionary:
	var me={"name":"Kamu","price":q.price,"quality":q.quality,"exp":mini(100,20*d.skills.get(q.get("field",""),d.wins)),"docs":q.get("docs",100),"rep":d.rep,"cap":q.get("cap",100),"timely":punctual()}
	if "flag" in q.get("modes",[]): me.exp=maxi(me.exp,60)
	var field=[me]+q.rivals
	var lowest=field[0].price
	for entry in field: lowest=mini(lowest,entry.price)
	var ranking=[]
	for i in field.size():
		var detail=parts(field[i],q.gov,lowest)
		if i==0:
			var bonus=5.0 if d.staff else 0.0
			if q.get("bid","")!="": bonus=maxf(bonus,CREW[q.bid].skill/15.0)
			if bonus>0: detail["staf tender"]=bonus
			if Retail.edge(self,q.get("kind",""))>0: detail["stok sendiri"]=Retail.edge(self,q.kind)
			if "steer" in q.get("modes",[]): detail["syarat khusus"]=15.0
			if drill()>0: detail["pelajaran"]=drill()
		var total=0.0
		for value in detail.values(): total+=value
		ranking.append({"name":field[i].name,"score":total,"quality":field[i].quality,"order":i,"parts":detail})
	# Ties go to quality, then to the earlier submission. The player files last.
	ranking.sort_custom(func(a,b):
		if a.score!=b.score: return a.score>b.score
		if a.quality!=b.quality: return a.quality>b.quality
		return (a.order if a.order else 99)<(b.order if b.order else 99))
	return {"ranking":ranking,"win":ranking[0].order==0}

# Three losses in a row teach something. The help ends with the next win.
func drill() -> float: return clampf((d.lost-2)*1.5,0,6)

static func points(value:float) -> String: return ("%.1f"%value).replace(".",",")

# How far off a lost offer was, and the one change that would have won it.
func near(q:Dictionary,outcome:Dictionary) -> Dictionary:
	var mine=outcome.ranking.filter(func(entry): return entry.order==0)[0]
	var first=outcome.ranking[0]
	var tip=""
	var trial=q.duplicate(true)
	for step in range(1,26):
		trial.price=int(q.price*(100-step)/100000.0)*1000
		var profit=q.profit-(q.price-trial.price)
		if trial.price<=0 or profit<=0: break
		if evaluate(trial).win:
			tip="Dengan harga %s, %d%% lebih rendah, kamu menang dan masih untung sekitar %s."%[money(trial.price),step,money(profit)]
			break
	if tip=="":
		trial=q.duplicate(true)
		if q.quality<95:
			trial.quality=95
			if evaluate(trial).win: tip="Dengan mutu 95 kamu menang."
		if tip=="" and q.gov and q.get("docs",100)<100:
			trial.docs=100
			if evaluate(trial).win: tip="Dengan dokumen lengkap%s kamu menang."%(" dan mutu 95" if q.quality<95 else "")
			else: tip="Lengkapi dokumen tender dulu. Nilainya masih %d dari 100."%q.docs
	if tip=="":
		var worst=""
		var most=0.0
		for key in mine.parts:
			var short=first.parts.get(key,0.0)-mine.parts[key]
			if short>most:
				most=short
				worst=key
		tip="%s terlalu kuat kali ini, terutama di %s. Coba bidang lain besok."%[first.name,worst if worst!="" else "nilai mutu"]
	return {"gap":first.score-mine.score,"name":first.name,"tip":tip}

func explain(outcome:Dictionary) -> String:
	var ranking=outcome.ranking
	var mine
	for entry in ranking:
		if entry.order==0: mine=entry
	var other=ranking[1] if outcome.win else ranking[0]
	var gaps=[]
	for key in mine.parts: gaps.append([key,mine.parts[key]-other.parts.get(key,0.0)])
	gaps.sort_custom(func(a,b): return absf(a[1])>absf(b[1]))
	var lines=[]
	for entry in ranking: lines.append("%s %.2f"%[entry.name,entry.score])
	var reasons=[]
	for gap in gaps.slice(0,2): reasons.append("%s %+.1f"%[gap[0],gap[1]])
	return "  •  ".join(lines)+"\nPembeda terbesar dengan %s: %s."%[other.name,", ".join(reasons)]

func estimate(job,price,quality):
	var q=job.duplicate()
	q.price=price
	q.quality=quality
	q.promise=quality
	# The first contract is a lesson without taxes. After it the real terms apply.
	q.terms=d.wins>0
	q.dp=int(price*maxf(Terms.advance(price,q.gov),Insider.RUSH if q.get("rush",false) else 0.0))
	q.bond=Terms.bond(price,q.base) if q.gov and q.terms else 0
	q.retain=roundi(price*Terms.RETAINED) if q.gov and q.terms and q.get("field","")=="bangunan" else 0
	q.cost=roundi(q.base*q.get("ratio",.725)*(1.0 if quality==95 else .62/.725))
	q.docs=100.0*papers(q.get("kind",""))/PAPERS.size()
	q.cap=minf(100,100.0*hands()/needed(q.base))
	q.bid=available("bid")
	q.buy=available("buy")
	if q.buy!="": q.cost=roundi(q.cost*(1-CREW[q.buy].skill/2000.0))
	q.profit=price-q.cost-q.fee
	q.tax=Terms.levy(price,q.profit,d.large,d.turnover) if q.terms else 0
	q.profit-=q.tax
	return q

# Why public tenders are closed to the player, or an empty string.
func barrier() -> String:
	if d.wins<1 or d.rep<10: return "Butuh 1 proyek lunas dan reputasi 10."
	if not d.case.is_empty(): return "Tender pemerintah ditutup selama pemeriksaan berlangsung."
	if d.day<d.ban and not borrowed(): return "Sanksi masih berlaku sampai hari %d."%d.ban
	return ""

func bid(q):
	if not d.business: return "Perlu usaha aktif."
	if active().size()>=slots(): return "Semua slot proyek terpakai."
	for other in active():
		if other.stage=="offer": return "Tanggapi penawaran sebelumnya dahulu."
	if q.gov and barrier()!="": return barrier()
	if d.arrears>0: return "Tender ditutup selama ada tunggakan. Bayar melalui Bank."
	if d.day<d.retry or d.hour>=23 or q.day!=d.day: return "Tunggu tender besok."
	if taken(q.get("kind",""),q.gov): return "Tender ini sudah kamu ikuti hari ini. Tender baru terbit besok."
	if q.price<=0 or q.price>Insider.limit(q): return "Harga harus positif dan sesuai pagu."
	if d.fund-reserved()<q.fee or d.fund-reserved()+q.dp<q.cost+q.fee+q.get("bond",0): return "Modal kurang. Buka Bank untuk setor dana."
	d.ledger.projects+=1
	q.no="P%03d %s"%[d.ledger.projects,q.get("title","Proyek")]
	move(BUSINESS,"Panitia tender",q.fee,"Pendaftaran",q)
	if d.tried.get("day",0)!=d.day: d.tried={"day":d.day,"list":[]}
	d.tried.list.append([q.get("kind",""),q.gov])
	q.stage="offer"
	q.roll=roll(3)
	if not d.project.is_empty(): d.parked.append(d.project)
	d.project=q
	record("Pendaftaran −"+money(q.fee) if q.fee>0 else "Penawaran terkirim tanpa biaya.")
	# Rivals become familiar faces, and so does whoever decides.
	for id in People.PEOPLE:
		if id!="hendra" and People.PEOPLE[id].has("firm") and q.get("rivals",[]).any(func(rival): return rival.name==People.PEOPLE[id].firm): known(id)
	if Contact.speaker(self,q)!="": known(Contact.speaker(self,q))
	return ""

static func private_score(price,lowest,quality,timely):
	return 40.0*lowest/price+0.35*quality+0.25*timely

# Bigger gifts change more results, and leave more traces.
const FAVOURS=[{"part":0.0,"win":17,"seen":33},{"part":.05,"win":45,"seen":45},{"part":.12,"win":80,"seen":65}]
func favour(level:int,who="") -> int:
	return Contact.cost(50000 if level==0 else maxi(100000*level,roundi(d.project.price*FAVOURS[level].part/1000)*1000),who)

# Chance of a second proof, which is what a ruling needs.
static func exposure(level:int,who="") -> int: return roundi(100-(100-Contact.seen(FAVOURS[level].seen,who))*.5)

# who: the person behind the contract. Without a name it is the one who asked.
func decide(choice,level=0,who=""):
	var q=d.project
	if q.get("stage")!="offer": return "Sudah diproses."
	if who=="": who=Contact.speaker(self,q)
	if choice>=2 and who=="": return "Tidak ada yang bisa dihubungi di sini."
	if choice==1 and not spend(1,0): return "Waktu tidak cukup."
	if choice==2 and d.fund-(reserved() if level>0 else 0)<favour(level,who): return "Kas kurang."
	if choice==3 and not d.gift: return "Tidak ada jam tangan di inventaris."
	var gift=favour(level,who)
	# An honest person hands the envelope back and writes it down.
	var odds=Contact.refusal(self,who) if choice>=2 else 0
	var refused=odds>0 and roll(100)<odds
	if choice==2 and not refused: move(BUSINESS,People.PEOPLE[who].name,gift,"Pemberian uang",q)
	if choice==3 and not refused: d.gift=false
	if choice==1: d.story.reports+=1
	if choice>=2: d.story.bribes+=1
	if choice==1:
		Contact.remember(self,who,"told")
		if who!="": bond(who,-25,"Kamu melaporkannya")
	elif choice>=2 and refused: bond(who,-15,"Menolak pemberianmu")
	elif choice>=2:
		Contact.remember(self,who,"paid")
		bond(who,6,"Menerima pemberianmu")
	d.integrity=clampi(d.integrity+[5,10,-20,-15][choice],0,100)
	var story=["Kamu menolak.","Laporan diterima. Evaluasi ditunda sehari.","%s menerima %s."%[People.PEOPLE[who].name if who!="" else "",money(gift)],"Jam tangan diserahkan."][choice]
	if refused: story="%s menolak, mengembalikan pemberianmu, dan membuat laporan."%People.PEOPLE[who].name
	if not q.has("rivals"): q.rivals=rivals(q.gov,q.base,"seragam" if q.gov else "atk")
	var outcome=evaluate(q)
	var win=outcome.win
	q.normal="sign" if win else "lost"
	if refused:
		strain(15)
		Insider.trace(self,"Mencoba menyuap %s untuk %s"%[People.PEOPLE[who].name,q.get("no",q.get("title","tender"))],["Laporan "+People.PEOPLE[who].name],who)
	elif choice>=2:
		strain(15)
		if level>0:
			var turned=roll(100)<Contact.win(FAVOURS[level].win,who)
			q.roll=2 if roll(100)<Contact.seen(FAVOURS[level].seen,who) else (1 if turned and not win else 0)
			win=win or turned
		var proof=[]
		if choice==2 or roll(2)==0: proof.append("Mutasi kas" if choice==2 else "Nota pembelian")
		if q.roll==2: proof.append("Keterangan saksi")
		if roll(2)==0: proof.append("Catatan "+People.PEOPLE[who].name)
		# A trace like any other: suspicion decides when somebody looks into it.
		if not proof.is_empty(): Insider.trace(self,("Memberi uang "+money(gift) if choice==2 else "Memberi jam tangan")+" kepada "+People.PEOPLE[who].name+" untuk "+q.get("no",q.get("title","tender")),proof,who)
		# Interference reopens the evaluation. It never guarantees a win.
		if level==0 and q.roll==1: win=roll(2)==0
		story+=" "+["Janji palsu, hasil tidak berubah.","Panitia mengevaluasi ulang.","Seorang saksi melihatnya."][q.roll]
	q.report=story+"\n"+explain(outcome)
	if win!=outcome.win: q.report+="\nEvaluasi ulang mengubah pemenang."
	q.stage="sign" if win else "lost"
	q.final=q.stage
	if win:
		Town.beaten(self,q)
		d.lost=0
	else:
		if not outcome.win: q.near=near(q,outcome)
		d.lost+=1
	if win and (not q.get("modes",[]).is_empty() or not outcome.win): Insider.won(self)
	if not win:
		Coach.lost(self,q)
		strain(5)
		for entry in outcome.ranking:
			if entry.order==0: continue
			# The winner is occupied from tomorrow, so today's tenders stay as published.
			if d.market.has(entry.name): d.market[entry.name].jobs.append([d.day+1,d.day+4+q.get("days",3),roundi(q.base*.1)])
			break
	if choice==1:
		q.after=q.stage
		q.stage="review"
	record("Keputusan tender • "+story)
	return ""

const HUNT=5
# A light violation is punished, but only grave ones count towards the end.
func violate(proof:Array,delay:int,act="Pemberian di luar kontrak",light=false):
	d.violations.append({"day":d.day,"proof":proof.duplicate(),"act":act,"light":light})
	# Gossip and the press come before the summons.
	var opens=d.day+delay+HUNT
	if d.audit==0:
		d.inside.chase=d.day
		d.inside.told=0
	d.audit=opens if d.audit==0 else mini(d.audit,opens)

func sign_contract():
	var q=d.project
	if q.get("stage")!="sign": return "Kontrak tidak tersedia."
	if d.fund+q.dp<q.get("bond",0): return "Perlu "+money(q.bond-q.dp)+" untuk jaminan pelaksanaan. Setor dana melalui Bank."
	move(client(q),BUSINESS,q.dp,"Uang muka",q)
	move(BUSINESS,"Bank Arunika",q.get("bond",0),"Jaminan pelaksanaan",q)
	q.held=q.get("bond",0)
	q.stage="ship"
	q.deadline=d.day+q.get("days",3)
	q.event=incident(q.get("kind","atk"))
	record("Uang muka +"+money(q.dp) if q.dp>0 else "Kontrak ditandatangani. Dibayar setelah serah terima.")
	Shop.impose(self,q)
	return ""

# The first project is always undisturbed. The next ones introduce each event.
func incident(job:String) -> String:
	var kind=""
	if d.wins in [1,2,4]: kind={1:"stock",2:"discount",4:"rain"}[d.wins]
	elif d.wins>4 and roll(100)<Catalog.JOBS[job].chance: kind=Catalog.JOBS[job].risk if roll(3)>0 else Catalog.RISKS.keys()[roll(6)]
	if kind==d.last_event: kind=""
	if kind!="": d.last_event=kind
	return kind

const EVENTS={
	"stock":["Stok habis","“Barang yang kamu pesan tinggal separuh. Aku bisa carikan dari gudang lain, tapi harganya naik.”",["Ambil dari gudang lain","Pakai barang pengganti  •  mutu −15","Tunggu stok besok"]],
	"discount":["Tawaran diskon","“Ada sisa produksi. Lebih murah 10%, tapi mutunya sedikit di bawah pesananmu.”",["Tetap sesuai pesanan","Ambil diskon  •  mutu −10"]],
	"rain":["Hujan deras","Jalan tergenang dan sopir belum berani berangkat. Barang bisa rusak kalau dipaksakan.",["Sewa truk tertutup","Tunggu reda  •  3 jam","Kirim besok"]],
	"spec":["Perubahan spesifikasi","Pelanggan meminta tambahan yang tidak tertulis di kontrak. “Sedikit saja, kok.”",["Penuhi permintaan baru","Negosiasi  •  2 jam","Tetap sesuai kontrak lama  •  mutu −10"]],
	"sick":["Pekerja sakit","Dua orang tidak masuk hari ini. Pekerjaan bisa molor kalau tidak ada pengganti.",["Bayar pekerja pengganti","Turun tangan sendiri  •  3 jam  •  20 energi","Tunggu mereka besok"]],
	"permit":["Izin belum terbit","Petugas lapangan belum boleh masuk lokasi sebelum izin keluar.",["Pakai biro jasa resmi","Urus sendiri  •  2 jam","Tunggu izin besok"]],
	"overdue":["Pembayaran terlambat","Pelanggan meminta tambahan dua hari untuk mencairkan pembayaran.",["Tunggu dua hari","Kirim surat tagihan  •  1 jam  •  maju 1 hari"]],
	"papers":["Berkas pencairan tertahan","",["Tunggu saja","Datangi kantornya  •  2 jam  •  lebih cepat","Beri uang pelicin  •  cair besok"]],
	"slow":["Klien belum membayar","",["Beri waktu","Tagih langsung  •  1 jam  •  lebih cepat","Beri potongan 2%  •  cair besok"]]
}

static func grease(q:Dictionary) -> int: return maxi(100000,roundi(q.price*.005/1000)*1000)

func event_cost(kind:String) -> int:
	return roundi(d.project.base*{"stock":.08,"spec":.06,"sick":.04,"rain":.03,"permit":.03}.get(kind,0.0))

func respond(choice:int) -> String:
	var q=d.project
	var kind=q.get("event","")
	if kind=="": return "Sudah diproses."
	var extra=0
	match kind:
		"stock":
			if choice==0: extra=event_cost(kind)
			elif choice==1: q.quality-=15
		"discount":
			if choice==1:
				extra=-roundi(q.cost*.1)
				q.quality-=10
		"rain":
			if choice==0: extra=event_cost(kind)
			elif choice==1 and not spend(3,0): return why(3,0)
		"spec":
			if choice==0: extra=event_cost(kind)
			elif choice==1 and not spend(2,0): return why(2,0)
			elif choice==2: q.quality-=10
		"sick":
			if choice==0: extra=event_cost(kind)
			elif choice==1 and not spend(3,20): return why(3,20)
		"permit":
			if choice==0: extra=event_cost(kind)
			elif choice==1 and not spend(2,0): return why(2,0)
		"overdue":
			if choice==1:
				if not spend(1,0): return why(1,0)
				q.due-=1
		"papers","slow":
			if choice==1:
				if not spend(2 if kind=="papers" else 1,0): return why(2 if kind=="papers" else 1,0)
				q.due=maxi(d.day+1,q.due-ceili(q.slip*.5))
			elif choice==2 and kind=="slow":
				var cut=mini(roundi(q.price*.02),incoming(q))
				q.price-=cut
				q.profit-=cut
				q.due=d.day+1
			elif choice==2:
				if d.fund<grease(q): return "Kas kurang."
				var desk=Contact.cashier(self,q)
				move(BUSINESS,People.PEOPLE[desk].name if desk!="" else "Petugas pencairan",grease(q),"Uang pelicin",q)
				q.profit-=grease(q)
				d.integrity=clampi(d.integrity-15,0,100)
				d.story.bribes+=1
				strain(10)
				Insider.trace(self,"Uang pelicin untuk pencairan "+q.no,["Mutasi kas"]+(["Keterangan staf"] if roll(100)<40 else []),desk)
				q.due=d.day+1
	q.cost+=extra
	q.profit-=extra
	q.event=""
	record(EVENTS[kind][0]+"  •  "+EVENTS[kind][2][choice].get_slice("  •  ",0))
	if choice==2 and not kind in ["spec","papers","slow"]: sleep_day()
	return ""

# Operations staff save the owner time and energy.
func labour(delegate:bool,hours:int,energy:int) -> String:
	var q=d.project
	if delegate:
		if q.get("ops","")=="": q.ops=available("ops")
		return "" if q.ops!="" else "Semua staf operasional sedang penuh."
	if not spend(hours,energy): return why(hours,energy)
	strain(12)
	return ""

const Portal=preload("res://src/portal.gd")
const Shop=preload("res://src/shop.gd")

# The shopping list, drawn up once the contract is undisturbed. The plan is the
# shop named in the bid, and following it costs exactly what was calculated.
func basket(q:Dictionary) -> Array:
	if q.has("basket"): return q.basket
	var goods=q.cost-roundi(q.cost*2/29.0)
	var rest=goods
	q.basket=[]
	var items=Shop.ITEMS[q.get("kind","seragam" if q.gov else "atk")]
	for i in items.size():
		var price=rest if i==items.size()-1 else roundi(goods*items[i][1])
		rest-=price
		q.basket.append({"name":items[i][0],"share":items[i][1],"price":price,"count":maxi(1,roundi(float(price)/items[i][2])),"unit":items[i][3],"quality":q.quality,"shop":""})
	return q.basket

func plan(q:Dictionary) -> String: return Shop.plan(95 if q.get("promise",q.quality)>=80 else 70,Shop.kind_of(q))

# direct: bought in the shop itself, for 3% less.
func price_at(q:Dictionary,index:int,shop:String,direct=false) -> int:
	return roundi(basket(q)[index].price*(.97 if direct else 1.0)*Shop.SHOPS[shop].factor/Shop.SHOPS[plan(q)].factor*Shop.mood(self,q,shop))

func purchase(index:int,shop:String,direct=false) -> String:
	var q=d.project
	if q.get("stage")!="ship": return "Belum ada kontrak."
	if q.get("event","")!="": return "Ada masalah pengiriman yang perlu diputuskan dahulu."
	var item=basket(q)[index]
	if item.shop!="": return "Barang ini sudah dibeli."
	var price=price_at(q,index,shop,direct)
	if not shop in Shop.sellers(self,q): return "%s tidak menjual barang ini."%Shop.SHOPS[shop].name
	if Shop.account(self,shop).blocked: return "%s menunggu utangmu dilunasi."%Shop.SHOPS[shop].name
	if shop=="sendiri" and Retail.stock(self,Shop.kind_of(q))<price: return "Stok tokomu tinggal %s. Bertambah 20%% setiap hari, atau beli yang ini dari pemasok lain."%money(Retail.stock(self,Shop.kind_of(q)))
	var tempo=Shop.on_credit(self,q,shop,price)
	if not tempo and (d.fund<price or d.fund-reserved()+item.price<price): return "Kas belum cukup untuk barang ini dan sisa kontrakmu. Setor dana melalui Bank."
	if not tempo: move(BUSINESS,Shop.SHOPS[shop].name,price,"Belanja "+item.name.to_lower(),q)
	item.shop=shop
	if shop=="sendiri": Retail.take(self,Shop.kind_of(q),price)
	item.quality+=Shop.grade(self,q,shop)-Shop.SHOPS[plan(q)].quality
	q.cost+=price-item.price
	q.profit-=price-item.price
	q.paid=q.get("paid",0)+price
	var total=0.0
	for entry in q.basket: total+=entry.share*entry.quality
	q.quality=clampi(roundi(total),0,100)
	q.shift=q.get("shift",0.0)+item.share*(Shop.grade(self,q,shop)-Shop.SHOPS[plan(q)].quality)
	Shop.bought(self,q,shop,price,tempo)
	record("%s dari %s −%s%s"%[item.name,Shop.SHOPS[shop].name,money(price),", dibayar nanti" if tempo else ""])
	return ""

# A signed contract that still needs goods.
func shopping_for():
	for q in active():
		if q.stage=="ship" and q.get("event","")=="" and bought(q)<basket(q).size(): return q
	return null

func bought(q:Dictionary) -> int: return basket(q).filter(func(item): return item.shop!="").size()

func deliver(delegate=false):
	var q=d.project
	if q.get("stage")!="ship": return "Belum ada kontrak."
	if q.get("event","")!="": return "Ada masalah pengiriman yang perlu diputuskan dahulu."
	if d.day<q.get("arrive",0): return "Barang dari pemasok baru tiba hari %d."%q.arrive
	var rest=q.cost-q.get("paid",0)
	if d.fund<rest: return "Setor dana melalui Bank."
	var problem=labour(delegate,VEHICLES[ride()].hours,VEHICLES[ride()].energy)
	if problem!="": return problem
	move(BUSINESS,Shop.SHOPS[plan(q)].name,rest,"Barang dan pengiriman",q)
	Shop.snubbed(self,q)
	record("Pengiriman −"+money(rest))
	if q.get("work",0)>0:
		q.stage="work"
		q.ready=d.day+q.work
		record("Pengerjaan dimulai. Inspeksi hari %d."%q.ready)
		return ""
	return inspect(q)

func repair_cost() -> int:
	return roundi(d.project.base*.1)

func inspect(q:Dictionary) -> String:
	if q.quality<q.get("need",70) and not q.has("thin"):
		q.stage="fix"
		record("Inspeksi gagal. Mutu %d, syarat %d."%[q.quality,q.need])
		return ""
	var late=maxi(0,d.day-q.get("deadline",d.day))
	q.late=late
	q.penalty=mini(roundi(q.price*.05),roundi(q.price*Terms.FINE)*late)
	q.profit-=q.penalty
	if q.get("terms",false):
		var margin=q.profit+q.tax
		q.tax=Terms.levy(q.price,margin,d.large,d.turnover)
		q.profit=margin-q.tax
	move("Bank Arunika",BUSINESS,q.get("held",0),"Jaminan kembali",q)
	q.held=0
	if q.has("thin") or q.has("fake"): Insider.delivered(self,q)
	q.stage="wait"
	# Someone inside puts your file on top of the pile.
	q.due=d.day+(7 if q.gov and Insider.helper(self,q.get("kind",""))=="" and not Election.protected(self) else 3)
	if q.gov and Election.clean_city(self): q.due=mini(q.due,d.day+5)
	record("Inspeksi lolos."+(" Terlambat %d hari, penalti %s."%[late,money(q.penalty)] if late else ""))
	return ""

func repair(delegate=false) -> String:
	var q=d.project
	if q.get("stage")!="fix": return "Tidak ada perbaikan."
	var cost=repair_cost()
	if d.fund<cost: return "Biaya perbaikan "+money(cost)+". Setor dana melalui Bank."
	var problem=labour(delegate,3,15)
	if problem!="": return problem
	move(BUSINESS,"Pemasok",cost,"Perbaikan",q)
	q.cost+=cost
	q.profit-=cost
	q.quality=q.need
	record("Perbaikan −"+money(cost))
	return inspect(q)

# Leaving a signed contract returns the advance and costs reputation.
func cancel() -> String:
	var q=d.project
	if not q.get("stage","") in ["ship","fix"]: return "Tidak ada kontrak berjalan."
	if d.fund<q.dp: return "Uang yang sudah diterima "+money(q.dp)+" harus dikembalikan. Setor dana melalui Bank."
	move(BUSINESS,client(q),q.dp,"Uang muka dikembalikan",q)
	d.rep=maxi(0,d.rep-10)
	d.retry=d.day+1
	d.project={}
	gather()
	record("Kontrak dibatalkan. Reputasi −10."+(" Jaminan %s hangus."%money(q.held) if q.get("held",0)>0 else ""))
	return ""

# Answers: 0 hand over documents, 1 deny, 2 confess.
func reply(choice:int) -> String:
	if d.case.get("stage","")!="exam": return "Tidak ada pemeriksaan yang menunggu."
	d.case.reply=choice
	if choice==4 and not Insider.can_talk(self): return "Tidak ada nama yang bisa kamu buka."
	d.integrity=clampi(d.integrity+[5,-10,10,0,20][choice],0,100)
	if choice==4: Insider.blow_whistle(self)
	if choice in [2,4]:
		verdict(true)
		return ""
	if not spend(1,0): d.hour=23
	d.case.stage="ruling"
	d.case.due=d.day+2
	record("Tanggapan disampaikan. Putusan hari %d."%d.case.due)
	return ""

# Paying off the examiner. It may close the case, come back later, or be reported.
const HUSH=[{"least":500000,"part":.01,"win":30},{"least":1500000,"part":.03,"win":55},{"least":4000000,"part":.08,"win":80}]
# A small firm pays small money. A search has more eyes to close: twice the
# price, and a smaller chance.
func hush(level:int) -> int:
	var least=roundi(HUSH[level].least*[.3,1.0,1.0][d.tier])
	return maxi(least,roundi(wealth()*HUSH[level].part/1000)*1000)*(2 if d.case.get("raid",false) else 1)
func hush_odds(level:int) -> int: return HUSH[level].win-(20 if d.case.get("raid",false) else 0)

func bribe_examiner(level:int,agreed=0) -> String:
	if d.case.get("stage","")!="exam": return "Tidak ada pemeriksaan yang menunggu."
	var fee=agreed if agreed>0 else hush(level)
	var purse=BUSINESS if d.business and d.fund-reserved()>=fee else PERSONAL
	if purse==PERSONAL and d.cash<fee: return "Perlu %s di kas bebas atau uang pribadi."%money(fee)
	move(purse,"Petugas pemeriksa",fee,"Pemberian uang")
	d.integrity=clampi(d.integrity-25,0,100)
	d.story.bribes+=1
	strain(15)
	if roll(100)<hush_odds(level):
		d.case={}
		record("Petugas menerima uangmu. Berkas pemeriksaan ditutup.")
		# Silence that was bought does not always last.
		if roll(100)<35: violate(["Rekaman telepon"]+(["Catatan bank"] if roll(2)==0 else []),12,"Menyuap petugas pemeriksa")
		return ""
	d.case.items.append({"day":d.day,"proof":["Uang sitaan","Laporan petugas"],"act":"Mencoba menyuap petugas pemeriksa"})
	d.case.reply=3
	verdict()
	return ""

# A finding needs two independent pieces of proof for the same violation.
func verdict(confessed=false):
	var guilty=confessed
	var grave=confessed and d.case.items.is_empty()
	for item in d.case.items:
		if item.proof.size()<2 and not confessed: continue
		guilty=true
		if item.get("light",false): continue
		grave=true
		Insider.jail(self,item.get("who",""))
	if guilty:
		var loss=[15,25,10,35,20][d.case.get("reply",1)]
		if grave: d.cases+=1
		else: loss=ceili(loss*.5)
		d.verdicts.append({"day":d.day,"items":d.case.items,"reply":d.case.get("reply",1),"loss":mini(loss,d.rep),"light":not grave})
		d.rep=maxi(0,d.rep-loss)
		d.ban=d.day+(7 if grave else 3)
		for id in People.PEOPLE:
			if id!="ibu" and acquainted(id) and People.PEOPLE[id].honest>=80: bond(id,-15,"Mendengar putusan pelanggaran")
		record("Pelanggaran %s terbukti. Reputasi −%d, tender pemerintah ditutup %d hari."%["berat" if grave else "ringan",loss,7 if grave else 3])
		if grave and d.cases>=2: d.end="Harga Sebuah Keputusan"
	else: record("Bukti tidak cukup. Kasus ditutup dan akses dipulihkan.")
	d.case={}

# One day of one project.
func advance(q:Dictionary):
	if q.get("stage")=="review": q.stage=q.after
	progress(q)
	if q.get("stage")=="work" and d.day>=q.ready: inspect(q)
	if q.get("stage")=="wait" and d.day>=q.due:
		if postponed_payment(q): pass
		elif d.wins%4==3 and not q.get("delayed",false) and (d.wins==3 or not q.get("terms",false)):
			q.delayed=true
			q.due+=2
			q.event="overdue"
			record("Pembayaran "+q.title+" terlambat.")
		else:
			move(client(q),BUSINESS,q.price-q.dp,"Pelunasan",q)
			move(BUSINESS,client(q),q.get("penalty",0),"Penalti terlambat",q)
			duties(q)
			var late=q.get("late",0)>0
			# Clients notice goods that are much worse or better than promised.
			var shift=q.get("shift",0)
			d.rep=clampi(d.rep+(-5 if late else (3 if shift<=-10 else (12 if shift>=3 else 10))),0,100)
			d.wins+=1
			d.done+=1
			if q.has("field"): d.skills[q.field]+=1
			if late: d.late+=1
			if q.gov: d.story.gov+=1
			record(q.title+" lunas! Laba "+money(q.profit))
			if is_same(q,d.project): d.project={}
			else: d.parked=d.parked.filter(func(other): return not is_same(other,q))

# Long public contracts are paid in stages: half the value at half the work.
func progress(q:Dictionary):
	if q.stage!="work" or not q.gov or not q.get("terms",false) or q.has("stage_paid"): return
	if q.price<=Terms.BONDED or q.work<2 or d.day<q.ready-int(q.work/2) or d.day>=q.ready: return
	q.stage_paid=int((q.price-q.dp)*.5)
	move(client(q),BUSINESS,q.stage_paid,"Termin 50%",q)
	q.dp+=q.stage_paid
	record("Termin %s cair +%s"%[q.title,money(q.stage_paid)])

# Paperwork and slow clients. Rolled once, when the money should have arrived.
func postponed_payment(q:Dictionary) -> bool:
	if not q.get("terms",false) or q.get("delayed",false) or d.wins<=3: return false
	q.delayed=true
	if q.gov and Insider.helper(self,q.get("kind",""))!="": return false
	var odds=Terms.LATE[q.gov][d.level]
	if roll(100)>=odds[0]: return false
	q.slip=2+roll(odds[1]-1)
	q.due=d.day+q.slip
	q.event="papers" if q.gov else "slow"
	q.reason=roll(Terms.REASONS[q.gov].size())
	record("Pembayaran %s mundur %d hari."%[q.title,q.slip])
	return true

# Tax, VAT and retention, booked when a contract is paid.
func duties(q:Dictionary):
	if not q.get("terms",false): return
	var year=int((d.day-1)/365.0)
	if year!=d.year:
		d.year=year
		d.turnover=0
	d.turnover+=q.price
	if q.gov: move(BUSINESS,"Kas negara",q.tax,"PPh dipotong",q)
	else: d.tax.income+=q.tax
	# Agencies pay VAT to the treasury themselves. Other clients pay it to you.
	if d.large and not q.gov:
		var vat=roundi(q.price*Terms.VAT)
		move(client(q),BUSINESS,vat,"Titipan PPN",q)
		d.tax.vat+=vat
	if taxes()>0 and d.tax.due==0: d.tax.due=Terms.due(d.day)
	if q.retain>0:
		move(BUSINESS,client(q),q.retain,"Retensi pemeliharaan",q)
		d.retained.append({"no":q.no,"title":q.title,"amount":q.retain,"due":d.day+Terms.UPKEEP,"quality":q.quality})
	if not d.large and d.turnover>Terms.SMALL: d.large=true

func pay_tax() -> String:
	var total=taxes()
	if total<=0: return "Tidak ada pajak terutang."
	if d.fund<total: return "Perlu %s di kas usaha."%money(total)
	move(BUSINESS,"Kas negara",d.tax.income,"PPh")
	move(BUSINESS,"Kas negara",d.tax.vat,"Setor PPN")
	d.tax={"due":0,"income":0,"vat":0}
	record("Pajak dibayar −"+money(total))
	return ""

func collect_tax():
	if taxes()<=0 or d.day<d.tax.due or pay_tax()=="": return
	var total=taxes()
	d.tax={"due":0,"income":0,"vat":0}
	d.debt+=total
	owe(total,"Pajak")

# Work that was only just good enough tends to need repairs before the client
# lets go of the last five percent.
func release():
	for item in d.retained.duplicate():
		if d.day<item.due: continue
		d.retained.erase(item)
		move("Pemerintah kota",BUSINESS,item.amount,"Retensi kembali",item)
		if roll(100)<clampi((95-item.quality)*3,5,60):
			move(BUSINESS,"Tukang",roundi(item.amount*.5),"Perbaikan garansi",item)
			record("Masa pemeliharaan %s selesai. Separuh retensi habis untuk perbaikan."%item.title)
		else: record("Retensi %s kembali +%s"%[item.title,money(item.amount)])

# Everything with a date, soonest first. Hidden audits stay hidden.
func agenda() -> Array:
	var list=[]
	for q in active():
		match q.stage:
			"review": list.append([d.day+1,"Hasil tender "+q.title])
			"ship","fix": list.append([q.get("deadline",d.day),"Tenggat "+q.title])
			"work":
				list.append([q.ready,"Inspeksi "+q.title])
				list.append([q.deadline,"Tenggat "+q.title])
			"wait": list.append([q.due,"Pelunasan %s +%s"%[q.title,money(incoming(q))]])
	if not d.loan.is_empty() and d.loan.left>0: list.append([d.loan.due,"Angsuran −"+money(installment())])
	for item in d.suppliers.owed: list.append([maxi(item.due,d.day),"Tempo %s −%s"%[Shop.SHOPS[item.shop].name,money(item.amount)]])
	if taxes()>0: list.append([d.tax.due,"Pajak −"+money(taxes())])
	for item in d.retained: list.append([item.due,"Retensi %s +%s"%[item.title,money(item.amount)]])
	for member in d.crew: list.append([member.due,"Gaji %s −%s"%[CREW[member.id].name,money(CREW[member.id].wage)]])
	for kind in d.rents: list.append([d.rents[kind].due,"Sewa %s −%s"%[offer(kind,d.rents[kind].id).name.to_lower(),money(offer(kind,d.rents[kind].id).rent)]])
	if d.patron.debt>0: list.append([maxi(d.patron.due,d.day),"Batas utang Surya −"+money(d.patron.debt)])
	if d.town.id!="": list.append([d.town.until,"Terakhir: "+Town.EVENTS[d.town.id].name.to_lower()])
	if d.arrears>0: list.append([d.overdue+14,"Batas tunggakan "+money(d.arrears)])
	if d.case.get("stage","")=="ruling": list.append([d.case.due,"Putusan pemeriksaan"])
	if d.election.stage=="campaign": list.append([d.election.vote,"Pemilihan wali kota"])
	if d.ban>d.day: list.append([d.ban,"Tender pemerintah dibuka lagi"])
	list.sort_custom(func(a,b): return a[0]<b[0])
	return list

const REPLIES=["menyerahkan dokumen","membantah tuduhan","mengakui pelanggaran","mencoba menyuap petugas","membuka semua nama"]

# What the career-ending rulings were based on, and what they cost.
func dossier() -> Array:
	var lines=[]
	for i in d.verdicts.size():
		var ruling=d.verdicts[i]
		var acts=ruling.items.filter(func(item): return item.proof.size()>=2 or ruling.reply in [2,4])
		for item in acts: lines.append("Putusan %d%s, hari %d\n%s (hari %d)\nBukti: %s"%[i+1," (ringan)" if ruling.get("light",false) else "",ruling.day,item.get("act","Pemberian di luar kontrak"),item.day,", ".join(item.proof) if not item.proof.is_empty() else "pengakuanmu"])
		lines.append("Tanggapanmu: %s. Reputasi −%d."%[REPLIES[ruling.reply],ruling.loss])
	var running=active().filter(func(q): return q.stage in ["sign","ship","fix","work","wait"])
	lines.append("Kerugian: kas usaha %s dibekukan%s, dan akses tender ditutup."%[money(d.fund),", %d kontrak senilai %s terhenti"%[running.size(),money(running.reduce(func(sum,q): return sum+q.price,0))] if not running.is_empty() else ""])
	return lines

const LEVELS=[
	{"name":"Santai","note":"Pesaing ramah, tanpa biaya hidup.","living":0,"price":0.0,"quality":0},
	{"name":"Normal","note":"Ada biaya hidup mingguan dan pesaing lebih tajam.","living":150000,"price":.02,"quality":3},
	{"name":"Sulit","note":"Biaya hidup lebih besar dan pesaing sangat tajam.","living":300000,"price":.03,"quality":5}
]

func living_cost() -> int: return LEVELS[d.level].living*[1,3,8][home_level()]

# Food, power and family, every seven days once the business has started.
func pay_living():
	if not d.business or living_cost()==0: return
	if d.living==0: d.living=d.day+6
	if d.day<d.living: return
	d.living=d.day+7
	var paid=mini(d.cash,living_cost())
	move(PERSONAL,"Kebutuhan rumah",paid,"Biaya hidup")
	if paid<living_cost():
		strain(15)
		record("Uang pribadi tidak cukup untuk biaya hidup. Stres +15.")
	else: record("Biaya hidup −"+money(paid))

func sleep_day():
	d.day+=1
	d.hour=7
	d.minute=0
	d.energy=100
	strain(-HOMES[home_level()].calm-Goods.total(self,"calm"))
	message="Hari baru. Energi penuh."
	trade()
	for q in active(): advance(q)
	gather()
	collect()
	pay_wages()
	pay_rents()
	release()
	collect_tax()
	pay_living()
	Shop.tick(self)
	Retail.tick(self)
	Lots.tick(self)
	Election.tick(self)
	Coach.tick(self)
	Errand.tick(self)
	Insider.tick(self)
	Patron.tick(self)
	Town.tick(self)
	Dilemma.tick(self)
	if d.case.get("stage","")=="ruling" and d.day>=d.case.due: verdict()
	# A mayor who owes you keeps the file in a drawer, until he is gone.
	if d.audit>0 and d.day>=d.audit and d.case.is_empty() and d.end=="" and not Election.protected(self):
		d.audit=0
		d.case=Insider.summons(self)
		d.violations=[]
		record("Kantormu digeledah." if d.case.get("raid",false) else "Pemeriksaan dibuka. Tanggapanmu ditunggu.")
	var fresh=News.pick(d)
	if fresh!="":
		d.news.id=fresh
		known(News.EVENTS[fresh].who)
	if d.end=="" and wealth()>=1000000000 and d.audit==0 and d.case.is_empty() and d.arrears==0 and not d.crowned:
		d.end="Miliarder Arunika"
	d.dawn={"wealth":wealth()}
