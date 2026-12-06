// =========================================================================
// TRASH BAG ROLL HOLDER
// =========================================================================
// A wall-mounted tube that holds a roll of trash bags. The bags feed out
// through a narrow slot down the front, which widens near the top so you
// can grab the first bag. Pull a bag down and tear it off with one hand.
//
// Mount it with two screws through the flat back rail (drive them from
// inside the tube, through the front slot) or with double-sided tape.
//
// Prints upright (floor on the bed) with no supports. Every edge is
// rounded: the top rim and floor come from a rounded 2D profile, and the
// slot edges are "beads" of spheres hulled along the slot outline.
// =========================================================================

/* [Roll Size] */
// Diameter of your trash bag roll (mm)
roll_diameter = 70; // [30:1:150]

// Height of your trash bag roll, i.e. how wide the bags are folded (mm).
// The holder's inside is this tall.
roll_height = 160; // [40:1:300]

// Extra room around the roll, across the diameter (mm), so it drops in
// and spins freely.
roll_clearance = 2; // [0:0.5:10]

/* [Shell] */
// Wall thickness (mm). Also sets how round the rim and slot edges are.
wall_thickness = 2; // [1.2:0.1:4]

// Floor thickness (mm)
floor_thickness = 2; // [1.2:0.1:5]

// Hole in the floor to push the roll up and out (mm). 0 = no hole.
floor_hole_diameter = 15; // [0:1:40]

// Radius of the fillet where the floor meets the wall, inside (mm)
floor_fillet_radius = 2; // [0.5:0.5:10]

/* [Dispensing Slot] */
// Width of the slot the bags feed out of (mm)
slot_width = 7; // [3:0.5:20]

// Height of the bottom of the slot above the floor (mm)
slot_bottom_height = 6; // [2:1:50]

// Width of the slot opening at the very top (mm)
slot_top_width = 26; // [5:1:60]

// How far down from the top the slot starts to widen (mm)
slot_flare_height = 35; // [5:1:100]

/* [Wall Mount] */
// Width of the flat mounting rail on the back (mm)
mount_width = 30; // [10:1:60]

// How far the flat back sticks out past the round tube (mm)
mount_standoff = 3; // [1:0.5:10]

// Radius of the rounded edges on the mounting rail (mm)
mount_edge_radius = 1.5; // [0.5:0.25:4]

// Add screw holes? Turn off to mount with double-sided tape.
screw_holes = true;

// Screw shank hole diameter (mm)
screw_hole_diameter = 4; // [2:0.1:8]

// Screw head diameter, for the countersink inside the tube (mm)
screw_head_diameter = 8; // [3:0.1:14]

// Distance from the top and bottom of the holder to each screw hole (mm)
screw_inset = 20; // [8:1:60]

/* [Display] */
// What to render.
// - "print_layout": the holder as printed (export this as the STL)
// - "assembled": the holder with a see-through roll (preview only)
// - "cross_section": cut in half through the slot and screw holes
part = "print_layout"; // [print_layout, assembled, cross_section]

// Rendering resolution (number of fragments for circles)
$fn = 64; // [24:8:180]


// Everything below this header is hidden from the Customizer. Without it,
// any internal value set to a plain number (not an expression) would show
// up as an adjustable parameter with no range.
/* [Hidden] */

// =========================================================================
// INTERNAL CALCULATIONS
// =========================================================================

// Orientation: the tube's axis is Z, the slot faces -Y (front) and the
// mounting rail faces +Y (back, against the wall).

// Small overlap for cutting shapes, so faces are never coincident.
eps = 0.1;

inner_radius = (roll_diameter + roll_clearance) / 2;
outer_radius = inner_radius + wall_thickness;
// The slot edge beads run along the middle of the wall.
mid_radius = inner_radius + wall_thickness / 2;
half_wall = wall_thickness / 2;

total_height = floor_thickness + roll_height;

// Radius of the rounded outside edge where the wall meets the floor.
bottom_edge_radius = min(half_wall, floor_thickness / 2);

// The top rim is a half-round, so its centre is half a wall below the top.
rim_center_z = total_height - half_wall;

floor_hole_radius = floor_hole_diameter / 2;

// Slot outline, measured along the curved wall (arc length at mid_radius).
slot_half = slot_width / 2;
slot_top_half = slot_top_width / 2;
// The round bottom end of the slot is a semicircle; this is its centre.
slot_end_z = floor_thickness + slot_bottom_height + slot_half;
// The flare is a quarter ellipse that starts vertical (matching the
// straight slot edge) and ends horizontal (matching the rim).
flare_start_z = rim_center_z - slot_flare_height;
flare_run = slot_top_half - slot_half;

