"""Synthesises the score and sounds of the blessed water and Murkala, all original and made here.

    python tools/build_murkala_audio.py

Writes 16-bit mono WAV files to assets/audio/murkala/.
  badai     the storm over the hill: wind and a low uneasy drone
  gelisah   talking it over at home: a slow minor piano that never settles
  dongeng   the book: a music box a little out of tune, over a deep hum
  cari      at the computer: a quiet ticking pulse
  harapan   a name at last: the same piano, turned to major
  petir_0-2 thunder
  kertas    one page turning
"""
import numpy as np

import build_audio as kit
from build_audio import RATE, add, band, bell, noise, note, pad, piano, pluck, reverb, rng, save, t

kit.OUT = kit.OUT.parent / "murkala"


def badai():
    seconds = 32.0
    x = t(seconds)
    wind = band(noise(seconds), 90, 700) * (0.55 + 0.45 * np.sin(2 * np.pi * x / 8.0) * np.sin(2 * np.pi * x / 3.2))
    track = wind * 0.5
    for i, root in enumerate((-36, -37, -34, -37)):
        add(track, pad(note(root), 9.5), i * 8.0, 0.3)
        add(track, pad(note(root + 6), 9.5), i * 8.0 + 1.5, 0.12)
    for i in range(7):
        add(track, bell(note(int(rng.choice([3, 6, 10]))) , 3.0), 2 + i * 4.3, 0.05)
    save("badai", reverb(track, seconds=2.6, wet=0.35, seed=31), 0.55)


def melody(name, chords, tune, beat, seed):
    length = int(len(chords) * 4 * beat * RATE)
    track = np.zeros(length)
    for bar, chord in enumerate(chords):
        add(track, pad(note(chord[0] - 12), 4.3 * beat), bar * 4 * beat, 0.09)
        for k, step in enumerate(chord):
            add(track, piano(note(step), 3.4), (bar * 4 + k) * beat, 0.16)
        add(track, piano(note(tune[bar % len(tune)]), 3.6), (bar * 4 + 2.5) * beat, 0.19)
    save(name, reverb(track, seconds=2.4, wet=0.34, seed=seed), 0.5)


def dongeng():
    beat = 60 / 66
    tune = [7, 10, 14, 13, 10, 7, 6, 7, 10, 15, 14, 10, 8, 7, 3, 2]
    length = int(len(tune) * 2 * beat * RATE)
    track = np.zeros(length)
    for i, step in enumerate(tune):
        add(track, bell(note(step + 12) * 2 ** (rng.uniform(-0.25, 0.25) / 12), 2.6), i * 2 * beat + rng.uniform(0, 0.08), 0.16)
    x = np.arange(length) / RATE
    period = length / RATE
    track += np.sin(2 * np.pi * round(46 * period) / period * x) * 0.09 * (0.6 + 0.4 * np.sin(2 * np.pi * 3 * x / period))
    save("dongeng", reverb(track, seconds=3.2, wet=0.5, seed=33), 0.5)


