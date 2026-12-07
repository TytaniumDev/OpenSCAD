#!/usr/bin/env python3
"""Combine STLs into one multi-colour 3MF, ready to open in a slicer.

OpenSCAD 2021.01 can't export colours, so a multi-colour part is exported
as one STL per colour (all in the same coordinates) and joined here.

The arguments after the output file are objects, separated by "/". Each
object is one or more coloured STLs. An object with several STLs becomes
one object made of coloured parts (e.g. a panel and its inlaid label), so
slicers such as Bambu Studio and PrusaSlicer keep them together. The
objects are laid out side by side along Y so they don't overlap.

Usage:
  scripts/stl_to_3mf.py <out.3mf> <a.stl>:<#RRGGBB> [<b.stl>:<#RRGGBB> ...] [/ <c.stl>:<#RRGGBB> ...]

Example (a box, and a black panel with a white label):
  scripts/stl_to_3mf.py set.3mf box.stl:#1A1A1A / panel.stl:#1A1A1A label.stl:#FFFFFF

Uses only the Python standard library.
"""

import os
import re
import struct
import sys
import zipfile
from xml.sax.saxutils import quoteattr

CORE_NS = "http://schemas.microsoft.com/3dmanufacturing/core/2015/02"


def read_stl(path):
    """Return the triangles in an STL file (ASCII or binary) as vertex triples."""
    with open(path, "rb") as f:
        data = f.read()
    # A binary STL is 84 header bytes plus 50 bytes per triangle. Check the
    # size rather than the "solid" keyword: some binary files start with it.
    if len(data) >= 84:
        (count,) = struct.unpack_from("<I", data, 80)
        if len(data) == 84 + 50 * count:
            return [
                tuple(struct.unpack_from("<3f", data, 84 + 50 * i + 12 + 12 * v) for v in range(3))
                for i in range(count)
            ]
    vertices = [
        tuple(float(x) for x in m.groups())
        for m in re.finditer(rb"vertex\s+(\S+)\s+(\S+)\s+(\S+)", data)
    ]
    if not vertices or len(vertices) % 3:
        raise ValueError(f"{path}: not a valid STL")
    return [tuple(vertices[i : i + 3]) for i in range(0, len(vertices), 3)]


def mesh_xml(triangles):
    """3MF <mesh> for the triangles, sharing vertices that are in the same place."""
    index = {}
    vertex_lines = []
    triangle_lines = []
    for tri in triangles:
        ids = []
        for v in tri:
            key = tuple(round(c, 5) for c in v)
            if key not in index:
                index[key] = len(index)
                vertex_lines.append('<vertex x="%g" y="%g" z="%g"/>' % key)
            ids.append(index[key])
        if len(set(ids)) == 3:  # skip triangles that collapsed to a line
            triangle_lines.append('<triangle v1="%d" v2="%d" v3="%d"/>' % tuple(ids))
    return (
        "<mesh><vertices>\n" + "\n".join(vertex_lines) + "\n</vertices><triangles>\n"
        + "\n".join(triangle_lines) + "\n</triangles></mesh>"
    )


def bounds(triangles):
    """Minimum and maximum corner of the triangles' bounding box."""
    points = [v for tri in triangles for v in tri]
    return [min(p[i] for p in points) for i in range(3)], [max(p[i] for p in points) for i in range(3)]


def model_xml(objects, gap=10):
    """The 3MF model. `objects` is a list of objects, each a list of
    (name, colour, triangles) parts. Every part is a mesh object with its
    own colour; an object with several parts also gets a parent object that
    groups them as components. Objects are placed in a row along Y, `gap`
    apart, with each one's bottom on the bed (z = 0)."""
    parts = [part for obj in objects for part in obj]
    materials = "\n".join(
        f"<base name={quoteattr(name)} displaycolor={quoteattr(color)}/>"
        for name, color, _ in parts
    )
    xml = []
    items = []
    next_id = 2  # id 1 is the materials
    part_index = 0
    y = 0.0
    for obj in objects:
        part_ids = []
        for name, _, triangles in obj:
            xml.append(
                f'<object id="{next_id}" type="model" name={quoteattr(name)} pid="1" pindex="{part_index}">'
                + mesh_xml(triangles) + "</object>"
            )
            part_ids.append(next_id)
            next_id += 1
            part_index += 1
        if len(part_ids) == 1:
            item_id = part_ids[0]
        else:
            components = "".join(f'<component objectid="{i}"/>' for i in part_ids)
            xml.append(
                f'<object id="{next_id}" type="model" name={quoteattr(obj[0][0])}>'
                f"<components>{components}</components></object>"
            )
            item_id = next_id
            next_id += 1
        lo, hi = bounds([tri for _, _, triangles in obj for tri in triangles])
        # Centre the object on x = 0, put its front edge at y, and sit it
        # on the bed. A 3MF transform is a 3x4 matrix: rotation, then move.
        move = (-(lo[0] + hi[0]) / 2, y - lo[1], -lo[2])
        items.append(f'<item objectid="{item_id}" transform="1 0 0 0 1 0 0 0 1 %g %g %g"/>' % move)
        y += hi[1] - lo[1] + gap
    return (
        '<?xml version="1.0" encoding="UTF-8"?>\n'
        f'<model unit="millimeter" xml:lang="en-US" xmlns="{CORE_NS}">\n'
        f'<resources>\n<basematerials id="1">\n{materials}\n</basematerials>\n'
        + "\n".join(xml)
        + "\n</resources>\n<build>\n" + "\n".join(items) + "\n</build>\n</model>\n"
    )


CONTENT_TYPES = """<?xml version="1.0" encoding="UTF-8"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
<Default Extension="model" ContentType="application/vnd.ms-package.3dmanufacturing-3dmodel+xml"/>
</Types>
"""

RELS = """<?xml version="1.0" encoding="UTF-8"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
<Relationship Target="/3D/3dmodel.model" Id="rel0" Type="http://schemas.microsoft.com/3dmanufacturing/2013/01/3dmodel"/>
</Relationships>
"""


def main(argv):
    if len(argv) < 3 or argv[1] in ("-h", "--help"):
        print(__doc__.strip())
        return 0 if len(argv) > 1 and argv[1] in ("-h", "--help") else 2
    out = argv[1]
    objects = [[]]
    for arg in argv[2:]:
        if arg == "/":
            objects.append([])
            continue
        path, sep, color = arg.rpartition(":")
        if not sep or not re.fullmatch(r"#[0-9A-Fa-f]{6}", color):
            print(f"expected <file.stl>:<#RRGGBB> or /, got {arg!r}", file=sys.stderr)
            return 2
        name = os.path.splitext(os.path.basename(path))[0]
        objects[-1].append((name, color.upper(), read_stl(path)))
    if not all(objects):
        print("every object needs at least one STL", file=sys.stderr)
        return 2
    with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
        z.writestr("[Content_Types].xml", CONTENT_TYPES)
        z.writestr("_rels/.rels", RELS)
        z.writestr("3D/3dmodel.model", model_xml(objects))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
