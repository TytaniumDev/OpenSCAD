// Snap-on wall plate: a dovetail bar you screw to the wall, and the
// matching grooved rail for the back of whatever hangs on it. Slide the
// rail down over the plate until it clicks.
//
// The plate is wider at the front than at the wall, so the rail's groove
// can't pull away from the wall. Its bottom is split into two springy
// prongs with bumps on their sloped sides; they squeeze together while
// the rail slides down, then spring into notches in the groove.
//
// Both use "plate coordinates": x across, y out from the wall (the wall
// is y = 0), z up. Move them onto your model with a transform.
//
// Shared parameters (mm unless noted):
//   width:          plate width at its front face
//   thickness:      plate thickness
//   dovetail_angle: lean of the dovetail sides (degrees, 45 or less to
//                   print without supports)
//   clearance:      gap between plate and groove, on each side
//   bump:           how far each snap bump sticks out
//   bump_height:    height of the bumps above the bottom of the plate
//   edge_radius:    rounding for outside edges (the dovetail itself uses
//                   snap_plate_edge_radius(), which is smaller)

use <shapes.scad>

// Width of the plate where it sits on the wall (narrower than `width`).
function snap_plate_base_width(width, thickness, dovetail_angle) =
    width - 2 * thickness * tan(dovetail_angle);

// Width of the slot between the prongs: enough for both bumps to squeeze in.
function snap_plate_slot_width(bump) = 2 * bump + 1;

// The dovetail's corners get a small rounding, so most of each sloped
// side stays straight and keeps its grip.
function snap_plate_edge_radius(thickness, edge_radius) = min(edge_radius, thickness / 8);

// Where each bump sits: halfway up a dovetail side, [x, y].
function snap_plate_bump_xy(width, thickness, dovetail_angle) =
    [(snap_plate_base_width(width, thickness, dovetail_angle) + width) / 4, thickness / 2];

// The plate, standing as it goes on the wall (back at y = 0, bottom at
// z = 0). Rotate it with rotate([90, 0, 0]) to lie it on its back for
// printing.
//   length: plate length
//   prong_length: length of the springy prongs at the bottom. 0 makes a
//     plain bar with no prongs or bumps, for a plate that's joined to
//     something at its bottom (so the prongs couldn't flex)
//   screw_zs: heights of the screw holes (put them above the prongs)
//   screw_hole_diameter, screw_head_diameter: screws; holes are
//     countersunk on the front so the rail slides over the heads
module snap_plate(length, width, thickness, dovetail_angle, bump, bump_height,
                  prong_length, screw_zs, screw_hole_diameter, screw_head_diameter,
                  edge_radius) {
    r = snap_plate_edge_radius(thickness, edge_radius);
    bump_xy = snap_plate_bump_xy(width, thickness, dovetail_angle);
    difference() {
        intersection() {
            linear_extrude(length)
                offset(r = r) offset(delta = -r)
                    snap_dovetail_shape(width, thickness, dovetail_angle, 0, 0);
            // Rounds the edges at the top and bottom ends.
            rounded_box([-width / 2, 0, 0], [width / 2, thickness, length], r);
        }
        if (prong_length > 0)
            snap_prong_slot(snap_plate_slot_width(bump), prong_length, thickness);
        for (z = screw_zs)
            snap_screw_hole(z, thickness, screw_hole_diameter, screw_head_diameter);
    }
    if (prong_length > 0)
        for (side = [-1, 1])
            translate([side * bump_xy.x, bump_xy.y, bump_height]) sphere(r = bump);
}

