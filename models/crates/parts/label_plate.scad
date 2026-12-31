// HomeRacker - Crate Label Plate
// Detachable label for a crate's label slits. Print it as it lies, face down.

include <../lib/label.scad>

/* [Label] */
// the widest plate for each kind of field on a Gridfinity crate
width = 28.2;  // [28.2:S - 28.2mm, 49.2:M - 49.2mm, 64.6:L - 64.6mm, 106.6:XL - 106.6mm]
// other width in mm, at least 19 (0 = use the one above)
custom_width = 0;  // [0:0.2:310]
// inlaid flush into the face
text = "M3 x 10";
// text size in mm, longer text gets smaller until it fits
text_size = 5;  // [3:0.5:16]
// Orbitron for headings, Source Code Pro for details
font = "Orbitron";  // [Orbitron, Source Code Pro]

/* [Debug Parameters] */
debug_colors = false;  // [false,true]

/* [Hidden] */
$fn = 100;

crate_label_plate(custom_width > 0 ? custom_width : width, text, text_size, font == "Orbitron" ? KL_FONT_HEADING : KL_FONT_BODY, debug_colors = debug_colors, anchor = FRONT, orient = FRONT);
