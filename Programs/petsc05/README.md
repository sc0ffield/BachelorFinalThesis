# petsc05

Educational PETSc/MPI example written by Rafel Amer (UPC) for teaching parallel programming with PETSc. This folder builds on [petsc04](../petsc04/README.md)'s `torus.geo`/`DMPlex` example, but the torus boundary is split into two separate physical surfaces instead of a single one, and it adds a small standalone Python script (`mesh.py`) that inspects a `.msh` file without depending on PETSc or Gmsh's own Python API. The code comments and the `help` strings are in English, following the same conventions as the previous folders.

## Geometry

[torus.geo](torus.geo) builds the same torus as petsc04 (`Torus(1) = {0, 0, 0, R, r}` with `R = 12`, `r = 6`) with OpenCASCADE, but instead of a single `Physical Surface`, the volume is first split in two with a boolean fragment against a box occupying the half-space `z <= 0`:

```
Box(2) = {-d, -d, -d, 2*d, 2*d, d};           // d = R + r + 1
BooleanFragments{ Volume{1}; Delete; }{ Volume{2}; Delete; }
```

This produces two volumes sharing a flat internal interface at `z = 0`. The leftover part of the box (outside the torus) is discarded via `Volume In BoundingBox`, and for each of the two remaining volumes the flat interface is told apart from the curved surface by its bounding-box thickness (`BoundingBox Surface{...}`, requires `Geometry.OCCBoundsUseStl = 1` for an accurate result on OCC's curved patches). The result is:

- `Physical Volume("Interior")` (tag 1) — both volumes together, so PETSc still sees a single interior region.
- `Physical Surface("FronteraSuperior")` (tag 2) — the part of the torus surface with `z > 0`.
- `Physical Surface("FronteraInferior")` (tag 3) — the part of the torus surface with `z <= 0`.

The internal interface itself carries no physical group, so it is not written to the mesh file (Gmsh only saves entities that belong to a physical group).

An earlier attempt cut the volume with a thin annulus surface tangent to the torus at the two equator circles (`z = 0`, radii `R-r` and `R+r`); OpenCASCADE's boolean engine handles that tangential configuration poorly and produced a lopsided, geometrically wrong split. Cutting with a solid box that crosses the volume transversally is robust.

## Build

The `Makefile` auto-detects Ubuntu (via `lsb_release`) vs. a Fedora/RHEL-style OpenMPI installation and sets `INCLUDES`/`LIBRARIES` accordingly, exactly like the previous folders':

```
make            # builds bin/ex01 and torus.msh with mpicc/gmsh
make clean      # removes bin/ and torus.msh
```

- Ubuntu: `-I/usr/lib/x86_64-linux-gnu/openmpi/include/ -I/usr/lib/petscdir/petsc64-3.24/x86_64-linux-gnu-real/include/`, libs from `-L/usr/lib/x86_64-linux-gnu/`
- Fedora/RHEL: `-I/usr/include/openmpi-x86_64 -I/usr/include/openmpi-x86_64/petsc`, libs from `-L/usr/lib64/openmpi/lib`

If PETSc/MPI are installed somewhere else, update `INCLUDES`/`LIBRARIES` in the Makefile instead. The compiled binary goes into `bin/`, ignored by the repository's root `.gitignore`.

## Input data

`ex01` calls `DMPlexCreateGmshFromFile()` and defaults to `torus.msh`, read as `-mesh_input <file>`.

`torus.msh` is **not** included in the repository, but it can be generated from [torus.geo](torus.geo) with the Makefile's `%.msh: %.geo` pattern rule:

```
make torus.msh   # runs: gmsh torus.geo -3 -nt 32 -o torus.msh
```

Unlike petsc04, this rule does **not** force `-format msh2`: it keeps Gmsh's current default output (MSH 4.1 ASCII). PETSc's `DMPlexCreateGmshFromFile` reads that format transparently, and `mesh.py` (below) is written specifically for the MSH 4.1 section layout (`$Entities`, per-block `$Nodes`/`$Elements`).

## Running the example

```
make
mpirun -np 4 bin/ex01 -mesh_input torus.msh
```

`ex01` reads the mesh, distributes it in parallel with `DMPlexDistribute` (METIS), and prints:

- the number of vertices, tetrahedra and triangular faces (interior + boundary) in the distributed `DM`;
- the number of triangles and the area of each boundary half, `FronteraSuperior` (tag 2) and `FronteraInferior` (tag 3), identified through the `Face Sets` label that PETSc builds from Gmsh's physical surface tags;
- the total interior volume, obtained by summing `DMPlexComputeCellGeometryFVM` over every local tetrahedron and reducing across processes;
- a `DMView` summary of the distributed `DM`.

PETSc does not preserve Gmsh's physical *names*, only the numeric tags, so `ex01.c` hardcodes the tag-to-name mapping (1 = Interior, 2 = FronteraSuperior, 3 = FronteraInferior) that follows directly from the declaration order in `torus.geo`. Vertex/face counts are summed naively across processes, so — unlike the exactly-owned tetrahedron count — they can be slightly inflated by points shared at partition boundaries after `DMPlexDistribute`.

## Running in a distributed environment

As in [petsc01](../petsc01/README.md#running-in-a-distributed-environment), to run across several nodes give OpenMPI a hostfile (one `node slots=N` line per machine) and launch with `--hostfile`:

```
mpirun -np 32 --hostfile ~/hosts bin/ex01 -mesh_input torus.msh
```

The same requirements apply: passwordless SSH between the nodes, the same OpenMPI/PETSc installed at the same path on every node, and `torus.msh` reachable on every node (on a shared filesystem or copied to the same path), since PETSc reads it before `DMPlexDistribute` scatters the partitions across ranks. The `mesh.py` cross-check below is a plain serial script and is meant to be run once on the login node, not under `mpirun`. On a SLURM cluster (e.g. MareNostrum 5) launch the same binary with `srun` from a job script instead.

## mesh.py

`mesh.py` is a small, dependency-free Python 3 script (no `gmsh`/`meshio` module required) that parses a Gmsh MSH 4.1 file directly and reports, per geometric entity and per physical group: element type and count, node count, and the geometric measure (triangle area or tetrahedron volume, computed from the node coordinates) — the same quantities `ex01` computes from inside PETSc, useful as an independent cross-check.

```
python3 mesh.py torus.msh          # defaults to torus.msh if no argument is given
```

Both tools should agree: for `R = 12`, `r = 6` scaled by `Mesh.ScalingFactor = 0.1` (so `R = 1.2`, `r = 0.6`), the analytic torus volume `2*pi^2*R*r^2 ≈ 8.527` and surface area `4*pi^2*R*r ≈ 28.42` are closely matched by the mesh's `8.51` and `2 * 14.20 = 28.41`.

When modifying or adding an example, keep the numbering scheme (`exNN.c`) and add the corresponding target to the `TARGETS` list in the Makefile.
