# Ratios for docs/two-firms-note.md.
#
# Reads the public figures in evidence/public_figures.csv, the source list in
# evidence/sources.csv and the two tables that R/zj_chain_curve.R writes to
# output/, and checks and counts the coded entries in evidence/disclosure_matrix.csv
# and evidence/policy_documents.csv. The workbook is not needed. Stops if a figure is missing or listed
# twice, if a source key or unit is unknown, or if one of the identities
# described in the note does not hold. Writes output/two_firm_derived.csv.
# reference/two_firm_reference.py repeats the calculation in Python.
#
# Usage: Rscript R/two_firm_ratios.R

fields <- count.fields("evidence/public_figures.csv", sep = ",", quote = "\"", comment.char = "")
if (any(fields != 9)) stop("Row with the wrong number of fields in evidence/public_figures.csv: line ", which(fields != 9)[1])
fields <- count.fields("evidence/sources.csv", sep = ",", quote = "\"", comment.char = "")
if (any(fields != 6)) stop("Row with the wrong number of fields in evidence/sources.csv: line ", which(fields != 6)[1])
fig  <- read.csv("evidence/public_figures.csv", colClasses = "character", encoding = "UTF-8")
src  <- read.csv("evidence/sources.csv", colClasses = "character", encoding = "UTF-8")
smry <- read.csv("output/results_summary.csv")
rk   <- read.csv("output/results_by_rank.csv")
columns <- c("firm", "scope", "indicator", "period", "value", "unit", "source", "page", "table")
if (!identical(names(fig), columns)) stop("Unexpected columns in evidence/public_figures.csv")

key <- paste(fig$firm, fig$scope, fig$indicator, fig$period)
if (anyDuplicated(key)) stop("Figure listed twice: ", key[anyDuplicated(key)])
if (anyDuplicated(src$key)) stop("Source key listed twice: ", src$key[anyDuplicated(src$key)])
unknown <- setdiff(fig$source, src$key)
if (length(unknown)) stop("Source key not in evidence/sources.csv: ", paste(unknown, collapse = ", "))
units <- c("10k_yuan", "yuan", "pct", "10k_kwh", "10k_tonnes", "tonnes", "tonnes_co2e", "tce", "tce_per_10k_yuan",
           "gw", "mw", "t_per_a", "10k_pieces", "mg_per_l", "t_per_mwh")
unknown <- setdiff(fig$unit, units)
if (length(unknown)) stop("Unknown unit: ", paste(unknown, collapse = ", "))
value <- suppressWarnings(as.numeric(fig$value))
if (anyNA(value)) stop("Value is not a number: ", key[is.na(value)][1])

# One documented figure, looked up by its four keys.
v <- function(firm, scope, indicator, period) {
  x <- value[key == paste(firm, scope, indicator, period)]
  if (length(x) != 1) stop("Figure not found: ", paste(firm, scope, indicator, period))
  x
}
same <- function(a, b, what, tol = 0.005) {
  if (abs(a - b) > tol) stop("Identity does not hold: ", what, " (", a, " against ", b, ")")
}
s      <- function(measure) smry$value[smry$measure == measure]
k      <- function(top_k, column) rk[rk$top_k == top_k, column]
growth <- function(new, old) 100 * (new / old - 1)

out <- list()
add <- function(name, x) out[[name]] <<- x

# Register sales of the two largest firms, from the published rank table.
c21 <- s("chain_sales_2021_100m")
c22 <- s("chain_sales_2022_100m")
m21 <- k(1, "base_share_pct") / 100 * c21
m22 <- k(1, "share_2022_pct") / 100 * c22
z21 <- k(2, "base_share_pct") / 100 * c21 - m21
z22 <- k(2, "share_2022_pct") / 100 * c22 - m22
add("meike_register_sales_2021_100m", m21)
add("meike_register_sales_2022_100m", m22)
add("cecep_register_sales_2021_100m", z21)
add("cecep_register_sales_2022_100m", z22)
add("cecep_register_growth_pct", growth(z22, z21))
add("meike_share_of_net_increase_pct", k(1, "share_of_net_increase_pct"))
add("cecep_share_of_net_increase_pct", k(2, "share_of_net_increase_pct") - k(1, "share_of_net_increase_pct"))
add("top2_share_of_net_increase_pct", k(2, "share_of_net_increase_pct"))
# Two descriptive benchmarks for the two largest firms. If every firm had grown at the chain's
# rate, a group's share of the net increase would equal its share of 2021 sales (ratio 1).
# Gross gains add up the increases of all firms whose sales rose, before any declines.
add("top2_share_of_net_increase_over_base_share_ratio", k(2, "share_of_net_increase_pct") / k(2, "base_share_pct"))
add("top2_share_of_gross_gains_pct", 100 * ((m22 - m21) + (z22 - z21)) / s("gross_gains_100m"))

