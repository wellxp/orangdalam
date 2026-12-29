extends SceneTree
# Bribes carried by hand: the money, the way, the door and the neighbours.
const Career=preload("res://src/career.gd")
const Errand=preload("res://src/errand.gd")
var scene
var fails=0
var n=0

func check(ok:bool,what:String):
	n+=1
	if ok: return
	fails+=1
	print("FAIL ",what)

func _initialize(): run.call_deferred()

func firm(id="bayu"):
	var g=Career.new()
	g.d.merge({"seed":77,"name":"Arka","business":true,"jobs":3,"wins":9,"done":9,"rep":50,"fund":900000000,"cash":5000000,"tier":2,"day":10,"hour":20},true)
	g.d.ledger={"open":[g.d.cash,g.d.fund],"rows":[],"projects":0}
	g.known(id).rel=70
	g.d.inside.ring[id]={"owed":4000000,"next":99,"nephew":false,"wage":0}
	return g

func ask(g,kind="cut",id="bayu") -> Dictionary:
	g.Insider.mail(g,{"type":"claim","who":id,"kind":kind,"amount":4000000})
	return g.d.inside.mail[-1]

func texts() -> Array: return scene.list.find_children("*","Button",true,false).map(func(b): return b.text+" "+" ".join(b.find_children("*","Label",true,false).map(func(l): return l.text)))
func click(start:String):
	for b in scene.list.find_children("*","Button",true,false):
		if (b.text+" "+" ".join(b.find_children("*","Label",true,false).map(func(l): return l.text))).strip_edges().begins_with(start):
			b.pressed.emit()
			return
	check(false,"no button %s in %s"%[start,texts()])
func heading() -> String: return scene.list.get_child(0).get_child(0).text
func fits(what:String):
	for i in 3: await process_frame
	check(scene.list.get_combined_minimum_size().y<710,"%s fits: %d"%[what,scene.list.get_combined_minimum_size().y])

