// =========================================================================
// TRASH BAG BOX (HORIZONTAL DISPENSER)
// =========================================================================
// A wall-mounted, rounded rectangular box that holds a roll of trash bags
// lying on its side. Flip open the hinged lid to drop a roll in and feed
// the first bag out through the slot halfway down the front. Pull bags
// straight out the front and tear them off.
//
// The lid has a snap-in hinge: a short pin on each end of its back edge
// snaps down into a slot in an "ear" on top of each end wall. No extra
// parts, and the lid pulls off again for cleaning. It opens just past
// upright (about 96 degrees) and rests against the wall.
//
// The slot is in a separate front panel. The box prints upright (open top
// up), so a slot in its own front wall would need a bridge as long as the
// box (over 220 mm) for its top edge. Instead the box's front wall has a
// big opening, and the panel, printed flat with the slot in it, slides
// down into place behind the front wall. Ribs behind its ends keep it
// there, and the lid's front lip holds its top edge when the lid is shut.
//
// It hangs on a one-piece wall mount: a tray the box sits in, with the
// same dovetail plate as the round trash bag holder (see
// lib/snap_wall_plate.scad) standing up from its back. Under the tray,
// gussets and a back plate brace it like a shelf bracket. Screw the mount
// to the wall, then slide the box down onto the plate until it sits in
// the tray. The tray takes the box's weight, so its back wall doesn't
// flex.
//
// Four parts, all printed without supports:
// - box: upright, floor on the bed
// - front panel: flat, front face on the bed
// - lid: upside down (top on the bed, lip and pins pointing up/out)
// - wall mount: on its back (the wall side on the bed), so the floor and
//   gussets stand up and every layer runs the full width
//
// Every edge is rounded. The walls are one rounded 2D cross-section swept
// around the box (rounded_rect_sweep() in lib/shapes.scad), and the edges
// of the front opening and the slot are rounded with a chain of spheres
// (sphere_chain()).
// =========================================================================

use <../../lib/shapes.scad>
use <../../lib/snap_wall_plate.scad>

/* [Roll Size] */
// Diameter of your trash bag roll (mm)
roll_diameter = 102; // [30:1:150]

// Height of your trash bag roll, i.e. how wide the bags are folded (mm).
// The roll lies on its side, so this is along the box's length.
roll_height = 224; // [40:1:240]

// Extra room around the roll in every direction, in total (mm), so it
// drops in and spins freely. (The box may come out longer than this, to
// fit the front opening between its rounded corners.)
roll_clearance = 10; // [2:1:30]

/* [Box] */
// Wall and floor thickness (mm). Also sets how round the rim is.
wall_thickness = 2; // [1.6:0.1:4]

// Radius of the box's rounded corners, seen from above (mm). Bigger
// corners make the box longer, because the front opening must fit
// between them.
corner_radius = 6; // [5:1:30]

// Radius of the rounded bottom edge and the lid's front edges (mm)
edge_radius = 0.8; // [0.4:0.1:2]

// Radius of the fillet where the floor meets the walls, inside (mm)
floor_fillet_radius = 2; // [0.5:0.5:6]

/* [Front Panel and Slot] */
// Height of the slot the bags come out of (mm)
slot_height = 10; // [4:1:40]

// How much wider the slot is than roll_height (mm)
slot_extra_length = 4; // [0:1:20]

// Height of the slot's centre, as a fraction of the box's height
// (0.5 = halfway down the front)
slot_position = 0.5; // [0.2:0.05:0.8]

// Radius of the rounded corners of the slot and the front opening (mm)
slot_corner_radius = 3; // [2:0.5:10]

// Thickness of the front panel (mm)
panel_thickness = 2.4; // [1.6:0.1:4]

// Gap around the front panel where it slides in (mm). Raise it if the
// panel is hard to slide in.
panel_clearance = 0.3; // [0.1:0.05:0.8]

// How far each end of the panel tucks in behind the front wall (mm)
panel_overlap = 5; // [3:0.5:10]

// Height of the strip of front wall below the opening, which keeps the
// bottom of the panel in place (mm)
front_lip_height = 8; // [3:1:30]

/* [Label] */
// Text on the front panel, above the slot. Leave empty for no label.
label_text = "Litter Robot Bags";

// Font for the label, by name as OpenSCAD lists it (Help > Font List)
label_font = "Liberation Sans:style=Bold";

// Height of the label's capital letters, roughly (mm)
label_size = 18; // [6:1:30]

// How deep the label is inlaid into the front of the panel (mm). Use a
// multiple of your layer height: 0.6 is 3 layers at 0.2 mm.
label_depth = 0.6; // [0.2:0.2:1.2]

/* [Cat Heads] */
// Debossed cat heads on both ends of the box
cat_heads = true;

// Width of each cat head (mm). It's about this tall too, with its ears.
cat_head_size = 70; // [30:5:90]

// How deep the cat heads are pressed into the end walls (mm). Their
// edges are rounded over by this much too.
cat_head_depth = 0.8; // [0.4:0.2:1]

/* [Lid] */
// Thickness of the lid (mm). The hinge pins are this thick too.
lid_thickness = 3; // [2.5:0.5:6]

// How far the lid's front lip reaches down behind the front panel (mm).
// It holds the top of the panel in place when the lid is shut.
lid_lip_height = 6; // [2:1:20]

// Gap between the lid's lip and the front panel (mm)
lid_clearance = 0.3; // [0.1:0.05:1]

// Gap between the lid's back edge and the inside of the back wall (mm).
// The back edge reaches past the hinge so the closed lid covers the
// whole top; this is what's left showing.
lid_back_clearance = 0.5; // [0.3:0.1:2]

