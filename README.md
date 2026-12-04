# Measuring growth in Zhenjiang's new-power equipment chain: sales, production and environmental reporting

What does a city's reported growth in a low-carbon industry measure, and what does it leave unmeasured? Zhenjiang's local newspaper reported the expansion of its new-power equipment chain as part of its coverage of the city's carbon-peaking and carbon-neutrality actions. This study compares the geography of recorded turnover with the geography of manufacturing and the coverage of environmental disclosures. It does not estimate a carbon footprint or establish that the city decoupled growth from resource use.

In 2022 the taxable sales of the 254 firms on the register of Zhenjiang's new-power (new-energy) equipment chain rose by 33.0%, the fastest growth among the city's eight priority chains (Zhu and Yang, 2023). Sales of all the city's industrial firms above designated size rose by 7.9%. The median firm in the chain, however, sold 0.85% less than in 2021, and 130 of the 254 firms recorded a decline.

I ranked the firms by their 2021 sales rather than their 2022 sales, so that a firm's rank does not depend on how much it grew. The three largest firms held 20.1% of chain sales in 2021 and accounted for 77.5% of the net increase in 2022, the two largest alone for 75.5%. The largest, a maker of silicon wafers for solar cells (Jiangsu Meike Solar Technology Inc., 2024), accounted for 58.8% by itself, while the third grew more slowly than the chain as a whole. The next 47 firms, ranked fourth to fiftieth, also grew as a group. Their combined sales rose by 15.2% and the median firm grew by 9.0%, although 21 of them recorded a decline and three accounted for more than half of the group's increase. The remaining 204 firms were flat as a group, at -0.25%, and their median firm shrank by 3.0%. Taken together, the 251 firms outside the three largest grew by 9.3%, compared with 33.0% for the whole chain.

The two largest firms held 15.2% of initial sales but accounted for 75.5% of net growth. Had each firm grown at the same proportional rate, those two firms would have contributed only 15.2% of the net increase (the diagonal in the figure). Their observed share is about 5.0 times that descriptive benchmark. They also account for 61.0% of the gross gains of firms whose sales rose, before subtracting the losses of declining firms. The concentration is therefore not merely an artefact of subtracting those losses. This comparison does not show that concentration was unusual relative to other industries or years.

![Cumulative share of the 2022 net increase against cumulative share of 2021 sales, firms ranked from largest](output/fig_concentration_curve.png)

Concentrated sales growth does not by itself mean that Zhenjiang gained little. Studies of global production networks ask how much of the value created in these networks a region manages to capture (Coe et al., 2004). In Zhenjiang that would show up in purchases from local suppliers, in local jobs and wages, and in taxes, rather than in sales booked in the city. The sales records also cannot tell whether the firms ranked fourth to fiftieth grew on orders from the largest firms or on wider demand and higher prices. The next question I would examine is how much of the largest firms' additional purchasing went to suppliers that produce in Zhenjiang, by type of input. It would need those firms' purchase records for both years, with the place where each supplier produces.

A separate [two-firm study](docs/two-firms-note.md), first completed in November 2026, reads the two largest firms' public filings beside the 2021 and 2022 sales data from the 2022 register. Their recorded sales stand for different kinds of expansion. The largest firm's growth rested on ingots made by a subsidiary in Inner Mongolia and on slicing partly done by other firms. The second, CECEP Solar Energy Technology (Zhenjiang), makes solar cells and modules, and its taxable sales rose by 94%. In volume, its reported module output rose by 40%, while the modules it sold, or delivered to its group's own power stations, rose by 78%. Modules bought from other makers made up almost all of the difference. These activities cannot be matched entry by entry with the taxable sales on the register, which remain the basis of the concentration results above.

The note also looks at the environmental figures in the same filings. The largest firm reports purchased electricity for direct production only for its group as a whole, and the figure rose from 412 GWh in 2021 to 1,051 GWh in 2022. The second firm's discharge tables for six water pollutants cannot show how discharges changed as its output grew. The register attributes turnover to firms; the filings locate some production stages but do not provide a common spatial and temporal boundary for measuring the associated environmental pressures. This mismatch matters when an industrial sales indicator is used to describe progress towards a low-carbon economy. The [discussion of accounting boundaries](docs/two-firms-note.md#4-discussion) separates what is established by the evidence from questions that require site-level data.

## Data

I compiled these data in 2023 as a research assistant at the Zhenjiang Academy of Social Sciences. The Academy has allowed me to use them and to publish the results, including those for individual firms. The workbook itself is not public and is not in this repository.

The workbook comes from the city's monitoring of its priority industry chains for January to December 2022. Its second sheet lists the 254 firms on the chain's register in 2022, with each firm's taxable sales (应税销售) for 2022 and for the same period of 2021. Its first sheet is the summary table, which the script uses to check the chain total and to take the figures for all of the city's industrial firms above designated size (规上工业企业, those with annual main business revenue of 20 million yuan or more). The chain's total sales and growth in the workbook agree with the figures reported in the local press (Zhu and Yang, 2023). Sales are in current prices. The workbook reports them in 10,000 yuan, and the results are in 100 million yuan (亿元).