# Reporting scopes, in 100 million yuan.
cz  <- "cecep_zj"
reg <- "parent_region_zhenjiang"
seg <- "parent_segment_manufacturing"
mod <- "module_business"
mk  <- function(indicator, y) v("meike", "group", indicator, y)
co  <- function(indicator, y) v(cz, "company", indicator, y)
md  <- function(indicator, y) v(cz, mod, indicator, y)
register_meike <- c("2021" = m21, "2022" = m22)
for (y in c("2021", "2022")) {
  add(paste0("meike_group_revenue_", y, "_100m"), mk("revenue", y) / 1e4)
  add(paste0("meike_register_over_group_revenue_pct_", y), 100 * register_meike[[y]] / (mk("revenue", y) / 1e4))
}
for (y in c("2021", "2022")) {
  add(paste0("cecep_company_revenue_", y, "_100m"), co("revenue", y) / 1e8)
  add(paste0("cecep_region_revenue_", y, "_100m"), v(cz, reg, "revenue", y) / 1e8)
  add(paste0("cecep_segment_revenue_", y, "_100m"), v(cz, seg, "revenue", y) / 1e8)
}
add("cecep_company_revenue_growth_pct", growth(co("revenue", "2022"), co("revenue", "2021")))

# CECEP Zhenjiang module volumes. The reply's table must add up as printed,
# and the annual reports must match it as the note says.
for (y in c("2020", "2021", "2022")) {
  same(md("output", y) + md("purchased", y), md("output_plus_purchased", y), paste("reply supply", y))
  same(md("internal_use", y) + md("external_sales", y), md("internal_plus_external", y), paste("reply disposals", y))
}
for (y in c("2020", "2021")) {
  same(v(cz, seg, "production_reported", y), md("output_plus_purchased", y), paste("reported production", y))
  same(v(cz, seg, "sales_reported", y), md("internal_plus_external", y), paste("reported sales", y))
}
same(v(cz, seg, "production_reported", "2022"),
     md("output_plus_purchased", "2022") - md("internal_use", "2022"), "reported production 2022")
same(v(cz, seg, "sales_reported", "2022"), md("external_sales", "2022"), "reported sales 2022")
add("cecep_module_output_growth_pct_2022", growth(md("output", "2022"), md("output", "2021")))
add("cecep_modules_purchased_ratio_2022_to_2021", md("purchased", "2022") / md("purchased", "2021"))
add("cecep_external_sales_growth_pct_2022", growth(md("external_sales", "2022"), md("external_sales", "2021")))
add("cecep_internal_plus_external_growth_pct_2022",
    growth(md("internal_plus_external", "2022"), md("internal_plus_external", "2021")))
add("cecep_reported_production_growth_pct_2022",
    growth(v(cz, seg, "production_reported", "2022"), v(cz, seg, "production_reported", "2021")))
for (y in c("2021", "2022")) {
  add(paste0("cecep_purchased_share_of_supply_pct_", y), 100 * md("purchased", y) / md("output_plus_purchased", y))
}
supply_change <- md("output_plus_purchased", "2022") - md("output_plus_purchased", "2021")
output_change <- md("output", "2022") - md("output", "2021")
bought_change <- md("purchased", "2022") - md("purchased", "2021")
same(output_change + bought_change, supply_change, "split of the 2022 change in supply")
add("cecep_supply_change_2022_mw", supply_change)
add("cecep_output_change_2022_mw", output_change)
add("cecep_purchased_change_2022_mw", bought_change)
add("cecep_output_share_of_supply_change_pct_2022", 100 * output_change / supply_change)
add("cecep_purchased_share_of_supply_change_pct_2022", 100 * bought_change / supply_change)

# CECEP Zhenjiang purchases from two module suppliers.
ta <- function(indicator, y) v(cz, "supplier_taineng", indicator, y)
ru <- function(indicator, y) v(cz, "supplier_ruijing", indicator, y)
same(v(cz, "parent_top5_suppliers", "supplier_one_purchases", "2022") / 1e4,
     ta("purchases_incl_vat", "2022"), "annual report supplier one is Taineng")
