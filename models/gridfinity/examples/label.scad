// Gridfinity example: label plates without and with magnet notches
include <../lib/label.scad>

$fs = 0.4;
$fa = 2;

label_plate(units = 2, text = "M3 Screws");
back(30) label_plate(units = 2, text = "M3 Screws", magnets = true);
