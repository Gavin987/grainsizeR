# Percentages by size class in micrometres; the size 0 is the pan.
import_um <- function(x) {
  as_gsd_tbl(x, sample_id, size, percent, size_unit = "um", value_type = "percent")
}