/* [Hinge] */
// Thickness of each hinge ear, from the outside of the end wall inwards (mm)
hinge_ear_thickness = 4; // [3:0.5:8]

// Front-to-back length of each hinge ear (mm)
hinge_ear_length = 14; // [10:1:30]

// Gap between the pin and its hole, all round (mm)
hinge_clearance = 0.3; // [0.1:0.05:0.6]

// How much narrower the slot above each hole is than the pin, on each
// side (mm). More = the lid snaps in harder and stays in better.
hinge_snap = 0.2; // [0:0.05:0.5]

// Gap between the lid's ends and the hinge ears (mm)
hinge_gap = 0.5; // [0.2:0.1:1.5]

// How far open the lid is drawn in the "open" view (degrees). On the
// wall it opens about 96 degrees, then rests against the wall.
open_angle = 90; // [0:5:90]

/* [Wall Mount] */
// Width of the rail on the back that slides onto the wall plate (mm)
mount_width = 30; // [20:1:60]

// How far the rail sticks out behind the box (mm). The groove needs about 5.
mount_standoff = 5; // [4:0.5:12]

// Radius of the rounded edges on the rail (mm)
mount_edge_radius = 1.5; // [0.5:0.25:3]

// Screw shank hole diameter (mm)
screw_hole_diameter = 4; // [2:0.1:8]

// Screw head diameter, for the countersinks (mm)
screw_head_diameter = 8; // [3:0.1:14]

// Distance from the top of the plate to its top screw hole (mm)
screw_inset = 15; // [8:1:40]

/* [Wall Mount Tray] */
// Thickness of the tray's floor, which the box sits on (mm)
tray_thickness = 4; // [3:0.5:8]

// How far the tray's back flange reaches up behind the box (mm). Its
// screws go through it, so it needs to be taller than the screw heads.
tray_flange_height = 30; // [16:1:60]

// Height of the lip along the front of the tray (mm). It leans out at
// 45 degrees, so it prints without supports. 0 for none.
tray_lip_height = 4; // [0:1:10]

// How far the bracket under the tray reaches down the wall (mm). Deeper
// is stronger: its bottom pushes on the wall while the screws above hold.
bracket_depth = 50; // [25:5:100]

// Number of gussets under the tray, spread along it
gusset_count = 4; // [2:1:8]

// Thickness of each gusset (mm)
gusset_thickness = 5; // [3:0.5:10]

// Gap between the tray and the box: in front of the box (the lip) and
// either side of the box's rail (the flange) (mm)
tray_clearance = 0.5; // [0.2:0.1:2]

// Distance from each end of the tray to its upper screw holes (mm)
tray_screw_inset = 30; // [15:1:80]

/* [Snap Plate] */
// Width of the wall plate at its front face (mm). It is narrower at the
// wall: that dovetail shape is what holds the box on.
plate_width = 18; // [10:1:28]

// Thickness of the wall plate (mm)
plate_thickness = 4; // [3:0.5:8]

// Lean of the dovetail sides (degrees). More grips harder; keep it at
// 45 or less so the plate prints without supports.
dovetail_angle = 25; // [10:1:45]

// Gap between the plate and the box's groove, on each side (mm).
// Raise it if the box is hard to slide on.
slide_clearance = 0.25; // [0.1:0.05:0.6]

// Size of the notches in the box's groove (mm). They were for the snap
// bumps on the old separate wall plate; the mount's plate doesn't need
// them, since the box sits in its tray. Keep this as it is, to match
// boxes that are already printed.
snap_bump = 0.6; // [0.3:0.1:1.2]

// Height of those notches above the bottom of the box (mm)
snap_bump_height = 8; // [4:1:30]

/* [Display] */
// What to render.
// - "print_layout": every part as printed (export this as the STL; the
//   box is close to bed-sized, so split it into one plate per part in
//   your slicer)
// - "assembled": the box with its lid closed, on its wall plate, with a
//   see-through roll (the roll shows in preview only)
// - "open": the same with the lid swung open by open_angle
// - "box", "front_panel", "lid", "wall_mount": one part, as printed
// - "front_panel_label": just the label's letters, in the same place as
//   "front_panel" so the two STLs line up for a two-colour print
// - "cross_section": the assembled box cut in half across its length
part = "print_layout"; // [print_layout, assembled, open, box, front_panel, front_panel_label, lid, wall_mount, cross_section]

// Rendering resolution (number of fragments for circles)
$fn = 64; // [24:8:180]


// Everything below this header is hidden from the Customizer. Without it,
// any internal value set to a plain number (not an expression) would show
// up as an adjustable parameter with no range.
/* [Hidden] */

// =========================================================================
// INTERNAL CALCULATIONS
// =========================================================================

// Orientation: the roll's axis is X, the front of the box faces -Y and
// the back (against the wall) faces +Y. The floor is at z = 0.

// Small overlap for cutting shapes, so faces are never coincident.
eps = 0.1;

t = wall_thickness;

// The bag slot (in the front panel), and the opening in the box's front
// wall that shows it: a little wider than the slot.
slot_length = roll_height + slot_extra_length;
opening_half = slot_length / 2 + 1;
// The panel tucks behind the front wall by panel_overlap at each end.
panel_half = opening_half + panel_overlap;

// Inside and outside sizes. The panel's ends sit just past the start of
// the box's rounded front corners; if that needs more room than the roll
// does, the box gets longer.
inner_size = [max(roll_height + roll_clearance,
                  2 * (panel_half + corner_radius - 1 + panel_clearance - wall_thickness)),
              roll_diameter + roll_clearance];
