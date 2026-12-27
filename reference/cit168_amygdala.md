# CIT168 Amygdala Nuclei Atlas

Probabilistic atlas of the amygdaloid complex delineated in the CIT168 7
Tesla group template, with 10 structures per hemisphere: the lateral,
basolateral (dorsal and intermediate, and ventral divisions),
basomedial, central, and cortical and medial nuclei, the amygdala and
amygdalostriatal transition areas, the anterior amygdaloid area, and the
remaining amygdala tissue the source leaves unassigned. Each voxel takes
the nucleus with the highest probability where that probability reaches
0.25, and the source's bilateral labels are split into hemispheres at
the midline. Drawn in one axial and one coronal view with the
surrounding brain in grey for anatomical context. Contains 2D polygon
geometry for
[`ggseg::geom_brain()`](https://ggsegverse.github.io/ggseg/reference/ggbrain.html)
and 3D mesh data for
[`ggseg3d::ggseg3d()`](https://ggsegverse.github.io/ggseg3d/reference/ggseg3d.html).

## Usage

``` r
cit168_amygdala()
```

## Value

A
[ggseg.formats::ggseg_atlas](https://ggsegverse.github.io/ggseg.formats/reference/ggseg_atlas.html)
object (subcortical).

## Details

Labels keep the names the published label file uses (`AMY_BLN_La`,
`AMY_CEN`), `region` is those stripped of the hemisphere suffix and
lower-cased, and the `name` column carries the spelled-out nucleus name.
Colours are the label file's own. The atlas data are distributed under
CC BY-SA 4.0.

## References

Tyszka JM, Pauli WM (2016). In vivo delineation of subdivisions of the
human amygdaloid complex in a high-resolution group template. *Human
Brain Mapping*, 37(11), 3979-3998.
([doi:10.1002/hbm.23289](https://doi.org/10.1002/hbm.23289) )

## See also

Other ggseg_atlases:
[`cit168()`](https://ggsegverse.github.io/ggsegCIT168/reference/cit168.md)

Other subcortical_atlases:
[`cit168()`](https://ggsegverse.github.io/ggsegCIT168/reference/cit168.md)

## Examples

``` r
cit168_amygdala()
#> 
#> ── cit168_amygdala ggseg atlas ─────────────────────────────────────────────────
#> Type: subcortical
#> Regions: 10
#> Hemispheres: left, right
#> Views: axial_2, coronal_2
#> Palette: ✔
#> Rendering: ✔ ggseg
#> ✔ ggseg3d (meshes)
#> ────────────────────────────────────────────────────────────────────────────────
#>    hemi             region                   label            display
#> 1  left         amy bln la         AMY_BLN_La_Left         AMY_BLN_La
#> 2  left amy bln bl bld+bli AMY_BLN_BL_BLD+BLI_Left AMY_BLN_BL_BLD+BLI
#> 3  left         amy bln bm         AMY_BLN_BM_Left         AMY_BLN_BM
#> 4  left            amy cen            AMY_CEN_Left            AMY_CEN
#> 5  left            amy cmn            AMY_CMN_Left            AMY_CMN
#> 6  left         amy bl blv         AMY_BL_BLV_Left         AMY_BL_BLV
#> 7  left            amy ata            AMY_ATA_Left            AMY_ATA
#> 8  left       amy ata asta       AMY_ATA_ASTA_Left       AMY_ATA_ASTA
#> 9  left            amy aaa            AMY_AAA_Left            AMY_AAA
#> 10 left                amy                AMY_Left                AMY
#>                                                      name
#> 1                                         Lateral nucleus
#> 2  Basolateral nucleus, dorsal and intermediate divisions
#> 3                                      Basomedial nucleus
#> 4                                         Central nucleus
#> 5                              Cortical and medial nuclei
#> 6                   Basolateral nucleus, ventral division
#> 7                                Amygdala transition area
#> 8                        Amygdalostriatal transition area
#> 9                                Anterior amygdaloid area
#> 10                             Amygdala, remaining tissue
#> ... with 10 more rows
plot(cit168_amygdala())
```
