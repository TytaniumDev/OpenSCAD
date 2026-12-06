// =========================================================================
// TRASH BAG ROLL HOLDER
// =========================================================================
// A wall-mounted tube that holds a roll of trash bags. The bags feed out
// through a narrow slot down the front, which widens near the top so you
// can grab the first bag. Pull a bag down and tear it off with one hand.
//
// Three ways to mount it (`mount_type`):
// - snap_plate: screw a small wall plate up first, then slide the holder
//   down onto it until it clicks. The plate is a dovetail bar; its bottom
//   is split into two springy prongs with bumps that snap into notches in
//   the holder's groove.
// - screws: screw straight through the back rail (drive the screws from
//   inside the tube, through the front slot).
// - tape: flat back for double-sided tape.
//
// The holder prints upright (floor on the bed) and the wall plate prints
// lying on its back, both with no supports. Every edge is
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

// How the holder attaches to the wall (see the header comment)
mount_type = "snap_plate"; // [snap_plate, screws, tape]

// How far the flat back sticks out past the round tube (mm). The snap
// plate's groove needs about 5 mm.
mount_standoff = 5; // [1:0.5:12]

// Radius of the rounded edges on the mounting rail (mm)
mount_edge_radius = 1.5; // [0.5:0.25:4]

// Screw shank hole diameter (mm)
screw_hole_diameter = 4; // [2:0.1:8]

// Screw head diameter, for the countersinks (mm)
screw_head_diameter = 8; // [3:0.1:14]

// Distance from the ends of the holder (or of the snap plate's solid
// part) to each screw hole (mm)
screw_inset = 20; // [8:1:60]

/* [Snap Plate] */
// Width of the wall plate at its front face (mm). It is narrower at the
// wall: that dovetail shape is what holds the holder on.
plate_width = 18; // [10:1:28]

// Thickness of the wall plate (mm)
plate_thickness = 4; // [3:0.5:8]

// Lean of the dovetail sides (degrees). More grips harder; keep it at
// 45 or less so the plate prints without supports.
dovetail_angle = 25; // [10:1:45]

// Gap between the plate and the holder's groove, on each side (mm).
// Raise it if the holder is hard to slide on.
slide_clearance = 0.25; // [0.1:0.05:0.6]

// How far each snap bump sticks out (mm). Bigger = firmer click.
snap_bump = 0.6; // [0.3:0.1:1.2]

// Length of the two springy prongs at the bottom of the plate (mm)
snap_prong_length = 50; // [25:1:100]

// Height of the snap bumps above the bottom of the plate (mm)
snap_bump_height = 8; // [4:1:30]

/* [Display] */
// What to render.
// - "print_layout": every part as printed (export this as the STL)
// - "assembled": the holder on its wall plate, with a see-through roll
//   (the roll shows in preview only)
// - "holder": just the holder
// - "wall_plate": just the snap wall plate, as printed
// - "cross_section": the holder cut in half through the slot and back
part = "print_layout"; // [print_layout, assembled, holder, wall_plate, cross_section]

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

is_snap = mount_type == "snap_plate";

// Snap plate. It is a dovetail: plate_width at the front, narrower where
// it sits on the wall. Local coordinates: x across, y out from the wall,
// z up along its length.
plate_base_width = plate_width - 2 * plate_thickness * tan(dovetail_angle);
// The holder's groove: the plate's shape plus slide_clearance all round.
groove_depth = plate_thickness + slide_clearance;
// Solid material left above the groove, which the plate's top rests on.
groove_stop = 4;
groove_top_z = mount_top_z - groove_stop;
// The plate is as long as the groove, less a little clearance, so when
// it's seated the plate's bottom lines up with the holder's bottom.
plate_length = groove_top_z - slide_clearance;
// The slot between the prongs must let both bumps squeeze inwards.
snap_slot_width = 2 * snap_bump + 1;
// The dovetail's corners get a smaller rounding than the rest of the
// rail, so most of each sloped side stays straight and keeps its grip.
dovetail_edge_radius = min(mount_edge_radius, plate_thickness / 8);
// Each bump sits halfway up a dovetail side.
bump_x = (plate_base_width + plate_width) / 4;
bump_y = plate_thickness / 2;
// Plate screws go in the solid part above the prongs.
plate_screw_zs = [snap_prong_length + screw_inset, plate_length - screw_inset];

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
assert(mount_type == "tape" || screw_head_diameter > screw_hole_diameter,
       "screw_head_diameter must be bigger than screw_hole_diameter");