inner_height = roll_diameter + roll_clearance;
outer_size = inner_size + [2 * t, 2 * t];
box_height = t + inner_height;
inner_corner_radius = corner_radius - t;

// The rim is a half-round, so its centre is half a wall below the top.
rim_center_z = box_height - t / 2;

// The front wall's opening is cut down from the rim. Its edges are
// rounded by beads along the middle of the front wall: this is that
// plane, and the height of the bead along the opening's bottom edge.
front_mid_y = -outer_size.y / 2 + t / 2;
opening_bottom_z = t + front_lip_height - t / 2;

// Front panel, just behind the front wall (y from panel_front_y to
// panel_back_y), standing on the floor and reaching up to the rim.
panel_front_y = -outer_size.y / 2 + t + panel_clearance;
panel_back_y = panel_front_y + panel_thickness;
panel_mid_y = (panel_front_y + panel_back_y) / 2;
// Every edge of the panel is a full round (half its thickness). Its
// bottom sits just high enough that the round bottom front edge clears
// the floor fillet by panel_clearance.
panel_edge_radius = panel_thickness / 2 - 0.01;
panel_bottom_z = t + max(panel_clearance, floor_fillet_radius - panel_edge_radius);
panel_top_z = box_height - panel_clearance;
// The bag slot's centre height.
slot_center_z = box_height * slot_position;
// Ribs behind each end of the panel keep it from falling inwards.
rib_thickness = 2;
// The panel's slot edges are rounded with beads, like the wall's.
panel_bead_diameter = panel_thickness / cos(180 / max(12, round($fn / 4)));

// The label is centred between the top of the slot and the rim.
slot_top_z = slot_center_z + slot_height / 2;
label_center_z = (slot_top_z + box_height) / 2;

// Cat heads: centred on each end wall. The head's 2D shape (see
// cat_head_2d()) runs from about -0.43 to +0.62 of its width, so this
// centres it vertically.
cat_head_center_z = box_height / 2 - 0.1 * cat_head_size;

// The slot edge beads are tiny (one wall thick), so they use fewer
// fragments than $fn: it keeps the render fast with no visible change.
bead_fn = max(12, round($fn / 4));
// Bead spheres are polygons that sit inside their nominal circle. Scale
// them up so their flat faces reach the wall's surfaces.
bead_diameter = t / cos(180 / bead_fn);

// Lid: its front lip sits just behind the front panel, between the ribs.
lid_lip_thickness = t;
lid_lip_y = panel_back_y + lid_clearance;
lid_lip_half = opening_half - lid_clearance - 0.5;

// Hinge axis (along X), in the middle of each ear and of the lid's
// thickness. The lid's back edge is a full round about this axis, so it
// can turn without hitting anything.
hinge_y = outer_size.y / 2 - hinge_ear_length / 2;
hinge_z = box_height + lid_thickness / 2;
hinge_pin_diameter = lid_thickness;
hinge_hole_diameter = hinge_pin_diameter + 2 * hinge_clearance;
// The ears rise above the lid, enough to hold the pin from above.
ear_top_z = hinge_z + hinge_hole_diameter / 2 + 2;
// Between the ears, the back of the lid is narrower.
lid_back_half_width = outer_size.x / 2 - hinge_ear_thickness - hinge_gap;
// The back of the lid reaches past the hinge axis, almost to the back
// wall, so there's no gap there when it's shut. When the lid opens,
// that strip swings down into the box. Its edge is a full round centred
// at the axis's height, so its farthest point from the axis is the back
// edge itself: lid_back_reach is the radius it sweeps.
lid_back_y = outer_size.y / 2 - t - lid_back_clearance;
lid_back_reach = lid_back_y - hinge_y;
// Closest the back wall's half-round rim comes to the hinge axis.
rim_distance_from_hinge = norm([outer_size.y / 2 - t / 2 - hinge_y, hinge_z - rim_center_z]) - t / 2;
// The full-width front part of the lid stops this far in front of the
// axis, so its corners swing clear of the ears.
lid_notch_y = hinge_y - (norm([hinge_ear_length / 2, ear_top_z - hinge_z]) + hinge_gap);

// Wall mount. The rail's back face (on the wall) is mount_standoff behind
// the box. Its front reaches almost through the back wall, so its rounded
// front edges are hidden inside the wall.
mount_back_y = outer_size.y / 2 + mount_standoff;
rail_depth = mount_standoff + t - 0.2;
rail_height = box_height - t;
groove_depth = plate_thickness + slide_clearance;
// Solid material left above the groove, which the plate's top rests on.
groove_stop = 4;
groove_top_z = rail_height - groove_stop;
// The plate stands on the tray's floor (z = 0, where the box's bottom
// sits) and is as long as the groove, less a little clearance.
plate_length = groove_top_z - slide_clearance;
// Two screws up the plate, and one in each of the tray's flanges.
plate_screw_zs = [plate_length / 2, plate_length - screw_inset];
countersink_depth = (screw_head_diameter - screw_hole_diameter) / 2;

// The mount's tray, in plate coordinates (y out from the wall, z = 0 at
// the bottom of the box). Its floor runs under the whole box, from the
// wall to just past the box's front. The flange stands in the gap between
// the wall and the box's back (mount_standoff), leaving a notch for the
// box's rail in the middle, where the plate stands.
tray_box_back_y = mount_standoff;
tray_box_front_y = mount_standoff + outer_size.y;
tray_lip_thickness = 2.4;
tray_lip_y = tray_box_front_y + tray_clearance;
// The lip leans out at 45 degrees, so its top is tray_lip_height further
// out than its foot.
tray_front_y = tray_lip_y + tray_lip_height + tray_lip_thickness;
// The floor is as long as the box, with the same rounded front corners.
tray_half_length = outer_size.x / 2;
// The straight part of the box's front, where the lip runs.
tray_lip_half = outer_size.x / 2 - corner_radius;
// Leave at least 1 mm between the flange and the box's back.
tray_flange_thickness = mount_standoff - 1;
tray_notch_half = mount_width / 2 + tray_clearance;
tray_screw_z = tray_flange_height / 2;
tray_screw_xs = [-1, 1] * (tray_half_length - tray_screw_inset);

