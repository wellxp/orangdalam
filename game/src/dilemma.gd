extends RefCounted
# Small choices between tenders. Each comes once in a career, and what was
# chosen may return days later.

static func fresh() -> Dictionary: return {"next":0,"told":{},"later":[]}

const TYPES=["dilema","susulan"]
const News=preload("res://src/news.gd")

# Effects: pay and get are parts of the usual sum for this size of company.
# proof leaves a trace, tidy removes that many proofs. "later" is a list of
# [odds, days, line, effects]: the first one that fits comes back.
# The last choice is what silence means, so it is never the crooked one.
const STORIES={
	"amplop":{"who":"dimas","need":"any","text":"“Ada amplop tertinggal di meja rapat. Isinya uang, tanpa nama. Kamu yang terakhir ke sini.”","choices":[
		["Akui itu milikmu",{"get":.5,"integrity":-8,"proof":"Rekaman lobi PT Arunika","light":true,"later":[[60,6,"“Amplop itu punya atasanku. Dia tahu siapa yang mengambil, dan dia menunggu.”",{"rep":-4,"bond":-15}]]},"Uangnya masuk ke tasmu. Dimas tidak bertanya lagi."],
		["Serahkan ke satpam",{"integrity":3,"bond":5,"later":[[70,7,"“Atasanku mencari amplop itu seminggu. Dia titip salam untukmu.”",{"rep":3,"bond":8}]]},"Satpam mencatat namamu di buku tamu."]]},
	"magang":{"who":"ibu","need":"any","text":"“Anak Bu Tejo mencari kerja. Ijazahnya belum ditebus. Bisa kamu bantu, Nak?”","choices":[
		["Tebus ijazahnya",{"pay":.3,"integrity":4,"later":[[80,12,"“Anak Bu Tejo sudah kerja. Ibunya bercerita ke semua orang di warung.”",{"rep":3,"stress":-10}]]},"Ibu memasukkan bekal tambahan ke tasmu."],
		["Belum bisa sekarang",{"stress":4},"Ibu mengangguk dan melanjutkan memasak."]]},
	"pinjaman":{"who":"tigor","need":"any","text":"“Dua adik saya belum gajian. Boleh pinjam dulu? Saya malu memintanya ke pesaing.”","choices":[
		["Pinjamkan",{"pay":1.0,"bond":15,"later":[[75,14,"“Ini uangmu, saya lebihkan sedikit. Adik saya titip terima kasih.”",{"get":1.1,"bond":8}],[100,14,"“Saya belum bisa mengembalikan. Kamu boleh marah.”",{"stress":6}]]},"Tigor menulis tanggal pengembaliannya di telapak tangan."],
		["Tolak baik-baik",{"bond":-4},"“Tidak apa-apa. Saya mengerti.”"]]},
	"retak":{"who":"karto","need":"any","text":"“Saya lewat proyek lamamu. Ada retak kecil. Orang lain belum lihat. Dibongkar atau dicat saja?”","choices":[
		["Bongkar dan ulangi",{"pay":.6,"integrity":5,"bond":10,"later":[[60,10,"“Saya ceritakan ke orang dinas bahwa kamu membongkar sendiri. Mereka tidak percaya.”",{"rep":4}]]},"Karto ikut mengaduk semen sampai sore."],
		["Cat saja",{"integrity":-6,"bond":-10,"later":[[55,12,"“Catnya sudah mengelupas. Laras memotretnya pagi ini.”",{"rep":-5,"proof":"Foto retakan"}]]},"Dari jauh tidak kelihatan."],
		["Minta Karto memantau",{"later":[[45,10,"“Retaknya melebar. Terpaksa saya tambal, ini tagihannya.”",{"pay":.8}]]},"Karto memberi tanda pensil di ujung retakan."]]},
	"pembukuan":{"who":"lina","need":"any","text":"“Saya menulis tentang pengusaha baru. Boleh saya lihat pembukuanmu? Kalau tidak ada apa-apa, itu bagus untukmu.”","choices":[
		["Buka semuanya",{"open":true},""],
		["Tolak dengan sopan",{"rep":-1},"Lina menulis satu kalimat pendek, lalu menutup bukunya."]]},
	"kiriman":{"who":"ratna","need":"any","text":"“Sopir saya salah alamat. Beberapa kardus barang saya diturunkan di tempatmu. Kamu menerima berapa?”","choices":[
		["Bilang cuma satu",{"get":.6,"integrity":-6,"later":[[50,8,"“Saya sudah menghitung ulang gudang. Saya tidak marah. Saya cuma tahu sekarang.”",{"bond":-25,"rep":-3}]]},"Barangnya kamu jual pelan-pelan."],
		["Kembalikan semuanya",{"integrity":3,"bond":12,"later":[[60,9,"“Saya cerita ke pelanggan lain soal kiriman itu. Ada yang menanyakan nomormu.”",{"rep":3}]]},"Ratna mengirim orang untuk mengambilnya."]]},
	"pameran":{"who":"kevin","need":"any","text":"“Ayo patungan bikin proyek yang bisa dipamerkan. Kalau ramai, kita bagi hasil.”","choices":[
		["Ikut patungan",{"pay":1.5,"bond":8,"later":[[55,15,"“Ramai sekali! Ini bagianmu. Wali kota sampai berfoto dua kali.”",{"get":2.6,"rep":3}],[100,15,"“Hujan tiga hari. Tidak ada yang datang. Maaf, ya.”",{"rep":1}]]},"Kevin sudah memesan spanduk sebelum kamu selesai bicara."],
		["Lain kali",{},"Kevin mencoret namamu dari spanduk."]]},
	"pekerja":{"who":"slamet","need":"any","text":"“Pekerja lama saya pindah ke tempatmu. Saya tidak marah. Tapi tunjangannya belum saya lunasi, dan saya sedang kosong.”","choices":[
		["Lunasi untuknya",{"pay":.5,"integrity":3,"bond":12,"later":[[60,11,"“Pekerja itu bilang kamu yang membayar. Saya ingat orang seperti itu.”",{"rep":2,"bond":5}]]},"Pekerja itu datang lebih pagi keesokan harinya."],
		["Itu urusan Slamet",{"rep":-1,"bond":-6},"Slamet menunduk. “Ya, memang urusan saya.”"]]},
	"contoh":{"who":"arif","need":"clean","text":"“Kami mencari contoh usaha yang bersih untuk pelatihan. Saya mengusulkan namamu. Bersedia?”","choices":[
		["Bersedia",{"rep":4,"integrity":3,"later":[[100,25,"",{"model":true}]]},"Fotomu dipasang di aula Komisi Integritas."],
		["Belum siap",{},"“Tidak apa-apa. Jaga terus, ya.”"]]},
	"kasur":{"who":"ibu","need":"dirty","text":"“Ibu menemukan uang di bawah kasurmu. Banyak sekali. Ini dari mana, Nak?”","choices":[
		["Bilang itu laba usaha",{"stress":10,"integrity":-4,"later":[[100,9,"“Bapakmu dulu juga menyimpan uang di situ. Bedanya, dia selalu cerita dari mana.”",{"stress":8}]]},"Ibu melipat selimutnya lagi. Pelan sekali."],
		["Ceritakan yang sebenarnya",{"stress":5,"integrity":8,"later":[[100,9,"“Ibu tidak bisa tidur. Tapi Ibu lebih takut kalau kamu berhenti bercerita.”",{"stress":-15}]]},"Ibu tidak marah. Itu yang paling berat."]]},
	"servis":{"who":"yanto","need":"dirty","text":"“Komputermu selesai diservis. Ada berkas yang mestinya tidak kulihat. Mau kuhapus sekalian?”","choices":[
		["Hapus",{"tidy":2,"pay":.3,"integrity":-5,"later":[[40,10,"“Aku ditanya orang Komisi. Aku tidak pandai bohong, jadi kuceritakan sedikit.”",{"proof":"Keterangan Yanto","bond":-10}]]},"Yanto menekan satu tombol tanpa melihat layar."],
		["Biarkan, dan minta ia diam",{"bond":-5,"stress":4},"“Aku tidak lihat apa-apa.” Ia tidak menatapmu."]]},
	"arsip":{"who":"rizal","need":"ring","text":"“Besok arsip lama dimusnahkan. Masih ada tempat di kardus paling bawah. Mau titip sesuatu?”","choices":[
		["Titip berkasmu",{"tidy":3,"pay":.8,"integrity":-5,"later":[[35,7,"“Kardusnya dibuka petugas. Saya bilang bukan punya saya. Maaf.”",{"proof":"Kardus arsip Balai Kota","rep":-2}]]},"Kardus itu disegel sore harinya."],
		["Tidak usah",{},"“Terserah. Kesempatannya setahun sekali.”"]]},
	"murid":{"who":"reza","need":"dirty","text":"“Klien saya kalah terus. Dia ingin belajar darimu. Katanya kamu selalu menang.”","choices":[
		["Ajari jalan belakang",{"get":1.5,"integrity":-10,"later":[[50,13,"“Klien saya tertangkap. Yang pertama ia sebut namamu.”",{"proof":"Kesaksian klien Reza","rep":-4}],[100,13,"“Dia menang! Sekarang dia yang mengajari orang lain.”",{"stress":8}]]},"Ia mencatat semuanya, sampai halaman terakhir."],
		["Ajari cara menghitung",{"integrity":4,"bond":8,"later":[[60,13,"“Klien saya menang tender pertamanya. Bersih. Dia menangis di telepon.”",{"rep":3,"stress":-10}]]},"Kamu baru sadar sudah lama tidak menghitung sendiri."]]},
	"foto":{"who":"lina","speaker":"Nomor tidak dikenal","need":"ring","text":"“Bagus ya, foto kamu makan malam dengan pejabat itu. Sayang kalau tersebar.”","choices":[
		["Bayar",{"pay":1.0,"stress":6,"later":[[60,10,"“Ternyata masih ada satu foto lagi. Sudah saya ambil biayanya dari temanmu, sekarang giliranmu.”",{"pay":1.5,"stress":8}]]},"Fotonya dikirim kepadamu. Kamu tidak tahu ada berapa salinannya."],
		["Abaikan",{"stress":5,"later":[[50,6,"“Kamu pikir saya bercanda?” Fotonya sudah sampai di Komisi Integritas.",{"proof":"Foto makan malam"}]]},"Pesan itu kamu hapus. Nomornya kamu ingat."]]},
	"berkas":{"who":"wulan","need":"dirty","text":"“Berkas tender yang kamu menangkan hilang dari arsip. Kamu tahu sesuatu?”","choices":[
		["Bilang tidak tahu",{"later":[[45,8,"“Berkasnya sudah ketemu. Ada catatan tangan yang bukan tulisan kami.”",{"proof":"Catatan tangan di berkas","bond":-15}]]},"Wulan menulis jawabanmu apa adanya."],
		["Bantu menyusun ulang",{"bond":10,"integrity":3,"rep":1},"Kalian bekerja sampai lampu kantor dimatikan."]]}
}

