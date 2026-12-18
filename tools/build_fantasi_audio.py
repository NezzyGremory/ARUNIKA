#!/usr/bin/env python3
"""Synthesises the air in the forest beyond the tear: the falls rushing somewhere near, crickets,
and now and then a soft tone like a bell far off. Loops cleanly.
    python tools/build_fantasi_audio.py"""
import os, wave
import numpy as np

RATE = 22050
SECONDS = 24
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "audio", "fantasi")
rng = np.random.default_rng(2604)
n = RATE * SECONDS
t = np.arange(n) / RATE

# The falls: broad noise with a low body and a soft top, steady with a slow breath in it.
spectrum = np.fft.rfft(rng.standard_normal(n))
freq = np.fft.rfftfreq(n, 1 / RATE)
shape = np.where(freq < 30, 0, 1 / (1 + (freq / 900.0) ** 1.6)) * (1 + 0.8 * np.exp(-((freq - 250) / 200.0) ** 2))
rush = np.fft.irfft(spectrum * shape, n)
rush /= np.abs(rush).max()
sound = rush * (0.5 + 0.08 * np.sin(2 * np.pi * 2 * t / SECONDS)) * 0.6

# Crickets: short trills of a high tone, in bursts.
for start in rng.uniform(0, SECONDS, 60):
    pitch = rng.uniform(4200, 5200)
    length = int(rng.uniform(0.12, 0.3) * RATE)
    k = np.arange(length) / RATE
    trill = np.sin(2 * np.pi * pitch * k) * (0.5 + 0.5 * np.sign(np.sin(2 * np.pi * 32 * k))) * np.hanning(length) * rng.uniform(0.03, 0.07)
    at = int(start * RATE)
    idx = (at + np.arange(length)) % n
    sound[idx] += trill

# Far tones: a soft bell, low and slow to fade.
for start, pitch in zip(rng.uniform(0, SECONDS, 5), rng.choice([392.0, 440.0, 523.25, 587.33, 659.25], 5)):
    length = int(4.0 * RATE)
    k = np.arange(length) / RATE
    bell = (np.sin(2 * np.pi * pitch * k) + 0.3 * np.sin(2 * np.pi * pitch * 2.01 * k)) * np.exp(-k * 1.1) * np.minimum(1, k * 40) * 0.08
    idx = (int(start * RATE) + np.arange(length)) % n
    sound[idx] += bell

sound = sound / np.abs(sound).max() * 0.85
os.makedirs(OUT, exist_ok=True)
with wave.open(os.path.join(OUT, "hutan.wav"), "wb") as f:
    f.setnchannels(1)
    f.setsampwidth(2)
    f.setframerate(RATE)
    f.writeframes((sound * 32767).astype("<i2").tobytes())
print("FANTASI_AUDIO=OK")
