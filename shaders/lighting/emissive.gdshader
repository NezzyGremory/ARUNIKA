shader_type canvas_item;
render_mode unshaded;
// Something that gives off its own light: a flame, lamp glass, a lit window, a spirit's glow.
// The environment director darkens the whole world with the ambient colour; this undoes that
// for the pixels that glow, so they keep their own colour at night and the screen shader's
// bloom picks them up. Lights do not touch it. "ambient" and "emissive" are set by the
// director from the area's profile.

#include "res://shaders/lighting/emissive.gdshaderinc"
