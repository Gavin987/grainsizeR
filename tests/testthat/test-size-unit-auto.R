test_that("auto size unit refuses ambiguous labels", {
  detect <- grainsizeR:::detect_size_unit
  expect_error(detect(c(900, 63, 0)), "Set `size_unit")
  expect_error(detect(c(63, 2)), "Set `size_unit")
  expect_error(detect(c(16, 2, 0.063)), "Set `size_unit")
  expect_equal(detect(c(2, 0.063, 0)), "mm")
  expect_equal(detect(10), "mm")
  expect_equal(detect(1000), "um")
})
