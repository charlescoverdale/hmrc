# The tax gap

HMRC's estimates of the difference between the tax that should be paid
and the tax that is, for each tax year since 2005-06, by tax and type of
taxpayer. A new edition comes out each June.

## Usage

``` r
hmrc_tax_gap(tax = NULL, tax_year = NULL, cache = TRUE)
```

## Source

HMRC, [Measuring tax gaps
tables](https://www.gov.uk/government/statistics/measuring-tax-gaps-tables),
Tables 1.1 and 1.2 in the 2026 edition. Open Government Licence v3.0.

## Arguments

- tax:

  One or more of `"VAT"`, `"Excise duty"`,
  `"Income Tax, NICs, Capital Gains Tax"`, `"Corporation Tax"`,
  `"Other taxes"` and `"Total tax gap"`, or `NULL` for all of them.

- tax_year:

  One or more tax years, such as `"2024-25"`, or `"latest"`, or `NULL`
  for all of them.

- cache:

  `TRUE` uses the saved file if HMRC has not published a newer one.
  `FALSE` downloads it again. See
  [`hmrc_clear_cache()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_clear_cache.md).

## Value

A data frame with one row for each component and tax year:

- tax_year:

  Such as `"2024-25"`, April to April

- tax:

  Group of taxes, as in the `tax` argument

- type:

  Part of the group, such as `"Self Assessment"` or `"Tobacco duty"`

- component:

  Type of taxpayer or duty, such as `"Small businesses"` or
  `"Cigarette duty"`

- gap_pct:

  The gap as a per cent of the tax that should be paid

- gap_gbp_bn:

  The gap in GBP billion, not adjusted for inflation

`attr(x, "source")` holds the address of the file and the date HMRC
published it.

## Details

**These are estimates, and they change.** Each edition revises the whole
series, so do not compare figures from two editions. HMRC says about two
thirds of the gap in 2023-24 and 2024-25 is projected, and that the
Corporation Tax gap for small businesses may be too low before 2019-20,
so that it may not be comparable with later years.

**Totals are rows too.** Their `component` starts with "Total". Leave
them out before you add up or rank components, but keep `"Total VAT"`
and `"Total avoidance"`: HMRC gives no parts for these two. The rest
then adds up to `"Total tax gap"`, to within GBP 0.3bn of rounding.

**Missing values.** `gap_pct` is `NA` for avoidance and the hidden
economy, which HMRC gives in pounds only. `gap_gbp_bn` is `NA` where
HMRC writes `<0.1`.

## Examples

``` r
# \donttest{
op <- options(hmrc.cache_dir = file.path(tempdir(), "hmrc"))
try({
  x <- hmrc_tax_gap("Total tax gap")
  tail(x)
})
#> Downloading Measuring_tax_gap_online_tables_2026.xlsx from GOV.UK.
#> # Measuring tax gaps tables, published 2026-06-23
#> # https://www.gov.uk/government/statistics/measuring-tax-gaps-tables
#>    tax_year           tax          type     component gap_pct gap_gbp_bn
#> 15  2019-20 Total tax gap Total tax gap Total tax gap     6.0       40.1
#> 16  2020-21 Total tax gap Total tax gap Total tax gap     5.7       36.9
#> 17  2021-22 Total tax gap Total tax gap Total tax gap     6.0       44.6
#> 18  2022-23 Total tax gap Total tax gap Total tax gap     6.6       55.3
#> 19  2023-24 Total tax gap Total tax gap Total tax gap     6.0       52.8
#> 20  2024-25 Total tax gap Total tax gap Total tax gap     6.4       59.2
options(op)
# }
```
