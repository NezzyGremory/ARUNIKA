#!/usr/bin/env python3
"""Synthesises the chickens at Mbah Surya's hut: clucks and a rooster's crow.
    python tools/build_gunung_audio.py"""
import math, os, random, struct, wave

RATE = 22050
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "audio", "gunung")
rng = random.Random(1907)


def note(seconds, pitch, rasp, formant):
    out, phase = [], 0.0
    n = int(seconds * RATE)
    for i in range(n):
        t = i / n
        phase += 2 * math.pi * pitch(t) / RATE
        env = min(1.0, t * 14) * min(1.0, (1 - t) * 6)
        v = sum(math.sin(phase * k) * math.exp(-((pitch(t) * k - formant) / 900.0) ** 2) for k in range(1, 9))
        v += (rng.random() * 2 - 1) * rasp
        out.append(v * env)
    return out


def rest(seconds):
    return [0.0] * int(seconds * RATE)


def save(name, samples):
    peak = max(abs(s) for s in samples) or 1.0
    with wave.open(os.path.join(OUT, name + ".wav"), "wb") as f:
        f.setnchannels(1); f.setsampwidth(2); f.setframerate(RATE)
        f.writeframes(b"".join(struct.pack("<h", int(s / peak * 22000)) for s in samples))


def cluck(base, high):
    return note(0.085, lambda t: base + high * math.sin(t * math.pi), 0.28, 1500)


save("cluck1", cluck(430, 190) + rest(0.09) + cluck(410, 170))
save("cluck2", cluck(470, 210) + rest(0.07) + cluck(450, 180) + rest(0.08) + cluck(500, 260))
save("cluck3", cluck(390, 140) + rest(0.11) + note(0.22, lambda t: 470 + 330 * t, 0.3, 1700))
save("crow",
     note(0.17, lambda t: 520 + 210 * t, 0.16, 1900) + rest(0.05)
     + note(0.15, lambda t: 690 + 150 * t, 0.16, 2000) + rest(0.04)
     + note(0.19, lambda t: 780 + 210 * t, 0.18, 2100) + rest(0.03)
     + note(0.72, lambda t: 1010 - 420 * t ** 1.6 + 16 * math.sin(t * 40), 0.22, 2100))
print("GUNUNG_AUDIO=OK")
