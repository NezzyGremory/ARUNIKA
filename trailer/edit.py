"""Cuts the takes in footage/ together with their transitions and the soundtrack into
trailer/ARUNIKA_trailer.mp4 (1920x1080, 60 fps, H.264 + AAC)."""
import subprocess
from pathlib import Path

from edit_lib import take_start
from timeline import CUT, starts

HERE = Path(__file__).parent
FOOTAGE = HERE / "footage"
OUT = HERE / "ARUNIKA_trailer.mp4"
FPS = 60
# The night forest is lifted a little so that it still reads on a small screen.
GRADE = {"hutan": "eq=gamma=1.3:saturation=1.08,", "hutan_dekat": "eq=gamma=1.3:saturation=1.08,"}


inputs, filters = [], []
for i, (shot, secs, skip, _kind, _blend) in enumerate(CUT):
    begin = take_start(shot) + int(skip * FPS)
    inputs += ["-i", str(FOOTAGE / (shot + ".avi"))]
    filters.append(f"[{i}:v]trim=start_frame={begin}:end_frame={begin + round(secs * FPS)},setpts=PTS-STARTPTS,"
                   f"fps={FPS},scale=1920:1080:flags=neighbor,setsar=1,{GRADE.get(shot, '')}format=yuv420p[c{i}]")

at, length = starts()
last = "c0"
for i, (shot, _secs, _skip, kind, blend) in enumerate(CUT[1:], start=1):
    filters.append(f"[{last}][c{i}]xfade=transition={kind}:duration={blend}:offset={at[shot]:.3f}[x{i}]")
    last = f"x{i}"
filters.append(f"[{last}]fade=t=out:st={length - 1.0:.3f}:d=1.0[v]")

subprocess.run(["ffmpeg", "-v", "error", "-y", *inputs, "-i", str(HERE / "audio" / "soundtrack.wav"),
                "-filter_complex", ";".join(filters), "-map", "[v]", "-map", f"{len(CUT)}:a",
                "-c:v", "libx264", "-preset", "slow", "-crf", "17", "-pix_fmt", "yuv420p", "-r", str(FPS),
                "-c:a", "aac", "-b:a", "256k", "-shortest", "-movflags", "+faststart", str(OUT)], check=True)
print("wrote", OUT, "%.1f s" % length)
