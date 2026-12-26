# hmrc: Download and Tidy HMRC Statistical Data

Provides functions to download, parse, and tidy statistical data
published by HM Revenue and Customs (HMRC) on GOV.UK. Returns annotated
`hmrc_tbl` data frames with provenance metadata (source URL, fetch time,
vintage, cell methods) for reproducible fiscal research. File URLs are
resolved at runtime via the GOV.UK Content API, so data is always
current.

## Data fetchers

- [`hmrc_tax_receipts()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_tax_receipts.md):
  monthly tax receipts and NICs (rolling window, currently April 2017
  onwards)

- [`hmrc_property_transactions()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_property_transactions.md):
  monthly property transactions (April 2005 onwards)

- [`hmrc_income_tax_stats()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_income_tax_stats.md):
  Income Tax liabilities by income range, outturn and projections

- [`hmrc_tax_gap()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_tax_gap.md):
  tax gap estimates by tax and taxpayer group (2005-06 onwards)

- [`hmrc_stamp_duty()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_stamp_duty.md):
  annual stamp duty receipts (SDLT, SDRT, 2003-04 onwards)

- [`hmrc_vat()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_vat.md):
  monthly VAT receipts breakdown (April 1973 onwards)

- [`hmrc_rd_credits()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_rd_credits.md):
  annual R&D tax credit statistics (2016-17 onwards)

- [`hmrc_fuel_duties()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_fuel_duties.md):
  monthly fuel duty receipts (January 1990 onwards)

- [`hmrc_tobacco_duties()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_tobacco_duties.md):
  monthly tobacco duty receipts (February 1991 onwards)

- [`hmrc_corporation_tax()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_corporation_tax.md):
  annual Corporation Tax receipts by type

- [`hmrc_capital_gains()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_capital_gains.md):
  annual CGT taxpayers, gains, liabilities (1987-88 onwards)

- [`hmrc_inheritance_tax()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_inheritance_tax.md):
  IHT estates and liabilities by net-estate band

- [`hmrc_patent_box()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_patent_box.md):
  annual Patent Box companies and relief

- [`hmrc_creative_industries()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_creative_industries.md):
  annual Film, High-end TV, Games, Theatre and other reliefs

## Discovery and infrastructure

- [`hmrc_search()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_search.md):
  keyword search of the dataset catalogue

- [`hmrc_publications()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_publications.md):
  index of implemented and planned publications

- [`hmrc_list_tax_heads()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_list_tax_heads.md):
  lookup table of tax-receipts identifiers

- [`hmrc_cache_info()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_cache_info.md):
  inspect locally cached files

- [`hmrc_clear_cache()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_clear_cache.md):
  manage locally cached files

- [`hmrc_meta()`](https://charlescoverdale.github.io/hmrc/reference/hmrc_meta.md):
  extract provenance metadata from any `hmrc_tbl` result

## Citation

Run `citation("hmrc")` for the structured citation, or see the
`CITATION.cff` file at the package root for the GitHub citation widget.

## Data source

All data is published by HMRC on GOV.UK under the Open Government
Licence. See
<https://www.gov.uk/government/organisations/hm-revenue-customs/about/statistics>.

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