def cari():
    beat = 60 / 84
    bars = 16
    length = int(bars * 4 * beat * RATE)
    track = np.zeros(length)
    for bar in range(bars):
        root = [-28, -28, -32, -30][bar // 4]
        add(track, pad(note(root), 4.2 * beat), bar * 4 * beat, 0.16)
        for k in range(8):
            add(track, pluck(note(root + 24 + [0, 7, 10, 7, 12, 7, 10, 3][k]), 0.5, 0.25), (bar * 4 + k / 2) * beat, 0.07)
            tick = band(noise(0.025), 2500, 7000) * np.exp(-t(0.025) * 220)
            add(track, tick, (bar * 4 + k / 2) * beat, 0.05 if k % 2 else 0.09)
    save("cari", reverb(track, seconds=1.6, wet=0.25, seed=34), 0.45)


def kota():
    """Walking home: soft keys over a slow brushed beat."""
    beat = 60 / 72
    chords = [(-16, -12, -9, -5), (-14, -10, -7, -3), (-19, -16, -12, -9), (-17, -14, -10, -7)] * 3
    length = int(len(chords) * 4 * beat * RATE)
    track = np.zeros(length)
    for bar, chord in enumerate(chords):
        add(track, pad(note(chord[0] - 12), 4.3 * beat), bar * 4 * beat, 0.12)
        for step in chord:
            add(track, piano(note(step), 3.6), bar * 4 * beat + rng.uniform(0, 0.04), 0.1)
        add(track, bell(note(chord[2] + 12), 2.4), (bar * 4 + 2.5) * beat, 0.05)
        for k in range(4):
            brush = band(noise(0.18), 3000, 8000) * np.exp(-t(0.18) * 28)
            add(track, brush, (bar * 4 + k) * beat, 0.035 if k % 2 else 0.018)
    save("kota", reverb(track, seconds=2.4, wet=0.33, seed=41), 0.5)


def nangis():
    """On her own at last: a bare piano line, strings coming in underneath."""
    beat = 60 / 50
    chords = [(-12, -9, -5), (-16, -12, -9), (-9, -5, -2), (-14, -10, -7), (-12, -9, -5), (-16, -12, -9), (-17, -13, -10), (-12, -8, -5)]
    tune = [7, 8, 10, 8, 7, 5, 3, 4, 7, 12, 10, 8, 7, 5, 7, 4]
    length = int(len(chords) * 4 * beat * RATE)
    track = np.zeros(length)
    for bar, chord in enumerate(chords):
        for k, step in enumerate(chord):
            add(track, piano(note(step), 4.2), (bar * 4 + k * 0.5) * beat, 0.13)
            add(track, pad(note(step - 12), 4.6 * beat), bar * 4 * beat, 0.035 + 0.008 * bar)
        for half in range(2):
            add(track, piano(note(tune[bar * 2 + half]), 4.0), (bar * 4 + 1.5 + half * 2) * beat, 0.21)
    save("nangis", reverb(track, seconds=3.2, wet=0.42, seed=42), 0.55)


def petir(index):
    local = np.random.default_rng(50 + index)
    seconds = 4.5
    x = t(seconds)
    crack = band(local.uniform(-1, 1, len(x)), 400, 6000) * np.exp(-x * (14 - index * 3)) * (0.9 - index * 0.2)
    rumble = band(local.uniform(-1, 1, len(x)), 25, 190)
    roll = np.zeros(len(x))
    for _ in range(7):
        at = local.uniform(0.05, 2.0)
        roll += np.where(x > at, np.exp(-(x - at) * local.uniform(1.6, 3.2)), 0) * local.uniform(0.3, 1.0)
    sound = crack + rumble * roll * np.minimum(1, (seconds - x) * 1.5)
    save(f"petir_{index}", sound, 0.8)


def kertas():
    seconds = 1.2
    x = t(seconds)
    swish = band(noise(seconds), 900, 6500) * np.sin(np.pi * x / seconds) ** 2
    crinkle = np.zeros(len(x))
    for _ in range(40):
        add(crinkle, band(noise(0.02), 2000, 8000) * np.exp(-t(0.02) * 260), rng.uniform(0.05, 1.05), rng.uniform(0.2, 0.9))
    save("kertas", swish * 0.6 + crinkle * 0.5, 0.45)


if __name__ == "__main__":
    kit.OUT.mkdir(parents=True, exist_ok=True)
    badai()
    melody("gelisah", [(-12, -9, -5), (-14, -10, -7), (-16, -12, -9), (-17, -13, -10)] * 2, [3, 2, 0, -1, 3, 5, 0, -2], 60 / 58, 32)
    dongeng()
    cari()
    melody("harapan", [(-9, -5, -2), (-4, 0, 3), (-7, -4, 0), (-2, 2, 5)] * 2, [7, 8, 5, 10, 7, 12, 8, 7], 60 / 62, 35)
    for index in range(3):
        petir(index)
    kertas()
    kota()
    nangis()
