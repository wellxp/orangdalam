extends SceneTree
# How a career begins: the shots, the answer to Ibu and when it comes back.
const Career=preload("res://src/career.gd")
const Story=preload("res://src/story.gd")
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

func click(start:String):
	for b in scene.list.find_children("*","Button",true,false):
		if (b.get_meta("full",b.text)+" "+" ".join(b.find_children("*","Label",true,false).map(func(l): return l.text))).strip_edges().begins_with(start):
			b.pressed.emit()
			return
	check(false,"no button "+start)
func heading() -> String: return scene.list.get_child(0).get_child(0).text
func written() -> String: return " ".join(scene.list.find_children("*","Label",true,false).map(func(l): return l.text))

func press(code:int):
	var key=InputEventKey.new()
	key.keycode=code
	key.pressed=true
	scene.scene._unhandled_input(key)

# A career on its first morning, with the name just given.
func begin():
	var g=Career.new(); g.d.seed=5; g.d.name="Arka"
	scene.telling=false; scene.adopt(g); scene.close(); scene.telling=true; scene.staging=true
	check(scene.tell() and scene.scene!=null,"the story opens")
	return scene.scene

func until(o,shot:int,push=Vector3.ZERO) -> float:
	var spent=0.0
	while is_instance_valid(o) and not o.over and o.shot<shot and spent<90:
		o.advance(.05,push); spent+=.05
	check(o.shot==shot,"reaches shot %d"%shot)
	return spent

func firm(answer:int,id="bayu"):
	var g=Career.new()
	g.d.merge({"seed":77,"name":"Arka","business":true,"jobs":3,"wins":9,"done":9,"rep":50,"fund":900000000,"cash":5000000,"tier":2,"day":10,"hour":20},true)
	g.d.ledger={"open":[g.d.cash,g.d.fund],"rows":[],"projects":0}
	for beat in Story.BEATS: g.d.story.told[beat.id]=0
	g.d.story.merge({"vow":answer,"door":true},true)
	g.known(id).rel=70
	g.d.inside.ring[id]={"owed":4000000,"next":99,"nephew":false,"wage":0}
	return g

func envelope(g):
	g.Insider.mail(g,{"type":"claim","who":"bayu","kind":"cut","amount":4000000})
	return Errand.start(g,Errand.for_letter(g,g.d.inside.mail[-1]))

