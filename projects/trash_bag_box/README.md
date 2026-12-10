# Trash Bag Box

A wall-mounted, rounded rectangular box for a roll of trash bags lying on its side. Flip open the hinged lid to drop a roll in, then pull bags straight out through the slot halfway down the front. It sits in a one-piece wall mount: a tray that takes its weight, with a dovetail plate that its back slides down over.

![Closed](docs/front.png)
![Open](docs/open.png)

## Design

* **Sized from your roll.** Set `roll_diameter` (default 102) and `roll_height` (default 224, the width of the folded bags). The roll lies along the box's length.
* **Slide-in front panel with the slot.** The box prints upright, so a slot halfway down its own front wall would need a 220 mm+ bridge for its top edge. Instead the slot is in a separate front panel that prints flat. The box's front wall has a big opening, and the panel slides down into it from the top, behind the front wall. Ribs behind its ends stop it falling inwards, and the lid's front lip holds its top edge when the lid is shut, so pulling a bag can't lift the lid.
* **Snap-in hinged lid.** A short pin on each end of the lid's back edge snaps down into a slot in an "ear" on each end wall. There are no extra parts, and the lid pulls off again for cleaning. On the wall it opens just past upright (about 96°) and rests against the wall. The lid's back edge reaches past the hinge to within `lid_back_clearance` (0.5 mm) of the back wall, so there's no gap there when it's shut. As the lid opens, that strip swings down into the box. Its edge is a full round about the hinge axis, so it swings without hitting anything (checked at several angles).
* **One-piece wall mount.** A tray the box sits in, with the dovetail plate from the shared `lib/snap_wall_plate.scad` standing up from the back of its floor. Under the floor, four gussets and a back plate brace it like a shelf bracket, so it holds several pounds in PETG: the gussets carry the floor's load down to the bottom of the back plate, which pushes against the wall, while the screws higher up hold the top in. Screw it to the wall (three screws along the bottom of the back plate, one in each flange behind the box, and two up the plate; use the flange and bottom screws at least, into studs or proper anchors), line the groove on the box's back up with the top of the plate, and slide the box down until it sits on the floor. The floor takes the box's weight, so its back wall doesn't flex when you push a roll in. It runs under the whole box with a low lip along the front, and its flanges stand in the 5 mm gap behind the box, either side of the rail. The plate is joined to the floor, so it has no snap prongs (they couldn't flex): the box doesn't click on, it just sits in the tray, and lifts straight off. The notches for the old plate's bumps are still in the box's groove, unused.

  ![Wall mount](docs/wall_mount.png)
* **Two-colour label.** "Litter Robot Bags" is inlaid flush into the front of the panel, 0.6 mm deep, above the slot. The letters are a separate part (`part = "front_panel_label"`) in exactly the same place as the panel, so a slicer can print them in a second colour. Since the panel prints face down, the colour change only happens in its first three layers.
* **Cat heads.** A cat's head is pressed 0.8 mm into each end wall, as a plain silhouette with its edges rounded over.
* **Rounded edges everywhere.** The walls are one rounded 2D cross-section swept around the box with `rounded_rect_sweep()` (`lib/shapes.scad`), and the opening's edges are rounded with a chain of spheres (`sphere_chain()`).

![Cross section](docs/cross_section.png)

## Parameters

Open [`trash_bag_box.scad`](trash_bag_box.scad) and use the Customizer panel. The main ones:

| Parameter | Default | What it does |
| --- | --- | --- |
| `roll_diameter` / `roll_height` | `102` / `224` | Your bag roll. |
| `roll_clearance` | `10` | Extra room around the roll. |
| `slot_height` | `10` | Height of the slot the bags come out of. |
| `slot_extra_length` | `4` | How much wider the slot is than the bags. |
| `slot_position` | `0.5` | Height of the slot as a fraction of the box (0.5 = halfway down). |
| `panel_clearance` | `0.3` | Gap around the front panel. Raise it if the panel is hard to slide in. |
| `corner_radius` | `6` | Rounding of the box's corners. Bigger corners make the box longer, because the front panel has to fit between them. |
| `hinge_snap` | `0.2` | How tight the lid's pins snap into the ears. Lower it if the lid is hard to snap in. |
| `hinge_clearance` | `0.3` | Play around the hinge pins. |
| `label_text` / `label_size` | `"Litter Robot Bags"` / `18` | The front panel's label. Leave the text empty for none. |
| `label_depth` | `0.6` | How deep the label is inlaid. Use a multiple of your layer height. |
| `cat_heads` / `cat_head_size` | on / `70` | The cat heads on the ends. |
| `lid_back_clearance` | `0.5` | Gap between the lid's back edge and the back wall. |
| `tray_thickness` / `tray_lip_height` | `4` / `6` | The mount's floor and front lip. |
| `tray_flange_height` | `30` | How far the mount's flanges reach up behind the box. |
| `bracket_depth` | `50` | How far the bracket under the tray reaches down the wall. Deeper is stronger. |
| `gusset_count` / `gusset_thickness` | `4` / `5` | The gussets under the tray. |
| `slide_clearance` | `0.25` | Fit of the box's groove on the mount's plate. |

With the defaults the box is 251 mm long, 116 mm front to back (121 mm with the rail) and 117 mm tall with the lid. The wall mount is 251 × 128 mm and 158 mm tall (50 mm of that is the bracket below the box). The exact sizes are printed in the OpenSCAD console.

## Print settings

![Print layout](docs/print_layout.png)

* **Font:** the label uses Liberation Sans Bold (`fonts-liberation` on Linux; on macOS/Windows install it or set `label_font` to a font you have).
* **Bed:** the box and lid are 251 mm long and the front panel 240 mm, so they need a 256 mm bed (e.g. Bambu Lab X1C/P1S) and each needs its own plate. Each part has its own STL in [`stl/`](stl/): `trash_bag_box_box.stl`, `_front_panel.stl`, `_front_panel_label.stl`, `_lid.stl` and `_wall_mount.stl` (251 × 158 mm on the bed, 128 mm tall). The project's main `trash_bag_box.stl` holds the box, lid, panel and mount in one file (not the label). To make your own, set `part` to `"box"`, `"front_panel"`, `"front_panel_label"`, `"lid"` or `"wall_mount"`.
* **Everything in one file (Bambu Studio):** open [`stl/trash_bag_box_all_parts.3mf`](stl/trash_bag_box_all_parts.3mf). It holds the box, lid, wall mount and front panel, each already in its print orientation. The panel and its label are one object with two parts, black and white; the rest are black. Change any part's filament in the object list. The parts are too big to share a plate, so give each its own plate (add plates and drag them across, or select all and **Arrange**). The label looks mirrored from above in the slicer because it is on the bed side; it reads correctly on the front of the box.
* **Orientation:** box upright (floor down), front panel flat (front face down), lid upside down (top down), wall mount on its back (wall side down, floor and gussets standing up). Printing the mount on its back means each layer runs the whole width, and the lip leans out at 45° so it needs no support. Use 4 walls and 25%+ infill for the mount. No supports.
* **Mounting:** screw the wall mount to the wall, level, then slide the box down onto its plate until it sits on the floor.
* **Assembly:** open the lid, slide the front panel down into the front of the box (slot side out), drop the roll in, feed the first bag out through the slot, and close the lid.
* **Material:** PLA or PETG. **Walls:** 3. **Infill:** 10–15%. **Layer height:** 0.2 mm.
