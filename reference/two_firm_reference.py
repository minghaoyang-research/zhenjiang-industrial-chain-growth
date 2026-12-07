"""Python version of R/two_firm_ratios.R.

Reads evidence/public_figures.csv, evidence/sources.csv, the two tables in
output/, evidence/disclosure_matrix.csv and evidence/policy_documents.csv,
makes the same checks as the R script and writes
reference/two_firm_derived_python.csv. If output/two_firm_derived.csv exists,
it also reports whether the two agree to six decimal places. It does not need
the workbook.

Usage: python3 reference/two_firm_reference.py
"""
import csv
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
UNITS = {"10k_yuan", "yuan", "pct", "10k_kwh", "10k_tonnes", "tonnes", "tonnes_co2e", "tce", "tce_per_10k_yuan",
         "gw", "mw", "t_per_a", "10k_pieces", "mg_per_l", "t_per_mwh"}


def read(path):
    with open(ROOT / path, newline="", encoding="utf-8") as f:
        return list(csv.DictReader(f))


COLUMNS = ["firm", "scope", "indicator", "period", "value", "unit", "source", "page", "table"]
with open(ROOT / "evidence" / "public_figures.csv", newline="", encoding="utf-8") as f:
    if next(csv.reader(f)) != COLUMNS:
        sys.exit("Unexpected columns in evidence/public_figures.csv")
for line, r in enumerate(read("evidence/sources.csv"), start=2):
    if None in r or None in r.values():
        sys.exit(f"Row with the wrong number of fields in evidence/sources.csv: line {line}")
fig, sources = {}, {r["key"] for r in read("evidence/sources.csv")}
for line, r in enumerate(read("evidence/public_figures.csv"), start=2):
    if None in r or None in r.values():
        sys.exit(f"Row with the wrong number of fields in evidence/public_figures.csv: line {line}")
    key = (r["firm"], r["scope"], r["indicator"], r["period"])
    if key in fig:
        sys.exit(f"Figure listed twice: {' '.join(key)}")
    if r["source"] not in sources:
        sys.exit(f"Source key not in evidence/sources.csv: {r['source']}")
    if r["unit"] not in UNITS:
        sys.exit(f"Unknown unit: {r['unit']}")
    try:
        fig[key] = float(r["value"])
    except ValueError:
        sys.exit(f"Value is not a number: {' '.join(key)}")
smry = {r["measure"]: float(r["value"]) for r in read("output/results_summary.csv")}
rank = {int(r["top_k"]): {c: float(x) for c, x in r.items()} for r in read("output/results_by_rank.csv")}


def v(firm, scope, indicator, period):
    try:
        return fig[(firm, scope, indicator, period)]
    except KeyError:
        sys.exit(f"Figure not found: {firm} {scope} {indicator} {period}")


def same(a, b, what, tol=0.005):
    if abs(a - b) > tol:
        sys.exit(f"Identity does not hold: {what} ({a} against {b})")


def growth(new, old):
    return 100 * (new / old - 1)


out = []
add = lambda name, x: out.append((name, x))

# Register sales of the two largest firms, from the published rank table.
c21, c22 = smry["chain_sales_2021_100m"], smry["chain_sales_2022_100m"]
m21 = rank[1]["base_share_pct"] / 100 * c21
m22 = rank[1]["share_2022_pct"] / 100 * c22
z21 = rank[2]["base_share_pct"] / 100 * c21 - m21
z22 = rank[2]["share_2022_pct"] / 100 * c22 - m22
add("meike_register_sales_2021_100m", m21)
add("meike_register_sales_2022_100m", m22)
add("cecep_register_sales_2021_100m", z21)
add("cecep_register_sales_2022_100m", z22)
add("cecep_register_growth_pct", growth(z22, z21))
add("meike_share_of_net_increase_pct", rank[1]["share_of_net_increase_pct"])
add("cecep_share_of_net_increase_pct", rank[2]["share_of_net_increase_pct"] - rank[1]["share_of_net_increase_pct"])
add("top2_share_of_net_increase_pct", rank[2]["share_of_net_increase_pct"])
# Two descriptive benchmarks for the two largest firms (see R/two_firm_ratios.R).
add("top2_share_of_net_increase_over_base_share_ratio", rank[2]["share_of_net_increase_pct"] / rank[2]["base_share_pct"])
add("top2_share_of_gross_gains_pct", 100 * ((m22 - m21) + (z22 - z21)) / smry["gross_gains_100m"])

