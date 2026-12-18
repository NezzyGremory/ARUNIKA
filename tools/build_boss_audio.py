"""The sound of the castle's end, synthesised here: two boss loops (deep choir, a drum line,
brass, strings and a tolling bell in a great stone hall), a slow sad piece for the credits and
the duel's effects. All original.

    python tools/build_boss_audio.py      (needs numpy)
"""
import os
import wave

import numpy as np

RATE = 22050
HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "..", "assets", "audio", "murkala")
rng = np.random.default_rng(7)
TAU = 2 * np.pi


def freq(semitones_from_d2):
    return 73.42 * 2 ** (semitones_from_d2 / 12)


def time(seconds):
    return np.arange(int(seconds * RATE)) / RATE


def add(buffer, at, sound, gain=1.0):
    """Mixes `sound` in from `at`, wrapping past the end so a loop has no seam."""
    index = (int(at * RATE) + np.arange(len(sound))) % len(buffer)
    np.add.at(buffer, index, sound * gain)


def shape(t, rise, fall):
    return np.minimum(t / rise, 1.0) * np.clip((t[-1] - t) / fall, 0.0, 1.0)


def noise(n):
    return rng.uniform(-1, 1, n)


def smooth(x, hz):
    """A soft low pass, done in the spectrum."""
    f = np.fft.rfftfreq(len(x), 1 / RATE)
    return np.fft.irfft(np.fft.rfft(x) / (1 + (f / hz) ** 2), len(x))


def hall(x, seconds, wet, wrap):
    """A stone hall: the sound smeared over a dying burst of noise. `wrap` keeps a loop whole."""
    tail = time(seconds)
    echo = smooth(noise(len(tail)), 2600) * np.exp(-tail * 6.0 / seconds)
    echo[: int(0.03 * RATE)] = 0
    echo /= np.sqrt(np.sum(echo ** 2))
    n = len(x) if wrap else len(x) + len(echo)
    far = np.fft.irfft(np.fft.rfft(x, n) * np.fft.rfft(echo, n), n)[: len(x)]
    return x * (1 - wet * 0.5) + far * wet


def save(name, buffer, level=28000, drive=0.0):
    x = buffer / (np.max(np.abs(buffer)) or 1.0)
    if drive:
        # Pushed a little, so it is loud without spitting.
        x = np.tanh(x * drive) / np.tanh(drive)
    with wave.open(os.path.join(OUT, name + ".wav"), "wb") as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(RATE)
        f.writeframes((x * level).astype("<i2").tobytes())
    print(name, round(len(x) / RATE, 2), "s")


def voices(f, seconds, mouths, rise=0.7, fall=0.8, singers=5):
    """A choir: harmonics weighted round the mouth's resonances, each singer a little off."""
    t = time(seconds)
    out = np.zeros_like(t)
    for s in range(singers):
        tune = f * (1 + rng.uniform(-0.007, 0.007))
        phase = TAU * tune * (t + 0.0009 * np.sin(TAU * rng.uniform(4.2, 5.6) * t + rng.uniform(0, TAU)))
        for n in range(1, 18):
            h = f * n
            weight = sum(a * np.exp(-((h - c) / w) ** 2) for c, w, a in mouths) + 0.2 / n
            out += weight / n ** 0.4 * np.sin(phase * n + rng.uniform(0, TAU))
    return out * shape(t, rise, fall) / (np.max(np.abs(out)) or 1.0)


AH = ((700, 240, 1.0), (1150, 300, 0.6))
OH = ((450, 180, 1.0), (800, 220, 0.5))


def saw(f, seconds, partials=14, detune=(0.994, 1.0, 1.007)):
    t = time(seconds)
    out = np.zeros_like(t)
    for d in detune:
        for n in range(1, partials + 1):
            if f * n > RATE / 2.4:
                break
            out += np.sin(TAU * f * d * n * t + n * d * 3) / n
    return out / len(detune)


def brass(f, seconds, rise=0.12, fall=0.3, bright=1500):
    x = saw(f, seconds)
    return smooth(x, bright) * shape(time(seconds), rise, fall)


def war_drum(pitch=48, length=1.1, skin=0.5):
    t = time(length)
    body = np.sin(TAU * pitch * (t + 0.9 * (1 - np.exp(-t * 26)) / 26)) * np.exp(-t * 4.2)
    return body + skin * smooth(noise(len(t)), 900) * np.exp(-t * 22)


def bell(f, length=5.0):
    t = time(length)
    out = np.zeros_like(t)
    for ratio, amount, decay in ((0.5, 0.6, 0.7), (1.0, 1.0, 0.9), (1.19, 0.7, 1.1), (1.5, 0.45, 1.5),
                                 (2.0, 0.5, 1.7), (2.74, 0.35, 2.4), (3.76, 0.2, 3.2), (5.1, 0.12, 4.5)):
        out += amount * np.sin(TAU * f * ratio * t + ratio) * np.exp(-decay * t)
    return out * np.minimum(t / 0.004, 1.0)


