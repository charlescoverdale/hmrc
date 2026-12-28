#' The taxes you can ask for
#'
#' The names to use in the `tax` argument of [hmrc_tax_receipts()]. The list comes
#' with the package, so this needs no connection.
#'
#' @return A data frame with one row for each series:
#'   \describe{
#'     \item{tax_head}{The name to use}
#'     \item{description}{What it is}
#'     \item{category}{A broad group: `"income"` (which includes taxes on
#'       profits, gains and inheritance, and levies on businesses),
#'       `"nics"`, `"consumption"`, `"property"`, `"environment"`, `"other"` or
#'       `"total"`. The groups are this package's, not HMRC's}
#'     \item{available_from}{The first year with a figure in HMRC's monthly table
#'       as of December 2026. The table started in 2017 then, so older taxes show
#'       2017. `NA` means the table has no figures for it}
#'   }
#' @examples
#' hmrc_list_tax_heads()
#' @export
hmrc_list_tax_heads <- function() {
  TAX_HEADS[c("tax_head", "description", "category", "available_from")]
}

# HMRC's column label | name | description | group | first year with a figure
TAX_HEADS <- strsplit(c(
  "Total HMRC Receipts|total_receipts|Total HMRC receipts|total|2017",
  "Total Paid Over|total_paid_over|Total paid over to the Consolidated Fund and National Insurance Fund|total|2017",
  "Income Tax|income_tax|Income Tax (PAYE and Self Assessment)|income|2017",
  "Capital Gains Tax|capital_gains_tax|Capital Gains Tax|income|2017",
  "Inheritance Tax|inheritance_tax|Inheritance Tax|income|2017",
  "Apprenticeship Levy|apprenticeship_levy|Apprenticeship Levy|income|2017",
  "National Insurance Contributions|nics_total|National Insurance Contributions (all classes)|nics|2017",
  "PAYE NIC1 (EMP'er)|nics_employer|National Insurance Contributions - employer (Class 1 and 1A, PAYE)|nics|2017",
  "PAYE NIC1 (EMP'ee)|nics_employee|National Insurance Contributions - employee (Class 1 PAYE)|nics|2017",
  "SA NIC2&4|nics_self_employed|National Insurance Contributions - self-employed (Class 2 & 4)|nics|2017",
  "Value Added Tax|vat|Value Added Tax|consumption|2017",
  "Corporation Tax|corporation_tax|Corporation Tax (including offshore)|income|2017",
  "Bank Levy|bank_levy|Bank Levy|income|2017",
  "Bank Surcharge|bank_surcharge|Bank Surcharge|income|2017",
  "Bank payroll tax|bank_payroll_tax|Bank Payroll Tax|income|NA",
  "Diverted Profits Tax|diverted_profits_tax|Diverted Profits Tax|income|2018",
  "Digital Services Tax|digital_services_tax|Digital Services Tax|income|2022",
  "Residential Property Developer Tax|residential_property_developer_tax|Residential Property Developer Tax|income|2022",
  "Energy Profits Levy|energy_profits_levy|Energy Profits Levy|income|2022",
  "Electricity Generator Levy|electricity_generators_levy|Electricity Generators Levy|income|2023",
  "Economic Crime Levy|economic_crime_levy|Economic Crime Levy|income|2023",
  "Petroleum Revenue Tax|petroleum_revenue_tax|Petroleum Revenue Tax|income|2017",
  "Hydrocarbon Oil (Fuel duties)|fuel_duty|Hydrocarbon Oil Duties (Fuel Duty)|consumption|2017",
  "Stamp Duty Shares|stamp_duty_shares|Stamp taxes on shares (SDRT and Stamp Duty)|property|2017",
  "Stamp Duty Land Tax|sdlt|Stamp Duty Land Tax|property|2017",
  "Annual Tax on Enveloped Dwellings|ated|Annual Tax on Enveloped Dwellings|property|2017",
  "Tobacco Duties|tobacco_duty|Tobacco Duties|consumption|2017",
  "Spirits Duties|spirits_duty|Spirits Duties|consumption|2017",
  "Beer Duties|beer_duty|Beer Duties|consumption|2017",
  "Wines Duties|wine_duty|Wine and Made-Wine Duties|consumption|2017",
  "Cider Duties|cider_duty|Cider and Perry Duties|consumption|2017",
  "Betting & Gaming|gambling_duties|Betting and Gaming Duties|consumption|2017",
  "Air Passenger Duty|air_passenger_duty|Air Passenger Duty|consumption|2017",
  "Insurance Premium Tax|insurance_premium_tax|Insurance Premium Tax|consumption|2017",
  "Landfill Tax|landfill_tax|Landfill Tax|environment|2017",
  "Climate Change Levy|climate_change_levy|Climate Change Levy|environment|2017",
  "Aggregates Levy|aggregates_levy|Aggregates Levy|environment|2017",
  "Soft Drinks Industry Levy|soft_drinks_levy|Soft Drinks Industry Levy|consumption|2018",
  "Plastic Packaging Tax|plastic_packaging_tax|Plastic Packaging Tax|environment|2022",
  "Customs Duties|customs_duties|Customs Duties|other|2017",
  "Misc|miscellaneous|Miscellaneous receipts|other|NA",
  "Penalties|penalties|Fines and penalties|other|2017"
), "|", fixed = TRUE)
TAX_HEADS <- as.data.frame(do.call(rbind, TAX_HEADS), stringsAsFactors = FALSE)
names(TAX_HEADS) <- c("label", "tax_head", "description", "category", "available_from")
TAX_HEADS$available_from[TAX_HEADS$available_from == "NA"] <- NA