// Mounting rail: back face position, and screw hole heights.
mount_back_y = outer_radius + mount_standoff;
mount_top_z = rim_center_z - half_wall;
screw_zs = [screw_inset, total_height - screw_inset];
// Depth of a 90-degree countersink from head diameter down to the shank.
countersink_depth = (screw_head_diameter - screw_hole_diameter) / 2;

// The slot edge beads are tiny (one wall thick), so they use fewer
// fragments than $fn: it keeps the render fast with no visible change.
bead_fn = max(12, round($fn / 4));
// Bead spheres are polygons that sit inside their nominal circle. Scale
// them up so their flat faces reach the wall surfaces and fully cover the
// cut edges of the slot.
bead_diameter = wall_thickness / cos(180 / bead_fn);
// Points along each curved part of the slot edge.
curve_steps = max(4, ceil($fn / 8));

echo(str("Trash bag holder: ", 2 * outer_radius, " mm across the tube, ",
         mount_back_y + outer_radius, " mm deep, ", total_height, " mm tall"));

assert(floor_hole_radius < inner_radius - floor_fillet_radius - wall_thickness,
       "floor_hole_diameter is too big for this roll_diameter");
assert(slot_top_width > slot_width, "slot_top_width must be wider than slot_width");
assert(flare_run < PI * mid_radius / 2,
       "slot_top_width is too wide for this roll_diameter");
assert(flare_start_z > slot_end_z,
       "slot_flare_height is too tall: the flare would start below the slot bottom");
assert(mount_width / 2 < inner_radius, "mount_width is wider than the tube");
assert(!screw_holes || screw_head_diameter > screw_hole_diameter,
       "screw_head_diameter must be bigger than screw_hole_diameter");
assert(!screw_holes || countersink_depth < wall_thickness + mount_standoff - 0.6,
       "Countersink is deeper than the back wall: raise mount_standoff or shrink the screw head");
assert(!screw_holes || screw_zs[0] - screw_head_diameter / 2 > slot_end_z,
       "Lower screw hole is below the slot, so a screwdriver can't reach it: raise screw_inset or lower slot_bottom_height");
assert(!screw_holes || screw_zs[0] + screw_head_diameter < screw_zs[1],
       "screw_inset is too big: the two screw holes overlap");


// =========================================================================
// MAIN ENTRY POINT
// =========================================================================

if (part == "print_layout") {
    holder();
} else if (part == "assembled") {
    holder();
    // `%` makes this a see-through "background" part: shown in preview
    // (F5) only, never exported. CGAL renders (F6, STL) skip it.
    %translate([0, 0, floor_thickness]) cylinder(h = roll_height, d = roll_diameter);
} else if (part == "cross_section") {
    difference() {
        holder();
        translate([0, -2 * mount_back_y, -eps])
            cube([2 * mount_back_y, 4 * mount_back_y, total_height + 2 * eps]);
    }
}


// =========================================================================
// COMPONENT MODULES
// =========================================================================

// The complete holder, sitting on the bed.
module holder() {
    difference() {
        union() {
            cup();
            mount_rail();
        }
        slot_cutter();
        if (screw_holes)
            for (z = screw_zs) screw_hole(z);
    }
    // Added after the slot is cut, so they round over its raw edges.
    slot_edge_beads();
}

// The round tube with its floor: a rounded 2D profile spun around Z.
module cup() {
    rotate_extrude() cup_profile();
}

// 2D cross-section of the tube wall and floor (x = radius, y = height):
// a floor and a wall, each the hull() of a few circles so their outside
// edges come out round, joined with a fillet on the inside corner.
module cup_profile() {
    intersection() {
        // offset(r = -F) after offset(delta = +F) is the standard OpenSCAD
        // trick to fillet inside corners: grow with sharp corners, then
        // shrink back with round ones. Outside corners are unchanged.
        offset(r = -floor_fillet_radius) offset(delta = floor_fillet_radius) {
            floor_profile();
            wall_profile();
        }
        // rotate_extrude() needs everything at x >= 0.
        square([outer_radius + 1, total_height + 1]);
    }
}

// The floor: flat top and bottom, a half-round edge around the floor hole
// and a rounded outer bottom corner.
module floor_profile() {
    half_floor = floor_thickness / 2;
    // With no floor hole, put the round edge left of the axis, where
    // cup_profile() trims it off.
    hole_edge_x = (floor_hole_diameter > 0 ? floor_hole_radius : -floor_thickness) + half_floor;
    hull() {
        translate([hole_edge_x, half_floor]) circle(r = half_floor);
        translate([outer_radius - bottom_edge_radius, bottom_edge_radius])
            circle(r = bottom_edge_radius);
        translate([outer_radius - eps, floor_thickness - eps]) square(eps);
    }
}

