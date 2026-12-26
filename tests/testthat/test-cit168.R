describe("cit168()", {
  it("is a subcortical ggseg_atlas", {
    expect_s3_class(cit168(), "ggseg_atlas")
    expect_s3_class(cit168(), "subcortical_atlas")
    expect_true(ggseg.formats::is_ggseg_atlas(cit168()))
  })

  it("has 14 structures per hemisphere", {
    core <- ggseg.formats::atlas_core(cit168())
    expect_identical(nrow(core), 28L)
    expect_identical(
      as.integer(table(core$hemi)[c("left", "right")]),
      c(14L, 14L)
    )
  })

  it("labels parcels the way the source lookup table does", {
    labels <- ggseg.formats::atlas_labels(cit168())
    structures <- unique(sub("_(Left|Right)$", "", labels))
    expect_setequal(
      structures,
      c(
        "Pu",
        "Ca",
        "NAC",
        "EXA",
        "GPe",
        "GPi",
        "SNc_PBP_VTA",
        "RN",
        "SNr",
        "VeP",
        "HN",
        "HTH",
        "MN",
        "STH"
      )
    )
  })

  it("derives region as a plain strip of the label", {
    core <- ggseg.formats::atlas_core(cit168())
    bare <- sub("_(Left|Right)$", "", core$label)
    stripped <- tolower(gsub("_", " ", bare, fixed = TRUE))
    expect_identical(core$region, stripped)
  })

  it("carries a spelled-out name for every region", {
    core <- ggseg.formats::atlas_core(cit168())
    expect_true("name" %in% names(core))
    expect_false(anyNA(core$name))
    expect_identical(
      core$name[core$region == "snr"][1],
      "Substantia nigra pars reticulata"
    )
    expect_identical(core$name[core$region == "sth"][1], "Subthalamic nucleus")
  })

  it("gives both hemispheres of a structure the same name", {
    core <- ggseg.formats::atlas_core(cit168())
    per_region <- tapply(core$name, core$region, function(x) length(unique(x)))
    expect_true(all(per_region == 1))
  })

  it("draws every structure with at least one axial and one coronal view", {
    atlas <- cit168()
    expect_true(ggseg.formats::is_atlas_polygon(atlas))
    planes <- sub("_\\d+$", "", ggseg.formats::atlas_views(atlas))
    expect_setequal(planes, c("axial", "coronal"))
    expect_length(ggseg.formats::atlas_undrawn(atlas), 0)
  })

  it("has a named palette covering every label", {
    pal <- ggseg.formats::atlas_palette(cit168())
    expect_type(pal, "character")
    expect_setequal(names(pal), ggseg.formats::atlas_labels(cit168()))
  })

  it("has 3D meshes for every label", {
    meshes <- ggseg.formats::atlas_meshes(cit168())
    expect_setequal(meshes$label, ggseg.formats::atlas_labels(cit168()))
  })

  it("gives both hemispheres of a structure the same colour", {
    pal <- ggseg.formats::atlas_palette(cit168())
    structure <- sub("_(Left|Right)$", "", names(pal))
    per_structure <- tapply(unname(pal), structure, function(x) {
      length(unique(x))
    })
    expect_true(all(per_structure == 1))
  })

  it("renders with ggseg", {
    skip_if_not_installed("ggseg")
    expect_doppelganger("cit168-2d", ggseg::brain_test_plot(cit168()))
  })
})
