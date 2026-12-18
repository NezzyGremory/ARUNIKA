"""Synthesises the sounds of Desa Pendek and Raka's house, all original and made here.

    python tools/build_village_audio.py

Writes 16-bit mono WAV files to assets/audio/desa_pendek/. The instruments are the station's.
"""
import numpy as np

import build_audio as kit
from build_audio import RATE, add, band, bell, noise, note, pad, reverb, rng, save, t

kit.OUT = kit.OUT.parent / "desa_pendek"


def chirp(freq, pulses, rate):
    """A cricket: a run of short pulses at one pitch."""
    x = t(pulses / rate)
    gate = np.clip(np.sin(2 * np.pi * rate * x - np.pi / 2) * 1.6, 0, 1)
    return np.sin(2 * np.pi * freq * x) * gate * np.sin(np.pi * x * rate / pulses) ** 0.4


def night():
    """Crickets near and far, a tree frog, soft air, and a street that is still awake."""
    seconds = 18
    x = t(seconds)
    track = band(noise(seconds), 80, 320) * (0.14 + 0.06 * np.sin(2 * np.pi * x * 2 / seconds))
    track += band(noise(seconds), 4200, 6400) * 0.035
    for freq, every, gain, offset in ((4350, 0.9, 0.10, 0.0), (3900, 1.2, 0.07, 0.35), (4900, 1.5, 0.05, 0.7)):
        for n in range(int(seconds / every)):
            if (n * 7 + int(freq)) % 5:
                add(track, chirp(freq * (1 + 0.004 * (n % 3)), 5, 28), n * every + offset, gain)
    for when in (2.6, 3.1, 8.8, 13.9, 14.4, 14.9):
        y = t(0.16)
        add(track, np.sin(2 * np.pi * (620 * y + 500 * y * y)) * np.sin(np.pi * y / 0.16) ** 2, when, 0.09)
    save("night", track, 0.42)


def frying():
    seconds = 5
    track = band(noise(seconds), 2200, 8500) * 0.22
    for _ in range(420):
        pop = band(noise(0.012), 1500, 8000) * np.exp(-t(0.012) * 420)
        add(track, pop, rng.uniform(0, seconds), rng.uniform(0.08, 0.7))
    save("frying", track, 0.55)


def grill():
    seconds = 6
    x = t(seconds)
    track = band(noise(seconds), 900, 4200) * (0.16 + 0.1 * np.sin(2 * np.pi * x * 3 / seconds))
    track += band(noise(seconds), 90, 420) * np.clip(np.sin(2 * np.pi * x * 15 / seconds), 0, 1) * 0.35
    for _ in range(60):
        crack = band(noise(0.03), 500, 5000) * np.exp(-t(0.03) * 180)
        add(track, crack, rng.uniform(0, seconds), rng.uniform(0.1, 0.8))
    save("grill", track, 0.5)


def voices(name, seconds, people, bright, peak):
    """A few people talking too far off to make out (no real words)."""
    track = np.zeros(int(seconds * RATE))
    for pitch, start, stop in people:
        when = start
        while when < stop:
            length = rng.uniform(0.09, 0.2)
            x = t(length)
            base = pitch * rng.uniform(0.88, 1.16)
            buzz = sum(np.sin(2 * np.pi * base * k * x * (1 - 0.1 * x / length)) / k for k in range(1, 12))
            low = rng.uniform(300, 620)
            add(track, band(buzz, low, low * bright) * np.sin(np.pi * x / length), when, rng.uniform(0.2, 0.4))
            when += length + rng.choice([0.02, 0.04, 0.3], p=[0.5, 0.38, 0.12])
    save(name, band(track, 160, 1800), peak)


def ring():
    track = np.zeros(int(1.1 * RATE))
    for i in range(2):
        for k in range(5):
            add(track, bell(2350 + 40 * (k % 2), 0.5) * np.linspace(1, 0, len(t(0.5))), i * 0.28 + k * 0.035, 0.4)
    save("bicycle_bell", track, 0.4)