## What these data cannot show

- Sales are nominal, so price and volume changes are mixed together. Silicon prices for solar manufacturing reached a ten-year high in 2022 (Zhang, 2022).
- Sales are not value added. They include the cost of bought-in inputs, and a sale from one firm in the chain to another can be counted again in the buyer's sales.
- Taxable sales recorded for a firm in Zhenjiang need not all come from production in the city. The largest firm's prospectus (Jiangsu Meike Solar Technology Inc., 2024) shows that in 2022 it was already making silicon ingots in Inner Mongolia and cutting them into wafers in Zhenjiang.
- Both years cover the firms on the chain's 2022 register, an administrative list, so firms that left the chain before 2022 are not counted.
- The results cover one year, 2021 to 2022.
- The workbook also contains tax columns, which are not used in this sales analysis. Their coverage, accounting period, and relationship to tax retained by the municipality would need to be established before using them to assess local fiscal benefits. Neither tax receipts nor accounting profit alone measure local value capture.
- The register does not establish whether taxable sales include intra-group transactions, how the figures treat tax, or when sales were recognised. These unresolved definitions preclude an exact reconciliation to consolidated revenue.

## Reproducing the results

The code was run with R 4.4.3 on macOS, and package versions are pinned by renv. Put the workbook in `data/` as the only .xlsx file there and run these commands from the project folder.

```sh
Rscript -e 'renv::restore()'   # first time only
Rscript R/zj_chain_curve.R
```

A workbook stored elsewhere can be passed as an argument, as in `Rscript R/zj_chain_curve.R path/to/workbook.xlsx`. The script writes two tables and the figure to `output/`. Their columns and measures are described in [docs/outputs.md](docs/outputs.md).

The figures in the two-firm note need no workbook. `Rscript --vanilla R/two_firm_ratios.R` reads `evidence/public_figures.csv`, which lists each figure with its source, page and table, and the two tables in `output/`, checks the identities used in the note and writes `output/two_firm_derived.csv`.

## Definitions

- Firms are ranked by their 2021 sales, largest first. The data contain no ties.
- A firm's contribution to chain growth, in percentage points, is its increase divided by total chain sales in 2021 (461.64, in 100 million yuan), times 100. The contributions add up to the chain's 33.0.
- A firm's share of the net increase is its increase divided by the chain's net increase (152.37), times 100. The shares add up to 100, so a group's share can go above 100 when the other firms shrink on balance. The 50 largest firms account for 100.2%, and the cumulative curve peaks at 102.4% at the 32nd firm.
- Median growth is taken over firms with positive 2021 sales, since a growth rate needs a positive base. This covers 253 firms in the whole chain, all 47 firms ranked fourth to fiftieth and 203 of the other 204. The counts of firms whose sales fell use every firm in the group.
- Within the firms ranked fourth to fiftieth, the three with the largest increases accounted for 56.7% of the group's net increase.
- Further definitions, including the two measures of the top three firms' share, are in [docs/outputs.md](docs/outputs.md#further-definitions).

## Python version

`reference/make_reference.py` repeats the analysis in Python. It reads the same workbook, needs the openpyxl package, writes the two tables in `reference/` and reports whether they agree with the R tables in `output/` to six decimal places. `reference/two_firm_reference.py` does the same for the two-firm note and reports whether its results agree with `output/two_firm_derived.csv` to six decimal places.

## References

- Coe, N.M., Hess, M., Yeung, H.W.-C., Dicken, P. and Henderson, J. (2004) ‘“Globalizing” regional development: a global production networks perspective’, *Transactions of the Institute of British Geographers*, 29(4), pp. 468–484. Available at: https://doi.org/10.1111/j.0020-2754.2004.00142.x.
- Jiangsu Meike Solar Technology Inc. (2024) *首次公开发行股票并在创业板上市招股说明书（注册稿）* [Prospectus for initial public offering and listing on the ChiNext board (registration draft)]. Available at: https://reportdocs.static.szse.cn/UpFiles/rasinfodisc1/202403/RAS_202403_301530905B104C509943CFB8D8928C077861E7.pdf (Accessed: 1 November 2026).
- Zhang, W. (2022) ‘光伏产业链价格迎来拐点 [Photovoltaic industry chain prices reach a turning point]’, *中国电子报* [China Electronics News], 30 December, p. 8. Available at: https://epaper.cena.com.cn/oldpaper/content/2022-12/30/content_763546.htm (Accessed: 1 November 2026).
- Zhu, J. and Yang, C. (2023) ‘镇江“双碳八大行动”调优能源结构 [Zhenjiang’s eight “dual carbon” actions optimise its energy structure]’, *镇江日报* [Zhenjiang Daily], 11 January. Available at: https://jsnews.jschina.com.cn/zj/a/202301/t20230111_3143509.shtml (Accessed: 1 November 2026).

Minghao Yang, November 2026

*December 2026 review draft: AI-assisted editorial and analytical revisions, pending author review and verification. The original data and empirical outputs are unchanged.*
