// 3D-printable case for the Extron Composite Adapter.
//
// Two shells split at the top surface of the PCB. The board drops into the
// bottom shell and rests on ledges along its two short (connector-free)
// edges; walls in the top shell clamp those same strips from above, and
// blocks beside those walls hang past the board's ends to stop it sliding.
// Four M3 screws pass through the top shell into heat-set inserts in the
// bottom shell. The bottom shell has ears for screwing the case to a
// surface.
//
// Render a part with: openscad -D 'part="bottom"' -o bottom.stl case.scad
//   part = "bottom"   bottom shell, print orientation
//          "top"      top shell, print orientation (roof on the bed)
//          "assembly" both shells with the board and connector envelopes
//          "exploded" as assembly, shells pulled apart
//          "shells"   both shells assembled, without the board
//          "check"    intersection of the case with the board,
//                     connectors and J3's mating plug; must render empty
//          "installed" like "check", but for exported STLs (bottom_stl,
//                     top_stl) put back in their installed positions;
//                     must render empty
//
// Coordinates: X/Y match the PCB with the origin at its lower-left corner as
// seen from the top (KiCad x - 104.14, 114.3 - KiCad y). Z = 0 is the
// underside of the case. All dimensions in mm.

part = "assembly";
bottom_stl = "";
top_stl = "";

/* [Fit] */
clr        = 0.3;   // gap between board edge and walls
notch_clr  = 0.4;   // extra clearance around connector openings

/* [Shell] */
wall       = 2.0;
floor_t    = 2.0;
roof_t     = 2.0;
under      = 4.0;   // space below the PCB for leads (longest is ~2.9 mm)
above      = 21.0;  // space above the PCB (J2 housing reaches 19.0 mm)
end_zone   = 8.0;   // space past each short board edge for the screw bosses
corner_r   = 2.0;

/* [Board clamp] */
// Bare strips along the short edges that the ledges and clamp walls touch.
strip_lo   = 1.2;   // Y 0 .. 1.2 (J3 starts at Y 1.41)
strip_hi   = 1.3;   // Y 62.2 .. 63.5 (J1 courtyard ends at Y 61.58)
// Blocks in the top shell, outside the clamp walls, that reach from the
// roof down past the board's short edges to the bottom of the board, so
// it can't slide along its length. They fit between the bottom shell's
// screw bosses, so the bottom shell needs no change.
stop_t     = 3.0;   // thickness along the board
stop_clr   = 0.5;   // gap to the bottom shell's screw bosses

/* [Fasteners] */
boss_d     = 8.0;
insert_d   = 4.0;   // M3 heat-set insert hole (use ~2.6 to self-tap)
insert_h   = 6.0;
boss_gap   = 1.5;   // top shell bosses stop short of the joint, leaving
                    // room for plastic pushed up around the inserts
boss_relief_d = 7.0; // that room also reaches into the end walls
screw_d    = 3.4;   // M3 clearance
head_d     = 6.5;   // M3 socket head counterbore
head_h     = 3.5;
ear_len    = 10.0;
ear_t      = 3.0;
ear_hole_d = 4.5;   // #8 / M4 mounting screws

$fn = 48;

// ---------------------------------------------------------------- board ----
pcb_w = 43.18;
pcb_l = 63.5;
pcb_t = 1.6;

z_pcb_bot = floor_t + under;
z_pcb_top = z_pcb_bot + pcb_t;
z_split   = z_pcb_top;
z_roof    = z_pcb_top + above;
z_top     = z_roof + roof_t;

// Case outline
x0 = -clr - wall;
x1 = pcb_w + clr + wall;
y0 = -clr - end_zone - wall;
y1 = pcb_l + clr + end_zone + wall;

boss_x = [x0 + wall + boss_d / 2 + 1, x1 - wall - boss_d / 2 - 1];
// bosses sink 1 mm into the end walls and stay clear of the board ledges
boss_y = [y0 + wall + boss_d / 2 - 1, y1 - wall - boss_d / 2 + 1];

// ----------------------------------------------------------- connectors ---
// Envelopes from the manufacturer drawings, heights above the PCB top.

// J1: Amphenol L77HDE15SD1CH4F, HD-15 with #4-40 screwlocks, flange at the
// left board edge. D shell and hex standoffs protrude 6.05 mm.
j1_y = 45.555;      // centre
j1_zc = 6.5;        // shell/standoff centre height
j1_notch = [29.6, 61.5, 11.0];   // y_min, y_max, height of wall opening