is_screws = mount_type == "screws";
assert(!is_screws || countersink_depth < wall_thickness + mount_standoff - 0.6,
       "Countersink is deeper than the back wall: raise mount_standoff or shrink the screw head");
assert(!is_screws || screw_zs[0] - screw_head_diameter / 2 > slot_end_z,
       "Lower screw hole is below the slot, so a screwdriver can't reach it: raise screw_inset or lower slot_bottom_height");
assert(!is_screws || screw_zs[0] + screw_head_diameter < screw_zs[1],
       "screw_inset is too big: the two screw holes overlap");

assert(!is_snap || mount_back_y - groove_depth - inner_radius >= wall_thickness,
       "The snap plate's groove would break into the tube: raise mount_standoff or lower plate_thickness");
assert(!is_snap || plate_width + 2 * slide_clearance <= mount_width - 4 * mount_edge_radius,
       "plate_width is too wide for mount_width");
assert(!is_snap || plate_base_width - snap_slot_width >= 6,
       "The snap prongs are too thin: widen plate_width or lower dovetail_angle");
assert(!is_snap || countersink_depth < plate_thickness - 1,
       "The countersink is too deep for plate_thickness");
assert(!is_snap || plate_screw_zs[0] + screw_head_diameter < plate_screw_zs[1],
       "snap_prong_length + screw_inset leave no room for two plate screws");
assert(!is_snap || snap_bump_height + snap_bump < snap_prong_length - snap_slot_width,
       "snap_bump_height must be well below the top of the prongs");


// =========================================================================
// MAIN ENTRY POINT
// =========================================================================

