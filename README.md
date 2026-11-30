# VEM_hyper

A MATLAB implementation of the **Virtual Element Method for two-dimensional finite-strain hyperelasticity** on polygonal meshes.

The project combines first-order displacement-based VEM, a compressible neo-Hookean material, incremental loading, Newton iterations, and displacement and stress visualization.

## Features

- Polygonal elements with two displacement degrees of freedom per vertex.
- First-order polynomial projection and a total Lagrangian formulation.
- Plane-strain kinematics and unit thickness.
- Material and geometric tangent stiffness contributions.
- Stabilization using a fixed reference stiffness scale.
- Prescribed displacements and reference edge tractions.
- Sparse global assembly and polygonal mesh visualization.

## Quick start

Download the project, open MATLAB, and set the project folder as the current folder. Run

```matlab
main
```

Keep the supplied MATLAB functions and `mesh.mat` in the same folder. The script begins with `clear`, which clears variables in the current workspace.

The example displays the initial mesh, prints convergence information for each load increment, and plots vertical displacement and averaged shear stress on the deformed mesh.

## Example configuration

| Parameter | Value |
| --- | --- |
| Dimension | 2 |
| Kinematics | Plane strain |
| Polynomial degree | 1 |
| Shear modulus `mu` | 40 |
| Lamé parameter `lambda` | 100 |
| Normal traction parameter `p` | -20 |
| Fixed boundary | Nodes with `x < -1.99` |
| Loaded boundary | Edges selected from nodes with `x > 1.99` |
| Load increments | 10 |
| Displacement-update tolerance | `1e-5` |
| Maximum Newton iterations | 100 per increment |

Use consistent units for geometry, material parameters, and loading. Positive normal traction points inward for counterclockwise polygons. The negative example value therefore applies outward traction. The force vector is computed on the reference mesh and represents dead loading.

## Mesh format

The input file `mesh.mat` contains the following variables.

| Variable | Format | Meaning |
| --- | --- | --- |
| `node` | N-by-2 numeric array | Reference nodal coordinates |
| `elem` | Cell array | Ordered vertex indices for each polygon |

```matlab
node = [0, 0; 1, 0; 1, 1; 0, 1];
elem = {[1, 2, 3, 4]};
save('mesh.mat', 'node', 'elem');
```

Vertices must follow the polygon boundary. The main script normalizes connectivity to row vectors and reverses clockwise ordering. A numeric connectivity matrix with one element per row is also accepted.

When replacing the mesh, update the coordinate-based boundary selections in `main.m` to match the new geometry.

## Mathematical formulation

The implementation uses the compressible neo-Hookean strain-energy density

$$
W = \frac{\mu}{2}(\operatorname{tr}\mathbf C-3)
-\mu\ln J+\frac{\lambda}{2}(\ln J)^2,
$$

where

$$
\mathbf F=\mathbf I+\nabla_X\mathbf u,\qquad
\mathbf C=\mathbf F^T\mathbf F,\qquad J=\det\mathbf F>0.
$$

Plane strain is imposed by embedding the planar deformation gradient in three dimensions with $F_{33}=1$ and zero transverse shear components.

The second Piola–Kirchhoff stress and Cauchy stress are

$$
\mathbf S=\mu(\mathbf I-\mathbf C^{-1})
+\lambda\ln J\,\mathbf C^{-1},\qquad
\boldsymbol\sigma=J^{-1}\mathbf F\mathbf S\mathbf F^T.
$$

The linear polynomial projection gives a constant projected displacement gradient within each element. A quadratic stabilization term controls the displacement component outside the projected space.

In the reviewed version, the stabilization coefficient is computed from the undeformed consistency stiffness and held fixed. This replaces the original displacement-dependent coefficient and makes the stabilization force and tangent consistent.

The global displacement vector stores all horizontal components followed by all vertical components. The detailed formulation is available in [theory.tex](theory.tex).

## Solution procedure

1. Read the mesh and normalize element connectivity.
2. Select constrained nodes and loaded edges.
3. Compute geometry, projections, and sparse assembly indices.
4. Increase the load factor incrementally.
5. Assemble internal forces and tangent stiffness.
6. Apply displacement constraints and perform Newton updates.
7. Recompute final stresses and visualize the results.

Convergence is measured by the displacement-update norm divided by `max(1,norm(UNew))`. The solver raises an error if the iteration limit is reached or an element develops a nonpositive deformation Jacobian.

## Code structure

| File | Purpose |
| --- | --- |
| `main.m` | Example setup, loading, solution, and postprocessing |
| `mesh.mat` | Example mesh |
| `globalMes.m` | Projection data and sparse assembly indices |
| `elemGeometry.m` | Polygon centroids, areas, and diameters |
| `calculatePi.m` | Linear projection and projected gradients |
| `elemK_GN.m` | Element tangent, internal force, and Cauchy stress |
| `neo_hooke.m` | Constitutive stress and tangent |
| `boundaryCondition.m` | Prescribed displacement enforcement |
| `findFace.m` | Loaded-edge identification |
| `getForce.m` | Reference edge-traction integration |
| `fun.m`, `dfunc.m` | Line shape functions and derivatives |
| `m_2_v9.m`, `v9_2_m.m` | Tensor storage conversions |
| `f9_open_l_9.m`, `f9_open_u_9.m` | Constitutive tensor products |
| `showmesh.m` | Mesh visualization |
| `showsolution.m` | Nodal scalar-field visualization |
| `auxgeometry.m` | Geometry compatibility wrapper |
| `theory.tex` | Mathematical formulation |
| `REVIEW.md` | Review findings and changes |

The archive also contains legacy routines `globalK.m` and `calculateStress.m` with missing dependencies and older interfaces. The supplied example uses `globalMes.m` and `elemK_GN.m` for assembly and stress evaluation.

## Visualization

```matlab
showmesh(node, elem);
showsolution(node, elem, u);
```

Here `u` is a scalar value at each vertex. To plot vertical displacement on the deformed mesh, use

```matlab
deformedNode = node + [ux, uy];
showsolution(deformedNode, elem, uy);
```

Displayed nodal stresses are arithmetic averages of neighboring element stresses and represent a smoothed field.

## Requirements and verification status

MATLAB is required. A minimum supported release has not been established.

The reviewed source has been inspected, but MATLAB and GNU Octave execution were unavailable during the review. Numerical results and version compatibility remain unverified.

The active implementation supports first-order plane-strain hyperelasticity. Changing `k` alone does not enable higher-order elements. The solver currently uses fixed load increments and displacement-update convergence. Line search, adaptive increments, and residual-based convergence are possible future extensions.

## Theory document

Compile the theory source using a LaTeX installation with `amsmath`, `amssymb`, and `geometry`.

```sh
pdflatex theory.tex
```

## Author

Bing-Bing Xu

[Research website](https://www.vemhub.com)