def loop(name, bpm, climax):
    beat = 60 / bpm
    bars = 8
    buffer = np.zeros(int(bars * 4 * beat * RATE))
    # D, D, B flat, A, then up the Phrygian step to E flat and home.
    roots = [0, 0, -4, -5, 0, 1, -4, -5]
    thirds = [3, 3, 4, 4, 3, 4, 4, 4]
    for bar, (root, third) in enumerate(zip(roots, thirds)):
        start = bar * 4 * beat
        t = time(4 * beat + 0.4)
        # A floor under everything, felt more than heard.
        add(buffer, start, np.sin(TAU * freq(root - 12) * t) * shape(t, 0.3, 0.4), 0.55)
        add(buffer, start, brass(freq(root - 12), 4 * beat + 0.3, 0.25, 0.4, 700), 0.55)
        add(buffer, start, voices(freq(root), 4 * beat + 0.6, OH), 0.55)
        for note in (0, third, 7):
            add(buffer, start, voices(freq(12 + root + note), 4 * beat + 0.6, AH), 0.3 if climax else 0.24)
        hits = ((0, 1.0, 46), (1.5, 0.55, 62), (2, 0.85, 46), (2.75, 0.45, 70), (3.5, 0.6, 58))
        if climax:
            hits = ((0, 1.0, 46), (0.5, 0.5, 70), (1, 0.8, 52), (1.75, 0.55, 70), (2, 1.0, 46), (2.5, 0.6, 62),
                    (3, 0.85, 52), (3.25, 0.5, 74), (3.5, 0.65, 70), (3.75, 0.7, 62))
        for hit, gain, pitch in hits:
            add(buffer, start + hit * beat, war_drum(pitch), gain * 0.95)
        # Strings sawing underneath.
        steps = 16 if climax else 8
        for step in range(steps):
            note = (0, 0, 7, 0, 0, third, 0, 1)[step % 8]
            at = start + step * beat * 4 / steps
            add(buffer, at, brass(freq(12 + root + note), beat * 3.4 / steps, 0.02, 0.08, 2400),
                (0.32 if step % 4 == 0 else 0.2) * (1.2 if climax else 1.0))
        # The call of the low brass over every other bar.
        if bar % 2 == 1:
            add(buffer, start, brass(freq(12 + root), 1.5 * beat), 0.5)
            add(buffer, start + 1.5 * beat, brass(freq(12 + root + 1), beat), 0.45)
            add(buffer, start + 2.5 * beat, brass(freq(12 + root), 1.5 * beat), 0.5)
        if climax:
            # High voices and a string that keeps tearing upward.
            add(buffer, start, voices(freq(24 + root + (7 if bar % 2 else third)), 4 * beat, AH, 0.3, 0.4), 0.22)
            for i, note in enumerate((24, 25, 27, 31)):
                add(buffer, start + (2 + i * 0.5) * beat, brass(freq(root + note), beat * 0.45, 0.03, 0.08, 3200), 0.16)
        if bar % (2 if climax else 4) == 0:
            add(buffer, start, bell(freq(24)), 0.42)
    save(name, hall(buffer, 2.8, 0.5, True), 29000, 2.2)


loop("boss", 80, False)
loop("boss_klimaks", 108, True)


def piano(f, length=4.0):
    t = time(length)
    out = np.zeros_like(t)
    for n, amount in ((1, 1.0), (2, 0.45), (3, 0.22), (4, 0.1), (5, 0.05)):
        out += amount * np.sin(TAU * f * n * (1 + 0.0004 * n * n) * t) * np.exp(-t * (0.9 + 0.55 * n))
    return out * np.minimum(t / 0.006, 1.0) * np.clip((length - t) / 0.3, 0, 1)


def ending():
    """For the credits: D minor, slow and sorrowful. A broken chord, a few falling notes of
    melody, and strings that only come in the second time round."""
    beat = 60 / 56
    chords = [(0, 3, 7), (-4, 0, 3), (-9, -5, -2), (-5, -1, 2), (0, 3, 7), (-7, -4, 0), (-4, 0, 3), (-5, -1, 2)]
    tune = [(19, 17, 15), (15, None, 12), (14, 15, 17), (14, None, 11), (19, 22, 19), (20, 19, 17), (15, 14, 12), (14, 11, None)]
    buffer = np.zeros(int(len(chords) * 2 * 4 * beat * RATE))
    for turn in range(2):
        for bar, chord in enumerate(chords):
            start = (turn * len(chords) + bar) * 4 * beat
            for i, note in enumerate((chord[0], chord[2], chord[1] + 12, chord[2], chord[0] + 12, chord[2], chord[1] + 12, chord[2])):
                add(buffer, start + i * beat / 2 + rng.uniform(0, 0.012), piano(freq(12 + note), 2.6), 0.2 if i else 0.28)
            add(buffer, start, piano(freq(chord[0]), 4.5), 0.3)
            for i, note in enumerate(tune[bar]):
                if note is not None:
                    at = start + (0, 1.5, 3)[i] * beat
                    add(buffer, at, piano(freq(24 + note), 3.6), 0.34)
            if turn == 1:
                for note in chord:
                    add(buffer, start, smooth(saw(freq(12 + note), 4 * beat + 0.8, 10), 900) * shape(time(4 * beat + 0.8), 1.4, 1.2), 0.11)
                add(buffer, start, voices(freq(24 + chord[1]), 4 * beat + 0.8, OH, 1.6, 1.4, 4), 0.09)
    save("ending", hall(buffer, 3.2, 0.55, True), 23000)


