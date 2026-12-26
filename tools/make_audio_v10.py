#!/usr/bin/env python3
"""Audio v0.10 Heri Porter: musik loop + SFX, 100% prosedural buatan
sendiri (tanpa aset/sampel pihak ketiga, lisensi: milik proyek).

Musik: menu/real ringan, isekai petualangan, boss/mid-boss tegang.
Semua nada di grid beat + delay sirkular agar loop mulus tanpa klik.
SFX: 13 lama dipoles (peak konsisten, anti-clipping, envelope anti-klik)
+ rock (batu golem), mountain (portal gunung), perfect (nyaris sempurna).
Kualitas di HP fisik: Implemented but Not Verified.
"""
import math
import random
import struct
import wave
import os

SR = 22050
OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "audio")
random.seed(20261226)


def freq(midi):
    return 440.0 * 2 ** ((midi - 69) / 12.0)


class Track:
    def __init__(self, seconds):
        self.n = int(seconds * SR)
        self.l = [0.0] * self.n
        self.r = [0.0] * self.n

    def add(self, t0, dur, fn, amp=0.3, pan=0.0):
        i0 = int(t0 * SR)
        m = int(dur * SR)
        gl = amp * math.sqrt(1.0 - max(0.0, pan))
        gr = amp * math.sqrt(1.0 + min(0.0, pan))
        for i in range(m):
            t = i / SR
            v = fn(t, dur)
            j = (i0 + i) % self.n  # wrap: ekor nada menyeberang loop
            self.l[j] += v * gl
            self.r[j] += v * gr

    def note(self, midi, t0, dur, amp=0.25, pan=0.0, kind="tri",
             attack=0.01, decay=0.35):
        f = freq(midi)

        def fn(t, d):
            env = min(1.0, t / attack) * math.exp(-decay * t / max(d, 0.01) * 3)
            ph = 2 * math.pi * f * t
            if kind == "sine":
                v = math.sin(ph) + 0.25 * math.sin(2 * ph)
            elif kind == "saw":
                v = 2 * ((f * t) % 1.0) - 1
                v = v * 0.6 + 0.3 * math.sin(ph)
            elif kind == "square":
                v = 0.5 if math.sin(ph) >= 0 else -0.5
                v += 0.3 * math.sin(ph)
            else:  # tri
                v = 2 * abs(2 * ((f * t) % 1.0) - 1) - 1
                v = -v * 0.8 + 0.2 * math.sin(ph)
            return v * env
        self.add(t0, dur, fn, amp, pan)

    def noise(self, t0, dur, amp=0.1, pan=0.0, lp=0.25, hp=False):
        state = [0.0, 0.0]

        def fn(t, d):
            env = min(1.0, t / 0.005) * math.exp(-3.0 * t / max(d, 0.01))
            w = random.uniform(-1, 1)
            state[0] += lp * (w - state[0])
            v = w - state[0] if hp else state[0]
            return v * env
        self.add(t0, dur, fn, amp, pan)

    def kick(self, t0, amp=0.5, f0=110.0):
        def fn(t, d):
            f = f0 * math.exp(-9 * t) + 42
            return math.sin(2 * math.pi * f * t) * math.exp(-7 * t)
        self.add(t0, 0.35, fn, amp)

    def finish(self, path, peak=0.55, delay=0.27, feedback=0.22):
        # delay sirkular: gema menyeberang batas loop -> loop mulus
        d = int(delay * SR)
        for _ in range(3):
            for ch in (self.l, self.r):
                src = ch[:]
                for i in range(self.n):
                    ch[i] += feedback * src[(i - d) % self.n]
        mx = max(max(abs(v) for v in self.l), max(abs(v) for v in self.r), 1e-6)
        g = peak / mx
        frames = bytearray()
        for a, b in zip(self.l, self.r):
            frames += struct.pack("<hh", int(max(-1, min(1, a * g)) * 32767),
                                  int(max(-1, min(1, b * g)) * 32767))
        with wave.open(path, "wb") as w:
            w.setnchannels(2)
            w.setsampwidth(2)
            w.setframerate(SR)
            w.writeframes(bytes(frames))
        print(path, round(self.n / SR, 2), "s peak", peak)


def music_menu():
    bpm, bars = 92, 8
    beat = 60.0 / bpm
    tr = Track(bars * 4 * beat)
    chords = [(48, [60, 64, 67]), (45, [57, 60, 64]),
              (41, [53, 57, 60]), (43, [55, 59, 62])] * 2
    arp_pat = [0, 1, 2, 1, 0, 1, 2, 1]
    for bar, (root, notes) in enumerate(chords):
        t0 = bar * 4 * beat
        for n in notes:  # pad lembut
            tr.note(n, t0, 4 * beat, 0.055, kind="sine", attack=0.4, decay=0.12)
        tr.note(root, t0, 2 * beat, 0.16, kind="sine", decay=0.5)
        tr.note(root + 7, t0 + 2 * beat, 2 * beat, 0.12, kind="sine", decay=0.5)
        for i, p in enumerate(arp_pat):
            tr.note(notes[p] + 12, t0 + i * beat / 2, beat / 2,
                    0.10, pan=-0.25 if i % 2 else 0.25, kind="tri", decay=0.8)
        for i in range(8):  # shaker halus
            tr.noise(t0 + i * beat / 2, 0.05, 0.018, hp=True, lp=0.6)
    tr.finish(os.path.join(OUT, "music_menu.wav"), peak=0.50)


