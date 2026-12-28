/**************************************************************************************
* Filename:   ex01.c
* Author:     Marina-Liao Colom (marina-liao.colom AT estudiantat.upc.edu) and Rafel Amer (rafel.amer AT upc.edu)
* Copyright:  Marina-Liao Colom and Rafel Amer 2026
* Assisted-by: Developed with the assistance of Claude Code (Anthropic), https://claude.com/claude-code
* Disclaimer: This code is presented "as is" and it has been written for
* educational purposes.
*
* License:    This program is free software; you can redistribute it and/or
* modify it under the terms of either:
*
* 1 the GNU Lesser General Public License as published by the Free
* Software Foundation; either version 3 of the License, or (at your
* option) any later version.
*
* or
*
* 2 the GNU General Public License as published by the Free Software
* Foundation; either version 2 of the License, or (at your option)
* any later version.
*
*	      See https://www.gnu.org/licenses/
***************************************************************************************/
#include <petscdmplex.h>
#include <petscsys.h>

static char help[] = "Reads a Gmsh mesh file (torus.msh), distributes it in parallel, and prints its geometric characteristics: vertex/cell/boundary-face counts, the total interior volume and the area of each boundary part.\n\n";

// Physical tags assigned by torus.geo, in declaration order: the interior
// volume is tag 1 (imported as the "Cell Sets" label), and the two halves
// of the torus surface (z > 0 and z <= 0) are tags 2 and 3 (imported as
// the "Face Sets" label).
#define TAG_INTERIOR          1
#define TAG_FRONTERA_SUPERIOR 2
#define TAG_FRONTERA_INFERIOR 3

// Sums the FVM generalized volume (length/area/volume, depending on the
// dimension of the point) of every point in [start, end) that either
// carries no label (label == NULL) or has the given value in that label.
static PetscErrorCode SumGeometry(DM dm, PetscInt start, PetscInt end, DMLabel label, PetscInt value, PetscInt *count, PetscReal *total)
{
    PetscErrorCode ierr;
    PetscReal      centroid[3], normal[3], vol;
    PetscInt       n = 0;
    PetscReal      sum = 0.0;

    for (PetscInt p = start; p < end; ++p)
    {
        if (label)
        {
            PetscInt labelValue;
            ierr = DMLabelGetValue(label, p, &labelValue); CHKERRQ(ierr);
            if (labelValue != value)
                continue;
        }
        ierr = DMPlexComputeCellGeometryFVM(dm, p, &vol, centroid, normal); CHKERRQ(ierr);
        sum += vol;
        n++;
    }

    *count = n;
    *total = sum;
    return 0;
}

