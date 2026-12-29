#' CIT168 Reinforcement-Learning Subcortical Atlas
#'
#' Probabilistic subcortical atlas built from high-resolution 7 Tesla Human
#' Connectome Project data, with 14 structures per hemisphere. It covers the
#' striatum and pallidum alongside the small midbrain and diencephalic nuclei
#' that coarser atlases lump together as "ventral DC": substantia nigra
#' (pars compacta and pars reticulata), red nucleus, subthalamic nucleus,
#' habenula and mammillary body. Drawn in four views, two coronal and two
#' axial, with the surrounding brain in grey for anatomical context. Contains
#' 2D polygon geometry for [ggseg::geom_brain()] and 3D mesh data for
#' [ggseg3d::ggseg3d()].
#'
#' Labels keep the abbreviations the published lookup table uses (`Pu`, `SNr`,
#' `SNc_PBP_VTA`), and `region` is those stripped of the hemisphere suffix and
#' lower-cased, so both are easy to match on. The `name` column carries the
#' spelled-out structure name for printing to a reader.
#'
#' @family ggseg_atlases
#' @family subcortical_atlases
#'
#' @references Pauli WM, Nili AN, Tyszka JM (2018). A high-resolution
#'   probabilistic in vivo atlas of human subcortical brain nuclei.
#'   *Scientific Data*, 5, 180063.
#'   (\doi{10.1038/sdata.2018.63})
#'
#' @return A [ggseg.formats::ggseg_atlas] object (subcortical).
#' @export
#' @examples
#' cit168()
#' plot(cit168())
cit168 <- function() .cit168

#' CIT168 Amygdala Nuclei Atlas
#'
#' Probabilistic atlas of the amygdaloid complex delineated in the CIT168 7
#' Tesla group template, with 10 structures per hemisphere: the lateral,
#' basolateral (dorsal and intermediate, and ventral divisions), basomedial,
#' central, and cortical and medial nuclei, the amygdala and
#' amygdalostriatal transition areas, the anterior amygdaloid area, and the
#' remaining amygdala tissue the source leaves unassigned. Each voxel takes
#' the nucleus with the highest probability where that probability reaches
#' 0.25, and the source's bilateral labels are split into hemispheres at the
#' midline. Drawn in one axial and one coronal view with the surrounding
#' brain in grey for anatomical context. Contains 2D polygon geometry for
#' [ggseg::geom_brain()] and 3D mesh data for [ggseg3d::ggseg3d()].
#'
#' Labels keep the names the published label file uses (`AMY_BLN_La`,
#' `AMY_CEN`), `region` is those stripped of the hemisphere suffix and
#' lower-cased, and the `name` column carries the spelled-out nucleus name.
#' Colours are the label file's own. The atlas data are distributed under
#' CC BY-SA 4.0.
#'
#' @family ggseg_atlases
#' @family subcortical_atlases
#'
#' @references Tyszka JM, Pauli WM (2016). In vivo delineation of
#'   subdivisions of the human amygdaloid complex in a high-resolution group
#'   template. *Human Brain Mapping*, 37(11), 3979-3998.
#'   (\doi{10.1002/hbm.23289})
#'
#' @return A [ggseg.formats::ggseg_atlas] object (subcortical).
#' @export
#' @examples
#' cit168_amygdala()
#' plot(cit168_amygdala())
cit168_amygdala <- function() .cit168_amygdala
