extends RefCounted
# The page between two days: what today brought, how far the next step is, and
# one thing that waits tomorrow.

# Taken before the night, because the night moves money and clears the clock.
static func note(g) -> Dictionary:
	var rows=[]
	for line in g.d.history:
		if not line.begins_with("H%d   "%g.d.day): break
		var text=line.get_slice("   ",1).get_slice("\n",0)
		if text.length()<=90 and not text in rows: rows.append(text)
	return {"day":g.d.day,"wealth":g.d.dawn.get("wealth",g.wealth()),"rows":rows.slice(0,3)}

# One line about what comes next. The most pressing thing wins.
static func tomorrow(g) -> String:
	var d=g.d
	var now=g.agenda().filter(func(entry): return entry[0]<=d.day)
	if not now.is_empty(): return "Hari ini: "+now[0][1]+"."
	for m in d.inside.mail: if not m.has("told"): return "Ada pesan penting yang belum kamu jawab."
	if d.news.id!="": return "%s ingin bicara denganmu."%g.People.PEOPLE[g.News.EVENTS[d.news.id].who].name
	if d.town.star!="" and d.town.left==1: return "Sekali lagi menang dari %s, dan masa jayanya selesai."%d.town.star
	if d.patron.debt>0 and d.patron.due-d.day<=5: return "Surya menagih %s dalam %d hari."%[g.money(d.patron.debt),maxi(1,d.patron.due-d.day)]
	var soon=g.agenda().filter(func(entry): return entry[0]==d.day+1)
	if not soon.is_empty(): return "Besok: "+soon[0][1]+"."
	if d.town.id!="": return "%s masih berlangsung sampai hari %d."%[g.Town.EVENTS[d.town.id].name,d.town.until]
	if d.business and g.hurdle()=="": return "Usahamu siap naik tingkat."
	var list=g.agenda()
	if not list.is_empty(): return "%s, %d hari lagi."%[list[0][1],list[0][0]-d.day]
	return "Tender baru sudah terbit pagi ini." if d.business else "Setiap upah mendekatkanmu ke usaha sendiri."
