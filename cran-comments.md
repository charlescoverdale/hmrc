# CRAN submission comments: hmrc 0.4.1

## Summary

Patch release of an existing CRAN package (current CRAN version: 0.4.0).
This is not a resubmission.

It fixes the ERROR listed under "Additional issues: donttest" on the CRAN
check page since 2026-08-25. The cause was upstream: HMRC retitled a table
in its Hydrocarbon Oils Bulletin, so the `hmrc_fuel_duties()` example could
no longer locate it.

Between June and September 2026 HMRC also renamed one file and restructured
several others. Because the package read HMRC's spreadsheets by fixed row and column
positions, one more function failed and several returned wrong values
without an error. This release:

* locates every table by its labels and every column by its header text,
  and stops with an informative, classed error when a table changes shape;
* fixes the value errors listed in NEWS.md, including an incorrect stamp
  duty total, proportions labelled as percentages, dropped rows, and month
  parsing that failed in non-English locales;
* wraps every network example in `try()` inside `\donttest{}`, so an
  unreachable or changed resource prints a message instead of failing the
  check.

Some returned values change because they were wrong; NEWS.md lists each one.

## Test environments

* macOS 15 (aarch64-apple-darwin20), R 4.5.2, local:
  `R CMD check --as-cran --run-donttest`, network available, with the live
  tests enabled (`NOT_CRAN=true`).
* Same machine and flags with the network blocked and `NOT_CRAN=false`.

## R CMD check results

0 errors | 0 warnings | 1 note, with the network available and with it
blocked. The note is "checking for future file timestamps ... unable to
verify current time", which comes from the check machine being unable to
reach a time server, not from the package.

The last local run was on 2026-09-30, against the HMRC editions published
between 17 and 30 September 2026.

## Downstream dependencies

None: no reverse dependencies.

## Notes for CRAN reviewers

* Every function that makes network requests is wrapped in `\donttest{}` and
  `try()` in examples, and guarded by `skip_on_cran()` and
  `skip_if_offline()` in tests. Offline unit tests cover the parsing
  helpers.
* Download URLs are resolved at runtime via the GOV.UK Content API
  (`https://www.gov.uk/api/content`) because the underlying asset URLs change
  with each publication.
* The cache uses `tools::R_user_dir("hmrc", "cache")`. Examples and tests
  redirect it to a subdirectory of `tempdir()`, so nothing is written to the
  user's home filespace.
