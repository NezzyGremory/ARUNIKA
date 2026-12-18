"""Synthesises the sounds of Aloen Aloen Arunika, all original and made here.

    python tools/build_alun_audio.py

Writes 16-bit mono WAV files to assets/audio/alun/. The instruments are the station's.
  taman          a calm morning-in-the-park tune
  karnaval       the carnival's tune: a bright waltz that is almost ordinary
  karnaval_ganjil  a layer to fade in over it: detuned bells and a low tritone drone
  tepuk          applause, for a crowd
"""
import numpy as np

import build_audio as kit
from build_audio import RATE, add, band, bell, noise, note, pad, pluck, reverb, rng, save, t

kit.OUT = kit.OUT.parent / "alun"


def taman():
    beat = 60 / 62
    scale = (-9, -7, -4, -2, 0, 3, 5, 8)
    tune = [4, 5, 4, 2, 4, 5, 6, 5, 4, 2, 1, 2, 4, 3, 2, 0]
    length = int(len(tune) * 2 * beat * RATE)
    track = np.zeros(length)
    for i, step in enumerate(tune):
        add(track, pluck(note(scale[step]), 1.6, 0.4), i * 2 * beat, 0.2)
        add(track, pluck(note(scale[(step + 2) % 8] - 12), 1.4, 0.3), (i * 2 + 1) * beat, 0.09)
        if i % 4 == 0:
            add(track, pad(note(scale[i // 4 % 3] - 24), 8.6 * beat), i * 2 * beat, 0.06)
    save("taman", reverb(track, seconds=2.0, wet=0.3, seed=21), 0.55)


def karnaval():
    beat = 60 / 112
    # A minor waltz, three beats a bar, oom-pah-pah under a bell tune.
    roots = [-24, -24, -19, -24, -20, -24, -19, -24]
    tune = [(0, 12), (1, 15), (2, 19), (3, 17), (4, 15), (5, 12), (6, 14), (7, 12)]
    bars = 16
    length = int(bars * 3 * beat * RATE)
    track = np.zeros(length)
    for bar in range(bars):
        root = roots[bar % len(roots)]
        add(track, bell(note(root), 0.5), bar * 3 * beat, 0.22)
        for k in (1, 2):
            for third in (0, 4, 7):
                add(track, pluck(note(root + 12 + third), 0.5, 0.6), (bar * 3 + k) * beat, 0.07)
    for i in range(bars * 2):
        semitone = [12, 15, 19, 17, 15, 12, 14, 12][i % 8]
        if i % 5 == 3:
            semitone += 2
        add(track, bell(note(semitone), 1.3), i * 1.5 * beat, 0.16)
    save("karnaval", reverb(track, seconds=1.4, wet=0.25, seed=22), 0.6)


def ganjil():
    seconds = 40.0
    x = t(seconds)
    track = np.zeros(len(x))
    # A drone a tritone apart that slowly breathes, and bells that are a little out of tune.
    for freq, gain in ((note(-33), 0.5), (note(-33) * 2 ** (6 / 12), 0.35), (note(-21), 0.2)):
        track += np.sin(2 * np.pi * freq * x + 0.6 * np.sin(2 * np.pi * x / 10.0)) * gain * (0.6 + 0.4 * np.sin(2 * np.pi * x / 8.0))
    for i in range(18):
        add(track, bell(note(int(rng.choice([12, 15, 18, 19, 22])) + rng.uniform(-0.45, 0.45)), 2.2), i * 2.2 + rng.uniform(0, 0.8), 0.18)
    save("karnaval_ganjil", reverb(track, seconds=3.0, wet=0.5, seed=23), 0.5)


def tepuk():
    seconds = 6.0
    track = band(noise(seconds), 800, 6000) * 0.08
    for _ in range(260):
        clap = band(noise(0.03), 900, 5500) * np.exp(-t(0.03) * 150)
        add(track, clap, rng.uniform(0, seconds), rng.uniform(0.25, 1.0))
    save("tepuk", track, 0.5)


if __name__ == "__main__":
    kit.OUT.mkdir(parents=True, exist_ok=True)
    taman()
    karnaval()
    ganjil()
    tepuk()
