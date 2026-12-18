"""Composes the trailer's music from nothing (synthesised here) and lays the game's own sounds
over it, following timeline.py. Writes trailer/audio/soundtrack.wav."""
import wave
from pathlib import Path

import numpy as np
from scipy.signal import butter, fftconvolve, resample_poly, sosfilt

from timeline import starts

HERE = Path(__file__).parent
SOUNDS = HERE.parent / "assets" / "audio"
RATE = 48000
AT, LENGTH = starts()
N = int((LENGTH + 0.5) * RATE)
rng = np.random.default_rng(7)


def hz(note):
    return 440.0 * 2 ** ((note - 69) / 12)


def low(signal, cut):
    return sosfilt(butter(2, cut, "low", fs=RATE, output="sos"), signal, axis=0)


def high(signal, cut):
    return sosfilt(butter(2, cut, "high", fs=RATE, output="sos"), signal, axis=0)


def put(track, when, mono, gain=1.0, pan=0.0):
    i = int(when * RATE)
    if i >= N or i < 0:
        return
    mono = mono[: N - i]
    track[i:i + len(mono), 0] += mono * gain * min(1.0, 1.0 - pan)
    track[i:i + len(mono), 1] += mono * gain * min(1.0, 1.0 + pan)


def piano(note, secs=3.0):
    t = np.arange(int(secs * RATE)) / RATE
    f = hz(note)
    body = sum(a * np.sin(2 * np.pi * f * k * (1 + 0.0004 * k * k) * t) * np.exp(-t * (1.1 + 0.9 * k))
               for k, a in enumerate([1.0, 0.45, 0.22, 0.1, 0.05], start=1))
    hammer = low(rng.standard_normal(len(t)), 2500) * np.exp(-t * 90) * 0.12
    out = (body + hammer) * np.minimum(1.0, t / 0.006)
    out[-2400:] *= np.linspace(1, 0, 2400)
    return out


def strings(notes, secs, attack=1.2, bright=1400):
    t = np.arange(int(secs * RATE)) / RATE
    out = np.zeros(len(t))
    for note in notes:
        for detune in (-0.07, 0.0, 0.08):
            f = hz(note + detune)
            phase = f * t + 0.0025 * f * np.sin(2 * np.pi * 5.1 * t + rng.random() * 6) / 5.1
            out += 2 * (phase % 1.0) - 1
    out = low(out, bright) / (3 * len(notes))
    env = np.minimum(1.0, t / attack) * np.minimum(1.0, (secs - t) / min(1.4, secs / 2))
    return out * env


def drum(size=1.0):
    t = np.arange(int(1.6 * RATE)) / RATE
    f = 46 + 70 * np.exp(-t * 18)
    boom = np.sin(2 * np.pi * np.cumsum(f) / RATE) * np.exp(-t * (4.2 / size))
    skin = low(rng.standard_normal(len(t)), 900) * np.exp(-t * 26) * 0.7
    return boom + skin


def riser(secs):
    t = np.arange(int(secs * RATE)) / RATE
    air = high(rng.standard_normal(len(t)), 700) * (t / secs) ** 3
    tone = sum(np.sin(2 * np.pi * np.cumsum(hz(n) * (1 + 0.5 * (t / secs) ** 2)) / RATE) for n in (50, 57))
    return (air * 0.5 + tone * 0.18 * (t / secs) ** 2)


def sound(name):
    with wave.open(str(SOUNDS / name), "rb") as f:
        rate, channels, width = f.getframerate(), f.getnchannels(), f.getsampwidth()
        raw = f.readframes(f.getnframes())
    assert width == 2, name
    data = np.frombuffer(raw, "<i2").astype(float) / 32768
    data = data.reshape(-1, channels).mean(axis=1)
    return resample_poly(data, RATE, rate) if rate != RATE else data