# Reporting scopes, in 100 million yuan.
cz, reg, seg, mod = "cecep_zj", "parent_region_zhenjiang", "parent_segment_manufacturing", "module_business"
mk = lambda indicator, y: v("meike", "group", indicator, y)
co = lambda indicator, y: v(cz, "company", indicator, y)
md = lambda indicator, y: v(cz, mod, indicator, y)
for y, register in (("2021", m21), ("2022", m22)):
    add(f"meike_group_revenue_{y}_100m", mk("revenue", y) / 1e4)
    add(f"meike_register_over_group_revenue_pct_{y}", 100 * register / (mk("revenue", y) / 1e4))
for y in ("2021", "2022"):
    add(f"cecep_company_revenue_{y}_100m", co("revenue", y) / 1e8)
    add(f"cecep_region_revenue_{y}_100m", v(cz, reg, "revenue", y) / 1e8)
    add(f"cecep_segment_revenue_{y}_100m", v(cz, seg, "revenue", y) / 1e8)
add("cecep_company_revenue_growth_pct", growth(co("revenue", "2022"), co("revenue", "2021")))

# CECEP Zhenjiang module volumes and the identities described in the note.
for y in ("2020", "2021", "2022"):
    same(md("output", y) + md("purchased", y), md("output_plus_purchased", y), f"reply supply {y}")
    same(md("internal_use", y) + md("external_sales", y), md("internal_plus_external", y), f"reply disposals {y}")
for y in ("2020", "2021"):
    same(v(cz, seg, "production_reported", y), md("output_plus_purchased", y), f"reported production {y}")
    same(v(cz, seg, "sales_reported", y), md("internal_plus_external", y), f"reported sales {y}")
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
for y in ("2021", "2022"):
    add(f"cecep_purchased_share_of_supply_pct_{y}", 100 * md("purchased", y) / md("output_plus_purchased", y))
supply_change = md("output_plus_purchased", "2022") - md("output_plus_purchased", "2021")
output_change = md("output", "2022") - md("output", "2021")
bought_change = md("purchased", "2022") - md("purchased", "2021")
same(output_change + bought_change, supply_change, "split of the 2022 change in supply")
add("cecep_supply_change_2022_mw", supply_change)
add("cecep_output_change_2022_mw", output_change)
add("cecep_purchased_change_2022_mw", bought_change)
add("cecep_output_share_of_supply_change_pct_2022", 100 * output_change / supply_change)
add("cecep_purchased_share_of_supply_change_pct_2022", 100 * bought_change / supply_change)

# CECEP Zhenjiang purchases from two module suppliers.
ta = lambda indicator, y: v(cz, "supplier_taineng", indicator, y)
ru = lambda indicator, y: v(cz, "supplier_ruijing", indicator, y)
same(v(cz, "parent_top5_suppliers", "supplier_one_purchases", "2022") / 1e4,
     ta("purchases_incl_vat", "2022"), "annual report supplier one is Taineng")
same(v(cz, "parent_top5_suppliers", "supplier_three_purchases", "2022") / 1e4,
     ru("purchases_incl_vat", "2022"), "annual report supplier three matches Ruijing")
add("cecep_taineng_purchases_2022_100m", ta("purchases_incl_vat", "2022") / 1e4)
add("cecep_ruijing_purchases_2022_100m", ru("purchases_incl_vat", "2022") / 1e4)

