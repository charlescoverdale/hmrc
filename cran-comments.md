# CRAN submission comments: hmrc, next release after 0.4.1

## Reason for this submission

The package is cut from 32 functions to 6. The functions that have gone mostly read
one GOV.UK spreadsheet each, and those spreadsheets change their layout often. The
figures from the functions that stay do not change. NEWS.md says what to use in place
of each removed function, and lists the faults in 0.4.1.

## R CMD check results

To be filled in from the final check before submission.

## Downstream dependencies

None: no reverse dependencies on 28 December 2026.

## Notes for CRAN reviewers

* Every example that downloads is wrapped in `try()` inside `\donttest{}`, and saves
  files in `tempdir()`.
* The tests need no internet. Four live tests run only on GitHub, once a week.
