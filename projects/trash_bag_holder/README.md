# Trash Bag Roll Holder

A wall-mounted tube for a roll of trash bags. The bags feed out through a slot down the front, which widens near the top so you can grab the first bag. Pull a bag down and tear it off with one hand. Inspired by the [Trash Bag Dispenser](https://makerworld.com/en/models/2906256-trash-bag-dispenser-customizable) on MakerWorld, rebuilt from scratch in OpenSCAD.

![Front](docs/front.png)
![Back, on its wall plate](docs/back.png)

## Design

* **Sized from your roll.** Set `roll_diameter` and `roll_height` and the tube is built around them, plus `roll_clearance` so the roll drops in and spins.
* **Rounded edges everywhere.** The rim, floor and floor hole come from a rounded 2D profile spun with `rotate_extrude()`. The slot edges are rounded with a "bead": a chain of small spheres hulled along the slot outline, in the middle of the wall.
* **Snap-on wall plate** (`mount_type = "snap_plate"`, the default). Screw the plate to the wall first, with nothing in the way of your screwdriver. Then line the holder's back groove up with the top of the plate and slide the holder down until it clicks. To take it off, lift it firmly.
  * The plate is a dovetail bar: wider at the front than at the wall, so the holder's matching groove can't pull away from the wall.
  * Its bottom is split into two springy prongs with small bumps on their sides. They squeeze together as the holder slides down, then spring into notches in the groove.
  * Other options: `"screws"` puts countersunk holes through the holder's back (drive them through the front slot), and `"tape"` leaves a flat back for double-sided tape.
* **Floor hole** so you can push the roll up and out.
* **No supports.** The holder prints upright, floor on the bed; the wall plate prints lying on its back.

![Cross section](docs/cross_section.png)

## Parameters

Open [`trash_bag_holder.scad`](trash_bag_holder.scad) and use the Customizer panel. The main ones:

| Parameter | Default | What it does |
| --- | --- | --- |
| `roll_diameter` | `70` | Diameter of your bag roll (mm). |
| `roll_height` | `160` | Height of the roll (how wide the bags are folded). The inside of the tube is this tall. |
| `roll_clearance` | `2` | Extra room around the roll, across the diameter. |
| `wall_thickness` | `2` | Wall thickness; also sets how round the rim and slot edges are. |
| `slot_width` | `7` | Width of the slot the bags come out of. |
| `slot_top_width` | `26` | Width of the slot opening at the very top. |
| `slot_flare_height` | `35` | How far down from the top the slot starts to widen. |
| `mount_type` | `snap_plate` | `snap_plate`, `screws` or `tape`. |
| `mount_width` / `mount_standoff` | `30` / `5` | Size of the back rail. The snap plate's groove needs a standoff of about 5. |
| `screw_hole_diameter` / `screw_head_diameter` | `4` / `8` | Fit your screws. |
| `slide_clearance` | `0.25` | Gap between plate and groove. Raise it if the holder is hard to slide on. |
| `snap_bump` | `0.6` | How far the snap bumps stick out. Bigger is a firmer click. |

With the defaults the holder is 76 mm across, 81 mm deep (front to wall) and 162 mm tall, and the wall plate is 18 × 4 × 156 mm. The exact size is printed in the OpenSCAD console.

## Print settings

![Print layout](docs/print_layout.png)

Export with the default `part = "print_layout"` to get the holder and wall plate together, or pick `holder` / `wall_plate` to print one.

* **Material:** PLA or PETG.
* **Orientation:** As exported, floor on the bed. No supports.
* **Walls:** 3, so the 2 mm wall prints solid. 10–15% infill is plenty.
* **Layer height:** 0.2 mm.