// The bracket under the tray: a back plate down the wall, and gussets
// (triangular ribs) from its bottom out to near the front of the floor.
// The gussets carry the floor's load down to the bottom of the back
// plate, which pushes against the wall, while the screws higher up hold
// the top in. That's how a shelf bracket works.
bracket_back_thickness = 5;
// Gussets: evenly spread, the outer ones 10 mm in from the ends, each
// reaching out to just behind the lip.
gusset_x_max = tray_half_length - gusset_thickness / 2 - 10;
gusset_xs = [for (i = [0 : gusset_count - 1])
                 -gusset_x_max + 2 * gusset_x_max * i / (gusset_count - 1)];
gusset_reach = tray_lip_y - 5;
// Screws in the back plate go between the gussets, near its bottom.
bracket_screw_xs = [for (i = [0 : gusset_count - 2]) (gusset_xs[i] + gusset_xs[i + 1]) / 2];
bracket_screw_z = -bracket_depth + screw_head_diameter / 2 + 5;

echo(str("Trash bag box: ", outer_size.x, " x ", outer_size.y + mount_standoff, " mm (",
         outer_size.y, " mm without the rail), ", box_height + lid_thickness,
         " mm tall with the lid; wall mount ", 2 * tray_half_length, " x ", tray_front_y,
         " mm, ", plate_length + bracket_depth, " mm tall"));

assert(lid_thickness >= 2 * edge_radius + 0.4, "lid_thickness is too thin for edge_radius");
assert(hinge_ear_thickness > t, "hinge_ear_thickness must be more than wall_thickness");
assert(hinge_ear_length >= hinge_hole_diameter + 6, "hinge_ear_length is too short for the pin");
assert(edge_radius <= t / 2, "edge_radius must be at most half of wall_thickness");
assert(corner_radius >= t + floor_fillet_radius + 1,
       "corner_radius is too small for wall_thickness and floor_fillet_radius");
assert(slot_corner_radius >= max(t, panel_thickness),
       "slot_corner_radius must be at least wall_thickness and panel_thickness");
assert(slot_corner_radius <= slot_height / 2, "slot_corner_radius is too big for slot_height");
assert(panel_overlap >= slot_corner_radius + 1,
       "panel_overlap must be bigger than slot_corner_radius, so the opening's corners fit");
assert(slot_center_z - slot_height / 2 > t + front_lip_height + slot_corner_radius,
       "The slot is below the bottom of the front opening: raise slot_position or lower front_lip_height");
assert(slot_center_z + slot_height / 2 < box_height - lid_lip_height - slot_corner_radius,
       "The slot is too high: it would be behind the lid's lip. Lower slot_position");
assert(label_depth <= panel_thickness - 1, "label_depth is too deep for panel_thickness");
assert(label_text == "" || 2 * label_size < box_height - slot_top_z,
       "label_size is too big for the space above the slot");
assert(!cat_heads || cat_head_depth <= t - 1, "cat_head_depth must leave at least 1 mm of end wall");
assert(!cat_heads || cat_head_size <= outer_size.y - 2 * corner_radius - 6,
       "cat_head_size is too wide for the end of the box");
assert(!cat_heads || cat_head_center_z + 0.62 * cat_head_size < box_height - 2 * t,
       "cat_head_size is too tall for the end of the box");
assert(mount_standoff >= groove_depth + 0.5,
       "mount_standoff is too small for the plate's groove: raise it or lower plate_thickness");
assert(plate_width + 2 * slide_clearance <= mount_width - 4 * mount_edge_radius,
       "plate_width is too wide for mount_width");
assert(countersink_depth < plate_thickness - 1, "The countersink is too deep for plate_thickness");
assert(lid_back_reach >= lid_thickness / 2,
       "lid_back_clearance is too big: the lid's back would stop before the hinge");
assert(lid_back_reach <= rim_distance_from_hinge - 0.5,
       "The lid's back edge would hit the back wall's rim as it opens: raise lid_back_clearance");
assert(tray_thickness > 2 * mount_edge_radius,
       "tray_thickness must be more than twice mount_edge_radius");
assert(countersink_depth < tray_flange_thickness - 1,
       "The countersink is too deep for the tray's flange: raise mount_standoff");
assert(tray_flange_height >= screw_head_diameter + 4,
       "tray_flange_height is too short for the screw heads");
assert(tray_screw_xs[1] - screw_head_diameter / 2 > tray_notch_half + 4,
       "tray_screw_inset is too big: the screws would be in the rail's notch");
assert(bracket_depth >= tray_thickness + screw_head_diameter + 10,
       "bracket_depth is too short for the back plate's screws");
assert(gusset_xs[1] - gusset_xs[0] >= gusset_thickness + screw_head_diameter + 4,
       "Too many gussets: there's no room for the screws between them");
assert(tray_screw_inset >= screw_head_diameter / 2 + 4,
       "tray_screw_inset is too small: the screws would be too close to the ends");
assert(screw_head_diameter > screw_hole_diameter,
       "screw_head_diameter must be bigger than screw_hole_diameter");
