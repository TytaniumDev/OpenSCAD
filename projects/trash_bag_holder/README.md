# Trash Bag Roll Holder

A wall-mounted tube for a roll of trash bags. The bags feed out through a slot down the front, which widens near the top so you can grab the first bag. Pull a bag down and tear it off with one hand. Inspired by the [Trash Bag Dispenser](https://makerworld.com/en/models/2906256-trash-bag-dispenser-customizable) on MakerWorld, rebuilt from scratch in OpenSCAD.

![Front](docs/front.png)
![Back](docs/back.png)

## Design

* **Sized from your roll.** Set `roll_diameter` and `roll_height` and the tube is built around them, plus `roll_clearance` so the roll drops in and spins.
* **Rounded edges everywhere.** The rim, floor and floor hole come from a rounded 2D profile spun with `rotate_extrude()`. The slot edges are rounded with a "bead": a chain of small spheres hulled along the slot outline, in the middle of the wall.
* **Flat back rail** for two screws or double-sided tape. The screw holes are countersunk from inside the tube; drive the screws through the front slot with a long screwdriver.
* **Floor hole** so you can push the roll up and out.
* **No supports.** It prints upright, floor on the bed.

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
| `mount_width` / `mount_standoff` | `30` / `3` | Size of the flat back rail. |
| `screw_holes` | `true` | Turn off to mount with tape only. |
| `screw_hole_diameter` / `screw_head_diameter` | `4` / `8` | Fit your screws. |

With the defaults the holder is 76 mm across, 79 mm deep (front to wall) and 162 mm tall. The exact size is printed in the OpenSCAD console.

## Print settings

* **Material:** PLA or PETG.
* **Orientation:** As exported, floor on the bed. No supports.
* **Walls:** 3, so the 2 mm wall prints solid. 10–15% infill is plenty.
* **Layer height:** 0.2 mm.
