#!/usr/bin/env python3
"""Synthesises the air on the misty slope: wind through wet trees and now and then a drop.
    python tools/build_kabut_audio.py"""
import os, wave
import numpy as np

RATE = 22050
SECONDS = 24
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "audio", "kabut")
rng = np.random.default_rng(1215)
n = RATE * SECONDS
t = np.arange(n) / RATE

# Wind: noise shaped to a soft hiss with a low body, rising and falling in whole cycles
# so the loop closes.
spectrum = np.fft.rfft(rng.standard_normal(n))
freq = np.fft.rfftfreq(n, 1 / RATE)
shape = np.where(freq < 40, 0, 1 / (1 + (freq / 380.0) ** 2.2)) * (1 + 1.4 * np.exp(-((freq - 700) / 500.0) ** 2))
wind = np.fft.irfft(spectrum * shape, n)
wind /= np.abs(wind).max()
swell = 0.55 + 0.3 * np.sin(2 * np.pi * 3 * t / SECONDS + 1.0) + 0.15 * np.sin(2 * np.pi * 7 * t / SECONDS)
sound = wind * swell * 0.55

# Drops: a short falling blip with a faint answer behind it.
for start in rng.uniform(0, SECONDS, 15):
    pitch = rng.uniform(700, 1500)
    length = int(0.09 * RATE)
    k = np.arange(length) / RATE
    drop = np.sin(2 * np.pi * (pitch * k - 3000 * k * k)) * np.exp(-k * 55) * rng.uniform(0.12, 0.3)
    at = int(start * RATE)
    for echo, gain in ((0, 1.0), (int(0.11 * RATE), 0.3)):
        for i in range(length):
            sound[(at + echo + i) % n] += drop[i] * gain

sound = sound / np.abs(sound).max() * 0.85
os.makedirs(OUT, exist_ok=True)
with wave.open(os.path.join(OUT, "angin.wav"), "wb") as f:
    f.setnchannels(1)
    f.setsampwidth(2)
    f.setframerate(RATE)
    f.writeframes((sound * 32767).astype("<i2").tobytes())
print("KABUT_AUDIO=OK")