// J2: CUI RCJ-32234 triple RCA (red R, white L, yellow video), housing
// front flush with the right board edge.
j2_y = [6.015, 51.015];
j2_h = 19.0;
j2_depth = 11.0;
j2_jack_y = [13.515, 28.515, 43.515];
j2_jack_z = 8.0;
j2_collar_d = 11.2;
j2_collar_l = 1.3;
j2_barrel_d = 8.3;
j2_barrel_l = 8.5;
j2_slot_w = 13.5;

// J3: TE 284512-5 header, face flush with the left board edge.
j3_y = [2.54, 22.34];
j3_h = 7.3;

// J3's mating plug, TE 284506-5 (customer drawing C-284506): 17.5 wide,
// 11.1 tall, 15.5 long including the 6.6 mm nose that enters the header.
// The nose is centred on the header contacts, 3.0 mm above the PCB, so
// the plug body reaches 3.2 mm below the PCB top, past the bottom shell's
// wall, which is cut away beneath it.
j3_plug_y = [12.44 - 17.5 / 2, 12.44 + 17.5 / 2];
j3_plug_z = [-3.2, 7.9];    // relative to the PCB top
j3_plug_l = 8.9;            // body length outside the header

// Opening for the plug body: y_min, y_max, height above the PCB top
j3_notch = [j3_plug_y[0] - notch_clr, j3_plug_y[1] + notch_clr,
            j3_plug_z[1] + notch_clr];


module rounded_box(xa, xb, ya, yb, za, zb, r = corner_r) {
    hull() for (x = [xa + r, xb - r], y = [ya + r, yb - r])
        translate([x, y, za]) cylinder(r = r, h = zb - za);
}

module box(xa, xb, ya, yb, za, zb) {
    translate([xa, ya, za]) cube([xb - xa, yb - ya, zb - za]);
}

module board() {
    color("darkgreen") board_only();
}

module board_only(e = 0) {
    box(e, pcb_w - e, e, pcb_l - e, z_pcb_bot + e, z_pcb_top - e);
}

module connectors() {
    z = z_pcb_top;
    color("dimgray") {
        // J1 body behind the flange, flange, D shell, standoffs
        box(-0.05, 16.1, 30.1, 61.01, z, z + 12.55);
        hull() {
            translate([-6.05, j1_y - 16.33 / 2, z + j1_zc + 3.95 - 0.01])
                cube([6.05, 16.33, 0.01]);
            translate([-6.05, j1_y - 14.0 / 2, z + j1_zc - 3.95])
                cube([6.05, 14.0, 0.01]);
        }
        for (dy = [-12.495, 12.495])
            translate([-6.05, j1_y + dy, z + j1_zc]) rotate([0, 90, 0])
                cylinder(d = 5.5, h = 6.05, $fn = 6);
        // J3
        box(0, 10.3, j3_y[0], j3_y[1], z, z + j3_h);
        // J2 housing, collars, barrels
        box(pcb_w - j2_depth, pcb_w, j2_y[0], j2_y[1], z, z + j2_h);
        for (y = j2_jack_y) translate([pcb_w, y, z + j2_jack_z])
            rotate([0, 90, 0]) {
                cylinder(d = j2_collar_d, h = j2_collar_l);
                cylinder(d = j2_barrel_d, h = j2_barrel_l);
            }
    }
}

// Mating plugs, for the collision check only.
module plugs() {
    z = z_pcb_top;
    color("green") box(-j3_plug_l, 0, j3_plug_y[0], j3_plug_y[1],
                       z + j3_plug_z[0], z + j3_plug_z[1]);
}

// --------------------------------------------------------------- shells ----
module bottom_shell() {
    difference() {
        union() {
            difference() {
                rounded_box(x0, x1, y0, y1, 0, z_split);
                box(x0 + wall, x1 - wall, y0 + wall, y1 - wall, floor_t, z_split + 1);
            }
            // board ledges along the short edges
            box(x0, x1, -clr, strip_lo, 0, z_pcb_bot);
            box(x0, x1, pcb_l - strip_hi, pcb_l + clr, 0, z_pcb_bot);
            // support post under the middle of the board (clear of leads)
            translate([22, 30, 0]) cylinder(d = 5, h = z_pcb_bot);
            // screw bosses
            for (x = boss_x, y = boss_y)
                translate([x, y, 0]) cylinder(d = boss_d, h = z_split);
            // mounting ears
            for (e = [[y0 - ear_len, y0 + wall], [y1 - wall, y1 + ear_len]])
                rounded_box(x0, x1, e[0], e[1], 0, ear_t);
        }
        // board pocket between the ledges (keeps the walls clear of the PCB)
        box(-clr, pcb_w + clr, -clr, pcb_l + clr, z_pcb_bot, z_split + 1);
        // left wall below J3's mating plug
        box(x0 - 1, -clr + 0.01, j3_notch[0], j3_notch[1],
            z_pcb_top + j3_plug_z[0] - notch_clr, z_split + 1);
        // insert holes
        for (x = boss_x, y = boss_y)
            translate([x, y, z_split - insert_h]) cylinder(d = insert_d, h = insert_h + 1);
        // ear holes
        for (y = [y0 - ear_len / 2, y1 + ear_len / 2], x = [x0 + 9, x1 - 9])
            translate([x, y, -1]) cylinder(d = ear_hole_d, h = ear_t + 2);
    }
}

