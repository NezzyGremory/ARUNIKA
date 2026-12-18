"""The cut: what plays, for how long, and how each take comes in. Shared by edit.py and score.py."""

# [shot, seconds used, seconds skipped at the head of the take, transition, its length]
CUT = [
    ["godot", 3.2, 0.0, None, 0.0],
    ["studio", 4.4, 0.0, "fadeblack", 0.5],
    ["sawah", 4.2, 0.0, "fadeblack", 0.8],
    ["gunung", 3.6, 0.0, "fade", 0.7],
    ["kabut", 3.2, 0.0, "fade", 0.7],
    ["desa", 3.6, 0.0, "fade", 0.5],
    ["desa_dekat", 2.6, 0.0, "fade", 0.3],
    ["kampus", 3.6, 0.0, "fade", 0.7],
    ["kota_hujan", 4.2, 0.0, "fade", 0.5],
    ["senja", 3.6, 0.0, "fade", 0.7],
    ["hutan", 4.2, 0.0, "fadeblack", 0.8],
    ["hutan_dekat", 3.0, 0.0, "fade", 0.5],
    ["kastil", 4.2, 0.0, "fadeblack", 0.8],
    ["raka_dekat", 2.2, 0.0, "fade", 0.3],
    ["murkala", 4.8, 0.0, "fade", 0.3],
    ["duel", 4.0, 0.0, "fade", 0.15],
    ["jurus", 3.3, 0.0, "fade", 0.15],
    ["judul", 11.0, 0.0, "fadeblack", 0.6],
]


def starts():
    """shot -> the second of the film at which it begins to appear, and the film's length."""
    at, end = {}, 0.0
    for shot, secs, _skip, _kind, blend in CUT:
        begin = max(end - blend, 0.0)
        at[shot] = begin
        end = begin + secs
    return at, end