# Meike: output, purchases, energy and returns.
for y in ("2021", "2022"):
    same(mk("wafer_output_own", y) + mk("wafer_outsourced_processing", y), mk("wafer_output_total", y),
         f"Meike wafer output {y}", tol=0.015)
    same(mk("wafer_output_own_pieces", y) + mk("wafer_outsourced_processing_pieces", y), mk("wafer_output_total_pieces", y),
         f"Meike wafer output in pieces {y}")
pieces_share = 100 * mk("wafer_outsourced_processing_pieces", "2022") / mk("wafer_output_total_pieces", "2022")
same(pieces_share, mk("wafer_outsourced_share_by_pieces", "2022"), "Meike outsourced share by pieces 2022")
add("meike_wafer_outsourced_share_by_pieces_pct_2022", pieces_share)
for y in ("2021", "2022"):
    add(f"meike_electricity_{y}_gwh", mk("electricity", y) * 1e4 / 1e6)
    add(f"meike_group_net_profit_{y}_100m", mk("net_profit", y) / 1e4)
# Group electricity against group ingot output, the stage that uses most of it (P, p. 1-1-165).
add("meike_electricity_growth_pct_2022", growth(mk("electricity", "2022"), mk("electricity", "2021")))
add("meike_ingot_output_growth_pct_2022", growth(mk("ingot_output_own", "2022"), mk("ingot_output_own", "2021")))
add("meike_net_profit_ratio_2022_to_2021", mk("net_profit", "2022") / mk("net_profit", "2021"))
add("meike_baotou_net_profit_over_group_net_profit_pct_2023",
    100 * v("meike", "baotou", "net_profit", "2023") / mk("net_profit", "2023"))

# CECEP Zhenjiang: net profit, in 100 million yuan.
for y in ("2021", "2022"):
    add(f"cecep_company_net_profit_{y}_100m", co("net_profit", y) / 1e8)
    add(f"cecep_manufacturing_net_profit_after_elimination_{y}_100m",
        v(cz, "manufacturing_after_elimination", "net_profit", y) / 1e4)

# CECEP Zhenjiang: discharge tables in the four reports.
pol = ["ammonia_nitrogen", "total_phosphorus", "total_nitrogen", "cod", "fluoride", "suspended_solids"]
reports = ["2022H1_report", "2022_annual_report", "2023H1_report", "2023_annual_report"]
disclosed = lambda p, r: co(f"discharge_{p}", r)
approved = lambda p, r: co(f"approved_{p}", r)
add("cecep_pollutants_with_same_approved_total_in_four_reports",
    sum(len({approved(p, r) for r in reports}) == 1 for p in pol))
add("cecep_pollutants_with_2022_half_year_above_2022_annual",
    sum(disclosed(p, "2022H1_report") > disclosed(p, "2022_annual_report") for p in pol))
add("cecep_pollutants_with_2023_half_year_equal_to_2023_annual",
    sum(disclosed(p, "2023H1_report") == disclosed(p, "2023_annual_report") for p in pol))
add("cecep_pollutants_with_2023_half_year_concentration_equal_to_annual",
    sum(co(f"concentration_{p}", "2023H1_report") == co(f"concentration_{p}", "2023_annual_report") for p in pol))
add("cecep_co2_purchased_electricity_2022_tonnes", co("co2_purchased_electricity", "2022") * 1e4)

# CECEP Zhenjiang: the company's own 2024 ESG report; the two measures with the other 2022 figures (pp. 68, 78) are arithmetic comparisons (see R/two_firm_ratios.R).
es = lambda indicator, y: v(cz, "company_esg", indicator, y)
add("cecep_esg_output_value_growth_pct_2022", growth(es("output_value_revenue", "2022"), es("output_value_revenue", "2021")))
add("cecep_esg_energy_growth_pct_2022", growth(es("energy_consumption_total", "2022"), es("energy_consumption_total", "2021")))
add("cecep_esg_energy_growth_pct_2022_using_p68_total",
    growth(es("electricity_use_tce", "2022"), es("energy_consumption_total", "2021")))
add("cecep_esg_energy_growth_pct_2022_using_p78_total",
    growth(es("comprehensive_energy_kpi", "2022"), es("energy_consumption_total", "2021")))