assert(plate_screw_zs[0] + screw_head_diameter < plate_screw_zs[1],
       "screw_inset is too big: the plate's two screws would overlap");


// =========================================================================
// MAIN ENTRY POINT
// =========================================================================

if (part == "print_layout") {
    box();
    // Lid upside down in front of the box, and the front panel in front
    // of that.
    translate([0, -(outer_size.y + 10), 0]) lid_for_print();
    translate([0, -(1.5 * outer_size.y + 20), 0]) panel_for_print();
    // Wall mount on its back, behind the box.
    translate([0, mount_back_y + 10 + plate_length, 0]) mount_for_print();
} else if (part == "assembled") {
    assembled();
    // `%` makes this a see-through "background" part: shown in preview
    // (F5) only, never exported. CGAL renders (F6, STL) skip it.
    %translate([-roll_height / 2, 0, t + roll_diameter / 2]) rotate([0, 90, 0])
        cylinder(h = roll_height, d = roll_diameter);
} else if (part == "open") {
    box();
    front_panel();
    on_box_back() wall_mount();
    swing_open(open_angle) translate([0, 0, box_height]) lid();
} else if (part == "box") {
    box();
} else if (part == "front_panel") {
    panel_for_print();
} else if (part == "front_panel_label") {
    on_panel_for_print() label();
} else if (part == "lid") {
    lid_for_print();
} else if (part == "wall_mount") {
    mount_for_print();
} else if (part == "cross_section") {
    difference() {
        assembled();
        translate([0, -outer_size.y, -eps])
            cube([outer_size.x, 2 * outer_size.y + 2 * mount_standoff, 2 * box_height]);
    }
}


// =========================================================================
// COMPONENT MODULES
// =========================================================================

// The box with its lid on, sitting in its wall mount.
module assembled() {
    box();
    front_panel();
    translate([0, 0, box_height]) lid();
    on_box_back() wall_mount();
}

// Turns the lid (as it sits on the box) open by `angle` about the hinge.
module swing_open(angle) {
    // Negative about X so the front of the lid swings up.
    translate([0, hinge_y, hinge_z]) rotate([-angle, 0, 0])
        translate([0, -hinge_y, -hinge_z]) children();
}

// The open box, sitting on the bed.
module box() {
    difference() {
        union() {
            rounded_rect_sweep(outer_size, corner_radius) wall_profile();
            box_floor();
            mount_rail();
            for (side = [-1, 1]) hinge_ear(side);
            for (side = [-1, 1]) panel_rib(side);
        }
        front_opening_cutter();
        for (side = [-1, 1]) hinge_slot(side);
        if (cat_heads) for (side = [-1, 1]) cat_head_cutter(side);
    }
    // Added after the opening is cut, so they round over its raw edges.
    front_opening_beads();
}

// 2D cross-section of a wall, for rounded_rect_sweep(): x is the distance
// out from the corner centres (the outside of the box is x =
// corner_radius) and y is height. A rounded bottom edge, a half-round
// rim and a fillet onto the floor.
module wall_profile() {
    // offset(r = -F) after offset(delta = +F) is the standard OpenSCAD
    // trick to fillet inside corners: grow with sharp corners, then
    // shrink back with round ones. Outside corners are unchanged.
    offset(r = -floor_fillet_radius) offset(delta = floor_fillet_radius) {
        // The wall itself: the hull() of its rounded bottom corner and
        // its half-round rim.
        hull() {
            translate([corner_radius - t, 0]) square([t - edge_radius, eps]);
            translate([corner_radius - edge_radius, edge_radius]) circle(r = edge_radius);
            translate([corner_radius - t / 2, rim_center_z]) circle(d = t);
        }
        // A strip of floor, so the fillet has an inside corner to fill.
        // It overlaps box_floor(), which fills the middle.
        translate([corner_radius - t - floor_fillet_radius - 1, 0])
            square([floor_fillet_radius + 1 + t - edge_radius, t]);
    }
}

// The floor inside the walls (overlapping into them).
module box_floor() {
    linear_extrude(t)
        rounded_rect(inner_size + [t, t], inner_corner_radius + t / 2);
}

// 2D rectangle of the given size with rounded corners, centred.
module rounded_rect(size, r) {
    offset(r = r) square(size - [2 * r, 2 * r], center = true);
}

// Cuts the big opening down from the rim of the front wall (the front
// panel fills it), along the
// middle of the wall's thickness so the beads can round it over.
// rotate([90, 0, 0]) stands the 2D shape up in the front wall's plane
// (x across, y becomes height) and extrudes it through the wall.
module front_opening_cutter() {
    translate([0, -outer_size.y / 2 + t + eps, 0]) rotate([90, 0, 0])
        linear_extrude(t + 2 * eps)
            polygon(concat(
                [for (p = front_opening_path()) [p.x, p.z]],
                [[opening_half + slot_corner_radius, box_height + 1],
                 [-(opening_half + slot_corner_radius), box_height + 1]]));
}

// Rounds the opening's edges with a bead of spheres along its outline.
module front_opening_beads() {
    sphere_chain(front_opening_path(), bead_diameter, $fn = bead_fn);
}

// The opening's outline as 3D points in the middle of the front wall,
// left to right: down from the rim around a rounded top corner, down the
// side, around a rounded bottom corner, along the bottom, and back up the
// other side to the rim. It meets the rim's half-round level and level.
function front_opening_path() =
    let(steps = max(4, ceil($fn / 8)),
        half = opening_half,
        r = slot_corner_radius,
        right = concat(
            // Bottom corner: from the bottom edge, curving up the side.
            [for (i = [0 : steps]) let(a = -90 + 90 * i / steps)
                [half - r + r * cos(a), opening_bottom_z + r + r * sin(a)]],
            // Top corner: from the side, curving out to meet the rim.
            [for (i = [0 : steps]) let(a = 180 - 90 * i / steps)
                [half + r + r * cos(a), rim_center_z - r + r * sin(a)]]),
        left = [for (i = [len(right) - 1 : -1 : 0]) [-right[i].x, right[i].y]])
    [for (p = concat(left, right)) [p.x, front_mid_y, p.y]];