same(v(cz, "parent_top5_suppliers", "supplier_three_purchases", "2022") / 1e4,
     ru("purchases_incl_vat", "2022"), "annual report supplier three matches Ruijing")
add("cecep_taineng_purchases_2022_100m", ta("purchases_incl_vat", "2022") / 1e4)
add("cecep_ruijing_purchases_2022_100m", ru("purchases_incl_vat", "2022") / 1e4)

# Meike: output, purchases, energy and returns.
for (y in c("2021", "2022")) {
  same(mk("wafer_output_own", y) + mk("wafer_outsourced_processing", y), mk("wafer_output_total", y),
       paste("Meike wafer output", y), tol = 0.015)
  same(mk("wafer_output_own_pieces", y) + mk("wafer_outsourced_processing_pieces", y), mk("wafer_output_total_pieces", y),
       paste("Meike wafer output in pieces", y))
}
pieces_share <- 100 * mk("wafer_outsourced_processing_pieces", "2022") / mk("wafer_output_total_pieces", "2022")
same(pieces_share, mk("wafer_outsourced_share_by_pieces", "2022"), "Meike outsourced share by pieces 2022")
add("meike_wafer_outsourced_share_by_pieces_pct_2022", pieces_share)
for (y in c("2021", "2022")) {
  add(paste0("meike_electricity_", y, "_gwh"), mk("electricity", y) * 1e4 / 1e6)
  add(paste0("meike_group_net_profit_", y, "_100m"), mk("net_profit", y) / 1e4)
}
# Group electricity against group ingot output, the stage that uses most of it (P, p. 1-1-165).
add("meike_electricity_growth_pct_2022", growth(mk("electricity", "2022"), mk("electricity", "2021")))
add("meike_ingot_output_growth_pct_2022", growth(mk("ingot_output_own", "2022"), mk("ingot_output_own", "2021")))
add("meike_net_profit_ratio_2022_to_2021", mk("net_profit", "2022") / mk("net_profit", "2021"))
add("meike_baotou_net_profit_over_group_net_profit_pct_2023",
    100 * v("meike", "baotou", "net_profit", "2023") / mk("net_profit", "2023"))

# CECEP Zhenjiang: net profit, in 100 million yuan.
for (y in c("2021", "2022")) {
  add(paste0("cecep_company_net_profit_", y, "_100m"), co("net_profit", y) / 1e8)
  add(paste0("cecep_manufacturing_net_profit_after_elimination_", y, "_100m"),
      v(cz, "manufacturing_after_elimination", "net_profit", y) / 1e4)
}

# CECEP Zhenjiang: discharge tables in the four reports.
pollutants <- c("ammonia_nitrogen", "total_phosphorus", "total_nitrogen", "cod", "fluoride", "suspended_solids")
reports <- c("2022H1_report", "2022_annual_report", "2023H1_report", "2023_annual_report")
disclosed <- function(p, r) co(paste0("discharge_", p), r)
approved  <- function(p, r) co(paste0("approved_", p), r)
add("cecep_pollutants_with_same_approved_total_in_four_reports",
    sum(sapply(pollutants, function(p) length(unique(sapply(reports, function(r) approved(p, r)))) == 1)))
add("cecep_pollutants_with_2022_half_year_above_2022_annual",
    sum(sapply(pollutants, function(p) disclosed(p, "2022H1_report") > disclosed(p, "2022_annual_report"))))
add("cecep_pollutants_with_2023_half_year_equal_to_2023_annual",
    sum(sapply(pollutants, function(p) disclosed(p, "2023H1_report") == disclosed(p, "2023_annual_report"))))
add("cecep_pollutants_with_2023_half_year_concentration_equal_to_annual",
    sum(sapply(pollutants, function(p) co(paste0("concentration_", p), "2023H1_report") ==
                                       co(paste0("concentration_", p), "2023_annual_report"))))
add("cecep_co2_purchased_electricity_2022_tonnes", co("co2_purchased_electricity", "2022") * 1e4)

# CECEP Zhenjiang: output value, energy use and carbon dioxide in the company's own 2024 ESG report (table on
# p. 62, with 2021 as base year). The two measures that substitute the report's other 2022 figures (electricity use in
# standard coal, p. 68; comprehensive energy consumption, p. 78) are arithmetic comparisons of disclosed values that
# cover different or unstated items, not bounds on the actual change.
es <- function(indicator, y) v(cz, "company_esg", indicator, y)
add("cecep_esg_output_value_growth_pct_2022", growth(es("output_value_revenue", "2022"), es("output_value_revenue", "2021")))
add("cecep_esg_energy_growth_pct_2022", growth(es("energy_consumption_total", "2022"), es("energy_consumption_total", "2021")))
add("cecep_esg_energy_growth_pct_2022_using_p68_total",
    growth(es("electricity_use_tce", "2022"), es("energy_consumption_total", "2021")))
