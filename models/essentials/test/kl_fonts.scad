// Asserts that both fonts are installed, then renders a sample of each.

include <../lib/kl_fonts.scad>

heading = fontmetrics(font = KL_FONT_HEADING).font;
body = fontmetrics(font = KL_FONT_BODY).font;
assert(heading.family == "Orbitron" && heading.style == "Black", "heading font is missing");
assert(body.family == "Source Code Pro" && body.style == "Medium", "body font is missing");

linear_extrude(1) {
  text("HEADING", font = KL_FONT_HEADING);
  translate([0, -14]) text("Body text", font = KL_FONT_BODY);
}
