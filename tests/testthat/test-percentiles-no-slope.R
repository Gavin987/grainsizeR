test_that("one single-class sample does not stop a batch", {
  x <- rbind(
    data.frame(sample_id = "ok", size = c(500, 250, 125, 63, 0), percent = c(5, 30, 40, 20, 5)),
    data.frame(sample_id = "mud", size = c(500, 250, 125, 63, 0), percent = c(0, 0, 0, 0, 100))
  )
  gsd <- import_um(x)
  expect_error(gs_d_values(gsd, 50), "`mud`")
  out <- suppressWarnings(gs_d_values(gsd, 50, extrapolate = "warn_linear"))
  expect_true(is.na(out$grain_size_um[out$sample_id == "mud"]))
  expect_equal(
    out$grain_size_um[out$sample_id == "ok"],
    gs_d_values(gsd[gsd$sample_id == "ok", ], 50)$grain_size_um
  )
  expect_warning(
    expect_warning(gs_d_values(gsd, 50, extrapolate = "warn_linear"), "linearly extrapolating"),
    "returning NA for D50"
  )
  fw <- suppressWarnings(gs_folk_ward(gsd, extrapolate = "warn_linear"))
  expect_true(is.na(fw$mean_fw_phi[fw$sample_id == "mud"]))
  diag <- suppressWarnings(gs_diagnostics(gsd, extrapolate = "warn_linear"))
  mud <- diag[diag$sample_id == "mud" & diag$check == "d_value_resolvable", ]
  expect_true(all(mud$value == "unresolved"))
})

test_that("a flat curve end extrapolates to NA instead of a non-finite size", {
  gsd <- import_um(data.frame(
    sample_id = "A", size = c(500, 250, 125, 63, 0), percent = c(10, 50, 0, 0, 40)
  ))
  out <- suppressWarnings(gs_d_values(gsd, c(10, 50), extrapolate = "warn_linear"))
  expect_true(is.na(out$grain_size_um[1]))
  expect_true(is.finite(out$grain_size_um[2]))
})