ending()


def effect(name, x, level=25000, wet=0.0, tail=0.0):
    if tail:
        x = np.concatenate([x, np.zeros(int(tail * RATE))])
    if wet:
        x = hall(x, max(tail, 0.4), wet, False)
    save(name, x, level)


def air(seconds, low, high):
    """Noise swept from dull to bright and back: a blade, or a body, through air."""
    n = int(seconds * RATE)
    arc = np.sin(np.pi * np.arange(n) / n)
    k = low + (high - low) * arc
    source = noise(n)
    out = np.zeros(n)
    a = b = 0.0
    for i in range(n):
        a += k[i] * (source[i] - a)
        b += k[i] * 0.25 * (a - b)
        out[i] = a - b
    return out * arc ** 2


def ring(seconds, partials, decay):
    t = time(seconds)
    return sum(a * np.sin(TAU * f * t) for f, a in partials) * np.exp(-decay * t)


def thud(seconds, f, fall, decay, grit=0.0):
    t = time(seconds)
    return (np.sin(TAU * (f * t - fall * t * t)) + grit * noise(len(t))) * np.exp(-decay * t)


def growl(seconds, f):
    t = time(seconds)
    voice = sum(np.sin(TAU * f * n * (t - 0.12 * t * t / seconds)) / n for n in range(1, 9))
    return (1 + 0.5 * np.sin(TAU * 31 * t)) * (voice + 0.35 * noise(len(t))) * shape(t, seconds * 0.25, seconds * 0.4)


effect("tebas", air(0.2, 0.08, 0.85) + 0.5 * ring(0.2, ((2600, 0.2), (3900, 0.12)), 22))
effect("tebas2", air(0.22, 0.05, 0.7) + 0.5 * ring(0.22, ((2100, 0.2), (3300, 0.12)), 20))
effect("tebas3", 1.3 * air(0.3, 0.05, 0.9) + 0.3 * thud(0.3, 140, 160, 10) + 0.5 * ring(0.3, ((1700, 0.25), (2900, 0.2)), 12), wet=0.2, tail=0.3)
effect("kena", thud(0.3, 150, 200, 16, 0.6) + ring(0.3, ((1900, 0.15), (2750, 0.1)), 24), wet=0.25, tail=0.3)
effect("tangkis", ring(0.45, ((420, 0.5), (1130, 0.4), (1870, 0.3), (2930, 0.2)), 11) + 0.8 * thud(0.45, 120, 100, 22, 0.8), wet=0.3, tail=0.4)
effect("tepis", ring(1.1, ((1320, 0.5), (1980, 0.4), (3310, 0.3), (4470, 0.18)), 4) + 0.7 * thud(1.1, 200, 200, 25, 0.9), wet=0.4, tail=0.6)
effect("guling", air(0.35, 0.02, 0.2) + 0.25 * thud(0.35, 80, 40, 14))
effect("luka", thud(0.4, 110, 110, 9, 0.45), wet=0.2, tail=0.3)
effect("awas", 0.6 * growl(0.5, 68) + 0.3 * ring(0.5, ((1480, 0.18), (2220, 0.1)), 7), wet=0.35, tail=0.5)
effect("banting", thud(1.2, 58, 18, 3.5, 0.25) + 0.6 * thud(1.2, 160, 150, 9, 0.9), wet=0.4, tail=0.8)
effect("auman", growl(1.6, 55) + 0.6 * growl(1.6, 82.4), 28000, wet=0.5, tail=1.4)
effect("runtuh", ring(3.0, ((73.4, 0.7), (146.8, 0.4), (176, 0.3), (220, 0.2)), 1.2) + 0.6 * thud(3.0, 50, 6, 2.0, 0.1), wet=0.45, tail=1.5)
# The finishing art: gathering, then the blades landing.
_t = time(1.1)
effect("jurus", (np.sin(TAU * (220 * _t + 340 * _t * _t)) + 0.5 * np.sin(TAU * (331 * _t + 500 * _t * _t))) * (_t / 1.1) ** 2
       + 0.8 * air(1.1, 0.02, 0.5) + 0.4 * ring(1.1, ((880, 0.4), (1320, 0.3), (1760, 0.2)), 1.5), wet=0.45, tail=0.8)
effect("hantam", thud(1.4, 72, 22, 3.0, 0.5) + 0.7 * ring(1.4, ((523, 0.4), (784, 0.35), (1046, 0.3), (1568, 0.2)), 3) + air(1.4, 0.3, 0.9), 29000, wet=0.5, tail=1.4)