// A rail to put on the back of a model: a rounded block with a dovetail
// groove up its back, open at the bottom and closed at groove_top, and
// notches for the plate's bumps. With groove_top = 0 it's a plain rail.
//   rail_width, rail_depth, rail_height: block size (x, y out from the
//     wall, z up). Overlap the front (y = rail_depth) into your model.
//   groove_top: height where the groove stops (the plate's top rests here)
module snap_rail(rail_width, rail_depth, rail_height, groove_top,
                 width, thickness, dovetail_angle, clearance, bump, bump_height,
                 edge_radius) {
    eps = 0.1;
    bump_xy = snap_plate_bump_xy(width, thickness, dovetail_angle);
    difference() {
        intersection() {
            // Rounds the edges at the top and bottom ends.
            rounded_box([-rail_width / 2, 0, 0], [rail_width / 2, rail_depth, rail_height],
                        edge_radius);
            // The rail's outline, with the groove below groove_top. The
            // two pieces overlap by eps inside the solid part, so the
            // groove ends exactly at groove_top.
            if (groove_top > 0) {
                translate([0, 0, -eps])
                    linear_extrude(groove_top + 2 * eps)
                        snap_rail_profile(rail_width, rail_depth, true, width, thickness,
                                          dovetail_angle, clearance, edge_radius);
                translate([0, 0, groove_top])
                    linear_extrude(rail_height - groove_top + eps)
                        snap_rail_profile(rail_width, rail_depth, false, width, thickness,
                                          dovetail_angle, clearance, edge_radius);
            } else {
                translate([0, 0, -eps])
                    linear_extrude(rail_height + 2 * eps)
                        snap_rail_profile(rail_width, rail_depth, false, width, thickness,
                                          dovetail_angle, clearance, edge_radius);
            }
        }
        // Notches the bumps click into, a little bigger than the bumps.
        if (groove_top > 0)
            for (side = [-1, 1])
                translate([side * bump_xy.x, bump_xy.y, bump_height])
                    sphere(r = bump + clearance);
    }
}

// 2D outline of the rail (x across, y out from the wall), every corner
// rounded:
// - offset(r = +R) after offset(delta = -R) rounds outside corners
//   (shrink with sharp corners, then grow back with round ones).
// - Rounding the groove before cutting it leaves fillets in the rail.
module snap_rail_profile(rail_width, rail_depth, grooved, width, thickness,
                         dovetail_angle, clearance, edge_radius) {
    r = snap_plate_edge_radius(thickness, edge_radius);
    // Round the lips at the groove's mouth.
    offset(r = r) offset(delta = -r)
        difference() {
            offset(r = edge_radius) offset(delta = -edge_radius)
                translate([-rail_width / 2, 0]) square([rail_width, rail_depth + 1]);
            if (grooved)
                offset(r = r) offset(delta = -r)
                    snap_dovetail_shape(width, thickness, dovetail_angle, clearance, 1);
        }
}

// 2D dovetail: the plate's cross-section grown by `grow` on every side,
// and carried `past_wall` behind the wall (y < 0) so a groove cut with it
// opens cleanly through the rail's back face.
module snap_dovetail_shape(width, thickness, dovetail_angle, grow, past_wall) {
    base = snap_plate_base_width(width, thickness, dovetail_angle);
    function side_x(y) = base / 2 + grow + y * tan(dovetail_angle);
    top = thickness + grow;
    polygon([
        [-side_x(-past_wall), -past_wall],
        [side_x(-past_wall), -past_wall],
        [side_x(top), top],
        [-side_x(top), top],
    ]);
}

// Splits the bottom of the plate into two prongs. The slot has a round
// top so the plate doesn't crack there.
module snap_prong_slot(slot_width, prong_length, thickness) {
    eps = 0.1;
    slot_top = prong_length - slot_width / 2;
    translate([-slot_width / 2, -eps, -eps])
        cube([slot_width, thickness + 2 * eps, slot_top + eps]);
    // rotate([-90, 0, 0]) points the cylinder along +Y, through the plate.
    translate([0, -eps, slot_top]) rotate([-90, 0, 0])
        cylinder(h = thickness + 2 * eps, d = slot_width);
}

// Screw hole through the plate at height z, countersunk on the front face.
module snap_screw_hole(z, thickness, hole_diameter, head_diameter) {
    eps = 0.1;
    translate([0, 0, z]) rotate([-90, 0, 0]) {
        translate([0, 0, -eps]) cylinder(h = thickness + 2 * eps, d = hole_diameter);
        translate([0, 0, thickness + eps - head_diameter / 2])
            cylinder(h = head_diameter / 2, d1 = 0, d2 = head_diameter);
    }
}
