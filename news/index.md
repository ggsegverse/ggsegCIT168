# Changelog

## ggsegCIT168 0.2.0

- Added
  [`cit168_amygdala()`](https://ggsegverse.github.io/ggsegCIT168/reference/cit168_amygdala.md),
  the CIT168 amygdala nuclei atlas (Tyszka & Pauli 2016, CC BY-SA 4.0):
  10 structures per hemisphere from the maximum probability nucleus at a
  0.25 floor, split into hemispheres at the midline, with the label
  file’s colours, drawn in one axial and one coronal view. The
  unassigned remainder (`AMY`) is one solid body per side and is kept as
  its own label.
- The build scripts share their helpers and each writes only its own
  atlas into `R/sysdata.rda`.

## ggsegCIT168 0.1.1

- The package describes itself as part of the ggsegverse

## ggsegCIT168 0.1.0

- `cit168` is rebuilt with the current ggseg.extra pipeline as an S7
  `ggseg_atlas`. The source volume is right-handed and the shipped atlas
  was mirrored left/right; the build now reorients it with
  `ggseg.extra::reorient_volume()` before registration, and both the 2D
  views and the 3D meshes place each hemisphere on its correct side.
  `region` follows the label/region/display contract and `display` keeps
  the source spelling. Requires ggseg.formats \>= 0.0.4.9073.

## ggsegCIT168 0.0.0.9000

- Added
  [`cit168()`](https://ggsegverse.github.io/ggsegCIT168/reference/cit168.md),
  the CIT168 probabilistic subcortical atlas (Pauli et al. 2018): 14
  structures per hemisphere covering the striatum, pallidum and the
  midbrain and diencephalic nuclei, drawn in two coronal and two axial
  views on the cortical ribbon, with 3D meshes.
