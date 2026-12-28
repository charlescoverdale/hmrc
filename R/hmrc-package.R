#' UK tax statistics from HMRC
#'
#' Downloads four tables that HM Revenue and Customs (HMRC) publishes on GOV.UK, and
#' returns each as a data frame:
#'
#' - [hmrc_tax_receipts()]: what each tax brings in, by month.
#'   [hmrc_list_tax_heads()] lists the taxes
#' - [hmrc_property_transactions()]: property sales in the UK, by month
#' - [hmrc_income_tax_stats()]: who pays Income Tax, by range of income
#' - [hmrc_tax_gap()]: how much tax goes unpaid, by year
#'
#' Every call asks GOV.UK for the current file, so a connection is needed. The file is
#' saved and downloaded again only when HMRC publishes a new edition.
#' [hmrc_clear_cache()] deletes the saved files. If GOV.UK cannot be reached, the last
#' saved copy is used, with a warning that gives its date.
#'
#' The data are Crown copyright, published under the [Open Government Licence
#' v3.0](https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/).
#' This package is not made or endorsed by HMRC.
#'
#' @keywords internal
"_PACKAGE"

# cli's cli_abort(), cli_warn() and cli_inform() call rlang, which cli only suggests
#' @importFrom rlang abort
NULL
