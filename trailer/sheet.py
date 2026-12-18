"""A contact sheet of the takes: three moments of every shot, one row each."""
import subprocess
from pathlib import Path

from PIL import Image, ImageDraw

from edit_lib import take_start
from timeline import CUT

HERE = Path(__file__).parent
sheet = Image.new("RGB", (1440, 270 * len(CUT)))
for row, (shot, secs, skip, _kind, _blend) in enumerate(CUT):
    for col, share in enumerate((0.15, 0.55, 0.92)):
        frame = take_start(shot) + int((skip + secs * share) * 60)
        png = HERE / "footage" / "frame.png"
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-ss", f"{frame / 60:.3f}", "-i",
                        str(HERE / "footage" / (shot + ".avi")), "-frames:v", "1", "-vf", "scale=480:270", str(png)],
                       check=True)
        sheet.paste(Image.open(png).convert("RGB"), (col * 480, row * 270))
    ImageDraw.Draw(sheet).text((4, row * 270 + 2), shot, fill=(255, 255, 0))
sheet.crop((0, 0, 1440, 270 * 9)).save(HERE / "footage" / "sheet1.png")
sheet.crop((0, 270 * 9, 1440, 270 * 18)).save(HERE / "footage" / "sheet2.png")