func run():
	# Money is set aside, not gone, and pays exactly once.
	for index in ["cut","squeeze","campaign"]:
		var g=firm(); var m=ask(g,index); var fund=g.d.fund; var free=g.Insider.spare(g)
		check(Errand.by_hand(m) and Errand.start(g,Errand.for_letter(g,m))=="" and g.d.fund==fund and g.Insider.spare(g)==free-4000000,"set aside "+index)
		check(Errand.start(g,Errand.for_letter(g,m))!="","one envelope at a time")
		var out=Errand.hand_over(g,false)
		check(out.error=="" and g.d.fund==fund-4000000 and g.d.inside.mail.is_empty() and not Errand.active(g) and g.audit_book()=="","paid "+index)
	var g=firm(); var m=ask(g,"nephew"); check(not Errand.by_hand(m),"a job is not an envelope")
	g=firm(); m=ask(g); var fund=g.d.fund; Errand.start(g,Errand.for_letter(g,m)); Errand.drop(g); check(g.d.fund==fund and g.d.inside.mail.size()==1 and g.reserved()==0,"called off")
	g=firm(); g.d.fund=100; m=ask(g); check(Errand.start(g,Errand.for_letter(g,m))!="" and not Errand.active(g),"no money")
	# Too late, or no longer needed.
	g=firm(); m=ask(g); Errand.start(g,Errand.for_letter(g,m)); for i in 6: g.sleep_day()
	check(not Errand.active(g) and g.audit_book()=="","too late")
	g=firm(); m=ask(g); Errand.start(g,Errand.for_letter(g,m)); g.d.inside.jailed.bayu=40; check(not Errand.valid(g) and Errand.hand_over(g,false).error!="" and g.d.fund==900000000,"arrested first")
	# Hour, vehicle, taxi and suspicion.
	g=firm(); Errand.start(g,Errand.for_letter(g,ask(g))); var night=Errand.risk(g,false); check(Errand.risk(g,true)==night+15,"parked in front"); g.d.errand.ride=true; check(Errand.risk(g,false)==night+10,"taxi"); g.d.errand.ride=false; g.d.hour=12; check(Errand.risk(g,false)>night,"daylight")
	var seen={true:0,false:0}
	for late in [true,false]:
		for i in 200:
			g=firm(); g.d.seed=i; g.d.hour=20 if late else 12; Errand.start(g,Errand.for_letter(g,ask(g))); var out=Errand.hand_over(g,not late); seen[late]+=int(out.seen)
			check(("Keterangan tetangga" in g.d.inside.traces[-1].proof)==out.seen and (out.seen or g.d.inside.traces[-1].proof.size()==1),"proof follows the witness")
	check(seen[true]<50 and seen[false]>80,"night is quieter %s"%seen)
	# Every other kind.
	g=firm(); Errand.start(g,{"kind":"leave","who":"bayu","label":"Bayu","amount":g.Insider.price_of_leaving(g),"until":13}); check(Errand.hand_over(g,false).error=="" and not g.d.inside.ring.has("bayu") and g.audit_book()=="","leaving")
	g=firm(); g.d.election.merge({"stage":"campaign","vote":25,"round":1},true); g.d.election.poll={"wening":33,"galih":33,"broto":34}
	Errand.start(g,{"kind":"fund","who":"wali","label":"Galih Santosa","id":"galih","amount":7000000,"until":13}); check(Errand.hand_over(g,false).error=="" and g.d.fund==893000000,"campaign money")
	g=firm(); g.d.case={"stage":"exam","items":[]}; g.d.fund=0; g.d.ledger.open[1]=0; Errand.start(g,{"kind":"exam","who":"petugas","label":"petugas pemeriksa","level":0,"amount":600000,"until":10}); check(g.d.errand.purse==g.PERSONAL and Errand.hand_over(g,false).error=="" and g.d.cash==4400000 and g.audit_book()=="","examiner, from the own pocket")
	g=firm(); var job=g.contract(false,.3); g.bid(g.estimate(job,job.base,95)); check(g.d.project.get("stage","")=="offer","an offer"); var price=g.favour(1)
	var buyer=g.Contact.speaker(g,g.d.project)
	Errand.start(g,{"kind":"offer","who":buyer,"label":g.People.PEOPLE[buyer].name,"level":1,"amount":price,"until":12}); check(Errand.valid(g) and Errand.hand_over(g,false).error=="" and g.d.project.stage in ["sign","lost"] and g.audit_book()=="","the buyer at home")
	var ends={}
	for i in 60:
		g=firm(); g.d.seed=i; g.d.case={"stage":"exam","items":[]}; Errand.start(g,{"kind":"exam","who":"petugas","label":"petugas pemeriksa","level":0,"amount":600000,"until":10}); var out=Errand.hand_over(g,false); ends[out.end]=true
		check((out.end=="reported")==(g.d.cases>0),"the examiner's answer")
	check(ends.has("paid") and ends.has("reported"),"both answers %s"%[ends.keys()])
	g=firm(); g.d.election.merge({"stage":"campaign","vote":25,"round":1},true); g.d.election.poll={"wening":33,"galih":33,"broto":34}; Errand.start(g,{"kind":"fund","who":"wali","label":"Wening Larasati","id":"wening","amount":7000000,"until":13}); check(Errand.hand_over(g,false).end=="returned" and g.d.fund==900000000,"an honest candidate gives it back")
	var old=firm().d.duplicate(true); old.erase("errand"); check(Career.new().upgrade(old).errand.is_empty(),"old save")
	# The town.
	scene=load("res://Main.tscn").instantiate(); scene.test_mode=true
	root.size=Vector2i(1280,720)
	root.add_child(scene); await process_frame
	var ids=Career.Insider.OFFICERS.keys()+["dimas"]+Errand.LODGERS.keys()
	for id in ids:
		check(scene.doors.has(id),"a home for "+id)
		if not scene.doors.has(id): continue
		var way=scene.schedule.bypass(scene.SPOTS[1],scene.doors[id])
		check(way!=null and scene.City.LIMIT.has_point(Vector2(scene.doors[id].x,scene.doors[id].z)),"a way to "+id)
		if way: check(way.sample_baked(way.get_baked_length()).distance_to(scene.doors[id])<1,"up to the door of %s"%id)
		var probe=scene.player.transform; probe.origin=scene.doors[id]+Vector3.UP*.12
		check(not scene.player.test_move(probe,Vector3.ZERO,null,.001,true),"room to stand at "+id)
		for other in ids: check(other<=id or scene.doors[other].distance_to(scene.doors[id])>6,"%s and %s apart"%[id,other])
		for stop in scene.SPOTS: check(stop.distance_to(scene.doors[id])>5.5,"%s away from the shops"%id)
	print(scene.doors)
	# From the letter to the door.
	g=firm(); g.d.hour=12; m=ask(g); scene.adopt(g); check(scene.letter(),"the letter"); click("Bayar"); check(heading()=="Ini melanggar hukum","warned"); click("Tetap lakukan")
	check(heading()=="Antar amplop" and g.d.fund==900000000,"sent on the way"); await fits("errand"); click("Berangkat")
	check(not scene.overlay.visible and scene.marker.visible and scene.marker.position.distance_to(scene.doors.bayu)<5 and scene.porch.visible and "Bayu" in scene.task.text and not scene.letter(),"shown the way")
	scene.player.position=scene.SPOTS[1]+Vector3.UP*.12; scene.refresh_exterior_hud(); check(scene.trail.visible and scene.trail.multimesh.visible_instance_count>10,"dots on the road")
	scene.open_map(); check(scene.atlas.errand.visible,"on the map"); scene.close()
	scene.player.position=scene.doors.bayu+Vector3.UP*.12; check(scene.nearest()==Errand.STOP,"at the door"); scene.visit(Errand.STOP); check(texts().any(func(t): return "Tunggu sampai" in t) and not texts().any(func(t): return "Serahkan" in t),"not home yet"); await fits("closed")
	click("Tunggu sampai"); check(scene.minutes()==scene.absence("bayu")[1] and texts().any(func(t): return "Serahkan" in t),"home from work"); await fits("door")
	click("Tunggu sampai 19"); check(g.d.hour==19,"night"); click("Serahkan"); check(heading()=="Amplop berpindah tangan" and g.d.fund==896000000 and not Errand.active(g),"handed over"); await fits("done"); click("Lanjut"); check(not scene.porch.visible and not scene.trail.visible,"signs are gone")
	# A taxi, and thinking twice.
	g=firm(); g.d.hour=20; ask(g); scene.adopt(g); scene.letter(); click("Bayar"); click("Tetap lakukan"); click("Naik ojek"); check(g.d.errand.ride and heading().begins_with("Bayu"),"by taxi"); click("Urungkan"); check(not Errand.active(g) and g.d.fund==900000000,"thought twice"); await fits("called off")
	# Choices that used to pay at once now lead to a door.
	g=firm(); scene.adopt(g); scene.person_page("bayu"); click("Akhiri"); check(g.d.errand.kind=="leave","leaving by hand"); scene.cancel_errand()
	g.d.case={"stage":"exam","items":[]}; scene.bribe_examiner(); click("Rp"); check(g.d.errand.kind=="exam","examiner by hand"); scene.close(); check(not scene.overlay.visible,"the examination waits for the visit"); scene.travel(Errand.STOP); check(texts().any(func(t): return "Serahkan" in t),"at the examiner's"); await fits("examiner"); click("Serahkan"); check(g.audit_book()=="" and not Errand.active(g),"decided at the door"); await fits("examiner answer")
	# Saved on the way.
	g=firm(); ask(g); Errand.start(g,Errand.for_letter(g,g.d.inside.mail[0])); var copy=Career.new(); copy.d=copy.upgrade(bytes_to_var(var_to_bytes(g.d))); check(Errand.valid(copy) and Errand.hand_over(copy,false).error=="","saved on the way")
	print("%d errand checks, %d failures"%[n,fails])
	quit(1 if fails>0 else 0)