// A rib on the floor behind one end of the front panel (side = -1 or
// +1), running from the end wall to the edge of the opening (clear of
// the lid's lip).
module panel_rib(side) {
    y0 = panel_back_y + panel_clearance;
    mirror([side < 0 ? 1 : 0, 0, 0])
        rounded_box([opening_half, y0, 0],
                    [outer_size.x / 2 - t + 0.5, y0 + rib_thickness, box_height - t],
                    edge_radius);
}

// The front panel with the bag slot, as it sits in the box.
module front_panel() {
    difference() {
        panel_blank();
        // The slot, cut along the middle of the panel so the beads can
        // round it over. rotate([90, 0, 0]) stands the 2D shape up in the
        // panel's plane and extrudes it through the panel.
        translate([0, panel_back_y + eps, 0]) rotate([90, 0, 0])
            linear_extrude(panel_thickness + 2 * eps)
                polygon([for (p = panel_slot_path()) [p.x, p.z]]);
        // The pocket the label fills: the label, poking out of the front
        // face by eps so the cut is clean.
        label(extra = eps);
    }
    // Round the slot's edges, trimmed to the panel's faces.
    intersection() {
        sphere_chain(panel_slot_path(), panel_bead_diameter, $fn = bead_fn);
        translate([-panel_half, panel_front_y, panel_bottom_z])
            cube([2 * panel_half, panel_thickness, panel_top_z - panel_bottom_z]);
    }
}

// The plain panel: a flat slab with every edge rounded. Its side
// profile is a rectangle rounded with the offset() trick, extruded across
// the box; the intersection() with a rounded box rounds off its ends.
module panel_blank() {
    intersection() {
        // rotate([90, 0, 90]) stands the side profile (y, z) up and
        // extrudes it along +X.
        translate([-panel_half, 0, 0]) rotate([90, 0, 90])
            linear_extrude(2 * panel_half)
                offset(r = panel_edge_radius) offset(delta = -panel_edge_radius)
                    translate([panel_front_y, panel_bottom_z])
                        square([panel_thickness, panel_top_z - panel_bottom_z]);
        rounded_box([-panel_half, panel_front_y - 1, panel_bottom_z - 1],
                    [panel_half, panel_back_y + 1, panel_top_z + 1], panel_edge_radius);
    }
}

// The slot's outline as 3D points in the middle of the panel: a rounded
// rectangle, ending where it starts so the bead is a closed loop.
function panel_slot_path() =
    let(steps = max(4, ceil($fn / 8)),
        r = slot_corner_radius,
        hx = slot_length / 2 - r,
        hz = slot_height / 2 - r,
        corners = [[hx, hz, 0], [-hx, hz, 90], [-hx, -hz, 180], [hx, -hz, 270]],
        loop = [for (c = corners, i = [0 : steps])
                    let(a = c[2] + 90 * i / steps)
                    [c[0] + r * cos(a), panel_mid_y, slot_center_z + c[1] + r * sin(a)]])
    concat(loop, [loop[0]]);

// The label's letters, as they sit in the panel: inlaid flush with its
// front face, label_depth deep. `extra` makes them stick out of the face
// that much, for cutting the pocket they fit in.
module label(extra = 0) {
    if (label_text != "")
        // rotate([90, 0, 0]) stands the 2D text up facing -Y (readable
        // from the front) and turns the extrusion towards -Y, so it runs
        // from the pocket's floor out to the front face.
        translate([0, panel_front_y + label_depth, label_center_z]) rotate([90, 0, 0])
            linear_extrude(label_depth + extra)
                text(label_text, size = label_size, font = label_font,
                     halign = "center", valign = "center");
}

// The panel lying flat for printing: front face on the bed.
module panel_for_print() {
    on_panel_for_print() front_panel();
}

// Moves its children from the panel's place in the box to where the
// panel lies for printing. Both the panel and its label use this, so their
// STLs line up exactly in the slicer.
module on_panel_for_print() {
    // rotate([90, 0, 0]) turns -Y (the front face) to face down; the
    // panel then runs from y = -panel_top_z to y = -panel_bottom_z.
    translate([0, 0, -panel_front_y]) rotate([90, 0, 0]) children();
}

// A cat head pressed into one end wall (side = -1 or +1), with rounded
// edges. A single cut would leave a sharp edge around the rim, so it's
// built from nested slabs: the deeper the slab, the less it's grown with
// offset(), following a quarter circle.
module cat_head_cutter(side) {
    steps = 4;
    r = cat_head_depth;
    // mirror() flips the -X end's copy, so both face outwards.
    mirror([side < 0 ? 1 : 0, 0, 0])
        for (i = [1 : steps]) {
            d = r * i / steps;  // how deep this slab goes
            grow = r - sqrt(r * r - (r - d) * (r - d));
            // rotate([90, 0, 90]) stands the 2D shape up on the end wall
            // (2D x along Y, 2D y up) and extrudes it along +X.
            translate([outer_size.x / 2 - d, 0, cat_head_center_z]) rotate([90, 0, 90])
                linear_extrude(d + eps)
                    offset(r = grow) cat_head_2d(cat_head_size);
        }
}

