# Provenance metadata of an `hmrc_tbl`

Returns the provenance list attached to a result from any `hmrc_*` data
fetcher: source URL, attachment URL, the GOV.UK publication timestamp of
the edition (`published_at`), fetch time, vintage, cell methods, and so
on. Useful for citation, audit trails, and reproducibility.

## Usage

``` r
hmrc_meta(x)
```

## Arguments

- x:

  An object returned by an `hmrc_*` data function.

## Value

A named list, or `NULL` if `x` has no metadata.

## See also

Other infrastructure:
[`hmrc_cache_info()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_cache_info.md),
[`hmrc_clear_cache()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_clear_cache.md),
[`hmrc_list_tax_heads()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_list_tax_heads.md),
[`hmrc_publications()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_publications.md),
[`hmrc_search()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_search.md)

## Examples

``` r
# \donttest{
op <- options(hmrc.cache_dir = file.path(tempdir(), "hmrc"))
try({
  tr <- hmrc_tax_receipts(tax = "vat", start = "2024-01")
  hmrc_meta(tr)
})
#> ℹ Resolving download URL from GOV.UK Content API
#> ✔ Resolving download URL from GOV.UK Content API [160ms]
#> 
#> ℹ Downloading data file
#> ✔ Downloading data file [427ms]
#> 
#> ℹ Parsing data
#> ✔ Parsing data [62ms]
#> 
#> $dataset
#> [1] "tax_receipts_monthly"
#> 
#> $hmrc_publication
#> [1] "HMRC tax receipts and NICs (monthly bulletin)"
#> 
#> $source_url
#> [1] "https://www.gov.uk/government/statistics/hmrc-tax-and-nics-receipts-for-the-uk"
#> 
#> $attachment_url
#> [1] "https://assets.publishing.service.gov.uk/media/6b28f573963d6bb841d0cb3c/NS_Table.ods"
#> 
#> $slug
#> [1] "hmrc-tax-and-nics-receipts-for-the-uk"
#> 
#> $cell_methods
#> [1] "cash"
#> 
#> $frequency
#> [1] "monthly"
#> 
#> $vintage_date
#> [1] NA
#> 
#> $published_at
#> [1] "2026-12-22 07:00:03 UTC"
#> 
#> $fetched_at
#> [1] "2026-12-26 10:47:08 UTC"
#> 
#> $package_version
#> [1] "0.4.1.9000"
#> 
options(op)
# }
```
