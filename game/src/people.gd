extends RefCounted
# Everyone the player can know. "start" is the relation at the first meeting.
# "honest" is the person's own integrity, "wants" is what matters to them.
# Relations never touch tender scores: they open news and lessons only.

const GROUPS=["Dekat dan mentor","Kantor dan klien","Pemerintah","Pesaing"]
const PEOPLE={
	"ibu":{"name":"Ibu","job":"Warung Ibu","group":0,"start":90,"honest":95,"wants":"Kamu pulang dengan tenang."},
	"rani":{"name":"Rani","job":"Percetakan","group":0,"start":55,"honest":85,"wants":"Mesin cetaknya terus bekerja.","teach":"barang"},
	"karto":{"name":"Karto","job":"Kontraktor senior","group":0,"start":35,"honest":90,"wants":"Ada penerus yang membangun dengan benar.","teach":"bangunan"},
	"yanto":{"name":"Yanto","job":"Teknisi komputer","group":0,"start":35,"honest":75,"wants":"Orang membayar jasa teknisi dengan layak.","teach":"teknologi"},
	"mbakyu":{"name":"Mbak Yu","job":"Jasa kebersihan","group":0,"start":35,"honest":80,"wants":"Semua anak buahnya punya kontrak tetap.","teach":"jasa"},
	"bima":{"name":"Bima","job":"Pesanan, Percetakan","group":1,"start":40,"honest":75,"wants":"Pesanan rapi dan tidak mendadak."},
	"dimas":{"name":"Dimas","job":"Pengadaan, PT Arunika","group":1,"start":25,"honest":65,"wants":"Barang datang sebelum atasannya bertanya.","news":"private"},
	"ayu":{"name":"Ayu","job":"Kontrak, PT Arunika","group":1,"start":25,"honest":85,"wants":"Kontrak tanpa kejutan."},
	"vera":{"name":"Vera","job":"Pembelian, Hotel Trunojoyo","group":1,"start":20,"honest":40,"wants":"Komisi yang tidak tercatat."},
	"parno":{"name":"Parno","job":"Ketua Koperasi Karya","group":1,"start":25,"honest":55,"wants":"Terpilih lagi jadi ketua."},
	"tania":{"name":"Tania","job":"Pengadaan, Klinik Gunawarman","group":1,"start":20,"honest":62,"wants":"Klinik tidak kehabisan barang."},
	"raka":{"name":"Raka","job":"Pemilik Kopi Senja","group":1,"start":30,"honest":58,"wants":"Cabang ketiga sebelum akhir tahun."},
	"samsul":{"name":"Samsul","job":"Pengelola Apartemen Bumi","group":1,"start":20,"honest":35,"wants":"Iuran penghuni yang tidak ditanya."},
	"nadia":{"name":"Nadia","job":"Teller, Bank Arunika","group":1,"start":30,"honest":85,"wants":"Nasabah yang mencatat uangnya."},
	"fajar":{"name":"Fajar","job":"Rekening, Bank Arunika","group":1,"start":30,"honest":70,"wants":"Target kredit tanpa tunggakan."},
	"lina":{"name":"Lina","job":"Wartawan Kabar Arunika","group":1,"start":20,"honest":90,"wants":"Cerita yang bisa dibuktikan."},
	"wulan":{"name":"Wulan","job":"Tender publik, Balai Kota","group":2,"start":20,"honest":80,"wants":"Pengumuman tender dibaca semua orang.","news":"public"},
	"rizal":{"name":"Rizal","job":"Verifikasi, Balai Kota","group":2,"start":20,"honest":55,"wants":"Berkas lengkap, meja cepat kosong."},
	"ratih":{"name":"Ratih","job":"Pengaduan, Komisi Integritas","group":2,"start":25,"honest":98,"wants":"Perkara lama selesai."},
	"arif":{"name":"Arif","job":"Pencegahan, Komisi Integritas","group":2,"start":25,"honest":92,"wants":"Pelaku usaha paham batasnya."},
	"sari":{"name":"Sari","job":"Pengadaan, Dinas Pendidikan","group":2,"start":20,"honest":80,"wants":"Sekolah tidak menunggu perlengkapan.","news":"public"},
	"agus":{"name":"Agus","job":"Verifikasi, Dinas Pendidikan","group":2,"start":20,"honest":60,"wants":"Pensiun tanpa masalah."},
	"maya":{"name":"Maya","job":"Pengadaan, Dinas Kesehatan","group":2,"start":20,"honest":88,"wants":"Alat puskesmas yang benar-benar dipakai.","news":"public"},
	"irfan":{"name":"Irfan","job":"Verifikasi, Dinas Kesehatan","group":2,"start":20,"honest":78,"wants":"Barang sesuai spesifikasi medis."},
	"bayu":{"name":"Bayu","job":"Pengadaan, Pekerjaan Umum","group":2,"start":20,"honest":45,"wants":"Jabatan kepala bidang.","news":"public"},
	"laras":{"name":"Laras","job":"Verifikasi, Pekerjaan Umum","group":2,"start":20,"honest":86,"wants":"Jalan yang tidak rusak dalam setahun."},
	"sutarjo":{"name":"Sutarjo","job":"Kepala Dinas Pendidikan","group":2,"start":10,"honest":38,"wants":"Namanya terpampang di gedung sekolah."},
	"endah":{"name":"Endah","job":"Kepala Dinas Kesehatan","group":2,"start":10,"honest":52,"wants":"Pesta wisuda anaknya."},
	"burhan":{"name":"Burhan","job":"Kepala Dinas Pekerjaan Umum","group":2,"start":10,"honest":28,"wants":"Rumah kedua di bukit."},
	"wiryo":{"name":"Wiryo","job":"Sekretaris Daerah, Balai Kota","group":2,"start":10,"honest":48,"wants":"Semua orang menunggu di depan pintunya."},
	"gatot":{"name":"Gatot","job":"Inspektur, Komisi Integritas","group":2,"start":10,"honest":30,"wants":"Pensiun lebih cepat, dengan kolam ikan."},
	"darto":{"name":"Darto","job":"Inspektur, Komisi Integritas","group":2,"start":10,"honest":58,"wants":"Tidak ada yang tahu ia pernah ragu."},
	"nurul":{"name":"Nurul","job":"Inspektur, Komisi Integritas","group":2,"start":10,"honest":90,"wants":"Satu kasus besar yang benar-benar selesai."},
	"harsono":{"name":"Harsono","job":"Ketua Komisi Integritas","group":2,"start":10,"honest":45,"wants":"Jabatan kedua, dan ketiga."},
	"marwan":{"name":"Marwan","job":"Jaksa","group":2,"start":10,"honest":36,"wants":"Rumah tepi danau atas nama orang lain."},
	"yulia":{"name":"Yulia","job":"Jaksa","group":2,"start":10,"honest":87,"wants":"Berkas yang tidak pernah hilang."},
	"subagyo":{"name":"Subagyo","job":"Hakim","group":2,"start":10,"honest":42,"wants":"Biaya kuliah tiga anak di luar negeri."},
	"retno":{"name":"Retno","job":"Hakim","group":2,"start":10,"honest":92,"wants":"Tidur nyenyak setelah setiap putusan."},
	"tika":{"name":"Tika","job":"Perizinan","group":2,"start":30,"honest":82,"wants":"Usaha kecil berani mendaftar."},
	"reza":{"name":"Reza","job":"Konsultasi usaha","group":2,"start":30,"honest":76,"wants":"Kliennya naik kelas."},
	"surya":{"name":"Surya","job":"Perantara tender","group":3,"start":30,"honest":10,"wants":"Bagian dari setiap kontrak."},
	"hendra":{"name":"Hendra","job":"Pemilik CV Cakrawala","group":3,"start":15,"honest":15,"wants":"Giliran menang tetap terjaga.","firm":"CV Cakrawala"},
	"mega":{"name":"Mega","job":"Pemilik PT Mega Niaga","group":3,"start":20,"honest":60,"wants":"Pasar terbesar di kota.","firm":"PT Mega Niaga"},
	"tigor":{"name":"Tigor","job":"Pemilik CV Tiga Saudara","group":3,"start":30,"honest":80,"wants":"Gaji dua adiknya aman.","firm":"CV Tiga Saudara"},
	"ratna":{"name":"Ratna","job":"Pemilik PT Sumber Rejeki","group":3,"start":20,"honest":70,"wants":"Pelanggan yang setia.","firm":"PT Sumber Rejeki"},
	"udin":{"name":"Udin","job":"Pemilik UD Makmur Jaya","group":3,"start":35,"honest":75,"wants":"Tokonya diwariskan ke anaknya.","firm":"UD Makmur Jaya"},
	"kevin":{"name":"Kevin","job":"Pemilik PT Nusa Digital","group":3,"start":20,"honest":65,"wants":"Proyek yang bisa dipamerkan.","firm":"PT Nusa Digital"},
	"slamet":{"name":"Slamet","job":"Pemilik PT Bersih Sentosa","group":3,"start":30,"honest":78,"wants":"Pekerja lamanya tidak pergi.","firm":"PT Bersih Sentosa"},
	"gunawan":{"name":"Gunawan","job":"Pemilik PT Graha Mandiri","group":3,"start":15,"honest":50,"wants":"Gedung tertinggi di Arunika.","firm":"PT Graha Mandiri"},
	"sinta":{"name":"Sinta","job":"Pemilik CV Solusi Prima","group":3,"start":25,"honest":82,"wants":"Timnya pulang sebelum malam.","firm":"CV Solusi Prima"},
	"hadi":{"name":"Hadi","job":"Pemilik CV Bina Karya","group":3,"start":25,"honest":68,"wants":"Alat beratnya tidak menganggur.","firm":"CV Bina Karya"}
}

static func feeling(value:int) -> String:
	return "dingin" if value<20 else ("kenal" if value<40 else ("akrab" if value<60 else ("percaya" if value<80 else "sangat dekat")))

static func character(value:int) -> String:
	return "suka jalan pintas" if value<40 else ("kadang longgar" if value<70 else "dikenal jujur")
