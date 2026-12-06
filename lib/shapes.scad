// Shared shape helpers. Only modules and functions: safe to `use`.

// A box between two corners with every edge rounded to radius r: the
// hull() of eight spheres placed r in from each corner.
//   min_corner, max_corner: opposite corners, [x, y, z] (mm)
//   r: edge radius (mm)
module rounded_box(min_corner, max_corner, r) {
    hull()
        for (x = [min_corner.x + r, max_corner.x - r],
             y = [min_corner.y + r, max_corner.y - r],
             z = [min_corner.z + r, max_corner.z - r])
            translate([x, y, z]) sphere(r = r);
}

// A round "bead" along a path of 3D points: each neighbouring pair of
// points becomes the hull() of two spheres. Good for rounding over the
// raw edge of a cut, by running it along the edge.
//   points: list of [x, y, z] (mm)
//   d: bead diameter (mm)
module sphere_chain(points, d) {
    for (i = [0 : len(points) - 2])
        hull() {
            translate(points[i]) sphere(d = d);
            translate(points[i + 1]) sphere(d = d);
        }
}

// Sweeps a 2D profile all the way around a rounded rectangle, centred on
// the origin: straight linear_extrude()s along the sides and 90-degree
// rotate_extrude()s at the corners. Use it for walls and rims whose
// cross-section you want to control, e.g. to round their top edge.
//   size: [x, y] outside size of the rounded rectangle (mm)
//   r: corner radius (mm)
//   children(): the profile, drawn with x = distance out from the corner
//     centres (so the outside of the rectangle is x = r) and y = height.
//     Keep it within 0 <= x <= r.
module rounded_rect_sweep(size, r) {
    cx = size.x / 2 - r;
    cy = size.y / 2 - r;
    // Corners, counter-clockwise from +x +y.
    for (corner = [[1, 1, 0], [-1, 1, 90], [-1, -1, 180], [1, -1, 270]])
        translate([corner[0] * cx, corner[1] * cy, 0]) rotate([0, 0, corner[2]])
            rotate_extrude(angle = 90) children();
    // Sides: [length, distance from centre, rotation]. rotate([90, 0, 90])
    // stands the profile up so it is extruded along +x, facing +y.
    for (side = [[2 * cx, cy, 0], [2 * cy, cx, 270], [2 * cx, cy, 180], [2 * cy, cx, 90]])
        if (side[0] > 0)
            rotate([0, 0, side[2]]) translate([-side[0] / 2, side[1], 0])
                rotate([90, 0, 90]) linear_extrude(side[0]) children();
}
