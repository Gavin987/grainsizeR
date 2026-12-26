# Percentages by size class in micrometres; the size 0 is the pan.
import_um <- function(x) {
  as_gsd_tbl(x, sample_id, size, percent, size_unit = "um", value_type = "percent")
}

pan_samples <- function() {
  as_gsd_tbl(
    data.frame(
      sample_id = rep(c("pan35", "mud", "clean"), each = 7),
      size_um = rep(c(2000, 1000, 500, 250, 125, 63, 0), 3),
      retained = c(
        0, 5, 10, 20, 20, 10, 35,
        0, 0, 0, 0, 0, 0, 100,
        0, 5, 25, 30, 30, 10, 0
      )
    ),
    sample_id, size_um, retained,
    size_unit = "um", value_type = "percent"
  )
}
one <- function(x, id) x[x$sample_id == id, ]

open_samples <- function() {
  as_gsd_tbl(
    data.frame(
      id = rep(c("both", "coarse", "fine", "closed", "single"), each = 6),
      size = rep(c(2000, 500, 250, 125, 63, 0), 5),
      retained = c(
        6, 14, 30, 30, 10, 10,
        20, 20, 30, 20, 10, 0,
        0, 20, 30, 20, 10, 20,
        0, 20, 30, 30, 20, 0,
        0, 0, 100, 0, 0, 0
      )
    ),
    id, size, retained,
    size_unit = "um", value_type = "percent"
  )
}