add("cecep_esg_co2_change_pct_2022", growth(es("co2_emissions", "2022"), es("co2_emissions", "2021")))
for y in ("2021", "2022"):
    add(f"cecep_esg_co2_per_tce_{y}", es("co2_emissions", y) / es("energy_consumption_total", y))

# Carbon per MWh of the 2022 electricity, for the three totals as each is labelled (the p. 78 total in tonnes of carbon
# dioxide equivalent), beside the nearest of the eight reference factors (see R/two_firm_ratios.R).
same(es("electricity_use", "2022") * 1e4 * 0.1229 / 1e3, es("electricity_use_tce", "2022"), "p. 68 electricity at 0.1229 kgce/kWh", tol=0.5)
mwh = {"purchased": es("purchased_electricity", "2022") * 10, "used": es("electricity_use", "2022") * 10}
co2_2022 = {"esg_p62": es("co2_emissions", "2022"), "esg_p78": es("carbon_emissions_kpi", "2022"),
            "ar22": co("co2_purchased_electricity", "2022") * 1e4}
factors = [x for k, x in fig.items() if k[0] == "official"]
for t, c in co2_2022.items():
    for e, m in mwh.items():
        r = c / m
        near = min(factors, key=lambda f: abs(r / f - 1))
        add(f"cecep_co2_per_mwh_2022_{t}_{e}", r)
        add(f"cecep_co2_per_mwh_2022_{t}_{e}_nearest_factor", near)
        add(f"cecep_co2_per_mwh_2022_{t}_{e}_pct_from_nearest", growth(r, near))
add("cecep_purchased_electricity_times_0.5810_2022_tonnes",
    mwh["purchased"] * v("official", "national_grid", "emission_factor", "2021_2022"))
for m in ("cooling_pump", "air_dryer"):
    add(f"cecep_ar22_expected_saving_co2_per_mwh_{m}",
        co(f"expected_saving_co2_{m}", "per_year") / (co(f"expected_saving_electricity_{m}", "per_year") * 10))

# Disclosure matrix (docs/disclosure-identifiability.md): known categories, pressure types and codes,
# listed sources, and the counts quoted in that note, for all entries on environmental pressures and by type.
dm = read("evidence/disclosure_matrix.csv")
DIMS = ["organisational_boundary", "geographic_boundary", "temporal_boundary", "plant_level", "comparable_over_time", "linkable_to_output"]
ids = [r["id"] for r in dm]
if len(ids) != len(set(ids)):
    sys.exit("Row listed twice in evidence/disclosure_matrix.csv")
TYPES = ["reported_quantity", "estimated_emissions", "expected_reduction", "avoided_emissions"]
for r in dm:
    if r["category"] not in {"economic", "production", "environmental_pressure", "environmental_management"}:
        sys.exit(f"Unknown category in evidence/disclosure_matrix.csv: {r['category']}")
    if r["pressure_type"] not in set(TYPES) | {"not_applicable"}:
        sys.exit(f"Unknown pressure type in evidence/disclosure_matrix.csv: {r['pressure_type']}")
    if (r["pressure_type"] in TYPES) != (r["category"] == "environmental_pressure"):
        sys.exit(f"Pressure type does not match the category in evidence/disclosure_matrix.csv: {r['id']}")
    for d in DIMS:
        if r[d] not in {"explicit", "partial", "not_disclosed", "indeterminate", "not_comparable", "not_applicable"}:
            sys.exit(f"Unknown code in evidence/disclosure_matrix.csv: {r[d]}")
    for k in r["source"].split(";"):
        if k.strip() not in sources | {"register"}:
            sys.exit(f"Source key not in evidence/sources.csv: {k.strip()}")
