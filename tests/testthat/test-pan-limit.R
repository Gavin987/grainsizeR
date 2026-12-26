test_that("an 8 phi limit reproduces GRADISTAT v9.1 Folk and Ward statistics", {
  # Reference values: GRADISTAT v9.1 calculation macros run on the same sample.
  fw <- one(gs_folk_ward(gs_set_pan_limit(pan_samples(), 8, unit = "phi")), "pan35")
  expect_equal(fw$mean_fw_phi, 3.322057807415188)
  expect_equal(fw$sorting_fw_phi, 2.404335657751048)
  expect_equal(fw$skewness_fw, 0.2974462471967184)
  expect_equal(fw$kurtosis_fw, 0.8374470205849339)
  expect_equal(fw$pan_limit_um, 3.90625)
  expect_true(fw$uses_pan_limit)
})

test_that("a 10 phi limit reproduces GRADISTAT v9.1 logarithmic moments", {
  moments <- one(gs_moments(gs_set_pan_limit(pan_samples(), 10, unit = "phi")), "pan35")
  expect_equal(moments$mean_moment_phi, 3.6224134812614888)
  expect_equal(moments$sd_moment, 2.637886966659439)
  expect_equal(moments$skewness_moment, 0.2547006167712559)
  expect_equal(moments$kurtosis_moment, 1.5192614264342914)
  expect_true(moments$uses_pan_limit)
})

test_that("only results inside the pan depend on the limit", {
  x <- pan_samples()
  open <- gs_d_values(x, c(10, 40, 50, 90), extrapolate = "na")
  closed <- gs_d_values(gs_set_pan_limit(x, 1), c(10, 40, 50, 90))
  measured <- !is.na(open$grain_size_phi)
  expect_equal(closed$grain_size_phi[measured], open$grain_size_phi[measured])
  expect_equal(closed$uses_pan_limit, !measured)
  # log-linear position inside the pan: 10 of 35 percent above the 1 um limit
  expect_equal(
    closed$grain_size_um[closed$sample_id == "pan35" & closed$percentile == 10],
    63^(10 / 35)
  )
  expect_named(
    gs_d_values(x, 50, extrapolate = "na"),
    c("sample_id", "percentile", "grain_size_um", "grain_size_mm",
      "grain_size_phi", "interpolation_scale", "extrapolated")
  )
})

test_that("the 63 um sieve still stands for 62.5 um when the pan is closed", {
  mud <- one(gs_fractions(gs_set_pan_limit(pan_samples(), 1)), "pan35")
  expect_equal(mud$percent[mud$component == "mud"], 35)
  expect_false(any(mud$uses_pan_limit))
  usda <- one(gs_fractions(gs_set_pan_limit(pan_samples(), 1), scheme = "usda"), "pan35")
  expect_equal(usda$uses_pan_limit, c(FALSE, TRUE, TRUE, TRUE))
  parameters <- gs_parameters(gs_set_pan_limit(pan_samples(), 1), "fractions")
  expect_equal(one(parameters, "pan35")$mud_percent, 35)
  expect_equal(one(parameters, "pan35")$pan_percent, 35)
})

test_that("limits can differ by sample and can be replaced", {
  x <- gs_set_pan_limit(pan_samples(), c(mud = 2))
  expect_true(one(x, "pan35")$is_open_lower[7])
  expect_equal(one(x, "mud")$pan_limit_um[7], 2)
  expect_equal(gs_set_pan_limit(gs_set_pan_limit(pan_samples(), 2), 1), gs_set_pan_limit(pan_samples(), 1))
  expect_equal(one(gs_set_pan_limit(pan_samples(), 1), "clean")$is_open_lower[7], TRUE)
  expect_equal(gs_quality_flags(x)$quality_status, gs_quality_flags(pan_samples())$quality_status)
})

test_that("invalid limits are rejected", {
  x <- pan_samples()
  expect_error(gs_set_pan_limit(x, 63), "Check samples: mud, pan35")
  expect_error(gs_set_pan_limit(x, 0), "greater than zero")
  expect_error(gs_set_pan_limit(x, NA_real_), "finite")
  expect_error(gs_set_pan_limit(x, c(1, 2)), "named by")
  expect_error(gs_set_pan_limit(x, c(other = 1)), "not in `x`: other")
})