def bed(track, name, begin, end, gain, fade=1.0):
    """An ambience looped from `begin` to `end`."""
    clip = sound(name)
    size = int((end - begin) * RATE)
    loop = np.tile(clip, size // len(clip) + 1)[:size]
    ramp = int(min(fade, (end - begin) / 2) * RATE)
    loop[:ramp] *= np.linspace(0, 1, ramp)
    loop[-ramp:] *= np.linspace(1, 0, ramp)
    put(track, begin, loop, gain)


music = np.zeros((N, 2))
world = np.zeros((N, 2))

# Opening: a few soft notes over a held D.
put(music, 0.3, strings([38, 50], 7.5, 2.5, 500), 0.25)
for when, note in [(0.7, 74), (1.9, 69), (3.5, 77), (4.6, 76), (5.6, 72), (6.4, 69)]:
    put(music, when, piano(note), 0.22, (note - 72) / 14)

# The beauty of the place: piano and strings, a chord every two bars of a slow 3.2 s.
beauty = AT["sawah"]
CHORDS = [[50, 57, 65], [46, 53, 62], [53, 57, 65], [48, 55, 64]]
ARPEGGIO = [0, 1, 2, 1, 3, 2]
MELODY = [(0.4, 81), (2.0, 77), (3.4, 74), (5.2, 77), (6.6, 81), (8.4, 84), (10.0, 81), (11.4, 79),
          (13.2, 77), (14.8, 74), (16.6, 76), (18.2, 79), (19.8, 81), (21.2, 77)]
span = AT["hutan"] - beauty
for bar in range(int(np.ceil(span / 3.2))):
    chord = CHORDS[bar % 4]
    at = beauty + bar * 3.2
    put(music, at, strings(chord, 3.9, 1.0, 1500), 0.3 + 0.012 * bar)
    put(music, at, piano(chord[0] - 12, 3.4), 0.2)
    tones = [chord[0] + 12, chord[1] + 12, chord[2] + 12, chord[0] + 24]
    for step, pick in enumerate(ARPEGGIO):
        put(music, at + step * 0.533, piano(tones[pick], 2.0), 0.11, (step - 2.5) / 6)
for when, note in MELODY:
    if beauty + when < AT["hutan"]:
        put(music, beauty + when, piano(note), 0.2, 0.15)

# The world changes: a low pad, a half step that will not settle, bell tones.
forest = AT["hutan"]
put(music, forest, strings([38, 45, 53], AT["kastil"] - forest + 1.0, 1.5, 900), 0.5)
put(music, forest + 2.5, strings([39, 46], 5.0, 2.0, 700), 0.3)
for i, note in enumerate([74, 75, 74, 69, 70]):
    put(music, forest + 0.8 + i * 1.3, piano(note, 4.0), 0.14, (-1) ** i * 0.5)
castle = AT["kastil"]
put(music, castle, strings([26, 38, 45], AT["murkala"] - castle + 1.0, 1.0, 600), 0.75)
for k, when in enumerate(np.arange(castle + 0.4, AT["murkala"], 1.6)):
    put(music, when, drum(1.0), 0.28 + 0.05 * k)

# Murkala: drums that close in, strings climbing, a great hit on each cut.
rise, last = AT["murkala"], AT["judul"]
put(music, rise - 2.0, riser(2.4), 0.45)
for i, chord in enumerate([[38, 50, 53, 57], [39, 51, 55, 58], [41, 53, 57, 62], [45, 57, 61, 64]]):
    seg = (last - rise) / 4
    put(music, rise + i * seg, strings(chord, seg + 0.5, 0.25, 2600 + 500 * i), 0.5 + 0.1 * i)
when, gap = rise + 0.9, 0.8
while when < last - 0.5:
    put(music, when, drum(0.7), 0.4)
    put(music, when + gap * 0.62, drum(0.35), 0.22)
    gap = 0.8 if when < AT["duel"] else 0.4
    when += gap
for hit in (rise + 1.3, AT["duel"], AT["jurus"]):
    put(music, hit, drum(1.6), 0.85)
put(music, last - 2.2, riser(2.2), 0.55)

# The end: one last blow, then quiet piano under the name.
put(music, last, drum(2.6), 0.9)
put(music, last + 0.3, strings([38, 50, 57, 62, 65], 9.5, 1.6, 1200), 0.38)
for when, note in [(0.9, 74), (2.3, 77), (3.9, 81), (5.4, 79), (6.6, 77), (8.0, 74)]:
    put(music, last + when, piano(note, 3.0), 0.22)

# The game's own sounds.
bed(world, "desa_pendek/morning.wav", AT["sawah"], AT["desa"] + 3.0, 0.55)
bed(world, "kabut/angin.wav", AT["gunung"], AT["desa"] + 0.5, 0.4)
bed(world, "desa_pendek/morning.wav", AT["desa"], AT["kampus"] + 0.5, 0.35)
bed(world, "desa_pendek/night.wav", AT["kampus"], AT["kota_hujan"] + 0.6, 0.5, 0.6)
bed(world, "station/rain.wav", AT["kota_hujan"], AT["senja"] + 0.6, 0.55, 0.5)
bed(world, "desa_pendek/night.wav", AT["senja"], AT["hutan"] + 0.5, 0.3)
bed(world, "fantasi/hutan.wav", AT["hutan"], AT["kastil"] + 0.5, 0.7)
bed(world, "murkala/badai.wav", AT["kastil"], AT["judul"], 0.35, 0.8)
for shot in ("sawah", "desa", "desa_dekat", "kota_hujan", "hutan_dekat", "raka_dekat"):
    end = AT[shot] + {"sawah": 3.4, "desa": 3.0, "desa_dekat": 2.2, "kota_hujan": 3.6, "hutan_dekat": 2.4,
                      "raka_dekat": 1.8}[shot]
    for i, when in enumerate(np.arange(AT[shot] + 0.4, end, 0.42)):
        put(world, when, sound("station/step%d.wav" % (i % 4 + 1)), 0.28)
for when, name, gain in [
        (AT["hutan"] + 2.2, "fantasi/gagak.wav", 0.4), (AT["kastil"] + 1.9, "murkala/petir_1.wav", 0.4),
        (AT["murkala"] + 1.0, "murkala/petir_1.wav", 0.55), (AT["murkala"] + 2.2, "murkala/auman.wav", 0.6),
        (AT["duel"] + 0.5, "murkala/guling.wav", 0.5), (AT["duel"] + 1.45, "murkala/tebas.wav", 0.7),
        (AT["duel"] + 1.75, "murkala/tebas2.wav", 0.7), (AT["duel"] + 2.05, "murkala/tebas3.wav", 0.8),
        (AT["duel"] + 2.2, "murkala/kena.wav", 0.6), (AT["jurus"] + 0.35, "murkala/jurus.wav", 0.85),
        (AT["jurus"] + 1.45, "murkala/hantam.wav", 0.8)]:
    put(world, when, sound(name), gain)

# A hall around the music.
t = np.arange(int(2.6 * RATE)) / RATE
for side in range(2):
    tail = low(rng.standard_normal(len(t)), 5000) * np.exp(-t * 2.4)
    tail /= np.sqrt(np.sum(tail ** 2))
    music[:, side] += fftconvolve(music[:, side], tail)[:N] * 0.35

mix = music * 0.85 + world * 0.8
fade_from, fade_to = int((LENGTH - 2.0) * RATE), int(LENGTH * RATE)
mix[fade_from:fade_to] *= np.linspace(1, 0, fade_to - fade_from)[:, None]
mix = mix[:fade_to]
mix = np.tanh(mix / np.percentile(np.abs(mix), 99.7) * 0.9) * 0.94
(HERE / "audio").mkdir(exist_ok=True)
with wave.open(str(HERE / "audio" / "soundtrack.wav"), "wb") as out:
    out.setnchannels(2)
    out.setsampwidth(2)
    out.setframerate(RATE)
    out.writeframes((mix * 32767).astype("<i2").tobytes())
print("soundtrack %.1f s, peak %.2f, rms %.3f" % (LENGTH, np.abs(mix).max(), np.sqrt((mix ** 2).mean())))