def motorbike():
    """One small engine going by in the next street."""
    seconds = 6.0
    x = t(seconds)
    near = np.exp(-((x - 2.8) / 1.25) ** 2)
    pitch = 74 - 9 * np.tanh((x - 2.8) * 1.6)
    phase = 2 * np.pi * np.cumsum(pitch) / RATE
    engine = sum(np.sin(phase * k) / k for k in (1, 2, 3, 5, 7)) + 0.3 * band(noise(seconds), 200, 900)
    save("motorbike", band(engine, 50, 750) * near * np.minimum(1, (seconds - x) * 2), 0.6)


def clock():
    track = np.zeros(int(2 * RATE))
    for i, pitch in enumerate((1900, 1500)):
        tick = np.sin(2 * np.pi * pitch * t(0.03)) * np.exp(-t(0.03) * 190) + band(noise(0.03), 1000, 5000) * np.exp(-t(0.03) * 260)
        add(track, tick, i * 1.0, 0.6)
    save("clock", track, 0.35)


def bark():
    """Two short, rough barks."""
    track = np.zeros(int(0.9 * RATE))
    for when, pitch in ((0.0, 430), (0.32, 390)):
        x = t(0.17)
        f = pitch * (1.25 - 2.4 * x)
        voice = sum(np.sin(2 * np.pi * np.cumsum(f * k) / RATE) / k for k in (1, 2, 3, 4, 6))
        rough = voice + 0.9 * band(noise(0.17), 500, 2600)
        add(track, rough * np.sin(np.pi * x / 0.17) ** 0.7, when, 0.5)
    save("bark", band(track, 250, 2800), 0.55)


def howl():
    x = t(3.2)
    pitch = 330 + 190 * np.sin(np.pi * np.clip(x / 3.2, 0, 1)) ** 0.6 + 6 * np.sin(2 * np.pi * 5.5 * x)
    phase = 2 * np.pi * np.cumsum(pitch) / RATE
    voice = np.sin(phase) + 0.35 * np.sin(2 * phase) + 0.12 * np.sin(3 * phase)
    voice *= np.sin(np.pi * x / 3.2) ** 0.8
    save("howl", reverb(np.concatenate([voice, np.zeros(RATE)]), seconds=1.8, wet=0.45, seed=9), 0.45)


def kentongan():
    """A slit bamboo drum, three knocks."""
    track = np.zeros(int(1.8 * RATE))
    for i in range(3):
        x = t(0.3)
        knock = sum(g * np.sin(2 * np.pi * 540 * r * x) * np.exp(-x * d)
                    for r, g, d in ((1, 1.0, 16), (2.3, 0.5, 28), (3.9, 0.25, 44)))
        add(track, knock + band(noise(0.3), 700, 3000) * np.exp(-x * 90), i * 0.42, 0.6)
    save("kentongan", track, 0.6)


def music():
    """"Pulang": an original, very slow piece for soft bars and strings in a five-note scale."""
    beat = 60 / 54
    scale = (-9, -7, -4, -2, 0, 3, 5, 8)
    bars = [(-33, (0, 2, 4)), (-28, (1, 3, 5)), (-31, (0, 3, 4)), (-26, (1, 2, 5))] * 2
    melody = [(0, 4, 2), (3, 5, 1), (4, 3, 3), (8, 4, 1), (9, 5, 1), (10, 6, 2), (13, 5, 2), (16, 7, 2), (19, 6, 1),
              (20, 5, 3), (24, 4, 1), (25, 3, 1), (26, 2, 2), (28, 3, 4)]
    length = int(len(bars) * 4 * beat * RATE)
    track = np.zeros(length)
    for bar, (root, chord) in enumerate(bars):
        add(track, pad(note(root), 4.6 * beat), bar * 4 * beat, 0.10)
        for i in chord:
            add(track, pad(note(scale[i] - 12), 4.6 * beat), bar * 4 * beat, 0.032)
        for i, index in enumerate(chord):
            add(track, bell(note(scale[index] - 12), 2.4), (bar * 4 + i + 0.5) * beat, 0.07)
    for when, step, beats in melody:
        add(track, bell(note(scale[step]), 1.6 + beats * 0.6), when * beat, 0.17)
    save("music", reverb(track, seconds=2.6, wet=0.4, seed=4), 0.6)