module top_shell() {
    zb = z_split;
    difference() {
        union() {
            difference() {
                rounded_box(x0, x1, y0, y1, zb, z_top);
                box(x0 + wall, x1 - wall, y0 + wall, y1 - wall, zb - 1, z_roof);
            }
            // clamp walls pressing on the board's short-edge strips
            box(x0, x1, -clr, strip_lo, zb, z_top);
            box(x0, x1, pcb_l - strip_hi, pcb_l + clr, zb, z_top);
            // end stops past the board's short edges
            for (y = [-clr - stop_t, pcb_l + clr])
                box(boss_x[0] + boss_d / 2 + stop_clr,
                    boss_x[1] - boss_d / 2 - stop_clr,
                    y, y + stop_t, z_pcb_bot, z_top);
            // screw bosses, stopping short of the bottom shell's bosses
            for (x = boss_x, y = boss_y)
                translate([x, y, zb + boss_gap])
                    cylinder(d = boss_d, h = z_top - zb - boss_gap);
        }
        // screw clearance, insert relief and head counterbores
        for (x = boss_x, y = boss_y) translate([x, y, 0]) {
            translate([0, 0, zb - 1]) cylinder(d = screw_d, h = z_top);
            translate([0, 0, zb - 1]) cylinder(d = boss_relief_d, h = boss_gap + 1);
            translate([0, 0, z_top - head_h]) cylinder(d = head_d, h = head_h + 1);
        }
        connector_openings();
    }
}

// Openings in the top shell's long walls, open at the bottom so the shell
// can be lowered over connectors that protrude through the walls.
module connector_openings() {
    z = z_split - 1;
    zt = z_pcb_top;
    // left wall: J1, J3
    box(x0 - 1, 0.5, j1_notch[0], j1_notch[1], z, zt + j1_notch[2]);
    box(x0 - 1, 0.5, j3_notch[0], j3_notch[1], z, zt + j3_notch[2]);
    // right wall: J2 jacks, U-shaped slots
    for (y = j2_jack_y) {
        box(pcb_w - 0.5, x1 + 1, y - j2_slot_w / 2, y + j2_slot_w / 2, z, zt + j2_jack_z);
        translate([pcb_w - 0.5, y, zt + j2_jack_z]) rotate([0, 90, 0])
            cylinder(d = j2_slot_w, h = x1 - pcb_w + 2);
    }
}

// Turns the top shell over for printing (roof on the bed). This is a
// rotation, not a mirror, so the printed part is the shell itself; applying
// it twice returns the original position.
module print_flip() {
    translate([0, y0 + y1, z_top]) rotate([180, 0, 0]) children();
}

// ----------------------------------------------------------------- parts ---
if (part == "bottom") {
    bottom_shell();
} else if (part == "top") {
    print_flip() top_shell();
} else if (part == "assembly" || part == "exploded") {
    lift = part == "exploded" ? 30 : 0;
    color("lightsteelblue") bottom_shell();
    translate([0, 0, lift / 2]) { board(); connectors(); }
    translate([0, 0, lift]) color("lightsteelblue", 0.6) top_shell();
} else if (part == "shells") {
    color("lightsteelblue") { bottom_shell(); top_shell(); }
} else if (part == "installed") {
    intersection() {
        union() { import(bottom_stl); print_flip() import(top_stl); }
        union() { board_only(0.01); connectors(); plugs(); }
    }
} else if (part == "check") {
    // Shrink the board slightly so its intended contact with the ledges
    // and clamp walls doesn't count as a collision.
    intersection() {
        union() { bottom_shell(); top_shell(); }
        union() {
            board_only(0.01);
            connectors();
            plugs();
        }
    }
}
