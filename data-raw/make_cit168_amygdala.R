# Create the CIT168 amygdala nuclei atlas for ggseg
#
# Tyszka & Pauli delineated nine amygdala nuclei and nuclear groups in the
# CIT168 7T group template and distribute them as a 4D probabilistic volume
# in FSL MNI152 1 mm space (182 x 218 x 182, LAS, float64 little-endian,
# diagonal sform). This script turns it into a maximum-probability label
# volume, splits every nucleus by hemisphere, and builds it through the
# subcortical pipeline inside the fsaverage5 aseg, as make_cit168.R does.
#
# Source: https://osf.io/hksa6/ (CIT168_Amygdala_v1.0.3/CIT168toMNI152_1mm),
#   the authors' own distribution; CANlab mirrors the same files in
#   canlab/Neuroimaging_Pattern_Masks.
# Licence: CC BY-SA 4.0 (LICENSE.txt in the distribution).
# Reference: Tyszka JM, Pauli WM (2016). In vivo delineation of subdivisions
#   of the human amygdaloid complex in a high-resolution group template.
#   Human Brain Mapping 37(11):3979-3998. DOI: 10.1002/hbm.23289
#
# Requires: ggseg.extra, ggseg.formats, FreeSurfer 7.4.1 with fsaverage5.
#
# Run with: Rscript data-raw/make_cit168_amygdala.R

library(ggseg.extra)
library(ggseg.formats)
source(here::here("data-raw", "helpers.R"))

future::plan(future::sequential)
progressr::handlers("cli")
progressr::handlers(global = TRUE)

fs_home <- Sys.getenv("FREESURFER_HOME", "/Applications/freesurfer/7.4.1")
Sys.setenv(FREESURFER_HOME = fs_home)
Sys.setenv(SUBJECTS_DIR = file.path(fs_home, "subjects"))

data_raw <- here::here("data-raw")
source_dir <- file.path(data_raw, "source")
volume <- file.path(source_dir, "CIT168_pAmyNuc_1mm_MNI.nii.gz")
label_file <- file.path(source_dir, "CIT168_AmyLabels.txt")
stopifnot(file.exists(volume), file.exists(label_file))

# A voxel is assigned to the nucleus with the highest probability, but only
# when that probability reaches the floor. The source has no threshold
# convention of its own; at 0.25 every nucleus keeps a solid core while the
# low-probability fringe, where neighbouring nuclei overlap, is left out.
# Lower floors (0.1) nearly double the unassigned-remainder label.
prob_floor <- 0.25

# Same shift as make_cit168.R: clears the aseg ids the context is written
# under and stays below the 1000+ range the pipeline reads as cortex. Left
# nuclei take the source id, right nuclei the source id + 100, as the CIT168
# subcortical lookup table numbers its own hemispheres.
id_offset <- 300L
right_offset <- 100L

# Spelled-out names, keyed on region, for printing to a reader.
region_names <- c(
  "amy bln la" = "Lateral nucleus",
  "amy bln bl bld+bli" = "Basolateral nucleus, dorsal and intermediate divisions",
  "amy bln bm" = "Basomedial nucleus",
  "amy cen" = "Central nucleus",
  "amy cmn" = "Cortical and medial nuclei",
  "amy bl blv" = "Basolateral nucleus, ventral division",
  "amy ata" = "Amygdala transition area",
  "amy ata asta" = "Amygdalostriatal transition area",
  "amy aaa" = "Anterior amygdaloid area",
  "amy" = "Amygdala, remaining tissue"
)

read_amygdala_lut <- function() {
  raw <- utils::read.table(
    label_file,
    col.names = c("idx", "R", "G", "B", "A", "VIS", "MSH", "name"),
    comment.char = "#",
    stringsAsFactors = FALSE
  )
  raw <- raw[raw$idx > 0, ]
  hemi <- rep(c("left", "right"), each = nrow(raw))
  both <- raw[rep(seq_len(nrow(raw)), times = 2), ]
  label <- paste(both$name, ifelse(hemi == "left", "Left", "Right"), sep = "_")
  unknown <- setdiff(label_to_region(label), names(region_names))
  if (length(unknown)) {
    cli::cli_abort("No spelled-out name for {.val {unknown}}.")
  }
  data.frame(
    idx = both$idx + id_offset + ifelse(hemi == "right", right_offset, 0L),
    label = label,
    R = both$R,
    G = both$G,
    B = both$B,
    A = 0L,
    stringsAsFactors = FALSE
  )
}

