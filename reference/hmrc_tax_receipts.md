# Download HMRC tax receipts and National Insurance contributions

Downloads and tidies the monthly HMRC Tax Receipts and National
Insurance Contributions bulletin published on GOV.UK. The bulletin
covers all major UK taxes and duties at monthly frequency and is updated
on approximately the 15th working day of each month. HMRC's monthly
table is a rolling window: it currently starts in April 2017.

## Usage

``` r
hmrc_tax_receipts(tax = NULL, start = NULL, end = NULL, cache = TRUE)
```

## Source

<https://www.gov.uk/government/statistics/hmrc-tax-and-nics-receipts-for-the-uk>

## Arguments

- tax:

  Character vector of tax head identifiers, or `NULL` (default) to
  return all available series. Use
  [`hmrc_list_tax_heads()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_list_tax_heads.md)
  to see valid values and descriptions.

- start:

  Character `"YYYY-MM"` or a `Date` object. If provided, rows before
  this month are dropped.

- end:

  Character `"YYYY-MM"` or a `Date` object. If provided, rows after this
  month are dropped.

- cache:

  Logical. If `TRUE` (default), the downloaded file is cached locally
  and reused on subsequent calls. Use
  [`hmrc_clear_cache()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_clear_cache.md)
  to reset.

## Value

An `hmrc_tbl` (subclass of `data.frame`) with columns:

- date:

  `Date`. The first day of the reference month.

- tax_head:

  Character. Tax or duty identifier (see
  [`hmrc_list_tax_heads()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_list_tax_heads.md)).

- description:

  Character. Plain-English series label.

- receipts_gbp_m:

  Numeric. Cash receipts in millions of pounds (GBP).

Provenance metadata (source URL, fetch time, vintage) is attached as the
`"hmrc_meta"` attribute and can be inspected with
[`hmrc_meta()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_meta.md).

## Details

HMRC marks a month `[X]`, returned as `NA`, when the tax did not exist
or when a monthly figure could reveal what one taxpayer paid. Taxes such
as Bank Levy are then reported in a few months of the year. The months
of a complete tax year still add up to HMRC's annual figure.

Do not add up the rows of a month. `total_receipts` and
`total_paid_over` are totals, and `nics_employer`, `nics_employee` and
`nics_self_employed` are parts of `nics_total`, which also includes some
smaller classes. HMRC's split of Income Tax into PAYE and Self
Assessment, and its figure for offshore Corporation Tax, are not
returned.

HMRC advises caution in two places. Income Tax, National Insurance and
VAT receipts from April 2026 are allocated to months in a new way, so
comparisons with earlier years may mislead. The split between wine and
cider duties from April 2023 is under review (as of December 2026).

If HMRC adds a new series to the bulletin, it is returned under a
snake_case `tax_head` built from its column label, with a one-off
message, until the package adds it to
[`hmrc_list_tax_heads()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_list_tax_heads.md).
That name works in `tax` too.

## See also

Other data fetchers:
[`hmrc_capital_gains()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_capital_gains.md),
[`hmrc_corporation_tax()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_corporation_tax.md),
[`hmrc_creative_industries()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_creative_industries.md),
[`hmrc_fuel_duties()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_fuel_duties.md),
[`hmrc_income_tax_stats()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_income_tax_stats.md),
[`hmrc_inheritance_tax()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_inheritance_tax.md),
[`hmrc_patent_box()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_patent_box.md),
[`hmrc_property_transactions()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_property_transactions.md),
[`hmrc_rd_credits()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_rd_credits.md),
[`hmrc_stamp_duty()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_stamp_duty.md),
[`hmrc_tax_gap()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_tax_gap.md),
[`hmrc_tobacco_duties()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_tobacco_duties.md),
[`hmrc_vat()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_vat.md)

## Examples

``` r
# \donttest{
op <- options(hmrc.cache_dir = file.path(tempdir(), "hmrc"))
try({
  tr <- hmrc_tax_receipts(tax = c("income_tax", "vat"), start = "2025-04")
  head(tr)
})
#> ℹ Resolving download URL from GOV.UK Content API
#> ✔ Resolving download URL from GOV.UK Content API [27ms]
#> 
#> ℹ Using cached file
#> ✔ Using cached file [6ms]
#> 
#> ℹ Parsing data
#> ✔ Parsing data [57ms]
#> 
#> # HMRC tax receipts and NICs (monthly bulletin)
#> # Source: https://www.gov.uk/government/statistics/hmrc-tax-and-nics-receipts-for-the-uk
#> # Fetched 2026-12-26 10:47:14 UTC | Vintage: latest | Cells: cash | Freq: monthly | 6 rows x 4 cols
#> 
#>         date   tax_head                           description receipts_gbp_m
#> 1 2025-04-01 income_tax Income Tax (PAYE and Self Assessment)          29822
#> 2 2025-05-01 income_tax Income Tax (PAYE and Self Assessment)          21208
#> 3 2025-06-01 income_tax Income Tax (PAYE and Self Assessment)          21052
#> 4 2025-07-01 income_tax Income Tax (PAYE and Self Assessment)          37751
#> 5 2025-08-01 income_tax Income Tax (PAYE and Self Assessment)          21775
#> 6 2025-09-01 income_tax Income Tax (PAYE and Self Assessment)          22053
options(op)
# }
```
