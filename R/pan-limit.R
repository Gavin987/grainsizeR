# Percentiles (percent finer) in the formula of each statistic.
.statistic_percentiles <- list(
  folk_ward = list(
    mean = c(16, 50, 84),
    sorting = c(5, 16, 84, 95),
    skewness = c(5, 16, 50, 84, 95),
    kurtosis = c(5, 25, 75, 95)
  ),
  indices = list(Cu = c(10, 60), Cc = c(10, 30, 60), So_trask = c(25, 75), Sk_trask = c(25, 50, 75)),
  d_spread = list(
    D90_D10 = c(10, 90),
    D75_D25 = c(25, 75),
    quartile_deviation = c(25, 75)
  )
)

# Rows that hold the fine tail: the open pan, or a pan closed by the user.
.fine_tail_rows <- function(x) {
  closed <- if ("pan_limit_um" %in% names(x)) !is.na(x$pan_limit_um) else FALSE
  x$is_open_lower | closed
}

# Is a size strictly inside a pan closed with an assumed limit? A size that is
# nominally the same sieve as the pan's upper boundary (62.5 and 63 um) is read
# from that sieve, not from the assumption. A size at or below the limit counts
# too: that nothing is finer than it follows from the assumption alone. Zero is
# the outer edge of a scheme, not a size.
.inside_assumed_pan <- function(size_um, upper) {
  same_sieve <- vapply(seq_along(size_um), function(i) {
    !is.na(upper[i]) && is_nominally_equivalent_mm(um_to_mm(size_um[i]), um_to_mm(upper[i]))
  }, logical(1))
  size_um > 0 & size_um < upper & !same_sieve
}

# Advice for an error about open classes. A pan limit does not help with the
# class above the coarsest sieve.
.open_class_hint <- function(in_pan, argument) {
  paste0(
    if (in_pan) "Use `gs_set_pan_limit()` to assume a lower limit for the pan, or " else "Use ",
    "`", argument, " = \"na\"` for missing values."
  )
}

# Mark results that depend on a user-assumed pan limit. Columns are only added
# when a limit was set, so output without an assumption is unchanged.
.flag_pan_limit <- function(out, x, uses_limit) {
  if (!"pan_limit_um" %in% names(x)) {
    return(out)
  }
  pan <- x[!is.na(x$pan_limit_um), ]
  row <- match(out$sample_id, pan$sample_id)
  limit <- pan$pan_limit_um[row]
  used <- uses_limit(pan$retained_percent[row], limit, pan$size_upper_um[row])
  out$pan_limit_um <- limit
  out$uses_pan_limit <- !is.na(limit) & !is.na(used) & used
  out
}

# Mark each statistic of a wide table. The statistic uses the limit when the pan
# holds more than the smallest percentile (percent finer) in its formula. `uses_pan_limit` is TRUE if any of them does.
.flag_pan_limit_by_statistic <- function(out, x, group) {
  if (!"pan_limit_um" %in% names(x)) {
    return(out)
  }
  needs <- vapply(.statistic_percentiles[[group]], min, numeric(1))
  out <- .flag_pan_limit(out, x, function(pan, limit, upper) pan > min(needs))
  pan <- x[!is.na(x$pan_limit_um), ]
  percent <- pan$retained_percent[match(out$sample_id, pan$sample_id)]
  for (statistic in names(needs)) {
    out[[paste0(statistic, "_uses_pan_limit")]] <- !is.na(percent) & percent > needs[[statistic]]
  }
  out
}

