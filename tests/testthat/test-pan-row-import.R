laser_sample <- function(pan_label, sizes = c(100, 10, 2, 1, 0.5)) {
  data.frame(
    sample_id = "L",
    size = c(sizes, pan_label),
    percent = c(0, 30, 30, 10, 10, 20)
  )
}

test_that("a pan labelled 0 stays the open row when classes reach 1 um or finer", {
  for (sizes in list(c(100, 10, 2, 1, 0.5), c(100, 10, 5, 2, 1))) {
    gsd <- import_um(laser_sample(0, sizes))
    expect_equal(gsd$retained_percent[gsd$is_open_lower], 20)
    expect_equal(tail(gs_cumulative(gsd)$percent_finer, 1), 20)
    expect_equal(tail(gs_cumulative(gsd)$boundary_um, 1), min(sizes))
    expect_error(gs_d_values(gsd, probs = 10), "outside the finite boundary curve range")
  }
})

test_that("a pan labelled 0 gives the same result as an explicit sub-class label", {
  zero <- import_um(laser_sample(0))
  explicit <- import_um(laser_sample(0.1))
  expect_equal(gs_d_values(zero, c(25, 50, 75)), gs_d_values(explicit, c(25, 50, 75)))
})

test_that("wide input keeps a sub-micrometre pan row open", {
  path <- tempfile(fileext = ".csv")
  on.exit(unlink(path))
  writeLines(c("size,L", "100,0", "10,40", "1,20", "0.5,20", "0,20"), path)
  gsd <- read_gsd_wide(path, size_unit = "um")
  expect_equal(gsd$retained_percent[gsd$is_open_lower], 20)
  expect_equal(tail(gs_cumulative(gsd)$boundary_um, 1), 0.5)
})

test_that("repeated pan rows are rejected", {
  x <- rbind(laser_sample(0), data.frame(sample_id = "L", size = 0, percent = 0))
  expect_error(import_um(x), "at most one pan row")
})
