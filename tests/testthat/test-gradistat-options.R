test_that("GRADISTAT silt and clay follow GRADISTAT v9.1", {
  schemes <- gs_fraction_schemes()
  expect_equal(schemes$upper_um[schemes$scheme == "gradistat" & schemes$component == "clay"], 2)
  # Silt:clay of exactly 0.5 is muddy in the sand-silt-clay diagram macro.
  half <- classify_texture(
    data.frame(sand = c(70, 40, 4), silt = c(10, 20, 32), clay = c(20, 40, 64)),
    scheme = "gradistat", basis = "sand_silt_clay_no_gravel"
  )
  expect_equal(half$texture_class_id, c("muddy_sand", "sandy_mud", "mud"))
})

test_that("the trace threshold is configurable and defaults to GRADISTAT", {
  x <- data.frame(gravel = c(0, 0.01, 0.05, 1), sand = c(95, 94.99, 94.95, 94), mud = 5)
  ids <- function(...) classify_texture(x, scheme = "gradistat", ...)$texture_class_id
  expect_equal(ids(), c("sand", rep("slightly_gravelly_sand", 3)))
  expect_equal(ids(trace_threshold = 0.05), c(rep("sand", 3), "slightly_gravelly_sand"))
  expect_error(ids(trace_threshold = 5), "from 0 to less than 5")
  shown <- grainsizeR:::.gradistat_ternary_points(x, "gravel_sand_mud", trace_threshold = 0.05)
  expect_equal(shown$y > 0, c(FALSE, FALSE, FALSE, TRUE))
  expect_s3_class(plot_texture_ternary(x, trace_threshold = 0.05), "ggplot")
})
