extends SceneTree
# 100 careers, 365 days each, with random but reproducible decisions.
const Career=preload("res://src/career.gd")
const Story=preload("res://src/story.gd")

var schemes={}
var tempo=0

# A careless owner courts officials, answers whatever comes and hides a little.
func scheme(g,rng):
	var s=g.d.inside
	for m in s.mail.duplicate():
		if m in s.mail and rng.randf()<.7:
			var options=Career.Insider.letter(g,m)[2].size()
			if Career.Insider.answer(g,m,rng.randi_range(0,options-1))=="": schemes[m.type]=schemes.get(m.type,0)+1
	if g.d.election.stage=="campaign" and rng.randf()<.3:
		var who=["wening","galih","broto"][rng.randi_range(0,2)]
		var deed=rng.randi_range(0,2)
		if (Career.Election.donate(g,who) if deed==0 else (Career.Election.bankroll(g,who) if deed==1 else Career.Election.dig(g)))=="": schemes["kampanye%d"%deed]=schemes.get("kampanye%d"%deed,0)+1
	if g.d.wins<1 or rng.randf()<.3: return
	var id=(["bayu","agus","rizal"][rng.randi_range(0,2)] if rng.randf()<.85 else Career.Insider.OFFICERS.keys()[rng.randi_range(0,7)])
	if s.ring.has(id):
		if rng.randf()<.05: Career.Insider.leave(g,id)
	elif g.relation(id)>=60:
		if Career.Insider.recruit(g,id)=="": schemes.recruit=schemes.get("recruit",0)+1
	else:
		g.meet(id)
		Career.Insider.treat(g,id)

