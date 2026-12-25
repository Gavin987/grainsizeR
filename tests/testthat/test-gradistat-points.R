test_that("GRADISTAT points are drawn in their classified region", {
  grid <- expand.grid(
    gravel = c(0, 0.01, 1, 4.99, 5, 7, 9.99, 10, 20, 29.99, 30, 79.99, 80, 100),
    sand_share = c(0.05, 0.3, 0.7, 0.95)
  )
  grid$sand <- (100 - grid$gravel) * grid$sand_share
  grid$mud <- 100 - grid$gravel - grid$sand
  points <- grainsizeR:::.gradistat_ternary_points(grid, "gravel_sand_mud")
  segments <- grainsizeR:::.gradistat_ternary_segments("gravel_sand_mud")
  line_y <- function(name) unique(segments$y[segments$boundary == name])

  # Independent of the transform: compare plotted heights with plotted lines.
  tol <- 1e-9
  expect_equal(points$y > line_y("Trace") - tol, grid$gravel > 0)
  for (threshold in c(5, 30, 80)) {
    expect_equal(
      points$y > line_y(paste0("gravel = ", threshold)) - tol,
      grid$gravel >= threshold
    )
  }
  # Sand share of the fines is read off the plotted position.
  top <- points$y / (sqrt(3) / 2)
  keep <- grid$gravel < 100
  expect_equal(((points$x - top / 2) / (1 - top))[keep], grid$sand_share[keep])
})
