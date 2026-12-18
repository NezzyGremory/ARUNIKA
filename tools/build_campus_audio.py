"""Synthesises the sound of Raka's phone alarm, made here.

    python tools/build_campus_audio.py
"""
import numpy as np

import build_audio as kit
from build_audio import RATE, add, save, t

kit.OUT = kit.OUT.parent / "uniru"
kit.OUT.mkdir(parents=True, exist_ok=True)


def alarm():
    """Four short beeps and a breath, made to be played round and round."""
    track = np.zeros(int(1.2 * RATE))
    for i in range(4):
        x = t(0.09)
        beep = (np.sin(2 * np.pi * 1480 * x) + 0.3 * np.sin(2 * np.pi * 2960 * x))
        add(track, beep * np.minimum(1, x * 200) * np.minimum(1, (0.09 - x) * 200), i * 0.14, 0.5)
    save("alarm", track, 0.5)


if __name__ == "__main__":
    alarm()