func _initialize():
	var faults={}
	var ends={}
	var wins=[]
	var firsts=[]
	var grown=[]
	var tiers=[[],[],[],[]]
	var loans=0
	var missed=0
	var failed=0
	var hires=0
	var fields={}
	var crowd={}
	var told={}
	var rows=0
	var most=0
	var parallel=0
	var bids=0
	var won=0
	var files=0
	var hushed=[0,0]
	var cases={}
	var gifts=[[0,0],[0,0],[0,0]]
	var shopped=0
	var leases=0
	var meals=0
	var public=[0,0]
	for run in 100:
		var g=Career.new()
		g.d.seed=run+1
		# Ten careers in a row per level, so every kind of player meets every level.
		g.d.level=floori(run/10.0) as int%3
		var rng=RandomNumberGenerator.new()
		rng.seed=run*7919+1
		var careful=run%2==0
		var first=0
		var tenth=0
		var stuck=0
		var last=""
		while g.d.day<=365 and g.d.end=="":
			for step in 14:
				var beat=Story.next(g.d)
				if beat==null: break
				if not beat.has("choices"): g.d.story.told[beat.id]=0
				elif Story.choose(g,beat,0 if careful else rng.randi_range(0,beat.choices.size()-1))!="": Story.choose(g,beat,beat.choices.size()-1)
			if g.d.news.id!="":
				var id=g.d.news.id
				var choices=Career.News.EVENTS[id].choices
				var before=g.wealth()
				var pick=0 if careful else rng.randi_range(0,choices.size()-1)
				if g.react(id,pick)!="":
					pick=choices.size()-1
					if g.react(id,pick)!="": faults["news "+id]=true
				if g.wealth()!=before+Career.News.amount(choices[pick][2],g.d)+choices[pick][2].get("cash",0): faults["news money "+id]=true
				told[id]=told.get(id,0)+1
			if rng.randf()<.2: g.meet(Career.People.PEOPLE.keys()[rng.randi_range(0,Career.People.PEOPLE.size()-1)])
			if not g.d.business:
				if not g.d.jobs&1: g.work(1)
				elif not g.d.jobs&2: g.work(2)
				elif g.d.cash>=550000: g.establish(500000)
				else: g.work(2)
			var today=g.d.day
			if g.hurdle()=="" and g.promote()=="": tiers[g.d.tier-1].append(g.d.day)
			# A third of careers never borrow. Careless ones borrow the most.
			if run%3 and g.refusal()=="" and rng.randf()<.15:
				if g.borrow(Career.TIERS[g.d.tier].credit/(4 if careful else 1))=="": loans+=1
			if g.d.arrears>0:
				if g.d.overdue==g.d.day: missed+=1
				if g.d.cash>0: g.transfer(g.d.cash)
				if g.d.fund>0: g.pay_arrears()
				if g.d.arrears>0 and not careful and rng.randf()<.2: g.restructure()
				if g.bankrupt():
					g.liquidate(); failed+=1; g.reopen()
					continue
			if g.d.debt!=g.d.arrears+(g.d.loan.rest if not g.d.loan.is_empty() else 0): faults["debt %d"%run]=true
			# Half of the careers build a team once a month of wages is spare.
			if run%4<2 and rng.randf()<.2:
				var id=Career.CREW.keys()[rng.randi_range(0,5)]
				if g.d.fund>Career.CREW[id].wage*4 and g.hire(id)=="": hires+=1
			for member in g.d.crew.duplicate():
				if rng.randf()<.003: g.dismiss(member.id)
				if g.workload(member.id)>Career.CREW[member.id].cap: faults["workload"]=true
			# Some live in rented homes, drive rented cars or open an office.
			if run%5==1 and rng.randf()<.1:
				var kind=["home","vehicle","office"][rng.randi_range(0,2)]
				var id={"home":1,"vehicle":"mobil","office":1}[kind]
				if g.d.rents.has(kind): g.end_rent(kind)
				elif g.rent(kind,id)=="": leases+=1
				elif kind=="office": g.buy_office(1)
			if run%5==2 and g.eat(rng.randi_range(0,2))=="": meals+=1
			for step in 24:
				if g.d.end!="" or g.d.day!=today: break
				if not careful and rng.randf()<.3:
					for id in Career.Bureau.reachable(g):
						if Career.Bureau.bribe(g,id,rng.randf()<.5)=="":
							hushed[1 if Career.Bureau.tried(g,id) else 0]+=1
							break
				if not g.d.case.is_empty(): cases[g.d.case.stage]=cases.get(g.d.case.stage,0)+1
				if careful and g.d.bureau.total>0: faults["clean total %d"%run]=true
				if Career.Bureau.safe(g) and not g.d.case.is_empty(): faults["small case %d"%run]=true
				if g.d.end!="": break
				if g.d.case.get("stage","")=="exam" and (careful or g.reply(rng.randi_range(0,4) if rng.randi_range(0,3)>0 else 4)!=""): g.reply(0)
				if not careful and g.d.business: scheme(g,rng)
				var next=g.urgent()
				if next!=null: g.focus(next)
				var q=next if next!=null else {}
				if q.is_empty():
					if not g.d.business or g.active().size()>=g.slots(): break
					var gov=g.barrier()=="" and rng.randf()<.4
					var kinds=g.board(gov).filter(func(kind): return g.locked(kind)=="")
					if kinds.is_empty(): break
					var job=g.published(gov,[1.0,.5,.3][rng.randi_range(0,2)] if g.slots()>1 else 1.0,kinds[rng.randi_range(0,kinds.size()-1)])
					fields[job.kind]=fields.get(job.kind,0)+1
					crowd[job.rivals.size()]=crowd.get(job.rivals.size(),0)+1
					if gov and careful:
						while g.prepare(job.kind)=="": files+=1
					if not careful and g.d.wins>0:
						for mode in ["leak","steer","markup","turn"]:
							if rng.randf()<.4 and Career.Insider.use(g,mode,job)=="": schemes[mode]=schemes.get(mode,0)+1
						job=g.published(gov,1.0 if g.slots()<2 else .5,job.kind)
					var offer=g.estimate(job,int(job.base*(rng.randf_range(.9,1.0) if careful else rng.randf_range(.8,1.0))),95 if careful or job.need>70 and rng.randf()<.7 else [95,70][rng.randi_range(0,1)])
					if g.bid(offer)!="":
						if g.d.cash>0 and g.d.fund<800000: g.transfer(g.d.cash)
						g.work(2)
						break
					bids+=1
					if gov: public[0]+=1
					most=maxi(most,g.active().size())
					if g.active().size()>1: parallel+=1
					if g.active().size()>g.slots(): faults["slots"]=true
				elif q.stage=="offer":
					var choice=0 if careful else rng.randi_range(0,2)
					var level=rng.randi_range(0,2)
					var losing=not g.evaluate(q).win
					if g.decide(choice,level)!="": g.decide(0)
					elif choice==2 and losing:
						gifts[level][0]+=1
						gifts[level][1]+=int(q.stage=="sign")
				elif q.stage=="lost" and not careful and Career.Election.can_protest(q) and Career.Election.protest(g)=="": schemes.sanggah=schemes.get("sanggah",0)+1
				elif q.stage=="lost":
					g.d.project={}; g.gather()
				elif q.stage=="sign":
					won+=1
					if q.gov: public[1]+=1
					g.sign_contract()
				elif q.get("event","")!="":
					if g.respond(0 if careful else rng.randi_range(0,Career.EVENTS[q.event][2].size()-1))!="": g.respond(0)
				elif q.stage=="ship" and not careful and rng.randf()<.5 and Career.Insider.thin(g)=="": schemes.thin=schemes.get("thin",0)+1
				elif q.stage=="ship" or q.stage=="fix":
					if q.stage=="ship" and rng.randf()<.5:
						for i in g.basket(q).size():
							var shop=Career.Shop.sellers(g,q)[rng.randi_range(0,Career.Shop.sellers(g,q).size()-1)] if not careful else g.plan(q)
							if not careful and rng.randf()<.2: Career.Shop.haggle(g,q,shop)
							if not careful: q.tempo=[shop]
							var worth=g.wealth()
							var ask=g.price_at(q,i,shop)
							var before=[q.get("paid",0)]
							if g.purchase(i,shop)=="":
								shopped+=1
								tempo+=int(not g.d.suppliers.owed.is_empty())
								# Goods bought stay in the books at cost.
								if g.wealth()!=worth or q.paid-before[0]!=ask: faults["stock value"]=true
						if q.cost<q.get("paid",0): faults["shopping total"]=true
					if (g.deliver(g.available("ops")!="") if q.stage=="ship" else g.repair())!="":
						if g.d.cash>0: g.transfer(g.d.cash)
						if g.work(2)!="": break
						if q.get("deadline",g.d.day)<g.d.day-6: g.cancel()
				else: break
			if first==0 and g.d.wins>0: first=g.d.day
			if tenth==0 and g.d.wins>=10: tenth=g.d.day
			var mark=str(g.d.project.get("stage",""))+str(g.d.wins)+str(g.d.project.get("due",0))+str(g.d.fund)+str(g.d.cash)
			stuck=stuck+1 if mark==last and not g.d.project.is_empty() else 0
			last=mark
			# Papers can hold a payment for two weeks.
			if stuck>18: faults["stuck %d %s day %d fund %d %s"%[run,g.d.project.stage,g.d.day,g.d.fund,g.repair() if g.d.project.stage=="fix" else ""]]=true
			if g.d.fund<0 or g.d.cash<0: faults["negative %d"%run]=true
			if g.d.day%30==0 and g.audit_book()!="": faults["book %d: %s"%[run,g.audit_book()]]=true
			for key in ["energy","stress","rep","integrity"]:
				if g.d[key]<0 or g.d[key]>100: faults["range %s"%key]=true
			if g.d.day==today and g.d.end=="":
				# Payments, wages and installments may only change wealth by
				# the interest and wages that fall due. Anything else is a leak.
				var before=g.wealth()
				var expected=0
				if not g.d.loan.is_empty() and g.d.loan.left>0 and g.d.loan.due==g.d.day+1: expected+=g.d.loan.interest
				for member in g.d.crew:
					if member.due==g.d.day+1: expected+=Career.CREW[member.id].wage
				var accepted=g.active().filter(func(p): return p.stage=="work" and p.ready==g.d.day+1 and (p.quality>=p.need or p.has("thin")))
				# An unanswered bill from Surya grows by itself.
				var bill=g.d.patron.debt
				var tally=g.d.ledger.rows.size()
				g.sleep_day()
				expected+=maxi(0,g.d.patron.debt-bill) if bill>0 else 0
				# Accepted work turns its cost into the price owed. The tax depends on the
				# turnover of that night, so it is read from the project itself.
				for p in accepted: expected-=p.price-p.cost-p.get("penalty",0)-(p.tax if p.get("terms",false) else 0)
				for row in g.d.ledger.rows.slice(tally): if str(row[5]).begins_with("Sewa ") or row[5] in ["Biaya hidup","Perbaikan garansi","Gaji titipan","Denda dan uang pengganti"]: expected+=row[4]
				# Consequences nobody opened in time: bills cost, repayments add.
				for row in g.d.ledger.rows.slice(tally): if str(row[5]).begins_with("Urusan dengan "): expected+=row[4] if row[2]==g.BUSINESS else -row[4]
				if g.wealth()!=before-expected: faults["payment %d day %d: %d"%[run,g.d.day,g.wealth()-before+expected]]=true
		ends[g.d.end if g.d.end!="" else "berlanjut"]=ends.get(g.d.end if g.d.end!="" else "berlanjut",0)+1
		if g.audit_book()!="": faults["book %d: %s"%[run,g.audit_book()]]=true
		rows=maxi(rows,g.d.ledger.rows.size())
		wins.append(g.d.wins); firsts.append(first)
		if tenth>0: grown.append(tenth)
	wins.sort(); firsts.sort(); grown.sort()
	print("Endings ",ends)
	print("Won %d of %d bids; public %d of %d; %d papers prepared"%[won,bids,public[1],public[0],files])
	print("Projects per career min %d median %d max %d; first payment median day %d; tenth project median day %d (%d careers)"%[wins[0],wins[50],wins[-1],firsts[50],grown[grown.size()/2] if grown else 0,grown.size()])
	for list in tiers: list.sort()
	for i in 4: print(Career.TIERS[i+1].name,": ",tiers[i].size()," careers, median day ",tiers[i][tiers[i].size()/2] if tiers[i] else 0)
	print("Hired %d; %d bids beside another project; at most %d at once"%[hires,parallel,most])
	print("Kinds ",fields.size()," ",fields)
	print("Rivals per tender ",crowd)
	print("News kinds %d of %d: "%[told.size(),Career.News.EVENTS.size()],told)
	print("Bribes tried while losing, won, by size %s; officials paid off %d, refused %d; %d items bought; %d leases; %d meals"%[gifts,hushed[0],hushed[1],shopped,leases,meals])
	print("Tempo ",tempo)
	print("Days in court ",cases)
	print("Schemes ",schemes)
	print("Loans %d, with arrears %d, liquidated %d"%[loans,missed,failed])
	print("Longest book %d rows"%rows)
	print("simulate ",("FAIL " if faults else "PASS "),faults.keys().slice(0,12))
	quit(1 if faults else 0)
