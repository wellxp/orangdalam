extends RefCounted
# How contracts are paid and taxed. Figures follow the rules in force in 2026:
# Perpres 16/2018 as changed by Perpres 46/2025 (articles 29, 33 and 79) and
# PP 20/2026 on the final income tax of small firms. Periods are shortened.

const FINE=.001            # late delivery, part of the contract per day
const BOND=.05             # performance bond above BONDED
const BONDED=200000000
const RETAINED=.05         # held back on public construction work
const UPKEEP=30            # days of the maintenance period
const SMALL=4800000000     # turnover up to which the 0.5% tax applies
const FINAL_TAX=.005
const PROFIT_TAX=.22
const VAT=.11

# Down payment as part of the price.
static func advance(price:int,gov:bool) -> float:
	if not gov: return .3
	if price<50000000: return 0.0
	return .5 if price<=BONDED else .3

static func bond(price:int,base:int) -> int:
	if price<=BONDED: return 0
	# An offer below 80% of the estimate is secured by the estimate.
	return roundi((base if price<base*.8 else price)*BOND)

# Income tax on one contract. Large firms pay on profit, with the reduction for
# the first Rp4.8 billion of turnover.
static func levy(price:int,margin:int,big:bool,turnover:int) -> int:
	if not big: return roundi(price*FINAL_TAX)
	return roundi(maxi(0,margin)*PROFIT_TAX*(1-.5*minf(1.0,float(SMALL)/maxi(turnover,1))))

# The bill for a month is due on the 15th of the next one.
static func due(day:int) -> int: return (floori((day-1)/30.0)+1)*30+15

# Chance in percent and longest extra wait, by difficulty.
const LATE={true:[[25,7],[40,10],[55,14]],false:[[15,4],[25,6],[35,8]]}
const REASONS={
	true:["“Berita acaranya belum diteken Pak Kabid. Beliau dinas luar.”","“Berkasnya balik lagi ke meja verifikasi. Ada satu stempel yang kurang.”","“Anggarannya masih direvisi. Semua pencairan antre dulu.”","“Bendahara sedang diklat. Penggantinya belum punya akses.”"],
	false:["“Bagian keuangan kami baru bayar tanggal muda. Sabar sedikit, ya.”","“Kami juga belum dibayar klien kami. Begitu cair, langsung ditransfer.”","“Tagihannya nyelip. Boleh kirim ulang?”"]
}