int main(int argc, char **argv)
{
    DM             dm, dmDist = NULL;
    DMLabel        faceSets;
    PetscErrorCode ierr;
    PetscMPIInt    rank, size;
    PetscBool      flg;
    char           filename[PETSC_MAX_PATH_LEN] = "torus.msh";

    ierr = PetscInitialize(&argc, &argv, (char*)0, help);
    if (ierr)
        return ierr;

    ierr = MPI_Comm_rank(PETSC_COMM_WORLD, &rank);
    CHKERRQ(ierr);
    ierr = MPI_Comm_size(PETSC_COMM_WORLD, &size);
    CHKERRQ(ierr);

    if (rank == 0)
    {
        PetscPrintf(PETSC_COMM_SELF, "========================================================\n");
        PetscPrintf(PETSC_COMM_SELF, " Running in parallel with %d processes\n", size);
        PetscPrintf(PETSC_COMM_SELF, "========================================================\n");
    }

    // Allow the mesh file to load to be set from the command line with -mesh_input
    ierr = PetscOptionsGetString(NULL, NULL, "-mesh_input", filename, sizeof(filename), &flg);
    CHKERRQ(ierr);

    if (rank == 0)
        PetscPrintf(PETSC_COMM_SELF, "[Process 0] Reading mesh file: %s...\n", filename);

    // Read the Gmsh mesh with interpolation (PETSC_TRUE), so that faces are
    // built as separate mesh points and the "Face Sets" label becomes
    // available for the two boundary halves.
    ierr = DMPlexCreateGmshFromFile(PETSC_COMM_WORLD, filename, PETSC_TRUE, &dm);
    CHKERRQ(ierr);

    ierr = DMSetFromOptions(dm);
    CHKERRQ(ierr);

    if (rank == 0)
        PetscPrintf(PETSC_COMM_SELF, "[Process 0] Partitioning and distributing the mesh with METIS...\n");

    ierr = DMPlexDistribute(dm, 0, NULL, &dmDist);
    CHKERRQ(ierr);
    if (dmDist)
    {
        ierr = DMDestroy(&dm);
        CHKERRQ(ierr);
        dm = dmDist;
    }

    ierr = DMGetLabel(dm, "Face Sets", &faceSets);
    CHKERRQ(ierr);

    // Vertices (depth 0), tetrahedra (height 0) and triangles (height 1)
    PetscInt vStart, vEnd, cStart, cEnd, fStart, fEnd;
    ierr = DMPlexGetDepthStratum(dm, 0, &vStart, &vEnd); CHKERRQ(ierr);
    ierr = DMPlexGetHeightStratum(dm, 0, &cStart, &cEnd); CHKERRQ(ierr);
    ierr = DMPlexGetHeightStratum(dm, 1, &fStart, &fEnd); CHKERRQ(ierr);

    PetscInt  localCounts[3] = {vEnd - vStart, cEnd - cStart, fEnd - fStart}, globalCounts[3];
    ierr = MPI_Allreduce(localCounts, globalCounts, 3, MPIU_INT, MPI_SUM, PETSC_COMM_WORLD);
    CHKERRQ(ierr);

    // Total interior volume: sum the FVM volume of every local tetrahedron
    PetscInt  nCells;
    PetscReal localVolume, globalVolume;
    ierr = SumGeometry(dm, cStart, cEnd, NULL, 0, &nCells, &localVolume); CHKERRQ(ierr);
    ierr = MPI_Allreduce(&localVolume, &globalVolume, 1, MPIU_REAL, MPI_SUM, PETSC_COMM_WORLD);
    CHKERRQ(ierr);

    // Area of each half of the boundary, identified by its Face Sets value
    PetscInt  nSup = 0, nInf = 0;
    PetscReal localSup = 0.0, localInf = 0.0, globalSup = 0.0, globalInf = 0.0;
    if (faceSets)
    {
        ierr = SumGeometry(dm, fStart, fEnd, faceSets, TAG_FRONTERA_SUPERIOR, &nSup, &localSup); CHKERRQ(ierr);
        ierr = SumGeometry(dm, fStart, fEnd, faceSets, TAG_FRONTERA_INFERIOR, &nInf, &localInf); CHKERRQ(ierr);
    }
    ierr = MPI_Allreduce(&localSup, &globalSup, 1, MPIU_REAL, MPI_SUM, PETSC_COMM_WORLD); CHKERRQ(ierr);
    ierr = MPI_Allreduce(&localInf, &globalInf, 1, MPIU_REAL, MPI_SUM, PETSC_COMM_WORLD); CHKERRQ(ierr);

    PetscInt localTriCounts[2] = {nSup, nInf}, globalTriCounts[2];
    ierr = MPI_Allreduce(localTriCounts, globalTriCounts, 2, MPIU_INT, MPI_SUM, PETSC_COMM_WORLD);
    CHKERRQ(ierr);

    // Each process reports the tetrahedra it owns after distribution
    ierr = PetscSynchronizedPrintf(PETSC_COMM_WORLD, "[Process %d] Holding a local block of %d tetrahedra in memory.\n", rank, cEnd - cStart);
    CHKERRQ(ierr);
    ierr = PetscSynchronizedFlush(PETSC_COMM_WORLD, PETSC_STDOUT);
    CHKERRQ(ierr);

    if (rank == 0)
    {
        PetscPrintf(PETSC_COMM_SELF, "\n--- Characteristics of %s ---\n", filename);
        PetscPrintf(PETSC_COMM_SELF, "  Vertices:                          %" PetscInt_FMT "\n", globalCounts[0]);
        PetscPrintf(PETSC_COMM_SELF, "  Tetrahedra (Interior, tag %d):      %" PetscInt_FMT "\n", TAG_INTERIOR, globalCounts[1]);
        PetscPrintf(PETSC_COMM_SELF, "  Triangular faces (all, interior+boundary): %" PetscInt_FMT "\n", globalCounts[2]);
        PetscPrintf(PETSC_COMM_SELF, "  Boundary triangles (total):        %" PetscInt_FMT "\n", globalTriCounts[0] + globalTriCounts[1]);
        PetscPrintf(PETSC_COMM_SELF, "    FronteraSuperior (tag %d, z>0):  %" PetscInt_FMT " triangles, area = %g\n", TAG_FRONTERA_SUPERIOR, globalTriCounts[0], (double)globalSup);
        PetscPrintf(PETSC_COMM_SELF, "    FronteraInferior (tag %d, z<=0): %" PetscInt_FMT " triangles, area = %g\n", TAG_FRONTERA_INFERIOR, globalTriCounts[1], (double)globalInf);
        PetscPrintf(PETSC_COMM_SELF, "  Total interior volume:              %g\n", (double)globalVolume);

        PetscPrintf(PETSC_COMM_SELF, "\n--- Summary of the DM's parallel structure ---\n");
    }
    ierr = DMView(dm, PETSC_VIEWER_STDOUT_WORLD); CHKERRQ(ierr);

    ierr = DMDestroy(&dm);
    CHKERRQ(ierr);
    ierr = PetscFinalize();
    return ierr;
}