def music_isekai():
    bpm, bars = 116, 8
    beat = 60.0 / bpm
    tr = Track(bars * 4 * beat)
    # D dorian: Dm - C - Bb - A (x2)
    chords = [(50, [62, 65, 69]), (48, [60, 64, 67]),
              (46, [58, 62, 65]), (45, [57, 61, 64])] * 2
    melody = [74, 72, 69, 72, 74, 76, 74, 72,
              69, 72, 74, 72, 69, 67, 69, -1,
              70, 69, 65, 69, 70, 74, 72, 70,
              69, 68, 69, -1, 74, 72, 69, -1]
    for bar, (root, notes) in enumerate(chords):
        t0 = bar * 4 * beat
        for n in notes:
            tr.note(n, t0, 4 * beat, 0.045, kind="sine", attack=0.3, decay=0.15)
        for i in range(8):  # bass eighth bergerak
            tr.note(root - 12 + (7 if i % 4 == 3 else 0), t0 + i * beat / 2,
                    beat / 2, 0.15, kind="tri", decay=0.9)
        tr.kick(t0, 0.30)
        tr.kick(t0 + 2 * beat, 0.26)
        for i in range(4):  # tamborin offbeat
            tr.noise(t0 + (i + 0.5) * beat, 0.07, 0.05, hp=True, lp=0.7)
    for i, m in enumerate(melody * 2):
        if m > 0:
            tr.note(m, i * beat / 2, beat * 0.9, 0.14,
                    pan=0.15, kind="sine", attack=0.03, decay=0.45)
    tr.finish(os.path.join(OUT, "music_isekai.wav"), peak=0.55)


def music_boss():
    bpm, bars = 140, 8
    beat = 60.0 / bpm
    tr = Track(bars * 4 * beat)
    roots = [50, 50, 46, 48, 50, 50, 51, 45]  # Dm Dm Bb C Dm Dm Eb A
    ost = [0, 0, 3, 0, 0, 5, 3, 0, 0, 0, 3, 0, 6, 5, 3, 1]
    for bar, root in enumerate(roots):
        t0 = bar * 4 * beat
        for i, p in enumerate(ost):  # ostinato string pendek
            tr.note(root + 12 + p, t0 + i * beat / 4, beat / 4,
                    0.085, pan=-0.2 if i % 2 else 0.2, kind="saw", decay=1.4)
        tr.note(root - 12, t0, 4 * beat, 0.16, kind="saw", attack=0.05, decay=0.25)
        tr.note(root - 5, t0, 4 * beat, 0.07, kind="saw", attack=0.05, decay=0.25)
        for i in range(4):
            tr.kick(t0 + i * beat, 0.42 if i % 2 == 0 else 0.30, f0=95)
        tr.noise(t0 + 3.5 * beat, 0.18, 0.06, lp=0.35)  # tom-ish
    tr.finish(os.path.join(OUT, "music_boss.wav"), peak=0.58)


