test_that("extrapolate = 'na' keeps the resolvable results of a batch", {
  x <- pan_samples()
  expect_silent(d <- gs_d_values(x, c(10, 50), extrapolate = "na"))
  expect_equal(is.na(d$grain_size_um), d$sample_id == "mud" | (d$sample_id == "pan35" & d$percentile == 10))
  expect_false(any(d$extrapolated))
  expect_equal(
    one(d, "clean"),
    gs_d_values(one(x, "clean"), c(10, 50))
  )
  expect_silent(fw <- gs_folk_ward(x, extrapolate = "na"))
  expect_equal(is.na(fw$mean_fw_phi), fw$sample_id != "clean")
  expect_silent(moments <- gs_moments(x, open_end = "na"))
  expect_equal(is.na(moments$mean_moment_phi), moments$sample_id != "clean")
  expect_silent(finer <- gs_percent_finer(x, sizes = c(20, 250), extrapolate = "na"))
  expect_true(all(is.na(finer$percent_finer[finer$threshold_um == 20])))
  expect_false(anyNA(finer$percent_finer[finer$threshold_um == 250]))
  expect_silent(parameters <- gs_parameters(
    x, c("D10", "folk_ward", "indices", "d_spread", "moments", "fractions"),
    extrapolate = "na", moments_open_end = "na", fraction_scheme = "usda"
  ))
  expect_equal(is.na(parameters$clay_percent), parameters$sample_id != "clean")
})

test_that("classification returns NA for unresolved samples only on request", {
  x <- pan_samples()
  expect_error(classify_texture(x, scheme = "usda"), "open-ended")
  usda <- classify_texture(x, scheme = "usda", extrapolate = "na")
  expect_equal(is.na(usda$texture_class), usda$sample_id != "clean")
  expect_equal(usda$rule_status[usda$sample_id == "mud"], "unresolved")
  gradistat <- classify_texture(
    x, scheme = "gradistat", basis = "sand_silt_clay_no_gravel", extrapolate = "na"
  )
  expect_equal(is.na(gradistat$texture_class), gradistat$sample_id != "clean")
})

test_that("a threshold above the coarsest sieve is unknown when material was retained there", {
  x <- open_samples()
  detailed <- gs_fractions(x, scheme = "wentworth_detailed", extrapolate = "na")
  coarse <- detailed[detailed$component == "fine_gravel", ]
  expect_equal(is.na(coarse$percent), coarse$sample_id %in% c("both", "coarse"))
  # The three-part scheme ends at 2 mm, a boundary of these samples.
  expect_false(anyNA(gs_fractions(x, extrapolate = "na")$percent[detailed$component == "gravel"]))
})