#' Set an assumed lower size limit for the pan
#'
#' Material finer than the finest measured size has no known lower size limit,
#' so percentiles, moments, and fine fractions that fall inside it cannot be
#' calculated from the data alone. `gs_set_pan_limit()` closes the pan class
#' with a limit that you choose. Every function that uses the returned object
#' then treats the pan as an ordinary class between that limit and the finest
#' measured size.
#'
#' The limit is an assumption, not a measurement. Results that depend on it are
#' marked with `uses_pan_limit = TRUE` in `gs_d_values()`,
#' `gs_percent_finer()`, `gs_fractions()`, `gs_fractions_wide()`,
#' `gs_folk_ward()`, `gs_moments()`, `gs_indices()`, `gs_d_spread()`,
#' `gs_parameters()`, and `classify_texture()`, next to a `pan_limit_um` column. Where one row holds several statistics that need
#' different percentiles, each has its own mark, such as `mean_uses_pan_limit`.
#'
#' Other programs apply fixed limits. GRADISTAT v9.1 places percentiles that
#' fall in the pan as if it ended at 8 phi (3.90625 um), except its 5 percent
#' coarser size, and uses 10 phi (0.9765625 um) for that size, moments, and
#' fractions. G2Sd 2.2.2 uses 1 um.
#'
#' @param x A valid `gsd_tbl` object.
#' @param limit Assumed lower size limit of the pan: one number for all samples,
#'   or a numeric vector named by `sample_id`. Samples not named keep an open
#'   pan. It must be finer than the finest measured size of each sample with
#'   material in the pan.
#' @param unit Unit of `limit`.
#'
#' @return A `gsd_tbl` with an additional `pan_limit_um` column, which holds the
#'   limit in the pan rows and `NA` elsewhere. Samples with an empty pan or
#'   without a pan row are unchanged. Calling the function again replaces the
#'   earlier limit.
#' @export
#'
#' @examples
#' sieve <- as_gsd_tbl(
#'   data.frame(
#'     sample_id = "A",
#'     size_um = c(500, 250, 125, 63, 0),
#'     retained = c(0, 20, 30, 20, 30)
#'   ),
#'   sample_id, size_um, retained,
#'   size_unit = "um", value_type = "percent"
#' )
#' gs_d_values(gs_set_pan_limit(sieve, 1), probs = c(10, 50))
gs_set_pan_limit <- function(x, limit, unit = c("um", "mm", "phi")) {
  validate_gsd_tbl(x)
  unit <- match.arg(unit)
  if (!is.numeric(limit) || length(limit) == 0 || any(!is.finite(limit))) {
    stop("`limit` must contain finite numbers.", call. = FALSE)
  }
  limit_um <- switch(unit, um = limit, mm = mm_to_um(limit), phi = phi_to_um(limit))
  if (any(limit_um <= 0)) {
    stop("`limit` must be greater than zero.", call. = FALSE)
  }

  sample_ids <- as.character(x$sample_id)
  if (is.null(names(limit))) {
    if (length(limit) != 1) {
      stop("`limit` must be one number or a vector named by `sample_id`.", call. = FALSE)
    }
    row_limit <- rep(limit_um, nrow(x))
  } else {
    unknown <- setdiff(names(limit), sample_ids)
    if (length(unknown) > 0) {
      stop("`limit` names samples that are not in `x`: ", paste(unknown, collapse = ", "), call. = FALSE)
    }
    if (anyDuplicated(names(limit))) {
      stop("`limit` must name each sample only once.", call. = FALSE)
    }
    row_limit <- unname(limit_um[match(sample_ids, names(limit))])
  }

  if (!"pan_limit_um" %in% names(x)) {
    x$pan_limit_um <- NA_real_
  }
  rows <- which(.fine_tail_rows(x) & x$retained_percent > 0 & !is.na(row_limit))
  too_coarse <- rows[is.na(x$size_upper_um[rows]) | row_limit[rows] >= x$size_upper_um[rows]]
  if (length(too_coarse) > 0) {
    stop(
      "`limit` must be finer than the finest measured size. Check samples: ",
      paste(sample_ids[too_coarse], collapse = ", "),
      call. = FALSE
    )
  }

  x$pan_limit_um[rows] <- row_limit[rows]
  x$raw_size_um[rows] <- row_limit[rows]
  x$size_lower_um[rows] <- row_limit[rows]
  x$size_mid_um[rows] <- sqrt(row_limit[rows] * x$size_upper_um[rows])
  x$size_mid_phi[rows] <- um_to_phi(x$size_mid_um[rows])
  x$is_open_lower[rows] <- FALSE
  validate_gsd_tbl(x)
  x
}
