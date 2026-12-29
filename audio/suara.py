"""Membuat semua musik dan efek suara Orang Dalam dari rumus, tanpa rekaman.

Jalankan: python3 audio/suara.py <folder keluaran WAV> [nama ...]
Lalu pasang ke game dengan audio/pasang.gd (lihat BACA-DULU.md).
"""
import array, math, random, sys, wave, zlib
from pathlib import Path

RATE = 22050
TAU = math.tau

def hz(note): return 440 * 2 ** ((note - 69) / 12)

class Track:
    def __init__(self, seconds, loop=False):
        self.n = int(seconds * RATE)
        self.data = array.array('d', bytes(8 * self.n))
        self.loop = loop

    def add(self, start, length, volume, partials, decay, attack=.004):
        """Partials: (ratio-frequency, strength, extra decay). Loops wrap around."""
        begin, count = int(start * RATE), int(length * RATE)
        data, n = self.data, self.n
        for freq, strength, damp in partials:
            if freq > RATE * .45: continue
            # A rotating phasor is much faster than calling sin for every sample.
            shrink = math.exp(-(decay * damp) / RATE)
            c, s = math.cos(TAU * freq / RATE) * shrink, math.sin(TAU * freq / RATE) * shrink
            x, y = 0.0, volume * strength
            rise, fall = max(1, int(attack * RATE)), min(count, int(.03 * RATE))
            for i in range(count):
                at = begin + i
                if at >= n:
                    if not self.loop: break
                    at %= n
                gain = i / rise if i < rise else (1 if i < count - fall else (count - i) / fall)
                data[at] += x * gain
                x, y = x * c + y * s, y * c - x * s

    def noise(self, start, length, volume, low, high, decay, rng, attack=.002):
        """Noise between two one-pole filters."""
        begin, count = int(start * RATE), int(length * RATE)
        a, b = 1 - math.exp(-TAU * high / RATE), 1 - math.exp(-TAU * low / RATE)
        slow = fast = 0.0
        rise = max(1, int(attack * RATE))
        for i in range(count):
            at = begin + i
            if at >= self.n:
                if not self.loop: break
                at %= self.n
            fast += a * (rng.random() * 2 - 1 - fast)
            slow += b * (fast - slow)
            gain = min(1, i / rise) * math.exp(-decay * i / RATE) * min(1, (count - i) / 200)
            self.data[at] += (fast - slow) * volume * gain

    def save(self, path, peak):
        top = max(1e-9, max(abs(v) for v in self.data))
        scale = 32767 * peak / top
        with wave.open(str(path), 'wb') as f:
            f.setparams((1, 2, RATE, 0, 'NONE', ''))
            f.writeframes(array.array('h', (int(v * scale) for v in self.data)).tobytes())

def pluck(t, at, note, volume, length=1.6):
    f = hz(note)
    t.add(at, length, volume, [(f, 1, 1), (f * 2.002, .45, 1.6), (f * 3.005, .22, 2.4), (f * 4.01, .1, 3.5)], 3.0)

def bell(t, at, note, volume, length=2.6):
    # Metallophone-like, slightly beating pair as in a gamelan.
    f = hz(note)
    t.add(at, length, volume, [(f, 1, 1), (f * 1.006, .6, 1), (f * 2.76, .25, 2.5), (f * 5.4, .08, 5)], 1.7)

def bass(t, at, note, volume, length=1.2):
    f = hz(note)
    t.add(at, length, volume, [(f, 1, 1), (f * 2, .3, 1.5)], 2.2, .012)

def pad(t, at, notes, volume, length):
    for note in notes:
        f = hz(note)
        t.add(at, length, volume, [(f, 1, 1), (f * 1.003, .8, 1), (f * 2, .12, 1)], .25, length * .35)

def melody(rng, scale, bars, steps, density):
    """Two motifs in AABA form, moving by small steps along the scale."""
    def motif():
        place, line = len(scale) // 2, []
        for i in range(bars * steps):
            if i % steps == 0 or rng.random() < density:
                place = max(0, min(len(scale) - 1, place + rng.choice([-2, -1, -1, 1, 1, 2])))
                line.append((i, scale[place]))
        return line
    a, b = motif(), motif()
    size = bars * steps
    return [(i + k * size, note) for k, part in enumerate([a, a, b, a]) for i, note in part]

def kota(rng):
    beat = 60 / 88
    t = Track(64 * beat, True)
    chords = [(43, [59, 62, 67]), (40, [59, 64, 67]), (45, [57, 60, 64]), (38, [57, 62, 66])]
    for bar in range(16):
        root, notes = chords[bar % 4]
        at = bar * 4 * beat
        bass(t, at, root, .5); bass(t, at + 2.5 * beat, root + 7, .3)
        for i, step in enumerate([1, 1.5, 3, 3.5]): pluck(t, at + step * beat, notes[i % 3], .16, .9)
        for step in range(8): t.noise(at + step * beat / 2, .06, .05 if step % 2 else .025, 3000, 9000, 60, rng)
    for i, note in melody(rng, [67, 69, 71, 74, 76, 79, 81], 4, 8, .38): pluck(t, i * beat / 2, note, .3)
    for i, note in melody(rng, [79, 81, 83, 86], 4, 2, .3): bell(t, i * 2 * beat, note, .09)
    return t, .5

