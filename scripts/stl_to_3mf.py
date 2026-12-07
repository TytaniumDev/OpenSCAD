#!/usr/bin/env python3
"""Combine STLs into one multi-colour 3MF, as one object made of coloured parts.

OpenSCAD 2021.01 can't export colours, so a multi-colour model is exported
as one STL per colour (all in the same coordinates) and joined here. Slicers
such as Bambu Studio and PrusaSlicer load the result as a single object with
one part per STL, each part already set to its colour.

Usage:
  scripts/stl_to_3mf.py <out.3mf> <part.stl>:<#RRGGBB> [<part.stl>:<#RRGGBB> ...]

Example:
  scripts/stl_to_3mf.py panel.3mf panel.stl:#1A1A1A label.stl:#FFFFFF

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


def model_xml(parts):
    """The 3MF model: one coloured mesh object per part, and one object that
    groups them as components, so slicers treat them as one object."""
    materials = "\n".join(
        f"<base name={quoteattr(name)} displaycolor={quoteattr(color)}/>"
        for name, color, _ in parts
    )
    objects = []
    for i, (name, _, triangles) in enumerate(parts):
        objects.append(
            f'<object id="{i + 2}" type="model" name={quoteattr(name)} pid="1" pindex="{i}">'
            + mesh_xml(triangles) + "</object>"
        )
    group_id = len(parts) + 2
    components = "".join(f'<component objectid="{i + 2}"/>' for i in range(len(parts)))
    objects.append(f'<object id="{group_id}" type="model"><components>{components}</components></object>')
    return (
        '<?xml version="1.0" encoding="UTF-8"?>\n'
        f'<model unit="millimeter" xml:lang="en-US" xmlns="{CORE_NS}">\n'
        f'<resources>\n<basematerials id="1">\n{materials}\n</basematerials>\n'
        + "\n".join(objects)
        + f'\n</resources>\n<build><item objectid="{group_id}"/></build>\n</model>\n'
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
    parts = []
    for arg in argv[2:]:
        path, sep, color = arg.rpartition(":")
        if not sep or not re.fullmatch(r"#[0-9A-Fa-f]{6}", color):
            print(f"expected <file.stl>:<#RRGGBB>, got {arg!r}", file=sys.stderr)
            return 2
        name = os.path.splitext(os.path.basename(path))[0]
        parts.append((name, color.upper(), read_stl(path)))
    with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
        z.writestr("[Content_Types].xml", CONTENT_TYPES)
        z.writestr("_rels/.rels", RELS)
        z.writestr("3D/3dmodel.model", model_xml(parts))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