# Maximum-probability labels, split into hemispheres by the sign of world x.
label_volume <- function(output_file) {
  prob <- RNifti::readNifti(volume)
  arr <- as.array(prob)
  winner <- apply(arr, 1:3, which.max)
  highest <- apply(arr, 1:3, max)
  lab <- array(0L, dim = dim(arr)[1:3])
  hit <- highest >= prob_floor
  lab[hit] <- winner[hit] + id_offset
  world_x <- RNifti::voxelToWorld(
    cbind(seq_len(dim(arr)[1]), 1L, 1L),
    prob
  )[, 1]
  on_midline <- hit & array(world_x == 0, dim = dim(lab))
  stopifnot("labelled voxels sit on the midline" = !any(on_midline))
  right <- hit & array(world_x > 0, dim = dim(lab))
  lab[right] <- lab[right] + right_offset
  RNifti::writeNifti(RNifti::asNifti(lab, reference = prob), output_file)
  counts <- table(lab[lab > 0])
  cli::cli_alert_info("Voxels per label at floor {prob_floor}:")
  print(counts)
  invisible(output_file)
}

cli::cli_h1("CIT168 amygdala")

# Wiped rather than reused: contours left over from an earlier slab layout are
# re-read by the pipeline and land in the atlas with no matching view.
work_dir <- file.path(data_raw, "cit168_amygdala")
unlink(work_dir, recursive = TRUE)
dir.create(work_dir, showWarnings = FALSE, recursive = TRUE)

lut <- read_amygdala_lut()
labelled <- label_volume(file.path(work_dir, "cit168_amygdala_maxprob.nii.gz"))

# Same embedding as make_cit168.R: the whole-brain pipeline draws no context
# for an atlas with no cortical labels, so the nuclei are stamped into the
# fsaverage5 aseg through the fixed mni152.register.dat transform (the volume
# is on the exact LAS 182x218x182 grid it was built for), and the kept aseg
# structures become the grey backdrop.
merged <- prepare_subcortical_mni152(
  input_volume = labelled,
  idx = lut$idx,
  lut = lut,
  output_file = file.path(work_dir, "cit168_amygdala_in_aseg.nii.gz")
)

slabs <- subcortical_views(
  merged$volume,
  idx = lut$idx,
  coronal = 2,
  axial = 2,
  pad = 2
)

raw <- create_subcortical_from_volume(
  input_volume = merged,
  atlas_name = "cit168_amygdala",
  output_dir = work_dir,
  views = slabs,
  skip_existing = FALSE,
  cleanup = FALSE
)

# Same post-processing as make_cit168.R: punch the white matter out of the
# ribbon, drop the context this atlas does not want behind its nuclei, grow
# and smooth the nuclei hard, polish the ribbon lightly.
cit168_amygdala <- raw |>
  ggseg.formats::atlas_region_op(
    x = "Cerebral-Cortex$",
    y = "Cerebral-White-Matter$",
    action = "difference",
    into = "cortex"
  ) |>
  ggseg.formats::atlas_region_remove(
    paste(
      "Cerebral-Cortex$",
      "Cerebral-White-Matter",
      "WM-hypointensities",
      "-Ventricle",
      "-Vent$",
      "CSF",
      "choroid-plexus",
      "vessel",
      "CC_",
      "Cerebellum",
      "Brain-Stem",
      sep = "|"
    ),
    match_on = "label"
  ) |>
  atlas_view_gather() |>
  atlas_dilate(0.6, exclude = ggseg.formats::context()) |>
  atlas_simplify(keep = 0.2, pattern = ggseg.formats::context()) |>
  atlas_simplify(keep = 0.35, exclude = ggseg.formats::context()) |>
  atlas_smooth(smoothness = 0.3, pattern = ggseg.formats::context()) |>
  atlas_smooth(smoothness = 0.9, exclude = ggseg.formats::context()) |>
  keep_covering_views() |>
  draw_order()

undrawn <- ggseg.formats::atlas_undrawn(cit168_amygdala)
if (length(undrawn)) {
  cli::cli_warn(c(
    "The kept views do not draw every nucleus.",
    "x" = "Undrawn: {.val {undrawn}}"
  ))
}

cit168_amygdala <- atlas_core_add(
  cit168_amygdala,
  data.frame(
    region = names(region_names),
    name = unname(region_names),
    stringsAsFactors = FALSE
  ),
  by = "region"
)

cli::cli_alert_success(
  "{length(atlas_labels(cit168_amygdala))} nuclei in \\
   {length(atlas_views(cit168_amygdala))} views"
)

save_internal(.cit168_amygdala = cit168_amygdala)