def kantor(rng):
    beat = 60 / 72
    t = Track(48 * beat, True)
    chords = [[53, 60, 64, 69], [50, 60, 65, 69], [55, 59, 65, 69], [48, 59, 64, 67]]
    for bar in range(12):
        notes = chords[bar % 4]
        at = bar * 4 * beat
        bass(t, at, notes[0] - 12, .4, 2)
        for i, note in enumerate(notes): pluck(t, at + i * .03, note, .15, 2.6)
        for note in notes[1:]: pluck(t, at + 2.5 * beat, note, .08, 1.4)
    for i, note in melody(rng, [72, 74, 76, 79, 81], 3, 4, .3): bell(t, i * beat, note, .1, 2)
    return t, .42

def malam(rng):
    beat = 60 / 58
    t = Track(48 * beat, True)
    chords = [[45, 57, 60, 64], [41, 57, 60, 65], [48, 55, 60, 64], [43, 55, 59, 62]]
    for bar in range(12):
        at = bar * 4 * beat
        pad(t, at, chords[bar % 4][1:], .07, 5 * beat)
        bass(t, at, chords[bar % 4][0], .3, 2.6)
    for i, note in melody(rng, [69, 72, 74, 76, 79], 3, 4, .28): bell(t, i * beat, note, .16, 3)
    return t, .42

def siang(rng):
    t = Track(24, True)
    # Long overlapping swells of distant traffic, then birds.
    for i in range(12): t.noise(i * 2, 6, .5, 70, 420, .35, rng, 2.0)
    for i in range(13):
        at, base = rng.uniform(0, 23), rng.uniform(2300, 3600)
        for k in range(rng.randint(2, 5)):
            t.add(at + k * .13, .09, .018, [(base * rng.uniform(.95, 1.12), 1, 1)], 12, .02)
    return t, .3

def jangkrik(rng):
    t = Track(20, True)
    for i in range(10): t.noise(i * 2, 6, .2, 60, 260, .35, rng, 2.0)
    for voice in range(3):
        freq, gap = 3900 + voice * 370, .62 + voice * .11
        for i in range(int(20 / gap)):
            for k in range(3): t.add(i * gap + k * .045, .035, .012, [(freq, 1, 1)], 6, .01)
    return t, .22

def effect(seconds, peak, build):
    def make(rng):
        t = Track(seconds)
        build(t, rng)
        return t, peak
    return make

def notes(player, sequence, volume=.4, length=.9):
    return lambda t, rng: [player(t, at, note, volume, length) for at, note in sequence]

def step(tone):
    def build(t, rng):
        t.noise(0, .09, 1, 120, tone, 45, rng)
        t.add(0, .07, .25, [(95, 1, 1)], 50)
    return build

def door(t, rng):
    t.noise(0, .22, .4, 200, 1400, 14, rng, .05)
    t.add(.2, .16, .8, [(110, 1, 1), (173, .5, 1.4)], 28)
    t.noise(.2, .05, .7, 300, 3000, 60, rng)

def paper(t, rng):
    t.noise(0, .16, .7, 1500, 7000, 18, rng, .03)
    t.noise(.11, .12, .5, 1200, 5000, 26, rng, .02)

def engine(hertz, rough, peak):
    """Whole cycles in one second, so the loop has no seam."""
    def make(rng):
        t = Track(1.0, True)
        parts = [(k, rng.random() * TAU, 1 / k ** rough) for k in range(1, 13)]
        for i in range(t.n):
            at = TAU * hertz * i / RATE
            pulse = .72 + .28 * math.sin(at / 2)
            t.data[i] = pulse * sum(g * math.sin(k * at + turn) for k, turn, g in parts)
        return t, peak
    return make

def horn(t, rng):
    for at, length in [(0, .13), (.2, .3)]:
        t.add(at, length, .5, [(415, 1, 1), (523, .8, 1), (830, .35, 1), (1046, .25, 1)], 1.5, .008)

SOUNDS = {
    'kota': kota, 'kantor': kantor, 'malam': malam, 'siang': siang, 'jangkrik': jangkrik,
    'klik': effect(.09, .28, lambda t, r: t.add(0, .08, 1, [(880, 1, 1), (1760, .3, 2)], 60, .002)),
    'masuk': effect(.8, .5, notes(bell, [(0, 83), (.08, 88), (.16, 95)], .4, .6)),
    'keluar': effect(.5, .4, notes(pluck, [(0, 67), (.09, 60)], .5, .38)),
    'menang': effect(1.9, .55, notes(bell, [(0, 67), (.13, 71), (.26, 74), (.39, 79), (.6, 83)], .4, 1.2)),
    'kalah': effect(1.4, .42, notes(pluck, [(0, 64), (.2, 60), (.42, 57)], .5, .9)),
    'pesan': effect(.6, .42, notes(bell, [(0, 81), (.12, 86)], .4, .45)),
    'awas': effect(1.0, .45, notes(pluck, [(0, 57), (.18, 58), (.36, 57)], .5, .6)),
    'pagi': effect(1.8, .45, notes(bell, [(0, 72), (.18, 76), (.36, 79), (.54, 84)], .35, 1.2)),
    'kertas': effect(.26, .3, paper),
    'pintu': effect(.4, .45, door),
    'langkah1': effect(.1, .26, step(900)),
    'langkah2': effect(.1, .26, step(680)),
    'mesin_motor': engine(74, .75, .4),
    'mesin_mobil': engine(46, 1.1, .42),
    'klakson': effect(.55, .34, horn),
}

if __name__ == '__main__':
    out = Path(sys.argv[1])
    out.mkdir(parents=True, exist_ok=True)
    for name in sys.argv[2:] or SOUNDS:
        # A fixed seed per sound makes every run identical.
        track, peak = SOUNDS[name](random.Random(zlib.crc32(name.encode())))
        track.save(out / f'{name}.wav', peak)
        print(name, round(track.n / RATE, 2), 's')
