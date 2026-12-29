# Delete saved files

The files that this package downloads are saved in
`tools::R_user_dir("hmrc", "cache")`, so that each edition is downloaded
only once. This deletes them.

## Usage

``` r
hmrc_clear_cache(max_age_days = NULL)
```

## Arguments

- max_age_days:

  Delete only files saved more than this many days ago. `NULL` deletes
  them all.

## Value

The number of files deleted, invisibly.

## Details

To save files elsewhere, use `options(hmrc.cache_dir = "path")`. In that
folder only files that this package saved are deleted.

## Examples

``` r
op <- options(hmrc.cache_dir = file.path(tempdir(), "hmrc"))
hmrc_clear_cache(max_age_days = 30)
#> Deleted 0 saved files.
hmrc_clear_cache()
#> Deleted 0 saved files.
options(op)
```
