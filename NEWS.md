# grainsizeR 0.3.0.9000

## Open classes and assumptions

- New `gs_set_pan_limit()` closes the pan with a lower size limit chosen by the
  user, for all samples or per sample. A limit of 8 phi reproduces the Folk and
  Ward statistics of GRADISTAT v9.1 (except where more than 95% of a sample is in
  the pan: GRADISTAT then places the 5 percent coarser size with a limit of 10
  phi), 10 phi reproduces its logarithmic moments, and 1 um reproduces the Folk
  and Ward statistics of G2Sd 2.2.2.
- Results that depend on the limit are marked with `uses_pan_limit` next to
  `pan_limit_um`. `gs_folk_ward()`, `gs_indices()`, `gs_d_spread()`, and
  `gs_parameters()` mark each statistic, because they need different percentiles: with 10% in the pan, the
  Folk and Ward mean is unaffected and the sorting is not. A size at or below the
  limit is marked too, since 0% finer then follows from the assumption.
- `extrapolate = "na"` is available in `gs_d_values()`, `gs_percent_finer()`,
  `gs_folk_ward()`, `gs_d_spread()`, `gs_indices()`, `gs_fractions()`,
  `gs_fractions_wide()`, `gs_parameters()`, and `classify_texture()`. Affected
  values are `NA` and other samples are still calculated. `gs_moments()` accepts
  `open_end = "na"`. Defaults are unchanged.
- With `extrapolate = "na"`, a fraction boundary above the coarsest sieve gives `NA`
  when material was retained on that sieve. The other settings still count all of
  that material as finer than the boundary.

## New statistics and options

- `classify_texture()`, `gs_gradistat_name()`, and `plot_texture_ternary()` accept
  `trace_threshold`, the gravel percentage up to which a sample counts as having no
  gravel. The default of 0 is unchanged.

## Changes to match GRADISTAT v9.1

- The sand/mud boundary of the `gravel_sand_mud` and `gradistat` schemes is now
  62.5 um (4 phi) instead of 63 um. GRADISTAT v9.1 interpolates its percentages at
  exactly -1 and 4 phi. Percentages change slightly for samples with classes finer
  than 63 um; samples whose finest sieve is 63 um are unchanged.
- Samples with exactly 5%, 30%, or 80% gravel now fall in the class below that
  boundary, as in GRADISTAT. For example, 5% gravel is slightly gravelly.
- The silt/clay boundary of the `gradistat` scheme is now 2 um instead of 4 um.
  GRADISTAT v9.1 separates very fine silt from clay at 9 phi (1.95 um). This
  changes silt and clay percentages and the sand-silt-clay classes; gravel, sand,
  and mud are not affected.
- A silt:clay ratio of exactly 1:2 now gives the muddy class, as in the GRADISTAT
  sand-silt-clay diagram.

## Shorter function names

- `gs_grain_size_indices()` is now `gs_indices()`, and
  `gs_gradistat_sediment_name()` is now `gs_gradistat_name()`. The former names
  still work.

## Bug fixes

- Samples with more than 30% and up to 80% gravel and a sand:mud ratio from 1:9 to
  1:1 are now classified as muddy gravel, as in Folk (1954) and GRADISTAT. They
  were labelled muddy sandy gravel, although the diagram already drew the boundary
  at 1:1.
- A pan row labelled `0` is now always the finest, open-ended row of its sample.
  Previously it was stored as 1 um, so in samples with classes at or below 1 um
  (typical of laser diffraction) the pan was treated as a measured class and
  percentiles inside the open tail were returned without an error. Results for
  samples whose finest class is coarser than 1 um are unchanged. More than one pan
  row in a sample is now an error.
- `size_unit = "auto"` no longer reads micrometre data with a largest size below
  1000 as millimetres. When the largest label is above 10 and below 1000 the unit
  is ambiguous and must be set explicitly.
- `plot_texture_ternary()` now draws samples with more than 0% and less than 30%
  gravel with the same display transform as the GRADISTAT class lines. Previously
  samples between 0% and 10% gravel appeared in the wrong class region.
  Classification results were not affected.
- `gs_d_values()` with `extrapolate = "warn_linear"` returns `NA` with a warning
  when a sample gives no usable slope, instead of stopping the whole call or
  returning non-finite sizes.
- `gs_moments()` with the default `open_end = "error"` no longer stops with
  `missing value where TRUE/FALSE needed` when the open-ended classes are empty.

# grainsizeR 0.3.0

## User-visible fixes and behavior changes

- Percentile interpolation now uses an explicit deterministic tie-breaking rule
  when consecutive zero-retained classes create duplicate cumulative
  percent-finer values. Requested percentiles or percent-finer thresholds on
  these tied plateaus no longer depend on incidental input row order. This
  affects `gs_d_values()`, `gs_percentile()`, and functions built on the same
  percentile path. Results for samples without tied cumulative values are
  unchanged.
