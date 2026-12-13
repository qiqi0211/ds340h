# NYC Citi Bike • Who rides electric?

How does e-bike use vary by rider type, start time and starting location? Among 120,000 sampled trips in September and October 2026, e-bikes accounted for 77.3% of casual trips and 72.0% of member trips.

## ShowMyData dashboards

Both dashboards use the same dataset (showmydata_matrix_data.csv).

| Matrix | Live dashboard | Saved figure |
| --- | --- | --- |
| Pearson, original scale | [Open Pearson dashboard](https://showmydata.shinyapps.io/multiplecorrelations/?color1=purple&color2=royalblue&options=fit&dotsize=30&jitter_perc=0&dotopacity=100&cats=2&maxtintcorr=0.5&digits=2&stattextsize=1&lw=25&smoothness=50&cushion=10&variablenamesize=1&ticklabelsize=30&plotsize=100&dottype=1&upper=data&lower=stats&fit=line&filetype=png&spearman=FALSE&poly=FALSE&tint=TRUE&tint2=TRUE&setmaxtintcorr=FALSE&showp=TRUE&equateaxes=FALSE&datalink=https://goosheet/d/1U7zvcTb4hWArpAQ_YTAfrzjO0K_q-k0JXgguZjCip3o/edit?usp=sharing) | [View poster matrix](ShowMyData/Original_scale.webp) |
| Spearman, percentile ranks | [Open Spearman dashboard](https://showmydata.shinyapps.io/multiplecorrelations/?color1=purple&color2=royalblue&options=fit&dotsize=30&jitter_perc=0&dotopacity=100&cats=2&maxtintcorr=0.5&digits=2&stattextsize=1&lw=25&smoothness=50&cushion=10&variablenamesize=1&ticklabelsize=30&plotsize=100&dottype=1&upper=data&lower=stats&fit=both&filetype=png&spearman=TRUE&poly=FALSE&tint=TRUE&tint2=TRUE&setmaxtintcorr=FALSE&showp=TRUE&equateaxes=FALSE&datalink=https://goosheet/d/1U7zvcTb4hWArpAQ_YTAfrzjO0K_q-k0JXgguZjCip3o/edit?usp=sharing) | [View supplementary matrix](ShowMyData/Percentile_rank.webp) |

To recreate the matrices, open [ShowMyData](https://showmydata.org), choose **Correlation → Multiple Measures** and paste all six columns with headers. Display the lower-left statistics and color by correlation strength. Use original values for Pearson, then switch to percentile ranks for Spearman. The notebook exports the same sample with descriptive headers in `showmydata_matrix_data.csv`.

## Reproduce the analysis

Extract the project ZIP. From the project folder, install the dependencies and open the notebook.

```sh
python -m pip install notebook pandas numpy matplotlib seaborn statsmodels scikit-learn
python -m notebook Citibike_NYC_Project.ipynb
```

There are two options to reproduce the analysis.
1. **Download and sample the raw data.** Download the September and October 2026 NYC archives from [Citi Bike System Data](https://citibikenyc.com/system-data) and extract each once under the project folder. The notebook reads batches of up to 500,000 rows, cleans each batch, and randomly selects 3% of eligible trips. It then retains 60,000 trips per month using seed 42 and builds station summaries from all eligible trips.
2. **Use the included sample (default).** The notebook loads the [120,000 selected trips](citibike_nyc_sample.csv) directly and uses the [full station summary](citibike_nyc_stations.csv) for the map. No additional downloads or sampling are needed.

## Run the Shiny app

From the project folder, run in R with the bundled CSVs.

```r
install.packages(c("shiny", "leaflet"))  # First run only
shiny::runApp("Shiny")
```

Trip Explorer filters the 120,000 sampled trips. Station Map and Rankings uses separate station totals covering 10,048,307 cleaned starts. 