def morning():
    """Small birds over soft air."""
    seconds = 16
    x = t(seconds)
    track = band(noise(seconds), 120, 500) * (0.07 + 0.03 * np.sin(2 * np.pi * x * 2 / seconds))
    for n in range(26):
        when = rng.uniform(0, seconds - 0.8)
        base = rng.choice([2600, 3100, 3700, 4300])
        gain = rng.uniform(0.05, 0.16)
        for i in range(int(rng.integers(2, 5))):
            y = t(0.09)
            sweep = base * y + rng.choice([-4000, 5000]) * y * y
            add(track, np.sin(2 * np.pi * sweep) * np.sin(np.pi * y / 0.09) ** 2, when + i * 0.13, gain)
    save("morning", track, 0.42)


def morning_music():
    """The same soft bars, quicker and higher, for the start of a day."""
    beat = 60 / 96
    scale = (-9, -7, -4, -2, 0, 3, 5, 8)
    tune = [4, 5, 6, 5, 7, 6, 4, 3, 4, 6, 7, 6, 5, 4, 3, 4]
    length = int(len(tune) * 2 * beat * RATE)
    track = np.zeros(length)
    for i, step in enumerate(tune):
        add(track, bell(note(scale[step]), 1.4), i * 2 * beat, 0.16)
        add(track, bell(note(scale[(step + 2) % 8] - 12), 1.2), (i * 2 + 1) * beat, 0.08)
        if i % 4 == 0:
            add(track, pad(note(scale[i // 4 % 3] - 24), 8.4 * beat), i * 2 * beat, 0.07)
    save("music_pagi", reverb(track, seconds=1.8, wet=0.3, seed=5), 0.55)


def revving():
    """A truck pulling away far too hard."""
    seconds = 3.2
    x = t(seconds)
    pitch = 55 + 130 * np.clip(x / 1.4, 0, 1) ** 1.5
    phase = 2 * np.pi * np.cumsum(pitch) / RATE
    engine = sum(np.sin(phase * k) / k for k in (1, 2, 3, 4, 6, 9)) + 0.5 * band(noise(seconds), 300, 1800)
    screech = np.sin(2 * np.pi * np.cumsum(1900 + 220 * np.sin(2 * np.pi * 31 * x)) / RATE) * ((x > 0.5) & (x < 1.2)) * 0.25
    save("truck", band(engine + screech, 50, 3200) * np.minimum(1, x * 4) * np.minimum(1, (seconds - x) / 1.2), 0.65)


def school_bell():
    """An electric school bell: a clapper beating a small gong, twice over."""
    seconds = 3.2
    track = np.zeros(int(seconds * RATE))
    for start, long in ((0.0, 1.3), (1.6, 1.4)):
        for i in range(int(long * 18)):
            y = t(0.22)
            ring = sum(a * np.sin(2 * np.pi * f * y) for f, a in ((1180, 1.0), (1760, 0.6), (2930, 0.35), (4100, 0.2)))
            add(track, ring * np.exp(-y * 16), start + i / 18.0, 0.22)
    save("bell", reverb(track, seconds=0.8, wet=0.2, seed=5), 0.55)


def school_air():
    """Wind coming and going through broad leaves, with a few birds in them."""
    seconds = 20
    x = t(seconds)
    gust = 0.55 + 0.3 * np.sin(2 * np.pi * x * 3 / seconds) + 0.15 * np.sin(2 * np.pi * x * 7 / seconds)
    track = band(noise(seconds), 90, 420) * 0.1 * gust + band(noise(seconds), 2200, 6500) * 0.05 * gust ** 2
    for _ in range(14):
        when, base = rng.uniform(0, seconds - 0.7), rng.choice([2900, 3500, 4100])
        for i in range(int(rng.integers(2, 4))):
            y = t(0.08)
            add(track, np.sin(2 * np.pi * (base * y + 3500 * y * y)) * np.sin(np.pi * y / 0.08) ** 2, when + i * 0.14, rng.uniform(0.04, 0.1))
    save("ambient_sekolah", track, 0.4)


def school_music():
    """"Berangkat Pagi": an original, light tune over walking bass and soft chords."""
    beat = 60 / 104
    scale = (-9, -7, -4, -2, 0, 3, 5, 8, 10)
    bars = [(-28, (0, 2, 4)), (-26, (1, 3, 5)), (-31, (2, 4, 6)), (-23, (1, 4, 5))] * 4
    phrases = [[4, None, 5, 4, 2, None, 3, 4], [5, None, 6, 5, 3, 4, 5, None], [6, 7, 6, None, 4, None, 5, 4], [3, 4, 5, None, 4, 2, 1, None]]
    length = int(len(bars) * 4 * beat * RATE)
    track = np.zeros(length)
    for bar, (root, chord) in enumerate(bars):
        start = bar * 4 * beat
        for i, step in enumerate((0, 7, 4, 7)):
            add(track, pad(note(root + step), 0.9 * beat), start + i * beat, 0.09)
        for i in chord:
            add(track, pad(note(scale[i] - 12), 4.3 * beat), start, 0.022)
        for i, index in enumerate(chord * 2):
            add(track, bell(note(scale[index]), 0.7), start + (i * 0.5 + 0.25) * beat, 0.03)
        for i, step in enumerate(phrases[bar % 4]):
            if step is not None:
                add(track, bell(note(scale[(step + (1 if bar >= 8 and bar % 4 == 2 else 0)) % 9]), 1.1), start + i * 0.5 * beat, 0.13)
    save("music_sekolah", reverb(track, seconds=1.6, wet=0.28, seed=8), 0.6)


def syahdu():
    """"Fajar": an original, very calm piece for the morning call: sparse felt piano over slow strings."""
    from build_audio import piano
    beat = 60 / 48
    # Am - F - C - G, one chord a bar, four beats a bar; two rounds.
    bars = [(-24, (0, 3, 7)), (-28, (0, 4, 7)), (-33, (0, 4, 7)), (-26, (0, 4, 7))] * 2
    # Absolute pitches, A minor pentatonic (A C D E G), so they sit over every bar.
    melody = [(0, 12, 3), (3, 10, 1), (4, 7, 3), (8, 10, 2), (10, 12, 2), (12, 7, 4), (16, 5, 3), (19, 7, 1),
              (20, 10, 3), (24, 12, 2), (26, 15, 2), (28, 12, 4)]
    length = int(len(bars) * 4 * beat * RATE)
    track = np.zeros(length)
    for bar, (root, chord) in enumerate(bars):
        for third in chord:
            add(track, pad(note(root + third), 4.4 * beat), bar * 4 * beat, 0.05)
        for i, third in enumerate(chord + (12,)):
            add(track, piano(note(root + third + 12), 3.0, 0.55), (bar * 4 + i) * beat, 0.11)
    for when, semitone, beats in melody:
        add(track, piano(note(semitone), 3.6 + beats * 0.4), when * beat, 0.2)
    save("music_syahdu", reverb(track, seconds=3.2, wet=0.5, seed=11), 0.55)


if __name__ == "__main__":
    import sys
    if sys.argv[1:] == ["syahdu"]:
        kit.OUT.mkdir(parents=True, exist_ok=True)
        syahdu()
        raise SystemExit
    kit.OUT.mkdir(parents=True, exist_ok=True)
    night()
    frying()
    grill()
    voices("neighbours", 9, ((118, 0.2, 2.6), (142, 2.9, 5.0), (105, 5.4, 6.6), (150, 6.2, 8.6)), 2.6, 0.5)
    voices("television", 7, ((205, 0.1, 3.0), (128, 3.3, 6.7)), 3.4, 0.35)
    ring()
    motorbike()
    clock()
    bark()
    howl()
    kentongan()
    music()
    morning()
    morning_music()
    revving()
    school_bell()
    school_air()
    school_music()
