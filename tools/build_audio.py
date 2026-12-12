"""Synthesises the station's sounds and music, all original and made here.
The train arriving and departing are recordings instead: see assets/audio/station/README.md.

    python tools/build_audio.py

Writes 16-bit mono WAV files to assets/audio/station/.
"""
import wave
from pathlib import Path

import numpy as np

RATE = 22050
OUT = Path(__file__).resolve().parents[1] / "assets" / "audio" / "station"
rng = np.random.default_rng(7)


def t(seconds):
    return np.arange(int(seconds * RATE)) / RATE


def noise(seconds):
    return rng.uniform(-1, 1, int(seconds * RATE))


def band(signal, low, high):
    """Keeps the frequencies between low and high. Circular, so loops stay seamless."""
    spectrum = np.fft.rfft(signal)
    f = np.fft.rfftfreq(len(signal), 1 / RATE)
    gain = 1 / (1 + (low / np.maximum(f, 1)) ** 4) / (1 + (f / high) ** 4)
    out = np.fft.irfft(spectrum * gain, len(signal))
    return out / (np.abs(out).max() + 1e-9)


def add(track, sound, at, gain=1.0):
    """Mixes a sound in at a time in seconds, wrapping past the end."""
    start = int(at * RATE)
    index = (start + np.arange(len(sound))) % len(track)
    np.add.at(track, index, sound * gain)


def save(name, signal, peak=0.85):
    """signal is mono, or two columns for stereo."""
    signal = signal / (np.abs(signal).max() + 1e-9) * peak
    channels = 1 if signal.ndim == 1 else signal.shape[1]
    with wave.open(str(OUT / f"{name}.wav"), "wb") as file:
        file.setnchannels(channels)
        file.setsampwidth(2)
        file.setframerate(RATE)
        file.writeframes((signal * 32767).astype("<i2").tobytes())
    print("made", name, f"{len(signal) / RATE:.1f}s")


def pluck(freq, seconds=1.2, bright=0.5):
    x = t(seconds)
    tone = np.sin(2 * np.pi * freq * x) + bright * np.sin(4 * np.pi * freq * x) * np.exp(-x * 6) \
        + 0.25 * np.sin(6 * np.pi * freq * x) * np.exp(-x * 9)
    return tone * np.exp(-x * 4.0) * np.minimum(1, x * 300)


def bell(freq, seconds=2.0):
    """A soft metal bar, a little like a gamelan saron."""
    x = t(seconds)
    tone = sum(g * np.sin(2 * np.pi * freq * r * x) * np.exp(-x * d)
               for r, g, d in ((1, 1.0, 2.2), (2.76, 0.35, 4.5), (5.4, 0.15, 8)))
    return tone * np.minimum(1, x * 400)


def note(semitones_from_a4):
    return 440 * 2 ** (semitones_from_a4 / 12)


def piano(freq, seconds=3.2, touch=1.0):
    """A soft felt piano: slightly stretched partials that fade at different speeds."""
    x = t(seconds)
    tone = np.zeros_like(x)
    for n, gain in enumerate((1.0, 0.45, 0.22, 0.11, 0.06), start=1):
        partial = freq * n * np.sqrt(1 + 0.0004 * n * n)
        tone += gain * np.sin(2 * np.pi * partial * x) * np.exp(-x * (1.1 + 0.7 * n))
    return tone * np.minimum(1, x * 180) * np.minimum(1, (seconds - x) * 6) * touch


def pad(freq, seconds):
    """Warm strings: two voices a hair apart, swelling in and out."""
    x = t(seconds)
    tone = sum(np.sin(2 * np.pi * freq * d * x) + 0.2 * np.sin(4 * np.pi * freq * d * x) for d in (0.997, 1.003))
    return tone * np.sin(np.pi * x / seconds) ** 0.8


