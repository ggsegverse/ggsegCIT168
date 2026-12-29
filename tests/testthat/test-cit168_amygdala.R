describe("cit168_amygdala()", {
  it("is a subcortical ggseg_atlas", {
    expect_s3_class(cit168_amygdala(), "ggseg_atlas")
    expect_s3_class(cit168_amygdala(), "subcortical_atlas")
    expect_true(ggseg.formats::is_ggseg_atlas(cit168_amygdala()))
  })

  it("has 10 nuclei per hemisphere", {
    core <- ggseg.formats::atlas_core(cit168_amygdala())
    expect_identical(nrow(core), 20L)
    expect_setequal(unique(core$hemi), c("left", "right"))
    expect_identical(
      as.integer(table(core$hemi)[c("left", "right")]),
      c(10L, 10L)
    )
  })

  it("labels nuclei the way the source label file does", {
    labels <- ggseg.formats::atlas_labels(cit168_amygdala())
    structures <- unique(sub("_(Left|Right)$", "", labels))
    expect_setequal(
      structures,
      c(
        "AMY_BLN_La",
        "AMY_BLN_BL_BLD+BLI",
        "AMY_BLN_BM",
        "AMY_CEN",
        "AMY_CMN",
        "AMY_BL_BLV",
        "AMY_ATA",
        "AMY_ATA_ASTA",
        "AMY_AAA",
        "AMY"
      )
    )
  })

  it("carries a spelled-out name for every region", {
    core <- ggseg.formats::atlas_core(cit168_amygdala())
    expect_false(anyNA(core$name))
    expect_identical(core$name[core$region == "amy cen"][1], "Central nucleus")
    per_region <- tapply(core$name, core$region, function(x) length(unique(x)))
    expect_true(all(per_region == 1))
  })

  it("draws every nucleus in one axial and one coronal view", {
    atlas <- cit168_amygdala()
    expect_true(ggseg.formats::is_atlas_polygon(atlas))
    planes <- sub("_\\d+$", "", ggseg.formats::atlas_views(atlas))
    expect_setequal(planes, c("axial", "coronal"))
    expect_length(ggseg.formats::atlas_undrawn(atlas), 0)
  })

  it("has the label file's colours, shared by both hemispheres", {
    pal <- ggseg.formats::atlas_palette(cit168_amygdala())
    expect_setequal(names(pal), ggseg.formats::atlas_labels(cit168_amygdala()))
    expect_false(anyNA(pal))
    expect_identical(unname(pal["AMY_CEN_Left"]), "#FF8000")
    structure <- sub("_(Left|Right)$", "", names(pal))
    per_structure <- tapply(unname(pal), structure, function(x) {
      length(unique(x))
    })
    expect_true(all(per_structure == 1))
  })

  it("has 3D meshes for every label", {
    meshes <- ggseg.formats::atlas_meshes(cit168_amygdala())
    expect_setequal(
      meshes$label,
      ggseg.formats::atlas_labels(cit168_amygdala())
    )
  })

  it("renders with ggseg", {
    skip_if_not_installed("ggseg")
    expect_doppelganger(
      "cit168-amygdala-2d",
      ggseg::brain_test_plot(cit168_amygdala())
    )
  })
})