if (part == "print_layout") {
    holder();
    if (is_snap)
        // Lie the plate on its back (wall side down) beside the holder.
        translate([outer_radius + plate_width / 2 + 10, plate_length / 2, 0])
            rotate([90, 0, 0]) wall_plate();
} else if (part == "assembled") {
    holder();
    if (is_snap) on_holder_back() wall_plate();
    // `%` makes this a see-through "background" part: shown in preview
    // (F5) only, never exported. CGAL renders (F6, STL) skip it.
    %translate([0, 0, floor_thickness]) cylinder(h = roll_height, d = roll_diameter);
} else if (part == "holder") {
    holder();
} else if (part == "wall_plate") {
    rotate([90, 0, 0]) wall_plate();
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
        if (is_screws)
            for (z = screw_zs) screw_hole(z);
        if (is_snap) snap_notches();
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

// Flat-backed rail on the back of the tube, for mounting to a wall. Its
// front half is buried in the wall; the part that would poke into the
// tube is trimmed off so the inside stays round. For the snap plate it
// has a dovetail groove up the back, open at the bottom.
module mount_rail() {
    difference() {
        intersection() {
            // Rounds the edges at the top and bottom ends.
            rounded_box(
                [-mount_width / 2, rail_front_y(), 0],
                [mount_width / 2, mount_back_y, mount_top_z],
                mount_edge_radius);
            // Cut the rail to its 2D profile, with the groove if needed.
            if (is_snap) {
                // The two pieces overlap by eps inside the solid part, so
                // the groove ends exactly at groove_top_z.
                translate([0, 0, -eps])
                    linear_extrude(groove_top_z + 2 * eps) rail_profile(grooved = true);
                translate([0, 0, groove_top_z])
                    linear_extrude(mount_top_z - groove_top_z + eps) rail_profile(grooved = false);
            } else {
                translate([0, 0, -eps])
                    linear_extrude(mount_top_z + 2 * eps) rail_profile(grooved = false);
            }
        }
        translate([0, 0, -eps]) cylinder(h = total_height + 2 * eps, r = inner_radius);
    }
}

// Where the rail starts, far enough forward that its rounded front
// corners are hidden inside the wall.
function rail_front_y() =
    sqrt(pow(inner_radius, 2) - pow(mount_width / 2, 2)) - mount_edge_radius;

// 2D outline of the rail seen from above (x across, y front to back),
// with every corner rounded:
// - offset(r = +R) after offset(delta = -R) rounds outside corners
//   (shrink with sharp corners, then grow back with round ones).
// - offset(r = -R) after offset(delta = +R) fillets inside corners.
module rail_profile(grooved) {
    // Round the lips at the groove's mouth.
    offset(r = dovetail_edge_radius) offset(delta = -dovetail_edge_radius)
        difference() {
            offset(r = mount_edge_radius) offset(delta = -mount_edge_radius)
                translate([-mount_width / 2, rail_front_y() - 1])
                    square([mount_width, mount_back_y - rail_front_y() + 1]);
            // Rounding the groove's own corners leaves a fillet in the rail.
            if (grooved) on_holder_back()
                offset(r = dovetail_edge_radius) offset(delta = -dovetail_edge_radius)
                    groove_profile();
        }
}

// Moves wall-plate coordinates (y out from the wall) onto the holder:
// the wall is at the rail's back face and "out from the wall" is -Y.
module on_holder_back() {
    translate([0, mount_back_y, 0]) rotate([0, 0, 180]) children();
}

// 2D dovetail shape of the snap plate (plate coordinates), corners rounded.
module plate_profile() {
    offset(r = dovetail_edge_radius) offset(delta = -dovetail_edge_radius)
        polygon([
            [-plate_base_width / 2, 0],
            [plate_base_width / 2, 0],
            [plate_width / 2, plate_thickness],
            [-plate_width / 2, plate_thickness],
        ]);
}

// 2D shape of the groove (plate coordinates): the plate's dovetail grown
// by slide_clearance, and carried a little past the wall so it cuts
// cleanly through the rail's back face.
module groove_profile() {
    function side_x(y) = plate_base_width / 2 + slide_clearance + y * tan(dovetail_angle);
    polygon([
        [-side_x(-1), -1],
        [side_x(-1), -1],
        [side_x(groove_depth), groove_depth],
        [-side_x(groove_depth), groove_depth],
    ]);
}

// Notches in the groove sides that the plate's bumps click into when the
// holder is fully down. A little bigger than the bumps, by the clearance.
module snap_notches() {
    on_holder_back()
        for (side = [-1, 1])
            translate([side * bump_x, bump_y, snap_bump_height])
                sphere(r = snap_bump + slide_clearance);
}

// The snap wall plate, standing as it goes on the wall (plate
// coordinates: back on the wall at y = 0, bottom at z = 0).
module wall_plate() {
    difference() {
        intersection() {
            linear_extrude(plate_length) plate_profile();
            // Rounds the edges at the top and bottom ends.
            rounded_box([-plate_width / 2, 0, 0],
                        [plate_width / 2, plate_thickness, plate_length],
                        dovetail_edge_radius);
        }
        snap_prong_slot();
        for (z = plate_screw_zs) plate_screw_hole(z);
    }
    // Bumps on the dovetail sides, near the bottom of the prongs.
    for (side = [-1, 1])
        translate([side * bump_x, bump_y, snap_bump_height]) sphere(r = snap_bump);
}

// Splits the bottom of the plate into two prongs that flex towards each
// other while the holder slides on, then spring back to click the bumps
// into the notches. The slot has a round top so it doesn't crack there.
module snap_prong_slot() {
    slot_top_z = snap_prong_length - snap_slot_width / 2;
    translate([-snap_slot_width / 2, -eps, -eps])
        cube([snap_slot_width, plate_thickness + 2 * eps, slot_top_z + eps]);
    // rotate([-90, 0, 0]) points the cylinder along +Y, through the plate.
    translate([0, -eps, slot_top_z]) rotate([-90, 0, 0])
        cylinder(h = plate_thickness + 2 * eps, d = snap_slot_width);
}

// Screw hole through the plate at height z, countersunk on the front
// face so the screw head sits flush and the holder slides over it.
module plate_screw_hole(z) {
    translate([0, 0, z]) rotate([-90, 0, 0]) {
        translate([0, 0, -eps])
            cylinder(h = plate_thickness + 2 * eps, d = screw_hole_diameter);
        translate([0, 0, plate_thickness + eps - screw_head_diameter / 2])
            cylinder(h = screw_head_diameter / 2, d1 = 0, d2 = screw_head_diameter);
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