# ---------------------------------------------------------------- SFX
def sfx(path, seconds, fn, peak=0.78):
    n = int(seconds * SR)
    vals = []
    for i in range(n):
        t = i / SR
        env = min(1.0, t / 0.004) * min(1.0, (seconds - t) / 0.02)
        vals.append(fn(t) * env)
    mx = max(max(abs(v) for v in vals), 1e-6)
    g = peak / mx
    frames = b"".join(struct.pack("<h", int(max(-1, min(1, v * g)) * 32767))
                       for v in vals)
    with wave.open(path, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(frames)
    print(path, seconds, "s peak", peak)


def tone(f0, f1, decay=6.0, harm=0.3):
    def fn(t):
        f = f0 + (f1 - f0) * min(1.0, t * 3)
        ph = 2 * math.pi * (f0 * t + (f - f0) * t * t * 1.5)
        return (math.sin(ph) + harm * math.sin(2 * ph)) * math.exp(-decay * t)
    return fn


def noise_burst(decay=8.0, lp=0.3, hp=False):
    state = [0.0]

    def fn(t):
        w = random.uniform(-1, 1)
        state[0] += lp * (w - state[0])
        return (w - state[0] if hp else state[0]) * math.exp(-decay * t)
    return fn


def mix(*fns):
    return lambda t: sum(f(t) for f in fns)


def delayed(fn, dt):
    return lambda t: fn(t - dt) if t >= dt else 0.0


def make_sfx():
    o = lambda name: os.path.join(OUT, name + ".wav")
    sfx(o("click"), 0.08, tone(1400, 900, 40, 0.1), 0.55)
    sfx(o("coin"), 0.28, mix(tone(1320, 1320, 14, 0.2),
                             delayed(tone(1760, 1760, 10, 0.2), 0.07)), 0.70)
    sfx(o("crash"), 0.55, mix(noise_burst(7, 0.22), tone(90, 45, 8, 0.4)), 0.85)
    sfx(o("horn"), 0.35, mix(tone(233, 233, 4, 0.5), tone(349, 349, 4, 0.3)), 0.72)
    sfx(o("success"), 0.75, mix(tone(523, 523, 5, 0.25),
                                delayed(tone(659, 659, 5, 0.25), 0.12),
                                delayed(tone(784, 784, 4, 0.25), 0.24),
                                delayed(tone(1046, 1046, 3, 0.2), 0.36)), 0.75)
    sfx(o("fail"), 0.8, mix(tone(392, 370, 3, 0.3),
                            delayed(tone(311, 294, 3, 0.3), 0.22),
                            delayed(tone(233, 220, 2.5, 0.3), 0.44)), 0.72)
    sfx(o("upgrade"), 0.4, mix(tone(659, 659, 8, 0.2),
                               delayed(tone(988, 988, 6, 0.2), 0.09),
                               delayed(tone(1318, 1318, 5, 0.15), 0.18)), 0.72)
    # near-miss: whoosh bandpass menyapu
    st = [0.0]

    def swipe(t):
        w = random.uniform(-1, 1)
        lp = 0.08 + 0.5 * math.sin(math.pi * min(1.0, t / 0.16))
        st[0] += lp * (w - st[0])
        return (w - st[0]) * math.sin(math.pi * min(1.0, t / 0.16))
    sfx(o("swipe"), 0.18, swipe, 0.68)
    # perfect: chime dua nada terang
    sfx(o("perfect"), 0.5, mix(tone(1568, 1568, 7, 0.35),
                               delayed(tone(2093, 2093, 6, 0.3), 0.08),
                               delayed(tone(2637, 2637, 5, 0.2), 0.16)), 0.74)
    # teleport/portal: sweep naik + shimmer
    def portal(t):
        f = 300 + 1400 * (t / 0.9) ** 1.5
        ph = 2 * math.pi * (300 * t + 700 * t ** 2.5 / 0.9 ** 1.5)
        env = math.sin(math.pi * min(1.0, t / 0.9)) ** 1.5
        return (math.sin(ph) + 0.4 * math.sin(2 * ph + 3 * math.sin(9 * t))) * env
    sfx(o("portal"), 0.95, portal, 0.74)
    # batu golem: whoosh turun + dentum pecah
    sfx(o("rock"), 0.6, mix(delayed(noise_burst(10, 0.5, hp=True), 0.0),
                            delayed(mix(noise_burst(9, 0.18),
                                        tone(75, 40, 9, 0.5)), 0.22)), 0.85)
    # portal gunung: rumble rendah + dentum besar lembut (tanpa gore)
    def mountain(t):
        rumble = math.sin(2 * math.pi * (38 + 6 * math.sin(2.2 * t)) * t)
        env = min(1.0, t / 0.25) * math.exp(-1.1 * t)
        return rumble * env
    sfx(o("mountain"), 1.8, mix(mountain, delayed(noise_burst(2.2, 0.10), 0.35),
                                delayed(tone(58, 34, 2.0, 0.5), 0.35)), 0.88)
    sfx(o("throw"), 0.32, mix(noise_burst(6, 0.45, hp=True),
                              tone(600, 240, 7, 0.15)), 0.66)
    sfx(o("boss_hit"), 0.5, mix(tone(160, 70, 6, 0.6),
                                noise_burst(8, 0.25)), 0.82)
    sfx(o("shot"), 0.5, mix(noise_burst(16, 0.7, hp=True),
                            tone(180, 60, 10, 0.4),
                            delayed(noise_burst(3, 0.12), 0.08)), 0.85)
    # engine loop 1 detik: putaran utuh agar loop mulus
    def engine(t):
        f = 55.0
        ph = 2 * math.pi * f * t
        return (0.6 * math.sin(ph) + 0.3 * math.sin(2 * ph)
                + 0.15 * math.sin(3 * ph)) * (0.85 + 0.15 * math.sin(2 * ph))
    sfx(o("engine"), 1.0, engine, 0.45)


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    music_menu()
    music_isekai()
    music_boss()
    make_sfx()
    print("audio v0.10 selesai: 3 musik + 16 SFX prosedural")
