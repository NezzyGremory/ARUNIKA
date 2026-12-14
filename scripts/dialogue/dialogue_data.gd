class_name DialogueData
extends Resource
## A written conversation. Each line is "who | mood | text"; mood may be empty. "pause | 0.6"
## is a silence in seconds, and "cue | name" tells the scene that something happens here.

@export_multiline var lines: PackedStringArray = []


## The parts of line i, without the spaces around them.
func parts(i: int) -> PackedStringArray:
	var cut := lines[i].split("|", true, 2)
	for n in cut.size():
		cut[n] = cut[n].strip_edges()
	return cut
