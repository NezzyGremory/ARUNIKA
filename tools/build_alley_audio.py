"""Synthesises the sounds of Gang Kenanga, all original and made here.

    python tools/build_alley_audio.py

Writes 16-bit mono WAV files to assets/audio/gang/. The instruments are the station's.
"""
import numpy as np

import build_audio as kit
from build_audio import RATE, add, band, bell, noise, note, pad, piano, reverb, rng, save, t

kit.OUT = kit.OUT.parent / "gang"


def clatter():
    """Empty biscuit tins coming down on paving, one after another, and the last one rolling."""
    seconds = 2.4
    track = np.zeros(int(seconds * RATE))
    for i, when in enumerate((0.0, 0.07, 0.13, 0.24, 0.36, 0.47, 0.66, 0.84, 1.0, 1.14, 1.26)):
        y = t(0.3)
        base = rng.uniform(620, 1150)
        tin = sum(a * np.sin(2 * np.pi * base * r * y) * np.exp(-y * d)
                  for r, a, d in ((1, 1.0, 16), (1.83, 0.7, 22), (2.71, 0.5, 30), (4.3, 0.3, 42)))
        add(track, tin + band(noise(0.3), 900, 5200) * np.exp(-y * 60) * 0.9, when, 0.9 * 0.86 ** i)
    x = t(0.9)
    add(track, band(noise(0.9), 500, 2600) * np.clip(np.sin(2 * np.pi * 13 * x), 0, 1) * np.exp(-x * 3.5), 1.3, 0.16)
    save("klontang", reverb(track, seconds=0.7, wet=0.18, seed=3) * np.minimum(1, (seconds - t(seconds)) * 5), 0.7)


def tense():
    """Held low strings and a slow pulse. Uneasy, not threatening."""
    beat = 60 / 66
    length = 16 * beat
    track = np.zeros(int(length * RATE))
    for bar, root in enumerate((-24, -24, -23, -24)):
        at = bar * 4 * beat
        for step, gain in ((0, 0.10), (7, 0.05), (13 if bar == 2 else 12, 0.035)):
            add(track, pad(note(root + step), 5.2 * beat), at, gain)
        for n in range(4):
            y = t(0.5)
            add(track, np.sin(2 * np.pi * 58 * y) * np.exp(-y * 9), at + n * beat, 0.16 if n % 2 == 0 else 0.08)
        add(track, piano(note(root + 24 + (3, 2, 1, -1)[bar]), 2.8, 0.6), at + 1.5 * beat, 0.08)
    save("tegang", reverb(track, seconds=2.4, wet=0.4, seed=11), 0.5)


def warm():
    """Two people who used to know each other: felt piano, a little shy, G major."""
    beat = 60 / 84
    chords = ((-14, (-2, 2, 5)), (-17, (-5, -2, 2)), (-21, (-9, -5, -2)), (-19, (-7, -3, 0))) * 2
    tune = ((5, 7, None, 2), (None, 5, 2, None), (0, 2, 3, None), (2, None, 0, None),
            (5, 7, None, 9), (None, 7, 5, None), (3, 2, 0, 2), (-2, None, None, None))
    track = np.zeros(int(len(chords) * 4 * beat * RATE))
    for bar, (root, tones) in enumerate(chords):
        at = bar * 4 * beat
        add(track, piano(note(root - 12), 3.0, 0.8), at, 0.15)
        for i, tone in enumerate(tones):
            add(track, piano(note(tone - 12), 2.4, 0.5), at + (i + 1) * beat, 0.10)
        add(track, pad(note(tones[0] - 12), 4.6 * beat), at, 0.025)
        for i, step in enumerate(tune[bar]):
            if step is not None:
                add(track, piano(note(step), 2.4, 0.7), at + i * beat, 0.16)
    save("reuni", reverb(track, seconds=2.0, wet=0.3, seed=4), 0.55)


def ping():
    """A message has come in: two soft notes, up."""
    track = np.zeros(int(0.7 * RATE))
    for at, pitch in ((0.0, 14), (0.11, 19)):
        length = np.arange(int(0.5 * RATE)) / RATE
        tone = np.sin(2 * np.pi * note(pitch) * length) + 0.25 * np.sin(4 * np.pi * note(pitch) * length)
        add(track, tone * np.exp(-length * 11.0) * np.minimum(length * 300.0, 1.0), at, 0.4)
    save("wa", track, 0.5)


if __name__ == "__main__":
    kit.OUT.mkdir(parents=True, exist_ok=True)
    clatter()
    tense()
    warm()
    ping()