# Does this story match what the player has really done and owns?
static func fits(d:Dictionary,id:String) -> bool:
	if News.shut(STORIES[id].who,d): return false
	match id:
		"retak": return d.skills.bangunan>0
		"kasur": return d.cash>=2000000
		"pekerja": return not d.crew.is_empty()
		"amplop": return d.wins>d.story.gov
		"berkas": return d.story.gov>0
		"murid": return d.wins>=5 and d.lost==0
	return true

static func ready(g,id:String) -> bool:
	var story=STORIES[id]
	if g.d.dilemma.told.has(id) or not fits(g.d,id): return false
	if not story.has("speaker") and g.reachable(story.who)!="": return false
	match story.need:
		"dirty": return g.d.inside.dirty>0 and not g.d.inside.traces.is_empty()
		"clean": return g.d.inside.dirty==0 and g.d.wins>=5 and g.d.cases==0
		"ring": return not g.d.inside.ring.is_empty() and (id!="arsip" or g.d.inside.ring.has("rizal"))
	return true

static func tick(g):
	var d=g.d
	var s=d.dilemma
	if d.end!="" or not d.business or d.wins<2: return
	for item in s.later.duplicate():
		if d.day<item.day: continue
		s.later.erase(item)
		if item.effect.has("model") and d.inside.dirty==0: continue
		g.Insider.mail(g,{"type":"susulan","id":item.id,"text":item.text,"effect":item.effect})
	if s.next==0: s.next=d.day+3
	if d.day<s.next or not d.inside.mail.is_empty() or not d.case.is_empty(): return
	var pool=STORIES.keys().filter(func(id): return ready(g,id))
	if pool.is_empty(): return
	var id=pool[posmod(hash([d.seed,d.day,"dilema"]),pool.size())]
	s.next=d.day+7+posmod(hash([d.seed,d.day,"jeda"]),6)
	if not STORIES[id].has("speaker"): g.known(STORIES[id].who)
	g.Insider.mail(g,{"type":"dilema","id":id})