func run():
	# The answer itself.
	for i in 3:
		var g=Career.new(); var before=[g.d.integrity,g.d.cash]
		Story.vow(g,i); Story.vow(g,(i+1)%3)
		check(g.d.story.vow==i and g.d.integrity-before[0]==[5,0,0][i] and g.d.cash-before[1]==[0,0,250000][i] and g.audit_book()=="","answer %d counts once"%i)
		check(Story.VOWS[i][1] in Story.body(Story.BEATS[0],g.d) and "antar nasi" in Story.body(Story.BEATS[0],g.d),"Ibu replies")
		g.d.end="Miliarder Arunika"; var clean=Story.epilogue(g.d); g.d.story.bribes=1; check(Story.VOWS[i][4][0] in clean and Story.VOWS[i][4][1] in Story.epilogue(g.d),"remembered at the end")
		check(Story.recall(g.d,2)!="" and Story.recall(g.d,3)!="","remembered on the way")
	var g=Career.new(); check(Story.recall(g.d,2)=="" and "percetakan" in Story.body(Story.BEATS[0],g.d) and Story.epilogue(g.d)!="","careers without an answer")
	# Surya comes at once to whoever wants to win at any price.
	for vow in [1,0]:
		g=Career.new(); g.d.merge({"business":true,"wins":1,"done":1,"jobs":3},true); g.d.story.vow=vow; g.Coach.tick(g)
		check(g.d.inside.mail.any(func(m): return m.type=="surya")==(vow==1),"Surya %d"%vow)
	scene=load("res://Main.tscn").instantiate(); scene.test_mode=true
	root.size=Vector2i(1280,720)
	root.add_child(scene); await process_frame
	# Walking the folder to Bapak, and everything after it by itself.
	var o=begin(); check(not scene.get_node("HUD").visible and o.camera.current and scene.d.hour==7,"the town waits")
	var child=o.cast.child.model; var from=child.position
	for i in 20: o.advance(.05,Vector3.RIGHT)
	check(child.position.x>from.x+1.5 and o.things.folder.position.distance_to(child.position+Vector3.UP*.72)<.35,"the child carries the folder")
	check(o.wrist(o.cast.child,"Left").distance_to(o.things.folder.global_position)<.3,"in both hands")
	var spent=until(o,o.HALL,Vector3(1,0,-.27).normalized()); check(spent<15,"handed over by the player in %.1f s"%spent)
	while o.clock<8: o.advance(.05)
	check(o.things.stamp.modulate.a>.9 and "CV Cakrawala" in o.line.text,"the wrong winner")
	until(o,o.DOOR)
	while o.clock<o.PASS+.7: o.advance(.05)
	var there=o.things.envelope.global_position
	check(o.wrist(o.cast.giver,"Right").distance_to(there)<.3 and o.wrist(o.cast.taker,"Left").distance_to(there)<.3,"the envelope changes hands")
	while o.clock<o.PASS+3.2: o.advance(.05)
	check(not o.things.envelope.visible and not "Surya" in o.line.text and not "Hendra" in o.line.text,"gone, and nobody is named yet")
	until(o,o.STREET); check(o.things.board.position.y>3,"the sign is up")
	while o.clock<6: o.advance(.05)
	check(o.things.board.position.y<.5,"the sign is down")
	until(o,o.STALL); check(not o.answers.visible,"not asked yet")
	while o.clock<o.ASK+1.5: o.advance(.05)
	check(o.answers.visible and o.things.photo.visible and "mau jadi seperti apa" in o.line.text,"Ibu asks")
	for i in 3: await process_frame
	check(o.answers.get_global_rect().end.y<=720-o.LOW_BAR and o.answers.get_global_rect().position.y>300,"answers fit %s"%o.answers.get_global_rect())
	press(KEY_3)
	check(scene.scene==null and scene.get_node("HUD").visible and scene.camera.current and scene.d.cash==750000 and scene.d.story.door,"back in town with the money")
	check(heading()=="Ibu" and "Ibu tidak susah" in written(),"Ibu answers"); click("Lanjut"); check(not scene.overlay.visible and not scene.tell() and scene.scene==null,"told once")
	# Nobody has to touch a key, and nobody has to watch.
	o=begin(); spent=0.0
	while o.shot<o.STALL or o.clock<o.ASK: o.advance(.05,Vector3.ZERO); spent+=.05
	check(spent>50 and spent<90,"%.0f seconds without a key"%spent); print("Tanpa tombol: %.0f detik"%spent)
	press(KEY_2); check(scene.d.story.vow==1,"second answer")
	o=begin(); press(KEY_ESCAPE); o.advance(.05); check(o.shot==o.STALL and o.answers.visible,"straight to the question"); press(KEY_SPACE); check(scene.scene!=null,"space does not answer"); press(KEY_ESCAPE); check(scene.scene==null and scene.d.story.vow==-1 and "percetakan" in written(),"no answer, the old prologue"); scene.close()
	o=begin(); for i in 4: press(KEY_SPACE)
	check(o.shot==o.STALL,"shot by shot"); o.answers.get_child(0).pressed.emit(); check(scene.d.story.vow==0 and scene.d.integrity==85,"by mouse"); scene.close()
	o=begin(); g=Career.new(); g.d.name="Dita"; scene.telling=false; scene.adopt(g); check(scene.scene==null and scene.get_node("HUD").visible,"another career closes the stage")
	# Saves from before the scene never see it.
	g=firm(0); g.d.story.erase("vow"); g.d.story.erase("door"); scene.adopt(g); scene.telling=true; scene.tell(); check(scene.scene==null,"old careers go on"); envelope(g); scene.hand_over(); check(scene.scene==null and heading()=="Amplop berpindah tangan","no echo for them"); scene.close()
	# Large letters, calm view, and every look.
	scene.settings.text=1.5; scene.settings.calm=true
	o=begin(); press(KEY_ESCAPE); o.advance(.05); for i in 3: await process_frame
	check(o.answers.get_global_rect().position.y>60 and o.line.get_global_rect().end.y<=720 and o.veil.modulate.a==0,"large letters fit"); o.answer(0); scene.close(); scene.settings.text=1.0; scene.settings.calm=false; scene.rebuild_ui()
	for look in scene.LOOKS:
		scene.d.look=look; scene.play_scene("res://assets/staff/Character_14.glb",func(_a): pass); check(scene.scene.shot==scene.scene.DOOR and scene.scene.cast.size()==3,"look "+look); scene.drop_scene()
	# The first envelope of the player: the same door from the other side.
	g=firm(1); scene.telling=false; scene.adopt(g); scene.telling=true; check(envelope(g)=="","an envelope"); scene.hand_over()
	o=scene.scene; check(o!=null and o.taker.contains("Character_20_Police") and g.d.fund==896000000,"the door comes back")
	while o.clock<6: o.advance(.05)
	check("Sekarang kamu" in o.line.text and not o.answers.visible,"the player holds it")
	while not o.over: o.advance(.05)
	await process_frame
	check(scene.scene==null and heading()=="Amplop berpindah tangan" and Story.recall(g.d,2) in written(),"what was said to Ibu"); for i in 3: await process_frame
	check(scene.list.get_combined_minimum_size().y<710,"page fits"); click("Lanjut"); scene.close()
	envelope(g); scene.hand_over(); check(scene.scene==null and not Story.recall(g.d,2) in written(),"only the first time"); scene.close()
	# In court.
	g=firm(0); g.d.bureau.total=9000000000; scene.adopt(g); g.Bureau.begin(g); g.Bureau.advance(g,"jaksa"); scene.case_status(); check(Story.recall(g.d,3) in written(),"Ibu in court"); for i in 3: await process_frame
	check(scene.list.get_combined_minimum_size().y<710,"court page fits %d"%scene.list.get_combined_minimum_size().y)
	print("Opening: ",n," checks, ",fails," failures")
	quit(int(fails>0))
