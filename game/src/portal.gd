extends RefCounted
# Contents of the two tender sites. Everything follows from the saved seed, so a
# package keeps its code, name and result every time the site is opened.

const Catalog=preload("res://src/catalog.gd")
const AGENCIES={6:"Dinas Pendidikan",7:"Dinas Kesehatan",8:"Dinas Pekerjaan Umum",4:"Balai Kota"}
const PLACES={
	6:["SDN 3 Arunika","SMPN 1 Arunika","Perpustakaan Kota","SMKN 2 Arunika"],
	7:["Puskesmas Melawai","RSUD Arunika","Puskesmas Senopati","Posyandu Bumi"],
	8:["Jl. Wijaya I","Taman Pakubuwono","Gedung Serbaguna","Terminal Trunojoyo"],
	4:["Kantor Wali Kota","Kelurahan Senopati","Kecamatan Melawai","Aula Balai Kota"]
}
const CLIENTS=["PT Arunika","Hotel Trunojoyo","Koperasi Karya","Klinik Gunawarman","Kopi Senja","Apartemen Bumi"]
const PAST=8

static func short(value:int) -> String:
	if value>=1000000000000: return ("%.1f T"%(value/1e12)).replace(".",",").replace(",0 "," ")
	if value>=1000000000: return ("%.1f M"%(value/1e9)).replace(".",",").replace(",0 "," ")
	if value>=1000000: return ("%.1f jt"%(value/1e6)).replace(".",",").replace(",0 "," ")
	return "%d rb"%roundi(value/1000.0)

static func dice(parts:Array) -> int: return absi(hash(parts))

static func entry(seed_value:int,day:int,gov:bool,kind:String) -> Dictionary:
	var pick=dice([seed_value,day,gov,kind,"paket"])
	var office=4
	for k in Catalog.SERVICES:
		if kind in Catalog.SERVICES[k]: office=k
	var agency=AGENCIES[office] if gov else CLIENTS[pick%CLIENTS.size()]
	var place=PLACES[office][int(pick/7.0)%4] if gov else agency
	return {"code":str(10180000+pick%9000)+"000","kind":kind,"day":day,"gov":gov,"agency":agency,"field":Catalog.JOBS[kind].field,
		"name":Catalog.JOBS[kind].title+(" untuk " if not kind in ["penerangan","taman","renovasi","gedung"] else " di ")+place}

# Every row of one site: today's packages, the player's own, then older ones.
static func rows(game,gov:bool,pool:Array=[]) -> Array:
	var d=game.d
	var list=[]
	for kind in game.board(gov,pool):
		var row=entry(d.seed,d.day,gov,kind)
		var job=game.published(gov,1.0,kind)
		row.merge({"state":"open","stage":"Pengumuman","value":job.base,"note":"%d pesaing  •  tutup pukul 23.00"%job.rivals.size(),"lock":game.entry_lock(kind)})
		if row.lock!="": row.stage="Terkunci"
		if job.title!=Catalog.JOBS[kind].title: row.name=job.title
		list.append(row)
	for q in game.active():
		if q.gov!=gov: continue
		var row=entry(d.seed,q.get("day",d.day),gov,q.get("kind","seragam" if gov else "atk"))
		row.merge({"state":"mine","stage":{"offer":"Evaluasi","review":"Evaluasi","sign":"Pemenang","lost":"Selesai","ship":"Belanja dan kirim","work":"Pengerjaan","fix":"Perbaikan","wait":"Menunggu bayar"}[q.stage],"value":q.base,"note":"Penawaranmu "+game.money(q.price),"project":q,"lock":""})
		list.append(row)
	for back in range(1,PAST):
		var day=d.day-back
		for i in 2:
			var kinds=Catalog.kinds(gov).filter(func(kind): return pool.is_empty() or kind in pool)
			var pick=dice([d.seed,day,gov,i,"arsip"])
			var kind=kinds[pick%kinds.size()]
			if list.any(func(row): return row.kind==kind and row.day==day): continue
			var row=entry(d.seed,day,gov,kind)
			var firm=Catalog.FIRMS.keys()[int(pick/11.0)%Catalog.FIRMS.size()]
			var value=int([4,9,25,60,140,480,1300][int(pick/3.0)%7]*(100+pick%90)/100.0)*1000000
			var off=pick%9==0
			row.merge({"state":"done","stage":"Tender batal" if off else "Tender selesai","value":value,"note":"Tidak ada penawaran yang sah" if off else "Pemenang  "+firm,"lock":""})
			list.append(row)
	return list