// The wall: straight up from the floor to a half-round top rim.
module wall_profile() {
    hull() {
        translate([inner_radius, bottom_edge_radius]) square([wall_thickness, eps]);
        translate([mid_radius, rim_center_z]) circle(d = wall_thickness);
    }
}

// Flat-backed rail on the back of the tube, for screwing or taping to a
// wall. Its front half is buried in the wall; the part that would poke
// into the tube is trimmed off so the inside stays round.
module mount_rail() {
    // Start the rail far enough forward that its rounded front corners
    // are hidden inside the wall.
    front_y = sqrt(pow(inner_radius, 2) - pow(mount_width / 2, 2)) - mount_edge_radius;
    difference() {
        rounded_box(
            [-mount_width / 2, front_y, 0],
            [mount_width / 2, mount_back_y, mount_top_z],
            mount_edge_radius);
        translate([0, 0, -eps]) cylinder(h = total_height + 2 * eps, r = inner_radius);
    }
}

// A box between two corners with all edges rounded to radius r. The hull
// of eight spheres placed r in from each corner. The bottom stays flat
// on the bed apart from the small rounded edges.
module rounded_box(min_corner, max_corner, r) {
    hull()
        for (x = [min_corner.x + r, max_corner.x - r],
             y = [min_corner.y + r, max_corner.y - r],
             z = [min_corner.z + r, max_corner.z - r])
            translate([x, y, z]) sphere(r = r);
}

// Screw hole through the back at height z, countersunk from inside the
// tube so the screw head sits flush with the inner wall.
module screw_hole(z) {
    // Point the cylinders along +Y (towards the wall).
    translate([0, 0, z]) rotate([-90, 0, 0]) {
        cylinder(h = mount_back_y + eps, d = screw_hole_diameter);
        // Start the countersink where the curved inner wall is at the
        // edge of the screw head, so its rim lands fully on the wall.
        translate([0, 0, sqrt(pow(inner_radius, 2) - pow(screw_head_diameter / 2, 2)) - eps])
            cylinder(h = screw_head_diameter / 2, d1 = screw_head_diameter, d2 = 0);
    }
}

// Removes the dispensing slot from the wall. Built from radial wedges so
// the cut faces point at the tube's axis and line up with the beads.
module slot_cutter() {
    path = slot_cut_path();
    for (i = [0 : len(path) - 2])
        hull() {
            for (p = [path[i], path[i + 1]], side = [-1, 1])
                radial_bar(side * p.x, p.y);
        }
}

// A thin bar running outwards from just inside the wall, at arc position
// u (along the wall) and height z. Hulls of these make radial wedges.
// It reaches far past the wall so the wedge's flat outer face never
// clips the curved outside of the tube.
module radial_bar(u, z) {
    rotate([0, 0, slot_angle(u)])
        translate([inner_radius - eps, -0.005, z - 0.005])
            cube([2 * outer_radius - inner_radius + eps, 0.01, 0.01]);
}

// Rounds the slot edges with a "bead" of spheres along the middle of the
// wall, on both sides of the slot.
module slot_edge_beads() {
    path = slot_edge_path();
    for (side = [-1, 1], i = [0 : len(path) - 2])
        hull() {
            for (p = [path[i], path[i + 1]])
                translate(wall_point(side * p.x, p.y))
                    sphere(d = bead_diameter, $fn = bead_fn);
        }
}

// Angle (degrees) around the tube for arc length u from the slot centre.
// The slot centre is at -Y, i.e. -90 degrees.
function slot_angle(u) = -90 + u / mid_radius * 180 / PI;

// 3D point in the middle of the wall at arc position u and height z.
function wall_point(u, z) = [mid_radius * cos(slot_angle(u)),
                             mid_radius * sin(slot_angle(u)), z];

// One side (u >= 0) of the slot edge, as [u, z] points: up from the
// centre of the round bottom, around the semicircle, straight up, then
// out along the quarter-ellipse flare to the rim.
function slot_edge_path() =
    let(steps = curve_steps)
    concat(
        [for (i = [0 : steps])
            let(a = -90 + 90 * i / steps)
            [slot_half * cos(a), slot_end_z + slot_half * sin(a)]],
        [for (i = [0 : steps])
            let(a = 180 - 90 * i / steps)
            [slot_top_half + flare_run * cos(a), flare_start_z + slot_flare_height * sin(a)]]
    );

// The slot edge path, extended straight up past the top so the cutter
// also opens the rim.
function slot_cut_path() =
    concat(slot_edge_path(), [[slot_top_half, total_height + eps]]);