- `gs_fractions()` and `gs_fractions_wide()` now handle thresholds below a
  sample's finest finite boundary consistently with `gs_percent_finer()`. When
  an open lower tail contains nonzero retained mass, the default
  `extrapolate = "error"` no longer silently reports 0 percent; callers may opt
  into `extrapolate = "warn_linear"` for a warned linear extrapolation. When the
  open lower tail is genuinely empty, exact 0 percent results are unchanged.
- Added documented nominal sieve-mesh equivalence handling for 0.0625 mm and
  0.063 mm. This is scoped to real sieve workflows and documented mesh
  designations, not mathematical equality. It lets fraction and percent-finer
  calls resolve thresholds through an equivalent measured boundary when no
  genuine finer-resolution data lie between the requested threshold and the
  sample boundary.

## New output and methods

- Added the Krumbein (1938) quartile deviation as `quartile_deviation_phi` in
  `gs_d_spread()` and in `gs_parameters()` when `parameters = "d_spread"`. The
  value is reported in phi units as `Qd = (D25_phi - D75_phi) / 2`. Existing
  `gs_d_spread()` and `gs_parameters()` columns are unchanged.

## Performance

- `gs_parameters()` now reuses shared cumulative curves, unioned percentile
  tables, and raw sample splits internally for selected parameter groups. This
  reduces repeated work in mixed `gs_parameters()` calls while preserving
  standalone public function behavior and signatures.
- The refactor is intentionally internal. It should not be read as a universal
  speed advantage; measured gains depend on the requested parameter groups and
  input size.

## Tests and hygiene

- Expected test warnings are now asserted or narrowly muffled so intentional
  warnings do not leak into the global testthat warning count.
- The full test suite is expected to report `WARN 0`.

# grainsizeR 0.2.0

## Breaking changes

- `gravel_sand_mud` is no longer an alias of `wentworth_major`. It is now an
  independently defined, GRADISTAT-compatible fraction scheme using a 63 um
  sand/mud boundary (Blott & Pye rounding convention), so its `mud_percent`
  now matches the `gradistat` scheme's `silt_percent + clay_percent` exactly.
  `wentworth_major`/`wentworth_detailed` are unchanged and keep the strict
  Udden-Wentworth phi-scale boundary (62.5 um = 1/16 mm). If your code
  assumed `gravel_sand_mud` and `wentworth_major` returned identical
  fractions, pick the scheme matching the boundary convention you intend.
- Bundled example files `inst/extdata/grain.wide.csv` and `grain.long.csv`
  now use a 0.063 mm (previously 0.0625 mm) fine-boundary value, consistent
  with the `gravel_sand_mud` change above. Sample IDs and all other values
  are unchanged.

## New features

- GRADISTAT and USDA official `gs_fractions_wide()` output can now be fed
  directly into `classify_texture()` and both ternary plot functions
  (`plot_texture_ternary()`/`plot_texture_triangle()`) without manual
  reshaping.

## Performance

- Optimized internal per-sample lookups used by `gs_fractions()`,
  `gs_fractions_wide()`, `gs_diagnostics()`, `gs_folk_ward()`,
  `gs_grain_size_indices()`, `gs_d_spread()`, `gs_parameters()`, and
  `plot_trigon()` for inputs with many samples (measured ~15-40% faster on
  realistic sample counts). Output values are unchanged.

## Documentation and internal changes

- Clarified `README`/vignette documentation of the `gravel_sand_mud` vs.
  `wentworth_major` boundary conventions and reduced repetitive phrasing in
  several vignettes.
- Removed an unused internal helper (`fraction_scheme_alias()`) with no
  remaining callers.
- Added an automated test (`tests/testthat/test-readme-examples.R`) that runs
  README's example code and checks it still works, since README's code
  chunks are not evaluated when the page is rendered.

# grainsizeR 0.1.0

- Initial public release of grainsizeR.
- Added long and wide grain-size CSV import workflows.
- Added `gsd_tbl` validation and unit-normalized grain-size representation.
- Added D-values, Folk and Ward statistics, moment statistics, modes,
  descriptors, diagnostics, and quality flags.
- Added fraction schemes including Wentworth major/detailed, USDA, GRADISTAT,
  and regional soil texture schemes.
- Added GRADISTAT and USDA ternary plotting workflows.
- Added distribution, cumulative, fraction, and ternary plotting functions.
- Added bundled example CSV files for reproducible README and vignette
  workflows.
- Standardized texture classification output names as `texture_class_id` and
  `texture_class`.
- Standardized USDA texture workflows under the public scheme name `usda`.
- Prepared GitHub pre-release documentation and repository templates.
