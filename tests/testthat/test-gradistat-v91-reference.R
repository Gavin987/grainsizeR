# Reference values come from running the unmodified calculation macros of
# GRADISTAT v9.1, in LibreOffice with chart drawing switched off, on the three synthetic samples below.
gradistat_v91_samples <- function() {
  as_gsd_tbl(
    data.frame(
      sample_id = rep(c("b5", "b30", "b80"), each = 8),
      size_um = rep(c(4000, 2000, 500, 100, 40, 10, 2, 0), 3),
      retained = c(
        0, 5, 20, 20, 20, 20, 15, 0,
        0, 30, 20, 20, 10, 10, 10, 0,
        0, 80, 5, 5, 4, 3, 3, 0
      )
    ),
    sample_id, size_um, retained,
    size_unit = "um", value_type = "percent"
  )
}

in_order <- function(x, ids = c("b5", "b30", "b80")) x[match(ids, x$sample_id), ]

test_that("fractions and classes at 5, 30, and 80 percent gravel match GRADISTAT v9.1", {
  fractions <- in_order(gs_fractions_wide(gradistat_v91_samples(), scheme = "gravel_sand_mud"))
  expect_equal(fractions$gravel_percent, c(5, 30, 80))
  expect_equal(fractions$sand_percent, c(50.25883189464121, 45.12941594732061, 12.051766378928235))
  expect_equal(fractions$mud_percent, c(44.741168105358796, 24.87058405267939, 7.948233621071765))

  classes <- in_order(classify_texture(gradistat_v91_samples(), scheme = "gradistat"))
  expect_equal(
    tolower(classes$texture_class),
    c("slightly gravelly muddy sand", "gravelly muddy sand", "muddy sandy gravel")
  )
})

test_that("percentiles and Folk and Ward statistics match GRADISTAT v9.1", {
  fw <- in_order(gs_folk_ward(gradistat_v91_samples()))
  expect_equal(fw$D50_phi, c(3.6524101186092026, 1, -1.375))
  expect_equal(fw$mean_fw_phi, c(3.432088769461309, 1.6590631743693525, -0.8583333333333333))
  expect_equal(fw$sorting_fw_phi, c(3.003662267600191, 3.187957012678793, 1.6981852812789988))
  expect_equal(fw$skewness_fw, c(-0.05743380418056253, 0.3490858818473187, 0.7453092955061162))
  expect_equal(fw$kurtosis_fw, c(0.8112082665751734, 0.7670682256990357, 4.752801873076322))
})

test_that("moments accept empty open-ended classes and match GRADISTAT v9.1", {
  moments <- in_order(gs_moments(gradistat_v91_samples()))
  expect_equal(moments$mean_moment_phi, c(3.453265511492651, 1.7253496664211536, -0.5291758191247803))
  expect_equal(moments$sd_moment, c(2.793206360432129, 3.0814441088244213, 2.2739939258171065))
  expect_equal(moments$skewness_moment, c(-0.01155470103385069, 0.6343448783917243, 2.4105435756488087))
  expect_equal(moments$kurtosis_moment, c(1.9303740770773337, 2.185248107055832, 7.786052850242288))
})
