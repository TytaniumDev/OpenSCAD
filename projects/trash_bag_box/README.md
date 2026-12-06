# Trash Bag Box

A wall-mounted, rounded rectangular box for a roll of trash bags lying on its side. Flip open the hinged lid to drop a roll in, then pull bags straight out through the opening along the front, just under the lid. It hangs on the same snap-on wall plate as the [round trash bag holder](../trash_bag_holder/).

![Closed](docs/front.png)
![Open](docs/open.png)

## Design

* **Sized from your roll.** Set `roll_diameter` (default 102) and `roll_height` (default 224, the width of the folded bags). The roll lies along the box's length.
* **Front opening at the top of the front wall.** The box prints upright, so a slot lower down would need a 220 mm+ bridge for its top edge. Cut down from the rim instead, it prints cleanly. The lid's front lip hangs inside the opening, so bags pass under the lip and out the front.
* **Snap-in hinged lid.** A short pin on each end of the lid's back edge snaps down into a slot in an "ear" on each end wall. There are no extra parts, and the lid pulls off again for cleaning. On the wall it opens just past upright (about 96°) and rests against the wall. The lid's back edge is a full round about the hinge axis, so it swings without hitting anything (checked at several angles).
* **Snap-on wall plate.** Screw the plate to the wall, line the groove on the box's back up with the top of the plate, and slide the box down until it clicks. It's the shared `lib/snap_wall_plate.scad`.
* **Rounded edges everywhere.** The walls are one rounded 2D cross-section swept around the box with `rounded_rect_sweep()` (`lib/shapes.scad`), and the opening's edges are rounded with a chain of spheres (`sphere_chain()`).

![Cross section](docs/cross_section.png)

## Parameters

Open [`trash_bag_box.scad`](trash_bag_box.scad) and use the Customizer panel. The main ones:

| Parameter | Default | What it does |
| --- | --- | --- |
| `roll_diameter` / `roll_height` | `102` / `224` | Your bag roll. |
| `roll_clearance` | `10` | Extra room around the roll. |
| `slot_height` | `10` | Height of the clear opening the bags come out of. |
| `slot_extra_length` | `4` | How much wider the opening is than the bags. |
| `corner_radius` | `6` | Rounding of the box's corners. Bigger corners make the box longer, because the opening has to fit between them. |
| `hinge_snap` | `0.2` | How tight the lid's pins snap into the ears. Lower it if the lid is hard to snap in. |
| `hinge_clearance` | `0.3` | Play around the hinge pins. |
| `slide_clearance` / `snap_bump` | `0.25` / `0.6` | Wall plate fit and click (same as the round holder). |

With the defaults the box is 250 mm long, 116 mm front to back (121 mm with the rail) and 117 mm tall with the lid. The wall plate is about 108 mm long. The exact size is printed in the OpenSCAD console.

## Print settings

![Print layout](docs/print_layout.png)

* **Bed:** the box is 250 mm long, so it needs a 256 mm bed (e.g. Bambu Lab X1C/P1S) and won't share a plate. The default `print_layout` STL holds all three parts; in Bambu Studio use **Split to objects** and put the box on its own plate. Or export one part at a time with `part = "box"`, `"lid"` or `"wall_plate"`.
* **Orientation:** box upright (floor down), lid upside down (top down), wall plate on its back. No supports.
* **Material:** PLA or PETG. **Walls:** 3. **Infill:** 10–15%. **Layer height:** 0.2 mm.