pr = [r for r in dm if r["category"] == "environmental_pressure"]
for g in ["pressure"] + TYPES:
    x = pr if g == "pressure" else [r for r in pr if r["pressure_type"] == g]
    add(f"disclosure_{g}_entries", len(x))
    add(f"disclosure_{g}_site_explicit", sum(r["plant_level"] == "explicit" for r in x))
    add(f"disclosure_{g}_period_explicit", sum(r["temporal_boundary"] == "explicit" for r in x))
    add(f"disclosure_{g}_site_and_period_explicit", sum(r["plant_level"] == "explicit" and r["temporal_boundary"] == "explicit" for r in x))
    add(f"disclosure_{g}_comparable_explicit", sum(r["comparable_over_time"] == "explicit" for r in x))
    add(f"disclosure_{g}_linkable_explicit", sum(r["linkable_to_output"] == "explicit" for r in x))
# The same counts for the two kinds of entry that describe the pressures themselves, reported quantities and the
# company's own emission estimates, leaving out expected savings and avoided emissions.
x = [r for r in pr if r["pressure_type"] in ("reported_quantity", "estimated_emissions")]
add("disclosure_reported_or_estimated_entries", len(x))
add("disclosure_reported_or_estimated_site_explicit", sum(r["plant_level"] == "explicit" for r in x))
add("disclosure_reported_or_estimated_period_explicit", sum(r["temporal_boundary"] == "explicit" for r in x))
add("disclosure_reported_or_estimated_site_and_period_explicit", sum(r["plant_level"] == "explicit" and r["temporal_boundary"] == "explicit" for r in x))

# Policy documents (docs/policy-indicators.md): known columns, document types, scopes and codes, and the counts of
# the documents coded, by type, and of those that give an energy or environmental figure for a chain, with and
# without the press reports.
DOC_COLUMNS = ["doc_id", "title", "date", "issuer", "doc_type", "copy_used", "url", "original_url", "scope",
               "statement_kinds", "policy_goals", "economic_indicators", "environmental_indicators", "boundaries",
               "chain_environment_figure", "link_kind", "link_evidence", "location", "assessment"]
with open(ROOT / "evidence" / "policy_documents.csv", newline="", encoding="utf-8") as f:
    if next(csv.reader(f)) != DOC_COLUMNS:
        sys.exit("Unexpected columns in evidence/policy_documents.csv")
pd = read("evidence/policy_documents.csv")
for line, r in enumerate(pd, start=2):
    if None in r or None in r.values():
        sys.exit(f"Row with the wrong number of fields in evidence/policy_documents.csv: line {line}")
ids = [r["doc_id"] for r in pd]
if len(ids) != len(set(ids)):
    sys.exit("Document listed twice in evidence/policy_documents.csv")
DOC_TYPES = ["news report", "government work report", "statistical bulletin", "government release", "industrial plan"]
coded = {r["doc_id"] for r in pd if r["scope"] == "in"}
for r in pd:
    if r["doc_type"] not in DOC_TYPES:
        sys.exit(f"Unknown document type in evidence/policy_documents.csv: {r['doc_type']}")
    if r["scope"].startswith("duplicate of "):
        if r["scope"][len("duplicate of "):] not in coded:
            sys.exit(f"Duplicate of a document not coded in evidence/policy_documents.csv: {r['scope']}")
    elif r["scope"] != "in" and not r["scope"].startswith("out: "):
        sys.exit(f"Unknown scope in evidence/policy_documents.csv: {r['scope']}")
    if r["scope"] == "in" and r["chain_environment_figure"] not in ("yes", "no"):
        sys.exit(f"Chain environmental figure not coded yes or no in evidence/policy_documents.csv: {r['doc_id']}")
d = [r for r in pd if r["scope"] == "in"]
add("policy_documents_coded", len(d))
for t in DOC_TYPES:
    add(f"policy_documents_{t.replace(' ', '_')}", sum(r["doc_type"] == t for r in d))
add("policy_documents_chain_environment_figure", sum(r["chain_environment_figure"] == "yes" for r in d))
d = [r for r in d if r["doc_type"] != "news report"]
add("policy_documents_excluding_news_reports", len(d))
add("policy_documents_excluding_news_reports_chain_environment_figure", sum(r["chain_environment_figure"] == "yes" for r in d))

