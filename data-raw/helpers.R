# Shared by the two build scripts in this directory.

# geom_brain() paints rows in order, so the last one lands on top. Sorting by
# structure with the two sides adjacent keeps a structure at the same depth as
# its contralateral twin, and the grey silhouette leads because it is the
# background the rest sits on and the only geometry present in every view.
draw_order <- function(atlas) {
  drawn <- ggseg.formats::atlas_geom(atlas)$label
  is_silhouette <- drawn %in% ggseg.formats::atlas_context(atlas)
  by_structure <- function(x) {
    x[order(
      toupper(sub("_(Left|Right)$", "", x)),
      toupper(x),
      method = "radix"
    )]
  }
  ggseg.formats::atlas_structure_reorder(
    atlas,
    c(by_structure(drawn[is_silhouette]), by_structure(drawn[!is_silhouette]))
  )
}

# Each script rebuilds one atlas, so the other objects already in sysdata.rda
# are carried over rather than overwritten.
save_internal <- function(...) {
  objects <- list(...)
  env <- new.env()
  sysdata <- here::here("R", "sysdata.rda")
  if (file.exists(sysdata)) {
    load(sysdata, envir = env)
  }
  for (name in names(objects)) {
    assign(name, objects[[name]], envir = env)
  }
  save(
    list = ls(env, all.names = TRUE),
    file = sysdata,
    envir = env,
    compress = "xz"
  )
}

# Keeps the slab drawing most parcels in each plane, then adds further slabs,
# busiest first, until every parcel is drawn. Mirrors ggsegCraddock's
# keep_busiest_views(), measured rather than hard-coded.
keep_covering_views <- function(atlas) {
  pg <- ggseg.formats::atlas_polygons(atlas)
  parcels <- ggseg.formats::atlas_labels(atlas)
  views <- ggseg.formats::atlas_views(atlas)
  drawn_in <- lapply(stats::setNames(views, views), function(v) {
    intersect(
      pg$label[vapply(pg$geometry, function(g) v %in% g$view, TRUE)],
      parcels
    )
  })
  n_drawn <- lengths(drawn_in)
  plane <- sub("_.*$", "", views)
  keep <- vapply(
    split(views, plane),
    function(v) v[which.max(n_drawn[v])],
    character(1)
  )
  missing <- setdiff(parcels, unlist(drawn_in[keep]))
  for (v in names(sort(n_drawn, decreasing = TRUE))) {
    if (!length(missing)) {
      break
    }
    if (v %in% keep || !length(intersect(drawn_in[[v]], missing))) {
      next
    }
    keep <- c(keep, v)
    missing <- setdiff(missing, drawn_in[[v]])
  }
  cli::cli_alert_info(
    "Views kept: {.val {unname(keep)}} ({n_drawn[keep]} parcels each)"
  )
  ggseg.formats::atlas_view_keep(atlas, unname(keep))
}