add("cecep_esg_energy_growth_pct_2022_using_p78_total",
    growth(es("comprehensive_energy_kpi", "2022"), es("energy_consumption_total", "2021")))
add("cecep_esg_co2_change_pct_2022", growth(es("co2_emissions", "2022"), es("co2_emissions", "2021")))
for (y in c("2021", "2022")) {
  add(paste0("cecep_esg_co2_per_tce_", y), es("co2_emissions", y) / es("energy_consumption_total", y))
}

# Carbon per MWh of the company's 2022 electricity, for the three 2022 totals as each is labelled (carbon dioxide, ESG
# report p. 62; carbon emissions in tonnes of carbon dioxide equivalent, p. 78; carbon dioxide for purchased electricity,
# 2022 annual report p. 47) and the two electricity figures in the ESG report (actual use, p. 68; purchased, p. 78).
# The measure names use "co2" for all three. These ratios assume that each total covers that electricity alone, which no document states. Each is set beside
# the nearest of the eight reference factors selected from the three ministry documents (evidence/public_figures.csv,
# firm "official"); other published factors are not compared. The documents differ in purpose and year, and nearness does not show which factor, if any, was used.
same(es("electricity_use", "2022") * 1e4 * 0.1229 / 1e3, es("electricity_use_tce", "2022"), "p. 68 electricity at 0.1229 kgce/kWh", tol = 0.5)
mwh <- c(purchased = es("purchased_electricity", "2022") * 10, used = es("electricity_use", "2022") * 10)
co2_2022 <- c(esg_p62 = es("co2_emissions", "2022"), esg_p78 = es("carbon_emissions_kpi", "2022"),
              ar22 = co("co2_purchased_electricity", "2022") * 1e4)
factors <- value[fig$firm == "official"]
for (t in names(co2_2022)) for (e in names(mwh)) {
  r <- co2_2022[[t]] / mwh[[e]]
  near <- factors[which.min(abs(r / factors - 1))]
  add(paste0("cecep_co2_per_mwh_2022_", t, "_", e), r)
  add(paste0("cecep_co2_per_mwh_2022_", t, "_", e, "_nearest_factor"), near)
  add(paste0("cecep_co2_per_mwh_2022_", t, "_", e, "_pct_from_nearest"), growth(r, near))
}
add("cecep_purchased_electricity_times_0.5810_2022_tonnes",
    mwh[["purchased"]] * v("official", "national_grid", "emission_factor", "2021_2022"))
for (m in c("cooling_pump", "air_dryer")) {
  add(paste0("cecep_ar22_expected_saving_co2_per_mwh_", m),
      co(paste0("expected_saving_co2_", m), "per_year") / (co(paste0("expected_saving_electricity_", m), "per_year") * 10))
}

# Disclosure matrix (docs/disclosure-identifiability.md): known categories, pressure types and codes,
# listed sources, and the counts quoted in that note, for all entries on environmental pressures and by type.
dm <- read.csv("evidence/disclosure_matrix.csv", colClasses = "character", encoding = "UTF-8")
dims <- c("organisational_boundary", "geographic_boundary", "temporal_boundary", "plant_level",
          "comparable_over_time", "linkable_to_output")