static func sum(g,part:float) -> int: return maxi(50000,roundi(g.Insider.CLAIM[g.d.tier]*part/10000)*10000)

# A bill that comes back later never takes more than half of the free cash.
static func bill(g,part:float) -> int: return mini(sum(g,part),floori(maxi(0,g.Insider.spare(g))/2000.0)*1000)

static func price(g,effect:Dictionary) -> String:
	return "  •  "+g.money(sum(g,effect.pay)) if effect.has("pay") else ("  •  +"+g.money(sum(g,effect.get)) if effect.has("get") else "")

static func letter(g,m:Dictionary) -> Array:
	var story=STORIES[m.id]
	var words
	if m.type=="dilema": words=[story.who,story.text,story.choices.map(func(choice): return [choice[0]+price(g,choice[1]),[choice[1].proof] if choice[1].has("proof") else null])]
	elif m.effect.has("model"): words=[story.who,"“Fotomu masih terpasang di aula kami. Hari ini ada yang bertanya kenapa.”\n\nReputasi −6.",[["Lanjut",null]]]
	else:
		var note=[]
		if m.effect.has("get"): note.append("Kamu menerima %s."%g.money(sum(g,m.effect.get)))
		if m.effect.has("pay") and bill(g,m.effect.pay)>0: note.append("Kas berkurang %s."%g.money(bill(g,m.effect.pay)))
		if m.effect.has("rep"): note.append("Reputasi %s%d."%["+" if m.effect.rep>0 else "−",absi(m.effect.rep)])
		if m.effect.has("proof"): note.append("Ada bukti baru: %s."%m.effect.proof.to_lower())
		words=[story.who,m.text+("\n\n"+" ".join(note) if not note.is_empty() else ""),[["Lanjut",null]]]
	if story.has("speaker"): words.append(story.speaker)
	return words

