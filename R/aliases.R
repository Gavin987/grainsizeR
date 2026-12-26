#' Convenience alias for Folk and Ward graphical statistics
#'
#' `gs_fw57()` is a short convenience alias for [gs_folk_ward()]. It does not
#' change calculation behavior.
#'
#' @param ... Arguments forwarded to [gs_folk_ward()].
#' @return See [gs_folk_ward()].
#' @export
gs_fw57 <- function(...) {
  gs_folk_ward(...)
}

#' Convenience alias for grain-size fractions
#'
#' `gs_frac()` is a short convenience alias for [gs_fractions()]. It does not
#' change calculation behavior.
#'
#' @param ... Arguments forwarded to [gs_fractions()].
#' @return See [gs_fractions()].
#' @export
gs_frac <- function(...) {
  gs_fractions(...)
}

#' Convenience alias for fraction schemes
#'
#' `gs_frac_schemes()` is a short convenience alias for
#' [gs_fraction_schemes()]. It does not change behavior.
#'
#' @return See [gs_fraction_schemes()].
#' @export
gs_frac_schemes <- function() {
  gs_fraction_schemes()
}

#' Convenience alias for wide grain-size fractions
#'
#' `gs_frac_wide()` is a short convenience alias for [gs_fractions_wide()]. It
#' does not change calculation behavior.
#'
#' @param ... Arguments forwarded to [gs_fractions_wide()].
#' @return See [gs_fractions_wide()].
#' @export
gs_frac_wide <- function(...) {
  gs_fractions_wide(...)
}

#' Convenience alias for grain-size diagnostics
#'
#' `gs_diag()` is a short convenience alias for [gs_diagnostics()]. It does not
#' change diagnostic behavior.
#'
#' @param ... Arguments forwarded to [gs_diagnostics()].
#' @return See [gs_diagnostics()].
#' @export
gs_diag <- function(...) {
  gs_diagnostics(...)
}

#' Convenience alias for descriptive parameter terms
#'
#' `gs_desc()` is a short convenience alias for [gs_describe_parameters()]. It
#' does not change calculation behavior.
#'
#' @param ... Arguments forwarded to [gs_describe_parameters()].
#' @return See [gs_describe_parameters()].
#' @export
gs_desc <- function(...) {
  gs_describe_parameters(...)
}

#' Convenience alias for grain-size quality flags
#'
#' `gs_qc()` is a short convenience alias for [gs_quality_flags()]. It does not
#' change diagnostic behavior.
#'
#' @param ... Arguments forwarded to [gs_quality_flags()].
#' @return See [gs_quality_flags()].
#' @export
gs_qc <- function(...) {
  gs_quality_flags(...)
}

#' Compatibility alias for texture ternary plots
#'
#' `plot_texture_triangle()` is retained as a compatibility alias for
#' [plot_texture_ternary()]. Both functions create texture ternary plots and
#' return ggplot objects with equivalent behavior. Sample labels are hidden by
#' default; use
#' `show_sample_labels = TRUE` to draw them. Point appearance can be adjusted
#' with `point_size`, `point_color`, and `point_alpha`, or mapped to a
#' summarized input column with `color_by`.
#'
#' @param ... Arguments forwarded to [plot_texture_ternary()].
#' @return See [plot_texture_ternary()].
#' @export
plot_texture_triangle <- function(...) {
  plot_texture_ternary(...)
}

#' Former name of `gs_indices()`
#'
#' `gs_grain_size_indices()` is the name that [gs_indices()] had up to version
#' 0.3.0. It is kept as a compatibility alias so that existing scripts continue
#' to work.
#'
#' @param ... Arguments passed to [gs_indices()].
#'
#' @return The return value from [gs_indices()].
#' @export
gs_grain_size_indices <- function(...) {
  gs_indices(...)
}

#' Former name of `gs_gradistat_name()`
#'
#' `gs_gradistat_sediment_name()` is the name that [gs_gradistat_name()] had up
#' to version 0.3.0. It is kept as a compatibility alias so that existing
#' scripts continue to work.
#'
#' @param ... Arguments passed to [gs_gradistat_name()].
#'
#' @return The return value from [gs_gradistat_name()].
#' @export
gs_gradistat_sediment_name <- function(...) {
  gs_gradistat_name(...)
}