if (anyDuplicated(dm$id)) stop("Row listed twice in evidence/disclosure_matrix.csv: ", dm$id[anyDuplicated(dm$id)])
unknown <- setdiff(dm$category, c("economic", "production", "environmental_pressure", "environmental_management"))
if (length(unknown)) stop("Unknown category in evidence/disclosure_matrix.csv: ", paste(unknown, collapse = ", "))
types <- c("reported_quantity", "estimated_emissions", "expected_reduction", "avoided_emissions")
unknown <- setdiff(dm$pressure_type, c(types, "not_applicable"))
if (length(unknown)) stop("Unknown pressure type in evidence/disclosure_matrix.csv: ", paste(unknown, collapse = ", "))
wrong <- dm$id[(dm$pressure_type %in% types) != (dm$category == "environmental_pressure")]
if (length(wrong)) stop("Pressure type does not match the category in evidence/disclosure_matrix.csv: ", paste(wrong, collapse = ", "))
unknown <- setdiff(unlist(dm[dims]), c("explicit", "partial", "not_disclosed", "indeterminate", "not_comparable", "not_applicable"))
if (length(unknown)) stop("Unknown code in evidence/disclosure_matrix.csv: ", paste(unknown, collapse = ", "))
unknown <- setdiff(trimws(unlist(strsplit(dm$source, ";"))), c(src$key, "register"))
if (length(unknown)) stop("Source key not in evidence/sources.csv: ", paste(unknown, collapse = ", "))
pr <- dm[dm$category == "environmental_pressure", ]
for (g in c("pressure", types)) {
  x <- if (g == "pressure") pr else pr[pr$pressure_type == g, ]
  add(paste0("disclosure_", g, "_entries"), nrow(x))
  add(paste0("disclosure_", g, "_site_explicit"), sum(x$plant_level == "explicit"))
  add(paste0("disclosure_", g, "_period_explicit"), sum(x$temporal_boundary == "explicit"))
  add(paste0("disclosure_", g, "_site_and_period_explicit"), sum(x$plant_level == "explicit" & x$temporal_boundary == "explicit"))
  add(paste0("disclosure_", g, "_comparable_explicit"), sum(x$comparable_over_time == "explicit"))
  add(paste0("disclosure_", g, "_linkable_explicit"), sum(x$linkable_to_output == "explicit"))
}
# The same counts for the two kinds of entry that describe the pressures themselves, reported quantities and the
# company's own emission estimates, leaving out expected savings and avoided emissions.
x <- pr[pr$pressure_type %in% c("reported_quantity", "estimated_emissions"), ]
add("disclosure_reported_or_estimated_entries", nrow(x))
add("disclosure_reported_or_estimated_site_explicit", sum(x$plant_level == "explicit"))
add("disclosure_reported_or_estimated_period_explicit", sum(x$temporal_boundary == "explicit"))
add("disclosure_reported_or_estimated_site_and_period_explicit", sum(x$plant_level == "explicit" & x$temporal_boundary == "explicit"))

# Policy documents (docs/policy-indicators.md): known columns, document types, scopes and codes, and the counts of
# the documents coded, by type, and of those that give an energy or environmental figure for a chain, with and
# without the press reports.
fields <- count.fields("evidence/policy_documents.csv", sep = ",", quote = "\"", comment.char = "")
if (any(fields != 19)) stop("Row with the wrong number of fields in evidence/policy_documents.csv: line ", which(fields != 19)[1])
pd <- read.csv("evidence/policy_documents.csv", colClasses = "character", encoding = "UTF-8")
doc_columns <- c("doc_id", "title", "date", "issuer", "doc_type", "copy_used", "url", "original_url", "scope",
                 "statement_kinds", "policy_goals", "economic_indicators", "environmental_indicators", "boundaries",
                 "chain_environment_figure", "link_kind", "link_evidence", "location", "assessment")
if (!identical(names(pd), doc_columns)) stop("Unexpected columns in evidence/policy_documents.csv")
if (anyDuplicated(pd$doc_id)) stop("Document listed twice in evidence/policy_documents.csv: ", pd$doc_id[anyDuplicated(pd$doc_id)])
doc_types <- c("news report", "government work report", "statistical bulletin", "government release", "industrial plan")
unknown <- setdiff(pd$doc_type, doc_types)
if (length(unknown)) stop("Unknown document type in evidence/policy_documents.csv: ", paste(unknown, collapse = ", "))
coded <- pd$scope == "in"
duplicate <- grepl("^duplicate of ", pd$scope)
unknown <- pd$scope[!(coded | duplicate | grepl("^out: ", pd$scope))]
if (length(unknown)) stop("Unknown scope in evidence/policy_documents.csv: ", paste(unknown, collapse = ", "))
unknown <- setdiff(sub("^duplicate of ", "", pd$scope[duplicate]), pd$doc_id[coded])
if (length(unknown)) stop("Duplicate of a document not coded in evidence/policy_documents.csv: ", paste(unknown, collapse = ", "))
unknown <- pd$doc_id[coded & !(pd$chain_environment_figure %in% c("yes", "no"))]
if (length(unknown)) stop("Chain environmental figure not coded yes or no in evidence/policy_documents.csv: ", paste(unknown, collapse = ", "))
d <- pd[coded, ]
add("policy_documents_coded", nrow(d))
for (t in doc_types) add(paste0("policy_documents_", gsub(" ", "_", t)), sum(d$doc_type == t))
add("policy_documents_chain_environment_figure", sum(d$chain_environment_figure == "yes"))
d <- d[d$doc_type != "news report", ]
add("policy_documents_excluding_news_reports", nrow(d))
add("policy_documents_excluding_news_reports_chain_environment_figure", sum(d$chain_environment_figure == "yes"))

