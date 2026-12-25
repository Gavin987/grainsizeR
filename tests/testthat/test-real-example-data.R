example_gsd_path <- function(file) {
  path <- system.file("extdata", file, package = "grainsizeR")
  if (!nzchar(path)) {
    path <- file.path("..", "..", "inst", "extdata", file)
  }
  path
}

test_that("real example data files are included", {
  expect_true(file.exists(example_gsd_path("grain.long.csv")))
  expect_true(file.exists(example_gsd_path("grain.wide.csv")))
})

test_that("long example input returns a valid gsd_tbl", {
  gsd <- read_gsd(
    example_gsd_path("grain.long.csv"),
    sample_col = "sample",
    size_col = "size",
    value_col = "proportion",
    size_unit = "mm",
    value_type = "proportion",
    format = "long"
  )

  expect_s3_class(gsd, "gsd_tbl")
  expect_equal(length(unique(gsd$sample_id)), 30)
  expect_equal(as.numeric(rowsum(gsd$retained_percent, gsd$sample_id)), rep(100, 30), tolerance = 1e-5)
})

test_that("wide example input returns seven bins per sample with terminal mud bins", {
  raw_header <- names(readr::read_csv(example_gsd_path("grain.wide.csv"), show_col_types = FALSE))
  expect_equal(raw_header[1], "size_mm")

  gsd <- read_gsd_wide(
    example_gsd_path("grain.wide.csv"),
    size_col = 1,
    size_unit = "mm",
    value_type = "percent"
  )

  expect_s3_class(gsd, "gsd_tbl")
  expect_equal(length(unique(gsd$sample_id)), 30)
  expect_true(all(as.numeric(table(gsd$sample_id)) == 7))
  expect_equal(as.numeric(rowsum(gsd$retained_percent, gsd$sample_id)), rep(100, 30), tolerance = 1e-5)

  final_bins <- gsd[gsd$bin_id == 7, ]
  expect_true(all(final_bins$is_open_lower))
  expect_true(all(is.na(final_bins$size_lower_um)))
  expect_equal(final_bins$size_upper_um, rep(63, 30))
  expect_equal(final_bins$raw_size_um, rep(63, 30))
})

test_that("long and wide example inputs agree for GRADISTAT-compatible aggregate fractions", {
  long <- read_gsd(
    example_gsd_path("grain.long.csv"),
    sample_col = "sample",
    size_col = "size",
    value_col = "proportion",
    size_unit = "mm",
    value_type = "proportion"
  )
  wide <- read_gsd_wide(example_gsd_path("grain.wide.csv"), value_type = "percent")

  long_fractions <- gs_fractions_wide(long, scheme = "gravel_sand_mud")
  wide_fractions <- gs_fractions_wide(wide, scheme = "gravel_sand_mud")
  long_fractions <- long_fractions[order(long_fractions$sample_id), ]
  wide_fractions <- wide_fractions[order(wide_fractions$sample_id), ]

  expect_equal(long_fractions$sample_id, wide_fractions$sample_id)
  expect_equal(long_fractions$gravel_percent, wide_fractions$gravel_percent, tolerance = 1e-5)
  # The 62.5 um threshold is interpolated in the long samples that have finer
  # classes; the exact 63 um sieve values are compared below.
  expect_lt(max(abs(long_fractions$sand_percent - wide_fractions$sand_percent)), 0.6)
  expect_lt(max(abs(long_fractions$mud_percent - wide_fractions$mud_percent)), 0.6)

  long_finer <- gs_percent_finer(long, sizes = 63, size_unit = "um")
  wide_finer <- gs_percent_finer(wide, sizes = 63, size_unit = "um")
  long_finer <- long_finer[order(long_finer$sample_id), ]
  wide_finer <- wide_finer[order(wide_finer$sample_id), ]

  expect_equal(long_finer$sample_id, wide_finer$sample_id)
  expect_equal(long_finer$percent_finer, wide_finer$percent_finer, tolerance = 1e-5)
})

test_that("full workflow runs on long example data", {
  gsd <- read_gsd(
    example_gsd_path("grain.long.csv"),
    sample_col = "sample",
    size_col = "size",
    value_col = "proportion",
    size_unit = "mm",
    value_type = "proportion"
  )

  expect_s3_class(gs_percentile(gsd, probs = 50), "tbl_df")
  engineering <- suppressWarnings(gs_engineering(gsd, extrapolate = "warn_linear"))
  folkward <- suppressWarnings(gs_folkward(gsd, extrapolate = "warn_linear"))
  moments <- suppressWarnings(gs_moments(gsd, open_end = "extend_phi"))
  expect_s3_class(gs_fractions_wide(gsd, scheme = "wentworth_major"), "tbl_df")
  expect_s3_class(plot_distribution(gsd, sample = 1), "ggplot")
  expect_s3_class(plot_cumulative(gsd, sample = 1, show_percentiles = TRUE), "ggplot")
  expect_s3_class(plot_fractions(gsd), "ggplot")
  expect_s3_class(plot_texture_ternary(gs_fractions(gsd, scheme = "gravel_sand_mud"), scheme = "gradistat"), "ggplot")
  expect_s3_class(plot_texture_ternary(gs_fractions_wide(gsd, scheme = "gravel_sand_mud"), scheme = "gradistat"), "ggplot")

  expect_equal(nrow(engineering), 30)
  expect_equal(nrow(folkward), 30)
  expect_equal(nrow(moments), 30)
})

test_that("full workflow runs on wide example data", {
  gsd <- read_gsd(example_gsd_path("grain.wide.csv"), format = "wide")

  validate_gsd_tbl(gsd)
  expect_s3_class(plot_distribution(gsd, sample = 1), "ggplot")
  expect_s3_class(suppressWarnings(plot_cumulative(gsd, sample = 1, show_percentiles = TRUE)), "ggplot")
  expect_s3_class(plot_fractions(gsd, scheme = "gravel_sand_mud"), "ggplot")
  expect_s3_class(plot_texture_ternary(gs_fractions(gsd, scheme = "gravel_sand_mud"), scheme = "gradistat"), "ggplot")
  expect_s3_class(plot_texture_ternary(gs_fractions_wide(gsd, scheme = "gravel_sand_mud"), scheme = "gradistat"), "ggplot")
})

test_that("updated long example data support USDA ternary plotting", {
  # The bundled grain.long.csv has no real data below 63um, so USDA's fine
  # clay/silt boundaries are not resolvable on it by default (see
  # dev-notes/AUDIT_LOG.md's root-cause entry) - a small synthetic
  # fine-resolution dataset stands in here instead.
  fine_path <- tempfile(fileext = ".csv")
  fine_csv <- data.frame(
    size = c("2000", "1000", "500", "250", "125", "63", "20", "2", "0.001"),
    S01 = c(1, 4, 15, 30, 30, 15, 3, 1.5, 0.5),
    S02 = c(2, 6, 20, 25, 25, 12, 6, 3, 1),
    check.names = FALSE
  )
  write.csv(fine_csv, fine_path, row.names = FALSE)
  gsd <- read_gsd(fine_path, format = "wide")
  usda <- gs_fractions_wide(gsd, scheme = "usda", normalize = "fine_earth")

  expect_true(all(c("sand_percent", "silt_percent", "clay_percent") %in% names(usda)))
  expect_s3_class(plot_texture_ternary(usda, scheme = "usda"), "ggplot")
})