def reverb(track, seconds=2.2, wet=0.32, seed=1):
    """A room around the sound. Circular, so the loop has no seam."""
    x = t(seconds)
    room = np.random.default_rng(seed).uniform(-1, 1, len(x)) * np.exp(-x * 3.2)
    room = band(room, 200, 4000)
    room /= np.sqrt((room ** 2).sum())
    padded = np.zeros(len(track))
    padded[:len(room)] = room
    return track * (1 - wet) + np.fft.irfft(np.fft.rfft(track) * np.fft.rfft(padded), len(track)) * wet


def music():
    """"Sore di Arunika": an original slow waltz-like piece in F major, two sections."""
    beat = 60 / 72
    # Root (bass) and chord tones, in semitones from A4. One chord a bar.
    f9 = (-28, (-16, -9, -5, -2))
    dm7 = (-31, (-19, -12, -9, -4))
    bb = (-35, (-23, -16, -11, -7))
    c = (-33, (-21, -14, -11, -9))
    am7 = (-24, (-24, -17, -14, -12))
    gm7 = (-26, (-26, -19, -16, -12))
    bars = [f9, am7, bb, c, dm7, am7, bb, c, bb, c, am7, dm7, gm7, c, f9, f9]
    # (beat, semitones from A4, length in beats)
    melody = [
        (0, 3, 1.5), (1.5, 0, .5), (2, -2, 2), (4, 0, 1.5), (5.5, 3, .5), (6, 7, 2),
        (8, 8, 1.5), (9.5, 7, .5), (10, 3, 2), (12, 5, 3), (15, 3, 1),
        (16, 0, 1.5), (17.5, 3, .5), (18, 8, 2), (20, 7, 1.5), (21.5, 3, .5), (22, 0, 2),
        (24, 1, 1.5), (25.5, 3, .5), (26, 5, 2), (28, 7, 4),
        (32, 8, 1), (33, 10, 1), (34, 12, 2), (36, 10, 1.5), (37.5, 8, .5), (38, 7, 2),
        (40, 7, 1), (41, 3, 1), (42, 7, 2), (44, 8, 1.5), (45.5, 7, .5), (46, 5, 2),
        (48, 5, 1), (49, 8, 1), (50, 10, 2), (52, 7, 1.5), (53.5, 5, .5), (54, 3, 2),
        (56, 3, 2), (58, -2, 2), (60, -4, 4),
    ]
    length = int(len(bars) * 4 * beat * RATE)
    left, right = np.zeros(length), np.zeros(length)

    def place(sound, at, gain, pan=0.0):
        add(left, sound, at, gain * (1 - pan))
        add(right, sound, at, gain * (1 + pan))

    for bar, (root, chord) in enumerate(bars):
        start = bar * 4 * beat
        place(pad(note(root), 4.4 * beat), start, 0.075)
        for i, step in enumerate(chord[1:]):
            place(pad(note(step), 4.6 * beat), start, 0.028, (i - 1) * 0.5)
        # A gentle broken chord under the tune.
        for i, index in enumerate((0, 1, 2, 3, 2, 1, 2, 1)):
            place(piano(note(chord[index]), 2.0, 0.8 if i else 1.0), start + i * beat / 2, 0.11, -0.3)
        place(piano(note(root), 3.0), start, 0.16)
    for when, step, beats in melody:
        sing = max(1.6, beats * beat + 1.4)
        place(piano(note(step), sing), when * beat + 0.012, 0.3, 0.15)
        place(bell(note(step + 12), 1.8), when * beat + 0.012, 0.028, 0.45)
    save("music", np.column_stack([reverb(left, seed=1), reverb(right, seed=2)]), 0.75)


def ambience():
    """A platform: a distant murmur, a sea breeze and now and then a bird."""
    seconds = 16
    x = t(seconds)
    murmur = band(noise(seconds), 180, 700) * (0.6 + 0.25 * np.sin(2 * np.pi * x * 3 / seconds)
                                               + 0.15 * np.sin(2 * np.pi * x * 11 / seconds))
    breeze = band(noise(seconds), 60, 260) * (0.5 + 0.4 * np.sin(2 * np.pi * x * 2 / seconds))
    track = murmur * 0.5 + breeze * 0.45
    for when in (1.3, 4.8, 5.3, 9.9, 13.4):
        for chirp in range(3):
            y = t(0.09)
            sweep = np.sin(2 * np.pi * (3200 * y + 9000 * y * y)) * np.sin(np.pi * y / 0.09)
            add(track, sweep, when + chirp * 0.13, 0.12)
    save("ambience", track, 0.55)


