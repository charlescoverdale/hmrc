# Download monthly UK property transaction counts

Downloads and tidies the HMRC Monthly Property Transactions bulletin,
which counts residential and non-residential property transactions (SDLT
returns, LBTT in Scotland, LTT in Wales) for England, Scotland, Wales,
Northern Ireland, and the UK total. Data runs from April 2005 to the
most recent completed month. Transactions of GBP 40,000 or more are
counted, in the month they were completed.

## Usage

``` r
hmrc_property_transactions(
  type = c("all", "residential", "non_residential"),
  nation = NULL,
  start = NULL,
  end = NULL,
  cache = TRUE,
  adjusted = FALSE
)
```

## Source

<https://www.gov.uk/government/statistics/monthly-property-transactions-completed-in-the-uk-with-value-40000-or-above>

## Arguments

- type:

  Character. One of `"all"` (default), `"residential"`, or
  `"non_residential"`.

- nation:

  Character vector or `NULL` (default = all nations). Valid values:
  `"uk"`, `"england"`, `"scotland"`, `"wales"`, `"northern_ireland"`.

- start:

  Character `"YYYY-MM"` or a `Date` object.

- end:

  Character `"YYYY-MM"` or a `Date` object.

- cache:

  Logical. Use cached file if available (default `TRUE`).

- adjusted:

  Logical. If `TRUE`, return the seasonally adjusted figures, which are
  HMRC's headline ones. HMRC publishes them for the UK only. The
  default, `FALSE`, returns unadjusted figures for the UK and each
  nation: these rise and fall with the time of year, so compare a month
  with the same month a year earlier.

## Value

An `hmrc_tbl` with columns `date`, `nation`, `type`, `transactions`, and
`provisional` (logical, `TRUE` for months HMRC flags as provisional).

## See also

Other data fetchers:
[`hmrc_capital_gains()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_capital_gains.md),
[`hmrc_corporation_tax()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_corporation_tax.md),
[`hmrc_creative_industries()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_creative_industries.md),
[`hmrc_fuel_duties()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_fuel_duties.md),
[`hmrc_income_tax_stats()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_income_tax_stats.md),
[`hmrc_inheritance_tax()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_inheritance_tax.md),
[`hmrc_patent_box()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_patent_box.md),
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
  mpt <- hmrc_property_transactions(type = "residential", nation = "england",
                                    start = "2025-01")
  head(mpt)
})
#> ℹ Resolving download URL from GOV.UK Content API
#> ✔ Resolving download URL from GOV.UK Content API [158ms]
#> 
#> ℹ Downloading data file
#> ✔ Downloading data file [423ms]
#> 
#> ℹ Parsing data
#> ✔ Parsing data [150ms]
#> 
#> # Monthly UK property transactions
#> # Source: https://www.gov.uk/government/statistics/monthly-property-transactions-completed-in-the-uk-with-value-40000-or-above
#> # Fetched 2026-12-26 10:47:10 UTC | Vintage: latest | Cells: counts | Freq: monthly | 6 rows x 5 cols
#> 
#>         date  nation        type transactions provisional
#> 1 2025-01-01 england residential        70030       FALSE
#> 2 2025-02-01 england residential        79240       FALSE
#> 3 2025-03-01 england residential       149940       FALSE
#> 4 2025-04-01 england residential        44140       FALSE
#> 5 2025-05-01 england residential        66730       FALSE
#> 6 2025-06-01 england residential        80600       FALSE
options(op)
# }
```
