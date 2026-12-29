# UK tax statistics from HMRC

Downloads four tables that HM Revenue and Customs (HMRC) publishes on
GOV.UK, and returns each as a data frame:

## Details

- [`hmrc_tax_receipts()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_tax_receipts.md):
  what each tax brings in, by month.
  [`hmrc_list_tax_heads()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_list_tax_heads.md)
  lists the taxes

- [`hmrc_property_transactions()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_property_transactions.md):
  property sales in the UK, by month

- [`hmrc_income_tax_stats()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_income_tax_stats.md):
  who pays Income Tax, by range of income

- [`hmrc_tax_gap()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_tax_gap.md):
  how much tax goes unpaid, by year

Every call asks GOV.UK for the current file, so a connection is needed.
The file is saved and downloaded again only when HMRC publishes a new
edition.
[`hmrc_clear_cache()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_clear_cache.md)
deletes the saved files. If GOV.UK cannot be reached, the last saved
copy is used, with a warning that gives its date.

The data are Crown copyright, published under the [Open Government
Licence
v3.0](https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/).
This package is not made or endorsed by HMRC.

## See also

Useful links:

- <https://charlescoverdale.github.io/hmrc/>

- <https://github.com/charlescoverdale/hmrc>

- Report bugs at <https://github.com/charlescoverdale/hmrc/issues>

## Author

**Maintainer**: Charles Coverdale <charlesfcoverdale@gmail.com>
([ORCID](https://orcid.org/0009-0005-0405-6153))

Authors:

- Charles Coverdale <charlesfcoverdale@gmail.com>
  ([ORCID](https://orcid.org/0009-0005-0405-6153))
