# Monthly tax receipts

What HMRC collected each month from every tax and duty it runs, from the
table behind its monthly bulletin.

## Usage

``` r
hmrc_tax_receipts(tax = NULL, start = NULL, end = NULL, cache = TRUE)
```

## Source

HMRC, [tax receipts and National Insurance contributions for the
UK](https://www.gov.uk/government/statistics/hmrc-tax-and-nics-receipts-for-the-uk).
Open Government Licence v3.0.

## Arguments

- tax:

  One or more names from
  [`hmrc_list_tax_heads()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_list_tax_heads.md),
  such as `"vat"`, or `NULL` for all of them.

- start, end:

  First and last month: text like `"2024-04"`, or a `Date`. `NULL` means
  the start or end of the table.

- cache:

  `TRUE` uses the saved file if HMRC has not published a newer one.
  `FALSE` downloads it again. See
  [`hmrc_clear_cache()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_clear_cache.md).

## Value

A data frame with one row for each tax and month:

- date:

  First day of the month (`Date`)

- tax_head:

  Name of the tax, as in
  [`hmrc_list_tax_heads()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_list_tax_heads.md)

- description:

  Its name in words

- receipts_gbp_m:

  Receipts in GBP million. Repayments larger than receipts give a
  negative number

`attr(x, "source")` holds the address of the file and the date HMRC
published it.

## Details

Figures are cash: money counted in the month HMRC received it, not the
month the tax was due or the income was earned. They are not adjusted
for inflation or for the time of year. HMRC publishes a new edition each
month, about three weeks after the month ends, and earlier months can
change. The latest tax year stays provisional until HMRC's annual
accounts are out the summer after it ends.

**Period.** The table covers about ten years, and its start moves. It
was April 2016 in early 2026, and April 2017 by December 2026. Older
editions are in the [National
Archives](https://webarchive.nationalarchives.gov.uk/). For totals by
tax year from 2006-07, see the sheet "Receipts_Annually" in HMRC's file,
whose address is in `attr(x, "source")`. You get a warning if you ask
for months that the table does not have.

**Forecasts.** The Office for Budget Responsibility forecasts receipts
in the year the tax is due (accrued), so its figures for past years
differ from these: GBP 117bn of VAT in 2020-21, against GBP 102bn here,
as businesses could pay VAT late that year.

**Do not add up the rows of a month.** `total_receipts` and
`total_paid_over` are totals. `nics_employer`, `nics_employee` and
`nics_self_employed` are parts of `nics_total`, which also has some
smaller classes. From April 2026 the parts can add up to more than the
total in a month.

**Missing values.** HMRC marks a month `[X]`, returned as `NA`, when the
tax was not in force, or when the figure could show what one taxpayer
paid. Some taxes, such as the Bank Levy, therefore have figures for a
few months of the year only.

**Comparisons over time.** HMRC advises caution when comparing Income
Tax, National Insurance and VAT from April 2026 with earlier years,
because it now lines them up with its accounts each month. It also says
that the split between wine and cider duties from April 2023 is under
review (as of December 2026). Stamp Duty Land Tax and Landfill Tax leave
out Scotland, and Wales from April 2018, because those countries now
have their own taxes.

**Not returned.** HMRC's split of Income Tax into PAYE and Self
Assessment, its figure for offshore Corporation Tax, and the Swiss
Capital Tax, which brought in GBP 51m in March 2018 and next to nothing
since.

If HMRC adds a tax to the table, it is returned with a message, under a
name made from its label. If a tax has gone from the table, there is a
warning, or an error if you asked for it by name.

## Examples

``` r
# \donttest{
op <- options(hmrc.cache_dir = file.path(tempdir(), "hmrc"))
try({
  x <- hmrc_tax_receipts(c("income_tax", "vat"), start = "2025-04")
  head(x)
})
#> Downloading NS_Table.ods from GOV.UK.
#> # HMRC tax receipts and National Insurance contributions for the UK, published 2026-12-22
#> # https://www.gov.uk/government/statistics/hmrc-tax-and-nics-receipts-for-the-uk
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
