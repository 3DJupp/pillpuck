// pillpuck: parametric NFC base or cap for round pill bottles
// https://github.com/3DJupp/pillpuck
// License: CC BY-NC-SA 4.0, 3DJupp

/* [Bottle] */
// Outer diameter of the bottle (or of its lid in cap mode), measure it!
bottle_diameter = 40; // [15:0.1:120]
// Gap all around, raise it if the fit is too tight
clearance = 0.3; // [0:0.05:1.5]
// Mode: base = bottle stands in it, cap = slips over the lid
mode = "base"; // [base, cap]

/* [Body] */
// Height of the side wall above the floor
rim_height = 12; // [4:0.5:40]
// Side wall thickness
wall = 2.4; // [1.2:0.2:5]
// Floor thickness (must hold the NFC pocket)
floor_thickness = 2.4; // [1.2:0.2:5]
// Edge chamfer
chamfer = 0.8; // [0:0.1:2]

/* [NFC tag] */
// Tag diameter (NTAG213/215 stickers are usually 25 mm)
nfc_diameter = 25; // [10:0.5:50]
// Tag thickness incl. some room
nfc_depth = 0.6; // [0.2:0.1:2]
// open = pocket in the floor, covered by the bottle; embedded = closed, insert during a print pause
nfc_mount = "open"; // [open, embedded]
// Material below an embedded tag
nfc_bottom_skin = 0.6; // [0.4:0.2:2]

/* [Label] */
// Text on the side wall, leave empty for none
label = "Taken?";
// Symbol on the side wall
icon = "capsule"; // [capsule, pill, none]
// Font size on the side wall (0 = automatic)
text_size = 0; // [0:0.5:20]
font = "Liberation Sans:style=Bold";
// raised or engraved
label_style = "raised"; // [raised, engraved]
// Depth/height of label and symbol
label_depth = 0.6; // [0.3:0.1:1.5]
// Also put the symbol on the visible top (cap mode only)
cap_top_icon = true;

/* [Hidden] */
$fn = 128;
eps = 0.01;

inner_r = bottle_diameter / 2 + clearance;
outer_r = inner_r + wall;
total_h = floor_thickness + rim_height;
ts      = text_size > 0 ? text_size : min(rim_height * 0.45, 8);
// in cap mode the part is used upside down, so the side label is flipped
flip    = mode == "cap";

assert(nfc_diameter < inner_r * 2, "NFC tag is larger than the bottle opening");
assert(nfc_mount == "open" || floor_thickness >= nfc_bottom_skin + nfc_depth + 0.4,
       "Floor too thin for an embedded tag, raise floor_thickness");

// ---------- 2D symbols ----------
module capsule2d(l) {
    w = l * 0.42;
    difference() {
        hull() {
            translate([-(l - w) / 2, 0]) circle(d = w);
            translate([ (l - w) / 2, 0]) circle(d = w);
        }
        // split line in the middle
        square([l * 0.06, w * 1.2], center = true);
    }
}

module pill2d(d) {
    difference() {
        circle(d = d);
        square([d * 0.62, d * 0.1], center = true);
    }
}

module icon2d(sz) {
    rotate(icon == "capsule" ? 30 : 0)
    if (icon == "capsule") capsule2d(sz * 1.5);
    else if (icon == "pill") pill2d(sz * 1.05);
}

// ---------- side wall decoration ----------
// arc length per character, rough but works for sans fonts
char_arc = ts * 0.72;
gap_arc  = ts * 1.0;
icon_arc = icon == "none" ? 0 : ts * 1.6;
n        = len(label);
span     = n * char_arc + (n > 0 && icon != "none" ? gap_arc : 0) + icon_arc;
deg      = 180 / (PI * outer_r);  // degrees per mm of arc
z_mid    = floor_thickness + rim_height / 2;

// place a 2D child upright on the outer surface at angle a
module on_wall(a, depth) {
    rotate([0, 0, a - 90]) // label faces -Y (front view)
    translate([outer_r - (label_style == "engraved" ? depth : 0.05), 0, z_mid])
    rotate([90, 0, 90])
    rotate([0, 0, flip ? 180 : 0])
    linear_extrude(depth + 0.05) children();
}

module side_decor(depth) {
    // text runs clockwise seen from outside, centered on angle 0
    dir   = flip ? -1 : 1;
    start = -dir * span / 2;
    for (i = [0 : n - 1])
        on_wall((start + dir * (i + 0.5) * char_arc) * deg, depth)
            text(label[i], size = ts, font = font, halign = "center", valign = "center");
    if (icon != "none")
        on_wall((start + dir * (n * char_arc + (n > 0 ? gap_arc : 0) + icon_arc / 2)) * deg, depth)
            icon2d(ts);
}

// ---------- body ----------
module body() {
    rotate_extrude()
    polygon([
        [0, 0],
        [outer_r - chamfer, 0],
        [outer_r, chamfer],
        [outer_r, total_h - chamfer],
        [outer_r - chamfer, total_h],
        [inner_r + chamfer * 0.5, total_h],
        [inner_r, total_h - chamfer * 0.5],
        [inner_r, floor_thickness],
        [0, floor_thickness]
    ]);
}

module nfc_pocket() {
    r = nfc_diameter / 2 + 0.3;
    if (nfc_mount == "open")
        translate([0, 0, floor_thickness - nfc_depth]) cylinder(r = r, h = nfc_depth + eps);
    else
        translate([0, 0, nfc_bottom_skin]) cylinder(r = r, h = nfc_depth);
}

// visible top in cap mode = underside of the floor (z = 0, on the bed),
// always engraved so the part still prints flat
module cap_top() {
    if (flip && cap_top_icon && icon != "none") {
        s = min(nfc_diameter, inner_r * 1.6) * 0.45;
        translate([0, 0, -eps])
        mirror([1, 0, 0])
        linear_extrude(label_depth + eps) icon2d(s);
    }
}

module pillpuck() {
    if (label_style == "raised") {
        difference() {
            union() { body(); side_decor(label_depth); }
            nfc_pocket();
            cap_top();
        }
    } else {
        difference() {
            body();
            nfc_pocket();
            side_decor(label_depth);
            cap_top();
        }
    }
}

pillpuck();
