# Download HMRC hydrocarbon oil (fuel duty) receipts

Downloads and tidies the HMRC Hydrocarbon Oils Bulletin, which reports
monthly fuel duty receipts. Data runs from January 1990 to the most
recent published month, updated twice per year (January and July).

## Usage

``` r
hmrc_fuel_duties(fuel = NULL, start = NULL, end = NULL, cache = TRUE)
```

## Source

<https://www.gov.uk/government/statistics/hydrocarbon-oils-bulletin>

## Arguments

- fuel:

  Character vector or `NULL` (default = all). Valid values: `"total"`,
  `"petrol"`, `"diesel"`, `"other"`.

- start:

  Character `"YYYY-MM"` or a `Date` object.

- end:

  Character `"YYYY-MM"` or a `Date` object.

- cache:

  Logical. Use cached file if available (default `TRUE`).

## Value

An `hmrc_tbl` with columns `date`, `fuel`, `description`,
`receipts_gbp_m`, and `provisional` (logical, `TRUE` for months HMRC
flags as provisional).

## Details

`petrol` and `diesel` are HMRC's "Total petrol" and "Total diesel"
columns. `other` is the sum of fuel oil, gas oil and road fuel gases.
`total` is HMRC's total hydrocarbon oils receipts. The split for March
1990 is an HMRC estimate.

## See also

Other data fetchers:
[`hmrc_capital_gains()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_capital_gains.md),
[`hmrc_corporation_tax()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_corporation_tax.md),
[`hmrc_creative_industries()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_creative_industries.md),
[`hmrc_income_tax_stats()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_income_tax_stats.md),
[`hmrc_inheritance_tax()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_inheritance_tax.md),
[`hmrc_patent_box()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_patent_box.md),
[`hmrc_property_transactions()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_property_transactions.md),
[`hmrc_rd_credits()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_rd_credits.md),
[`hmrc_stamp_duty()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_stamp_duty.md),
[`hmrc_tax_gap()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_tax_gap.md),
[`hmrc_tax_receipts()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_tax_receipts.md),
[`hmrc_tobacco_duties()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_tobacco_duties.md),
[`hmrc_vat()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_vat.md)

## Examples

``` r
# \donttest{
op <- options(hmrc.cache_dir = file.path(tempdir(), "hmrc"))
try({
  fuel <- hmrc_fuel_duties(fuel = "total", start = "2024-01")
  head(fuel)
})
#> ℹ Resolving download URL from GOV.UK Content API
#> ✔ Resolving download URL from GOV.UK Content API [158ms]
#> 
#> ℹ Downloading data file
#> ✔ Downloading data file [876ms]
#> 
#> ℹ Parsing data
#> ✔ Parsing data [119ms]
#> 
#> # Hydrocarbon Oils Bulletin (fuel duties)
#> # Source: https://www.gov.uk/government/statistics/hydrocarbon-oils-bulletin
#> # Fetched 2026-12-26 10:47:05 UTC | Vintage: latest | Cells: cash | Freq: monthly | 6 rows x 5 cols
#> 
#>         date  fuel                     description receipts_gbp_m provisional
#> 1 2024-01-01 total Total hydrocarbon oils receipts       1834.276       FALSE
#> 2 2024-02-01 total Total hydrocarbon oils receipts       2107.229       FALSE
#> 3 2024-03-01 total Total hydrocarbon oils receipts       2022.634       FALSE
#> 4 2024-04-01 total Total hydrocarbon oils receipts       1903.166       FALSE
#> 5 2024-05-01 total Total hydrocarbon oils receipts       2044.154       FALSE
#> 6 2024-06-01 total Total hydrocarbon oils receipts       2066.890       FALSE
options(op)
# }
```
