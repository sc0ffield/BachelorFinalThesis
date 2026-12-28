#!/usr/bin/env python3
"""Comprova el contingut d'un fitxer de malla Gmsh (format MSH 4.1).

Llegeix les seccions $PhysicalNames i $Elements i mostra, per a cada
entitat geometrica, quants elements conte i a quin grup fisic pertany.
"""

import re
import sys
from collections import Counter

ELEMENT_TYPES = {
    1: "segment",
    2: "triangle",
    3: "quadrangle",
    4: "tetraedre",
    5: "hexaedre",
}


def read_physical_names(text):
    m = re.search(r"\$PhysicalNames\n(.*?)\n\$EndPhysicalNames", text, re.S)
    if not m:
        return {}
    lines = m.group(1).splitlines()[1:]
    names = {}
    for line in lines:
        dim, tag, name = line.split(None, 2)
        names[(int(dim), int(tag))] = name.strip('"')
    return names


def read_entity_physical_tags(text):
    m = re.search(r"\$Entities\n(.*?)\n\$EndEntities", text, re.S)
    if not m:
        return {}
    lines = m.group(1).splitlines()
    numPoints, numCurves, numSurfaces, numVolumes = map(int, lines[0].split())
    idx = 1
    tags = {}

    idx += numPoints

    for dim, count in ((1, numCurves), (2, numSurfaces), (3, numVolumes)):
        for _ in range(count):
            fields = lines[idx].split()
            idx += 1
            tag = int(fields[0])
            numPhys = int(fields[7])
            phys = [int(fields[8 + k]) for k in range(numPhys)]
            tags[(dim, tag)] = phys
    return tags


def read_mesh_format(text):
    m = re.search(r"\$MeshFormat\n(.*?)\n\$EndMeshFormat", text, re.S)
    version, filetype, datasize = m.group(1).split()
    return version, int(filetype), int(datasize)


def read_nodes(text):
    m = re.search(r"\$Nodes\n(.*?)\n\$EndNodes", text, re.S)
    lines = m.group(1).splitlines()
    numEntityBlocks, numNodes, minTag, maxTag = map(int, lines[0].split())
    idx = 1
    coords = {}
    entity_node_count = Counter()
    for _ in range(numEntityBlocks):
        entDim, entTag, parametric, numInBlock = map(int, lines[idx].split())
        idx += 1
        tags = [int(lines[idx + k]) for k in range(numInBlock)]
        idx += numInBlock
        for k in range(numInBlock):
            xyz = lines[idx + k].split()
            coords[tags[k]] = (float(xyz[0]), float(xyz[1]), float(xyz[2]))
        idx += numInBlock
        entity_node_count[(entDim, entTag)] += numInBlock
    return coords, numNodes, entity_node_count


def read_elements(text):
    m = re.search(r"\$Elements\n(.*?)\n\$EndElements", text, re.S)
    lines = m.group(1).splitlines()
    numEntityBlocks, numElements, minTag, maxTag = map(int, lines[0].split())
    idx = 1
    counts = Counter()
    conn = {}
    for _ in range(numEntityBlocks):
        entDim, entTag, elType, numElts = map(int, lines[idx].split())
        idx += 1
        elems = [tuple(int(v) for v in lines[idx + k].split()[1:]) for k in range(numElts)]
        idx += numElts
        counts[(entDim, entTag, elType)] += numElts
        conn.setdefault((entDim, entTag, elType), []).extend(elems)
    return counts, conn, numElements


def triangle_area(coords, nodes):
    a, b, c = (coords[n] for n in nodes)
    ux, uy, uz = b[0] - a[0], b[1] - a[1], b[2] - a[2]
    vx, vy, vz = c[0] - a[0], c[1] - a[1], c[2] - a[2]
    cx, cy, cz = uy * vz - uz * vy, uz * vx - ux * vz, ux * vy - uy * vx
    return 0.5 * (cx ** 2 + cy ** 2 + cz ** 2) ** 0.5


def tet_volume(coords, nodes):
    a, b, c, d = (coords[n] for n in nodes)
    ux, uy, uz = b[0] - a[0], b[1] - a[1], b[2] - a[2]
    vx, vy, vz = c[0] - a[0], c[1] - a[1], c[2] - a[2]
    wx, wy, wz = d[0] - a[0], d[1] - a[1], d[2] - a[2]
    det = (ux * (vy * wz - vz * wy)
           - uy * (vx * wz - vz * wx)
           + uz * (vx * wy - vy * wx))
    return abs(det) / 6.0


def measure(coords, elType, elems):
    if elType == 2:
        return sum(triangle_area(coords, e) for e in elems)
    if elType == 4:
        return sum(tet_volume(coords, e) for e in elems)
    return None


def bounding_box(coords):
    xs = [c[0] for c in coords.values()]
    ys = [c[1] for c in coords.values()]
    zs = [c[2] for c in coords.values()]
    return (min(xs), max(xs)), (min(ys), max(ys)), (min(zs), max(zs))


def main():
    path = sys.argv[1] if len(sys.argv) > 1 else "torus.msh"
    text = open(path).read()

    version, filetype, datasize = read_mesh_format(text)
    names = read_physical_names(text)
    entity_phys = read_entity_physical_tags(text)
    coords, numNodes, entity_node_count = read_nodes(text)
    counts, conn, total = read_elements(text)
    bx, by, bz = bounding_box(coords)

    print(f"Fitxer: {path}")
    print(f"Format MSH: {version}  (binari={bool(filetype)}, mida real={datasize} bytes)")
    print(f"Nodes: {numNodes}")
    print(f"Capsa englobant: x[{bx[0]:.4g}, {bx[1]:.4g}]  "
          f"y[{by[0]:.4g}, {by[1]:.4g}]  z[{bz[0]:.4g}, {bz[1]:.4g}]")
    print(f"Total d'elements escrits: {total}\n")

    phys_measure = Counter()
    phys_nodes = Counter()

    for (dim, tag, elType), n in sorted(counts.items()):
        phys_tags = entity_phys.get((dim, tag), [])
        phys_str = ", ".join(names.get((dim, p), str(p)) for p in phys_tags) or "(cap)"
        etype = ELEMENT_TYPES.get(elType, f"tipus {elType}")
        m = measure(coords, elType, conn[(dim, tag, elType)])
        nnodes = entity_node_count.get((dim, tag), 0)
        extra = ""
        if m is not None:
            unit = "area" if elType == 2 else "volum"
            extra = f"  {unit}={m:.6g}"
        print(f"  entitat dim={dim} tag={tag:3d}  {etype:10s}  {n:8d} elements  "
              f"{nnodes:7d} nodes  -> {phys_str}{extra}")
        for p in phys_tags:
            if m is not None:
                phys_measure[(dim, p)] += m
            phys_nodes[(dim, p)] += nnodes

    print("\nResum per grup fisic:")
    for (dim, tag), name in sorted(names.items()):
        n_elts = sum(c for (d, t, _), c in counts.items()
                     if d == dim and tag in entity_phys.get((d, t), []))
        line = f"  {name:20s} (dim={dim})  {n_elts:8d} elements"
        if (dim, tag) in phys_measure:
            unit = "area" if dim == 2 else "volum"
            line += f"  {unit}={phys_measure[(dim, tag)]:.6g}"
        print(line)


if __name__ == "__main__":
    main()