test_that("each statistic is marked by the percentiles that it needs", {
  # 10% in the pan: the Folk and Ward mean starts at D16, the other three at D5.
  x <- as_gsd_tbl(
    data.frame(id = "A", size = c(500, 250, 125, 63, 0), retained = c(0, 30, 40, 20, 10)),
    id, size, retained, size_unit = "um", value_type = "percent"
  )
  closed <- gs_set_pan_limit(x, 1)
  fw <- gs_folk_ward(closed)
  expect_false(fw$mean_uses_pan_limit)
  expect_true(fw$sorting_uses_pan_limit && fw$skewness_uses_pan_limit && fw$kurtosis_uses_pan_limit)
  expect_true(fw$uses_pan_limit)
  indices <- gs_indices(closed)
  expect_false(indices$uses_pan_limit)
  expect_true(gs_indices(closed, fine_threshold_um = 20)$fine_content_uses_pan_limit)
  expect_false(gs_d_spread(closed)$uses_pan_limit)
  # The marks agree with a direct comparison of two limits.
  other <- gs_set_pan_limit(x, 4)
  columns <- c(mean = "mean_fw_phi", sorting = "sorting_fw_phi", skewness = "skewness_fw", kurtosis = "kurtosis_fw")
  changed <- vapply(columns, function(column) fw[[column]] != gs_folk_ward(other)[[column]], logical(1))
  expect_equal(unlist(fw[paste0(names(columns), "_uses_pan_limit")]), changed, ignore_attr = TRUE)
  expect_false(any(grepl("pan_limit", names(gs_folk_ward(x, extrapolate = "na")))))
})

test_that("a size at or below the assumed limit is marked", {
  closed <- gs_set_pan_limit(pan_samples(), 3.90625)
  clay <- one(gs_fractions(closed, scheme = "usda"), "pan35")
  expect_equal(clay$percent[clay$component == "clay"], 0)
  expect_true(clay$uses_pan_limit[clay$component == "clay"])
  finer <- one(gs_percent_finer(closed, sizes = c(3.90625, 250), extrapolate = "na"), "pan35")
  expect_equal(finer$uses_pan_limit, c(TRUE, FALSE))
  wide <- gs_fractions_wide(closed, scheme = "usda")
  expect_equal(wide$uses_pan_limit, wide$sample_id != "clean")
  texture <- classify_texture(closed, scheme = "usda")
  expect_equal(texture$uses_pan_limit, texture$sample_id != "clean")
  expect_false(any(classify_texture(closed, scheme = "gradistat")$uses_pan_limit))
})

test_that("errors suggest a pan limit only for values inside the pan", {
  x <- as_gsd_tbl(
    data.frame(id = "A", size = c(2000, 500, 250, 125, 63, 0), retained = c(20, 20, 30, 20, 10, 0)),
    id, size, retained, size_unit = "um", value_type = "percent"
  )
  message_of <- function(expr) tryCatch(expr, error = conditionMessage)
  pan <- one(pan_samples(), "pan35")
  expect_match(message_of(gs_d_values(pan, 10)), "gs_set_pan_limit")
  expect_match(message_of(gs_percent_finer(pan, 20)), "gs_set_pan_limit")
  expect_match(message_of(gs_moments(pan)), "gs_set_pan_limit")
  expect_no_match(message_of(gs_d_values(x, 95)), "gs_set_pan_limit")
  expect_no_match(message_of(gs_percent_finer(x, 4000)), "gs_set_pan_limit")
  expect_no_match(message_of(gs_moments(x)), "gs_set_pan_limit")
})

test_that("gs_parameters() marks the same statistics as the single functions", {
  closed <- gs_set_pan_limit(pan_samples(), 3.90625)
  out <- gs_parameters(
    closed, c("D10", "D50", "indices", "d_spread", "folk_ward", "moments", "fractions"),
    fraction_scheme = "usda"
  )
  d <- gs_d_values(closed, c(10, 50))
  expect_equal(out$D10_uses_pan_limit, d$uses_pan_limit[d$percentile == 10])
  expect_equal(out$D50_uses_pan_limit, d$uses_pan_limit[d$percentile == 50])
  expect_equal(out$moments_uses_pan_limit, gs_moments(closed)$uses_pan_limit)
  expect_equal(out$fractions_uses_pan_limit, gs_fractions_wide(closed, scheme = "usda")$uses_pan_limit)
  for (single in list(gs_folk_ward(closed), gs_indices(closed), gs_d_spread(closed))) {
    marks <- grep("._uses_pan_limit$", names(single), value = TRUE)
    expect_equal(out[marks], single[marks])
  }
  expect_equal(out$uses_pan_limit, out$sample_id != "clean")
  expect_false(any(gs_parameters(closed, "fractions")$fractions_uses_pan_limit))
  long <- gs_parameters(closed, "D10", output = "long")
  expect_equal(unique(long$method[grepl("pan", long$parameter)]), "metadata")
  expect_false(any(grepl("pan", names(gs_parameters(pan_samples(), "D10", extrapolate = "na")))))
})
