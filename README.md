# OpenSCAD Models

A collection of my parametric 3D models, written in [OpenSCAD](https://openscad.org/).

## Projects

| Project | Description |
| --- | --- |
| [Bag clip](projects/bag_clip/) | Springless two-piece sliding bag sealer (chip clip) that prints flat with no supports. |
| [Cat feeder funnel](projects/cat_feeder_funnel/) | Wide, anti-jam funnel that sits in the top of a PetLibro automatic feeder. Prints without supports. |
| [Mosaic stand](projects/mosaic_stand/) | Desk stand that shows a square framed mosaic on its corner as a diamond, leaning back for stability. Prints without supports. |
| [Photosynthesis seed box](projects/photosynthesis_seed_box/) | Tiny box with a sliding, click-shut lid and an embossed seed for the Photosynthesis seed tokens. Prints without supports. |
| [Trash bag box](projects/trash_bag_box/) | Horizontal, wall-mounted box for a roll of trash bags, with a snap-in hinged lid and a slide-in front panel with a two-colour label. Bags pull out a slot halfway down the front. Debossed cat heads on the ends. Hangs on the same snap wall plate, with a support tray underneath. Prints without supports. |
| [Trash bag holder](projects/trash_bag_holder/) | Wall-mounted tube for a roll of trash bags, sized from the roll's diameter and height, that snaps onto a screw-on wall plate. Prints without supports. |

## Layout

```
projects/<name>/       One folder per model
  <name>.scad          Main, parametric source (open this in OpenSCAD)
  <name>.stl           Exported, print-ready mesh
  README.md            What it is, parameters, print settings
  docs/                Render images used by the README
lib/                   Reusable modules shared across projects
scripts/               Render helpers (STL export, PNG previews)
```

## Rendering

Open any `projects/<name>/<name>.scad` file in OpenSCAD and use the Customizer panel to tweak parameters.

From the command line:

```sh
scripts/render.sh              # re-export every project's STL
scripts/render.sh bag_clip     # re-export one project
scripts/render.sh --check      # make sure everything renders, without writing files
scripts/preview.sh bag_clip    # write a PNG preview to build/bag_clip.png
```

Projects with several parts list them in `projects/<name>/parts.txt`, and `scripts/render.sh` also exports each one to `projects/<name>/stl/`. Parts listed in `colors.txt` are also joined into one ready-coloured 3MF there, so the whole model opens in a slicer as a single file.

Every pull request runs `scripts/render.sh --check` in GitHub Actions, so a model that fails to render can't be merged unnoticed.

## License

[MIT](LICENSE)