def rain():
    seconds = 6
    track = band(noise(seconds), 900, 6000) * 0.55 + band(noise(seconds), 150, 900) * 0.25
    for _ in range(700):
        drop = band(noise(0.012), 1800, 7000) * np.exp(-t(0.012) * 500)
        add(track, drop, rng.uniform(0, seconds), rng.uniform(0.1, 0.55))
    save("rain", track, 0.75)


def door_sound():
    doors = np.zeros(int(1.4 * RATE))
    add(doors, band(noise(0.8), 2000, 9000) * np.exp(-t(0.8) * 4), 0.0, 0.5)
    add(doors, band(noise(0.25), 60, 500) * np.exp(-t(0.25) * 22), 0.75, 1.0)
    for i, step in enumerate((10, 6)):
        add(doors, bell(note(step), 0.5) * np.linspace(1, 0, len(t(0.5))), 0.05 + i * 0.2, 0.3)
    save("train_doors", doors, 0.7)


def announcement():
    """The station jingle, then a muffled voice through a horn speaker (no real words)."""
    track = np.zeros(int(3.8 * RATE))
    for i, step in enumerate((3, 7, 10, 15)):
        add(track, bell(note(step), 1.3), i * 0.28, 0.6)
    when = 1.7
    while when < 3.5:
        length = rng.uniform(0.09, 0.17)
        x = t(length)
        pitch = rng.uniform(165, 230)
        buzz = sum(np.sin(2 * np.pi * pitch * k * x) / k for k in range(1, 14))
        low = rng.uniform(350, 700)
        syllable = band(buzz, low, low * 2.6) * np.sin(np.pi * x / length)
        add(track, syllable, when, 0.3)
        when += length + rng.uniform(0.01, 0.07)
    save("announcement", track, 0.7)


def carriage():
    """Inside the moving train: a muffled rumble and the steady double knock of the rails."""
    seconds = 4.8
    track = band(noise(seconds), 30, 220) * 0.6
    for n in range(4):
        for offset, gain in ((0.0, 0.55), (0.17, 0.4)):
            x = t(0.14)
            knock = band(noise(0.14), 60, 600) * np.exp(-x * 38)
            add(track, knock, n * 1.2 + offset, gain)
    save("carriage", track, 0.6)


def squeak():
    x = t(0.5)
    tone = sum(np.sin(2 * np.pi * (2600 * x + 500 * np.sin(2 * np.pi * 9 * x) / (2 * np.pi * 9)) * k) / k for k in (1, 2))
    gate = (np.sin(2 * np.pi * 7 * x) > -0.2).astype(float)
    save("squeak", tone * gate * np.sin(np.pi * x / 0.5), 0.45)


def steps():
    """Four soft footfalls on stone: a round thud with a little grit, no two alike."""
    for n, (low, decay) in enumerate(((420, 48), (520, 55), (380, 44), (470, 60)), 1):
        x = t(0.16)
        thud = band(noise(0.16), 70, low) * np.exp(-x * decay)
        grit = band(noise(0.16), 1800, 4200) * np.exp(-((x - 0.012) * 90) ** 2) * 0.16
        save("step%d" % n, thud + grit, 0.5)


def meow():
    x = t(0.7)
    pitch = 620 + 260 * np.sin(np.pi * np.clip(x / 0.55, 0, 1)) - 180 * x
    phase = 2 * np.pi * np.cumsum(pitch) / RATE
    tone = np.sin(phase) + 0.5 * np.sin(2 * phase) + 0.25 * np.sin(3 * phase)
    save("meow", tone * np.sin(np.pi * x / 0.7) ** 1.5, 0.6)


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    music()
    ambience()
    rain()
    door_sound()
    announcement()
    meow()
    carriage()
    squeak()
    steps()
