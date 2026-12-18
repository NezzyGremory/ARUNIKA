"""Where each take becomes usable, as capture.gd reported it."""
from pathlib import Path

FOOTAGE = Path(__file__).parent / "footage"


def take_start(shot):
    for line in (FOOTAGE / (shot + ".log")).read_text(errors="ignore").splitlines():
        if line.startswith("START "):
            return int(line.split()[1])
    raise SystemExit("no take for " + shot)
