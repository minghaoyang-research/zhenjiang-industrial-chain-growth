# Reproduction and outputs

## Reproducing the results

The code was run with R 4.4.3 on macOS, and package versions are pinned by renv. Put the workbook in `data/` as the only .xlsx file there and run these commands from the project folder.

```sh
Rscript -e 'renv::restore()'   # first time only
Rscript R/zj_chain_curve.R
```

A workbook stored elsewhere can be passed as an argument, as in `Rscript R/zj_chain_curve.R path/to/workbook.xlsx`. The script writes the two tables and the figure described [below](#concentration-tables-and-figure) to `output/`.

The figures in the two-firm and disclosure notes need no workbook. `Rscript --vanilla R/two_firm_ratios.R` reads `evidence/public_figures.csv`, which lists each figure with its source, page and table, and the two tables in `output/`, checks the identities used in the notes, checks and counts the codes in `evidence/disclosure_matrix.csv` and `evidence/policy_documents.csv`, and writes `output/two_firm_derived.csv`.

`reference/make_reference.py` repeats the analysis in Python. It reads the same workbook, needs the openpyxl package, writes the two tables in `reference/` and reports whether they agree with the R tables in `output/` to six decimal places. `reference/two_firm_reference.py` does the same for the two-firm, disclosure and policy notes and reports whether its results agree with `output/two_firm_derived.csv` to six decimal places.

## Concentration tables and figure

`output/results_by_rank.csv` has one row for each group of the largest 1, 2, 3, 5, 10, 20 and 50 firms, ranked by 2021 sales.

| Column | Meaning |
|---|---|
| `top_k` | number of firms in the group |
| `base_share_pct` | the group's share of chain sales in 2021 (%) |
| `share_2022_pct` | the same firms' share of chain sales in 2022 (%) |
| `contribution_pp` | the group's increase, in percentage points of chain growth |
| `share_of_net_increase_pct` | the group's increase as a share of the chain's net increase (%) |
| `rest_growth_pct` | growth of all the other firms taken together (%) |

`output/results_summary.csv` has 30 measures, one per row. Sales are in 100m yuan; shares and growth rates are in %.

| Measure | Meaning |
|---|---|
| `firms`, `firms_positive_2021` | firms in the data; those with 2021 sales above zero |
| `chain_sales_2021_100m`, `chain_sales_2022_100m`, `chain_growth_pct` | chain sales and growth |
| `n_down`, `n_up`, `n_flat` | firms whose sales fell, rose or did not change |
| `median_firm_growth_pct` | median growth of the firms with 2021 sales above zero (%) |
| `gross_gains_100m`, `gross_losses_100m` | total increase of the firms that grew; total fall of those that shrank (negative) |
| `hhi_2021`, `hhi_2022` | Herfindahl index of firm shares of chain sales, on a 0 to 1 scale |
| `cr3_2021_pct`, `top3_2021_fixed_share_2022_pct`, `cr3_2022_reranked_pct` | share of chain sales in 2021 held by the three largest firms of 2021; the same three firms' share in 2022; share in 2022 held by the three largest firms ranked on 2022 sales (see [below](#definitions)) |
| `curve_peak_pct`, `curve_peak_rank` | highest point of the cumulative curve and the rank at which it is reached |
| `rest_after_50_base_share_pct`, `rest_after_50_growth_pct` | the 204 firms outside the largest 50: their 2021 share and their growth as a group |
| `top3_growth_pct` | growth of the three largest firms by 2021 sales, as a group (%) |
| `rank4_50_growth_pct` | growth of the firms ranked 4th to 50th by 2021 sales, as a group (%) |
| `rank4_50_median_growth_pct` | median growth of the firms ranked 4th to 50th, over those with positive 2021 sales (%) |
| `rank4_50_share_declining_pct` | share of the firms ranked 4th to 50th whose sales fell (%) |
| `rank4_50_top3_gainers_share_pct` | share of the net increase of the firms ranked 4th to 50th that came from the three of them with the largest increases (%) |
| `rest_after_50_median_growth_pct` | median growth of the firms ranked 51st to 254th, over those with positive 2021 sales (%) |
| `rest_after_50_share_declining_pct` | share of the firms ranked 51st to 254th whose sales fell (%) |
| `city_sales_2021_100m`, `city_sales_2022_100m`, `city_growth_pct` | all industrial firms above designated size in the city |

`output/fig_concentration_curve.png` is the figure shown in the [README](../README.md). The curve plots the cumulative share of the 2022 net increase against the cumulative share of 2021 sales, adding firms from the largest down. The dashed line is where the curve would lie if every firm had grown at the chain's rate of 33.0%.

## Definitions

- Firms are ranked by their 2021 sales, largest first. The data contain no ties.
- A firm's contribution to chain growth, in percentage points, is its increase divided by total chain sales in 2021 (461.64, in 100 million yuan), times 100. The contributions add up to the chain's 33.0.
- A firm's share of the net increase is its increase divided by the chain's net increase (152.37), times 100. The shares add up to 100, so a group's share can go above 100 when the other firms shrink on balance. The 50 largest firms account for 100.2%, and the cumulative curve peaks at 102.4% at the 32nd firm.
- Median growth is taken over firms with positive 2021 sales, since a growth rate needs a positive base. This covers 253 firms in the whole chain, all 47 firms ranked fourth to fiftieth and 203 of the other 204. The counts of firms whose sales fell use every firm in the group.
- Within the firms ranked fourth to fiftieth, the three with the largest increases accounted for 56.7% of the group's net increase.
- The two largest firms' share of the net increase is compared with their share of 2021 sales; if every firm had grown at the chain's rate, the two shares would be equal. Gross gains are the summed increases of all firms whose sales rose, before the declines of other firms are subtracted. Both comparisons describe how the increase was distributed and are not statistical tests.
- The top three share is given both ways. The three largest firms of 2021 held 34.36% of chain sales in 2022, and the three largest of 2022, ranked on 2022 sales, held 34.78%.

## Two-firm, disclosure and policy notes

`output/two_firm_derived.csv` is written by `R/two_firm_ratios.R` and holds the derived and converted figures behind [the two-firm note](two-firms-note.md) and [the disclosure note](disclosure-identifiability.md), and the counts of documents in [the policy note](policy-indicators.md), one per row, as `measure, value`. Names containing `_100m` are in 100 million yuan, `_pct` in per cent, `_mw` in megawatts, `_gwh` in gigawatt hours and `_tonnes` in tonnes, `co2_per_tce` is tonnes of carbon dioxide per tonne of standard coal equivalent and `co2_per_mwh` tonnes per megawatt hour of the carbon total named, in the unit in which that total is printed. Names containing `ratio` are ratios; the four measures on pollutants and the 34 beginning with `disclosure_` are counts, for all entries on environmental pressures (`disclosure_pressure_`), for each kind of entry and, in the four beginning with `disclosure_reported_or_estimated_`, for the reported quantities and the company's estimated emissions taken together, the two kinds that describe the pressures themselves. The nine beginning with `policy_documents_` count the documents coded in the policy note, in all, by type and without the press reports, and those among them that give an energy or environmental figure for a chain. All these counts describe the coding. They are not statistical tests, since the entries and documents are not independent observations of one kind.

The ten measures beginning with `cecep_esg_` use CECEP Zhenjiang's 2024 ESG report; the two ending in `using_p68_total` and `using_p78_total` substitute the report's other figures for 2022, the standard coal equivalent of electricity use on p. 68 and the comprehensive energy consumption on p. 78, which cover different or unstated items, into the comparison with the 2021 total in its table of assessment indicators. They are arithmetic comparisons of disclosed values, not bounds on the actual change. The two ending in `_over_used_pct_2022` and `_over_p62_pct_2022` give, in per cent, how far the purchased electricity exceeds the actual use and the key-indicator table's total, printed in tonnes of carbon dioxide equivalent, exceeds the assessment table's total of carbon dioxide, a comparison of printed totals rather than of emissions on a common basis. `cecep_esg_energy_per_output_value_change_pct_2022` gives the change between the energy use per 10,000 yuan of output value (revenue) printed in the table of assessment indicators for 2021 and for 2022, 0.0292 and 0.0165 tonnes of standard coal equivalent; the script stops unless, in both years, the table's energy total divided by its output value rounds to the printed figure. It is a change in a disclosed ratio, not a measure of energy saved, and the report does not say whether the output value includes modules bought in and sold on.

The 18 measures beginning with `cecep_co2_per_mwh_2022_` divide each of the three carbon totals for 2022, labelled carbon dioxide (`esg_p62`), carbon dioxide equivalent (`esg_p78`) and carbon dioxide for purchased electricity (`ar22`), by the company's purchased electricity and by its actual electricity use in the ESG report, so that the ratios for `esg_p78` are in tonnes of carbon dioxide equivalent per MWh, and give for each ratio the nearest of the eight reference factors selected from the ministry documents (the rows with firm `official` in `evidence/public_figures.csv`) and its distance from that factor in per cent; other published factors are not compared. They assume that each total covers that electricity alone. The annual report names purchased electricity as the source of its total but gives no quantity, so it is not known whether that total rests on either of the ESG report's electricity figures, and the ESG report names no source for its two totals; nearness does not show which factor was used. `cecep_purchased_electricity_times_0.5810_2022_tonnes` multiplies purchased electricity by the national grid factor of 0.5810, the two ending in `at_lowest_factor` and `at_highest_factor` multiply it by the lowest and the highest of the eight factors, and `cecep_co2_2022_three_totals_range_tonnes` is the difference between the largest and the smallest of the three printed totals, which are not on a common basis; they show how far the choice of factor alone moves a figure, not which factor was used. `cecep_purchased_electricity_2022_tonnes_factor_span` is the difference between the highest and the lowest of these products, and the two ending in `excluding_fossil` give the highest product and the span without the factor for fossil-fuel electricity (scope `national_fossil`), which averages emissions over fossil-fuel generation alone, while the other seven average over the generation of a grid, region or province. The two ending in `excluding_fossil_and_replaced` give the same without the factor marked as replaced as well (indicator `emission_factor_replaced`), the national grid factor of 0.6101 that the guidance of 2022 lowered to 0.5810, leaving six factors that still differ in the years for which they were set, the electricity they average over and their use. These products are arithmetic on published factors, not estimates of the company's emissions, and none of the sets is taken to be the factors that apply to the company.

The two measures beginning with `cecep_ar22_expected_saving_` divide the carbon dioxide savings that the 2022 annual report expects from two measures by the electricity they save. The register sales of the two largest firms are recovered from `results_by_rank.csv` as the share of chain sales times the chain total in `results_summary.csv`, the second firm being the top two minus the top one.

Two measures compare the two largest firms with descriptive benchmarks. `top2_share_of_net_increase_over_base_share_ratio` divides their share of the net increase by their share of 2021 sales; it would be 1 if every firm had grown at the chain's rate, which is the dashed line in the figure. `top2_share_of_gross_gains_pct` gives their increase as a share of the summed increases of all firms whose sales rose, before the declines of other firms are subtracted. Neither is a statistical test.

`evidence/public_figures.csv` lists every figure taken from a published source with its firm, scope, indicator, period, unit, source, printed page and the title of the table it comes from. Units are `10k_yuan` (10,000 yuan), `yuan`, `pct`, `10k_kwh`, `10k_tonnes`, `tonnes`, `tonnes_co2e` (tonnes of carbon dioxide equivalent, as printed), `tce` (tonnes of standard coal equivalent), `tce_per_10k_yuan` (tonnes of standard coal equivalent per 10,000 yuan), `10k_pieces` (10,000 wafers), `gw`, `mw`, `mg_per_l`, `t_per_a` (tonnes per year as printed) and `t_per_mwh` (tonnes of carbon dioxide per megawatt hour, equal to kilograms per kWh). Rows with firm `official` are the eight emission factors selected for comparison from those published by the Ministry of Ecology and Environment, alone or with the National Bureau of Statistics; their scope names the grid, region or province, and their period the years for which they apply. `evidence/sources.csv` gives the issuer, title, date and address of each source key. The script stops if a row of either file has the wrong number of fields, if a figure is missing, listed twice or not a number, if a column, source key or unit is unknown, or if one of the reconciliations described in the note does not hold. `reference/two_firm_reference.py` makes the same checks in Python and writes `reference/two_firm_derived_python.csv`.

`evidence/disclosure_matrix.csv` codes the two firms' environmental disclosures, and their main economic and production figures, as entries, each a figure or a set of figures printed together, on six dimensions: organisational, geographic and temporal boundary, whether the entry belongs to one identified production site, whether it can be compared over time and whether it can be set against output. `pressure_type` gives the kind of each entry on environmental pressures: a quantity used, generated or discharged (`reported_quantity`), emissions estimated by the company (`estimated_emissions`), savings expected from particular measures (`expected_reduction`) or emissions said to be avoided by solar generation (`avoided_emissions`); other rows are `not_applicable`. The codes and their rules are set out in the disclosure note. Both scripts stop if a category, pressure type, code or source key in this file is unknown, if a pressure type does not match the category or if a row is listed twice, and they count the codes for the entries on environmental pressures, in all and by kind.

`evidence/policy_documents.csv` lists the 34 documents read for [the policy note](policy-indicators.md): the 28 coded and, as marked in `scope`, three duplicate reprints and three documents outside the period. For each it gives the title, date, issuer, the copy read and its address, the indicators and statements coded with their location, quoted in Chinese between 「 」, and the kinds of statement. `chain_environment_figure` records whether the document gives an energy or environmental figure for a chain, and `link_kind` how it connects industrial growth with energy or the environment (`same_target_list`, `allocation`, `narrative`, `policy_statement`, `product_measure` or `none`). Both scripts stop if a column, document type or scope in this file is unknown, if a document is listed twice or marked as the duplicate of one that is not coded, or if a coded document's `chain_environment_figure` is not `yes` or `no`, and they count the coded documents by type and by `chain_environment_figure`.