# CECEP Zhenjiang's 2022 electricity figures and carbon totals compared, the purchased electricity at the lowest and
# highest reference factors, and the spread of the three 2022 totals (see R/two_firm_ratios.R).
add("cecep_esg_electricity_purchased_over_used_pct_2022", growth(mwh["purchased"], mwh["used"]))
add("cecep_esg_co2_p78_over_p62_pct_2022", growth(co2_2022["esg_p78"], co2_2022["esg_p62"]))
add("cecep_purchased_electricity_2022_tonnes_at_lowest_factor", mwh["purchased"] * min(factors))
add("cecep_purchased_electricity_2022_tonnes_at_highest_factor", mwh["purchased"] * max(factors))
add("cecep_co2_2022_three_totals_range_tonnes", max(co2_2022.values()) - min(co2_2022.values()))

# The span of those products, and the same without the factor for fossil-fuel electricity (scope "national_fossil")
# (see R/two_firm_ratios.R).
if sum(k[0] == "official" and k[1] == "national_fossil" for k in fig) != 1:
    sys.exit("Expected one factor for fossil-fuel electricity")
averages = [x for k, x in fig.items() if k[0] == "official" and k[1] != "national_fossil"]
add("cecep_purchased_electricity_2022_tonnes_factor_span", mwh["purchased"] * (max(factors) - min(factors)))
add("cecep_purchased_electricity_2022_tonnes_at_highest_factor_excluding_fossil", mwh["purchased"] * max(averages))
add("cecep_purchased_electricity_2022_tonnes_factor_span_excluding_fossil",
    mwh["purchased"] * (max(averages) - min(averages)))

# The same again without the factor marked as replaced (indicator "emission_factor_replaced") (see R/two_firm_ratios.R).
if sum(k[0] == "official" and k[2] == "emission_factor_replaced" for k in fig) != 1:
    sys.exit("Expected one replaced factor")
current = [x for k, x in fig.items()
           if k[0] == "official" and k[1] != "national_fossil" and k[2] != "emission_factor_replaced"]
add("cecep_purchased_electricity_2022_tonnes_at_highest_factor_excluding_fossil_and_replaced",
    mwh["purchased"] * max(current))
add("cecep_purchased_electricity_2022_tonnes_factor_span_excluding_fossil_and_replaced",
    mwh["purchased"] * (max(current) - min(current)))

# Energy use per 10,000 yuan of output value (revenue) in the ESG report's table of assessment indicators (p. 62): the
# printed ratio must equal the printed numerator over the printed denominator to the fourth decimal in 2021 and 2022;
# the change uses the two printed ratios (see R/two_firm_ratios.R).
for y in ("2021", "2022"):
    same(es("energy_consumption_total", y) / es("output_value_revenue", y), es("energy_per_output_value_revenue", y),
         f"p. 62 energy per 10,000 yuan of output value, {y}", tol=5e-5)
add("cecep_esg_energy_per_output_value_change_pct_2022",
    growth(es("energy_per_output_value_revenue", "2022"), es("energy_per_output_value_revenue", "2021")))

with open(ROOT / "reference" / "two_firm_derived_python.csv", "w", newline="\n", encoding="ascii") as f:
    f.write('"measure","value"\n')
    for name, x in out:
        f.write(f'"{name}",{x:.6f}\n')

r_path = ROOT / "output" / "two_firm_derived.csv"
if r_path.exists():
    r_vals = {r["measure"]: float(r["value"]) for r in read("output/two_firm_derived.csv")}
    if list(r_vals) != [name for name, _ in out]:
        sys.exit("output/two_firm_derived.csv has different measures or order")
    differ = [name for name, x in out if f"{x:.6f}" != f"{r_vals[name]:.6f}"]
    print(f"{len(out)} measures; {len(differ)} differ from output/two_firm_derived.csv at six decimals")
    if differ:
        sys.exit("Differ: " + ", ".join(differ))
else:
    print("output/two_firm_derived.csv not found, so no comparison was made")