static func answer(g,m:Dictionary,index:int) -> String:
	var story=STORIES[m.id]
	if m.type=="susulan":
		if m.effect.has("model"): apply(g,m.id,{"rep":-6,"stress":8})
		else: apply(g,m.id,m.effect,true)
		g.d.inside.mail.erase(m)
		return ""
	var choice=story.choices[index]
	if choice[1].has("pay") and g.Insider.spare(g)<sum(g,choice[1].pay): return "Perlu %s kas bebas."%g.money(sum(g,choice[1].pay))
	g.d.dilemma.told[m.id]=index
	apply(g,m.id,choice[1])
	if choice[1].has("open"):
		if g.d.inside.traces.is_empty():
			g.d.rep=mini(100,g.d.rep+4)
			g.record("“Rapi sekali. Ini jarang.” Reputasi +4.")
		else:
			g.Insider.trace(g,"Pembukuan dibaca wartawan",["Catatan Lina"],"",true)
			g.record("Lina berhenti di satu halaman, lama sekali. Ia mencatat sesuatu.")
	else: g.record(choice[2])
	for i in choice[1].get("later",[]).size():
		var row=choice[1].later[i]
		if posmod(hash([g.d.seed,m.id,index,i]),100)<row[0]:
			g.d.dilemma.later.append({"id":m.id,"day":g.d.day+row[1],"text":row[2],"effect":row[3]})
			break
	g.d.inside.mail.erase(m)
	return ""

static func apply(g,id:String,effect:Dictionary,late=false):
	var d=g.d
	var story=STORIES[id]
	var who=story.get("speaker",g.People.PEOPLE[story.who].name)
	if effect.has("pay"):
		var due=bill(g,effect.pay) if late else sum(g,effect.pay)
		if due>0: g.move(g.BUSINESS,who,due,"Urusan dengan "+who)
	if effect.has("get"): g.move(who,g.BUSINESS,sum(g,effect.get),"Urusan dengan "+who)
	d.rep=clampi(d.rep+effect.get("rep",0),0,100)
	d.integrity=clampi(d.integrity+effect.get("integrity",0),0,100)
	if effect.has("stress"): g.strain(effect.stress)
	if effect.has("bond"): g.bond(story.who,effect.bond,"Keputusanmu")
	if effect.has("tidy"): tidy(g,effect.tidy)
	if effect.has("proof"): blame(g,effect.proof,effect.get("light",false))

static func tidy(g,count:int): g.Bureau.calm(g,8*count)

# Somebody remembers, which only matters to those with much to hide.
static func blame(g,proof:String,light:bool):
	g.Insider.trace(g,"Keputusan yang diragukan",[proof],"",true)
	g.Bureau.raise(g,3 if light else 8)