// A cat's head facing you, `width` wide, centred on its face: a round
// face with two pointed ears, every corner rounded: a plain silhouette.
module cat_head_2d(width) {
    round_r = 0.04 * width;
    // offset(r = +) then offset(r = -) rounds the inside corners (where
    // the ears meet the face); the next pair rounds the outside corners
    // (the ear tips).
    offset(r = round_r) offset(r = -2 * round_r) offset(r = round_r)
        scale(width) union() {
            scale([1, 0.85]) circle(d = 1);
            for (s = [-1, 1]) scale([s, 1])
                polygon([[0.12, 0.38], [0.44, 0.62], [0.47, 0.05]]);
        }
}

// One hinge ear, on top of the end wall at the back (side = -1 or +1).
// Its inner face is thicker than the wall below it, so it widens out
// over a 45-degree slope that prints without supports.
module hinge_ear(side) {
    x_out = outer_size.x / 2;
    x_in = x_out - hinge_ear_thickness;
    overhang = hinge_ear_thickness - t;
    y0 = outer_size.y / 2 - hinge_ear_length;
    y1 = outer_size.y / 2;
    // Keep it inside the box's rounded outline.
    intersection() {
        mirror([side < 0 ? 1 : 0, 0, 0])
            hull() {
                rounded_box([x_in, y0, box_height - t], [x_out, y1, ear_top_z], edge_radius);
                translate([x_out - t, y0 + edge_radius, box_height - t - overhang - 1])
                    cube([t, hinge_ear_length - 2 * edge_radius, 1]);
            }
        linear_extrude(ear_top_z + 1) rounded_rect(outer_size, corner_radius);
    }
}

// The pin's hole through an ear, with a slot down from the top that is a
// little narrower than the pin, so the pin snaps in. The top of the slot
// flares out to guide the pin in.
module hinge_slot(side) {
    neck = hinge_pin_diameter - 2 * hinge_snap;
    mirror([side < 0 ? 1 : 0, 0, 0])
        translate([outer_size.x / 2 - hinge_ear_thickness - eps, 0, 0])
            rotate([90, 0, 90]) linear_extrude(hinge_ear_thickness + 2 * eps) {
                translate([hinge_y, hinge_z]) circle(d = hinge_hole_diameter);
                translate([hinge_y - neck / 2, hinge_z]) square([neck, ear_top_z - hinge_z + 1]);
                // Lead-in: a V at the top of the slot.
                polygon([[hinge_y - neck / 2, ear_top_z - 1.5],
                         [hinge_y + neck / 2, ear_top_z - 1.5],
                         [hinge_y + neck / 2 + 1.5, ear_top_z + eps],
                         [hinge_y - neck / 2 - 1.5, ear_top_z + eps]]);
            }
}

// The lid, as it sits on the box (underside at z = 0): a full-width front
// part, a narrower back part between the hinge ears ending in a full
// round about the hinge axis, the hinge pins, and the front lip.
module lid() {
    lid_front();
    lid_back();
    for (side = [-1, 1]) lid_pin(side);
    lid_front_lip();
}

// The full-width front of the lid: the hull() of four rounded "pucks",
// one per corner, so every edge is round. The front corners match the
// box; the back corners are just big enough to round over.
module lid_front() {
    back_r = lid_thickness;
    hull() {
        for (x = [-1, 1]) {
            translate([x * (outer_size.x / 2 - corner_radius), -outer_size.y / 2 + corner_radius, 0])
                lid_puck(corner_radius);
            translate([x * (outer_size.x / 2 - back_r), lid_notch_y - back_r, 0])
                lid_puck(back_r);
        }
    }
}

// A round disc of radius r and the lid's thickness, its top and bottom
// edges rounded by edge_radius.
module lid_puck(r) {
    rounded_puck(r, lid_thickness, edge_radius);
}

// The narrow back of the lid: the hull() of four spheres, each as thick
// as the lid, so all its edges are a full round. The back pair sits at
// the hinge axis's height, so the back edge reaches lid_back_y and its
// round turns about the axis without catching on the back wall.
module lid_back() {
    r = lid_thickness / 2;
    hull()
        for (x = [-1, 1], y = [lid_notch_y - lid_thickness, lid_back_y - r])
            translate([x * (lid_back_half_width - r), y, r]) sphere(r = r);
}

// A hinge pin sticking out of one end of the lid's back, into an ear.
// rotate([0, 90, 0]) points the cylinder along +X; the pin's tip edge is
// rounded with the offset() trick on its 2D profile.
module lid_pin(side) {
    length = hinge_gap + hinge_ear_thickness - 0.6;
    mirror([side < 0 ? 1 : 0, 0, 0])
        translate([lid_back_half_width - lid_thickness / 2, hinge_y, lid_thickness / 2])
            rotate([0, 90, 0])
                rotate_extrude()
                    offset(r = 0.5) offset(delta = -0.5)
                        square([hinge_pin_diameter / 2, length + lid_thickness / 2]);
}

// The lip that hangs down just behind the front panel, holding its top
// edge in place when the lid is shut.
module lid_front_lip() {
    rounded_box([-lid_lip_half, lid_lip_y, -lid_lip_height],
                [lid_lip_half, lid_lip_y + lid_lip_thickness, lid_thickness / 2],
                lid_lip_thickness / 2 - 0.01);
}

// The lid flipped over for printing: top on the bed, lip pointing up.
module lid_for_print() {
    translate([0, 0, lid_thickness]) rotate([180, 0, 0]) lid();
}