# CECEP Zhenjiang's 2022 figures again (see the carbon block above; placed last so that the rows above keep their
# order): how far the ESG report's two electricity figures and its two carbon totals differ, the purchased electricity
# converted at the lowest and the highest of the eight reference factors, and the spread of the three 2022 totals.
# This shows how far the choice of factor alone moves a figure, not which factor, if any, was used.
add("cecep_esg_electricity_purchased_over_used_pct_2022", growth(mwh[["purchased"]], mwh[["used"]]))
add("cecep_esg_co2_p78_over_p62_pct_2022", growth(co2_2022[["esg_p78"]], co2_2022[["esg_p62"]]))
add("cecep_purchased_electricity_2022_tonnes_at_lowest_factor", mwh[["purchased"]] * min(factors))
add("cecep_purchased_electricity_2022_tonnes_at_highest_factor", mwh[["purchased"]] * max(factors))
add("cecep_co2_2022_three_totals_range_tonnes", max(co2_2022) - min(co2_2022))

# The span of those products, and the same without the factor for fossil-fuel electricity (scope "national_fossil"),
# which averages emissions over fossil-fuel generation alone; the other seven average over the generation of a grid,
# region or province. Placed last so that the rows above keep their order. These are arithmetic on published factors,
# not estimates of the company's emissions.
official_scope <- fig$scope[fig$firm == "official"]
if (sum(official_scope == "national_fossil") != 1) stop("Expected one factor for fossil-fuel electricity")
averages <- factors[official_scope != "national_fossil"]
add("cecep_purchased_electricity_2022_tonnes_factor_span", mwh[["purchased"]] * (max(factors) - min(factors)))
add("cecep_purchased_electricity_2022_tonnes_at_highest_factor_excluding_fossil", mwh[["purchased"]] * max(averages))
add("cecep_purchased_electricity_2022_tonnes_factor_span_excluding_fossil",
    mwh[["purchased"]] * (max(averages) - min(averages)))

# The same again without the factor marked as replaced (indicator "emission_factor_replaced"), the national grid factor
# that the guidance of March 2022 lowered for the reports on 2021 and 2022. The remaining six still differ in the year,
# the reports and the generation for which they were set; they are not taken to apply to the company, and the products
# are not estimates of its emissions. Placed last so that the rows above keep their order.
official_indicator <- fig$indicator[fig$firm == "official"]
if (sum(official_indicator == "emission_factor_replaced") != 1) stop("Expected one replaced factor")
current <- factors[official_scope != "national_fossil" & official_indicator != "emission_factor_replaced"]
add("cecep_purchased_electricity_2022_tonnes_at_highest_factor_excluding_fossil_and_replaced",
    mwh[["purchased"]] * max(current))
add("cecep_purchased_electricity_2022_tonnes_factor_span_excluding_fossil_and_replaced",
    mwh[["purchased"]] * (max(current) - min(current)))

# CECEP Zhenjiang's energy use per 10,000 yuan of output value (revenue) in the ESG report's table of assessment
# indicators (p. 62), which gives the total energy consumption as numerator and the output value (revenue) as
# denominator. Stops unless, for 2021 and 2022, that quotient rounds to the printed ratio. The change is computed from
# the two printed ratios. It is a change in a disclosed ratio, not a measure of energy saved: the report does not say
# whether the output value includes modules bought in and sold on. Placed last so that the rows above keep their order.
for (y in c("2021", "2022")) {
  same(es("energy_consumption_total", y) / es("output_value_revenue", y), es("energy_per_output_value_revenue", y),
       paste("p. 62 energy per 10,000 yuan of output value,", y), tol = 5e-5)
}
add("cecep_esg_energy_per_output_value_change_pct_2022",
    growth(es("energy_per_output_value_revenue", "2022"), es("energy_per_output_value_revenue", "2021")))

res <- data.frame(measure = names(out), value = unlist(out, use.names = FALSE))
write.csv(res, "output/two_firm_derived.csv", row.names = FALSE)
