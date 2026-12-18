#!/usr/bin/env python3
"""Build a short, rough forest crow call for the Fantasy Forest."""

import math
import random
import struct
import wave
from pathlib import Path

RATE = 22050
OUT = Path(__file__).resolve().parents[1] / "assets/audio/fantasi/gagak.wav"


def call(seconds: float, pitch: float, seed: int) -> list[float]:
    rng = random.Random(seed)
    phases = [rng.random() * math.tau for _ in range(12)]
    phase = low = high = 0.0
    samples = []
    for i in range(round(seconds * RATE)):
        t = i / RATE
        u = t / seconds
        # A falling fundamental and irregular pulses give the call its rasp.
        f0 = pitch * (1.05 - 0.34 * u + 0.035 * math.sin(2 * math.pi * 19 * t))
        phase += math.tau * f0 / RATE
        voice = 0.0
        for harmonic in range(1, 13):
            hz = harmonic * f0
            formant = (math.exp(-((hz - 900) / 320) ** 2)
                       + 0.55 * math.exp(-((hz - 1550) / 400) ** 2)
                       + 0.24 * math.exp(-((hz - 2350) / 500) ** 2))
            voice += formant * math.sin(phase * harmonic + phases[harmonic - 1]) / harmonic ** 0.35
        noise = rng.uniform(-1.0, 1.0)
        low += 0.22 * (noise - low)
        high += 0.48 * (noise - high)
        rasp = high - low
        envelope = min(1.0, u / 0.09) * min(1.0, (1.0 - u) / 0.32) ** 1.4
        pulse = 0.78 + 0.22 * math.sin(math.tau * 31 * t + 0.8 * math.sin(t * 83))
        samples.append(envelope * (voice * pulse + 0.38 * rasp))
    return samples


def main() -> None:
    samples = call(0.32, 380, 31) + [0.0] * round(0.16 * RATE) + call(0.40, 355, 47)
    peak = max(abs(x) for x in samples)
    pcm = [round(x / peak * 0.72 * 32767) for x in samples]
    OUT.parent.mkdir(parents=True, exist_ok=True)
    with wave.open(str(OUT), "wb") as audio:
        audio.setparams((1, 2, RATE, 0, "NONE", "not compressed"))
        audio.writeframes(struct.pack(f"<{len(pcm)}h", *pcm))
    print(f"FANTASI_CROW=OK ({len(pcm) / RATE:.2f}s, peak 0.72)")


if __name__ == "__main__":
    main()