// Rail on the back of the box that slides onto the wall plate.
module mount_rail() {
    on_box_back()
        snap_rail(
            rail_width = mount_width,
            rail_depth = rail_depth,
            rail_height = rail_height,
            groove_top = groove_top_z,
            width = plate_width,
            thickness = plate_thickness,
            dovetail_angle = dovetail_angle,
            clearance = slide_clearance,
            bump = snap_bump,
            bump_height = snap_bump_height,
            edge_radius = mount_edge_radius);
}

// Moves wall-plate coordinates (y out from the wall) onto the box: the
// wall is at the rail's back face and "out from the wall" is -Y.
module on_box_back() {
    translate([0, mount_back_y, 0]) rotate([0, 0, 180]) children();
}

// The one-piece wall mount, standing as it goes on the wall (plate
// coordinates): a floor the box sits on, a lip along its front, a flange
// up the wall either side of the box's rail, the dovetail plate standing
// up in the middle, which the box's groove slides down over, and the
// bracket underneath. The box's weight rests on the floor, so its back
// wall doesn't flex when a roll is pushed in.
module wall_mount() {
    difference() {
        union() {
            tray_floor();
            for (side = [-1, 1]) tray_flange(side);
            if (tray_lip_height > 0) tray_lip();
            mount_plate();
            bracket_back();
            for (x = gusset_xs) bracket_gusset(x);
        }
        for (x = tray_screw_xs)
            translate([x, 0, 0])
                snap_screw_hole(tray_screw_z, tray_flange_thickness,
                                screw_hole_diameter, screw_head_diameter);
        for (x = bracket_screw_xs)
            translate([x, 0, 0])
                snap_screw_hole(bracket_screw_z, bracket_back_thickness,
                                screw_hole_diameter, screw_head_diameter);
    }
}

// The bracket's back plate, down the wall under the floor. Its top is
// buried in the floor so only its outer edges show, all rounded.
module bracket_back() {
    rounded_box([-tray_half_length, 0, -bracket_depth],
                [tray_half_length, bracket_back_thickness, -tray_thickness / 2],
                mount_edge_radius);
}

// One gusset at x: the hull() of three spheres, one at each corner of
// the triangle (bottom of the back plate, and under the floor at the
// wall and out at the front), so every edge is a full round. The two top
// spheres sit inside the floor, joining the gusset to it.
module bracket_gusset(x) {
    r = gusset_thickness / 2;
    hull()
        for (yz = [[r, -bracket_depth + r],
                   [r, -tray_thickness / 2],
                   [gusset_reach, -tray_thickness / 2]])
            translate([x, yz[0], yz[1]]) sphere(r = r);
}

// The dovetail plate, with this model's settings. It starts at the
// bottom of the floor, so it's solidly joined to it and its rounded
// bottom end is buried. Without prongs (prong_length = 0) it's a plain
// bar: prongs joined to the floor couldn't flex, and the floor holds the
// box up anyway.
module mount_plate() {
    translate([0, 0, -tray_thickness])
        snap_plate(
            length = plate_length + tray_thickness,
            width = plate_width,
            thickness = plate_thickness,
            dovetail_angle = dovetail_angle,
            bump = snap_bump,
            bump_height = snap_bump_height,
            prong_length = 0,
            screw_zs = plate_screw_zs + [1, 1] * tray_thickness,
            screw_hole_diameter = screw_hole_diameter,
            screw_head_diameter = screw_head_diameter,
            edge_radius = mount_edge_radius);
}

// The floor: the hull() of four rounded pucks, like lid_front(). The
// front corners follow the box's; the back ones (against the wall) are
// just big enough to round over (a puck must be wider than twice its
// edge radius, or offset() shrinks it to nothing).
module tray_floor() {
    back_r = tray_thickness;
    hull()
        for (x = [-1, 1]) {
            translate([x * (tray_half_length - corner_radius), tray_front_y - corner_radius,
                       -tray_thickness])
                rounded_puck(corner_radius, tray_thickness, mount_edge_radius);
            translate([x * (tray_half_length - back_r), back_r, -tray_thickness])
                rounded_puck(back_r, tray_thickness, mount_edge_radius);
        }
}

// One half of the flange (side = -1 or +1), from the rail's notch out to
// the end of the tray. It starts at the bottom of the floor so its
// rounded bottom edges are buried in it.
module tray_flange(side) {
    mirror([side < 0 ? 1 : 0, 0, 0])
        rounded_box([tray_notch_half, 0, -tray_thickness],
                    [tray_half_length, tray_flange_thickness, tray_flange_height],
                    mount_edge_radius);
}

// The lip along the front: the hull() of four spheres, two buried in the
// floor and two at its top, set out by its height so it leans out at 45
// degrees. Printed on the mount's back, that lean is what lets it print
// without supports.
module tray_lip() {
    r = tray_lip_thickness / 2;
    hull()
        for (x = [-1, 1], yz = [[tray_lip_y + r, -r],
                                [tray_lip_y + tray_lip_height + r, tray_lip_height - r]])
            translate([x * (tray_lip_half - r), yz[0], yz[1]]) sphere(r = r);
}

// The mount as printed: on its back, the wall side on the bed. rotate()
// by 90 degrees about X turns "out from the wall" (+Y) into "up" (+Z);
// the plate then runs along -Y, from y = -plate_length to y =
// bracket_depth.
module mount_for_print() {
    rotate([90, 0, 0]) wall_mount();
}

// A round disc of radius r and height h, its top and bottom edges
// rounded by edge_r. rotate_extrude() spins the 2D profile (a rectangle
// with its outer corners rounded by the offset() trick) about Z.
module rounded_puck(r, h, edge_r) {
    rotate_extrude()
        offset(r = edge_r) offset(delta = -edge_r)
            square([r, h]);
}
