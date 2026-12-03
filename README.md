# What Drives Airfares on US Domestic Routes: Cost or Competition?

**Data Analytics for Managers Using Python | Individual Assignment (Python, SQL & Portfolio)**
Anipudi Kelly Sharani · BP/920/2022

| | |
|---|---|
| **Industry** | Aviation (US domestic airline pricing) |
| **Dataset** | US DOT Consumer Airfare Report, Table 1a (2022 Q1 to 2024 Q1), 17,502 route-quarters, 23 columns |
| **Dataset link** | _add your Kaggle dataset link here_ |
| **Licence** | _add the licence shown on the Kaggle page_ (the source data is published by the US Department of Transportation) |
| **Kaggle notebook** | _add your public Kaggle notebook link here_ |
| **Tools** | Python (pandas, NumPy, Matplotlib, Seaborn, SciPy, statsmodels, scikit-learn), SQLite |

---

## 1. Business problem

Fares vary a lot across US domestic routes, and airline revenue managers and airport route-development teams can't tell how much of that comes from cost factors like distance and how much from competition, meaning who dominates the route and whether a low-cost carrier leads it.

**Key business question:** How do route distance, passenger demand, market concentration and the type of carrier leading a route affect the average airfare, and does the extra fare per mile depend on whether a legacy or low-cost carrier leads the route?

**Outcome variable (Y):** `fare`, the average one-way fare on a route in a quarter (USD)

## 2. Variables used

| Variable | Type | Role | Why it matters |
|---|---|---|---|
| `fare` | Numeric | Outcome | Average revenue per passenger on the route |
| `nsmiles` | Numeric | Predictor | Distance, the main cost driver |
| `passengers` | Numeric | Predictor | Route demand and density |
| `large_ms` | Numeric (0–1) | Predictor | Market share of the largest airline (market power) |
| `lf_ms` | Numeric (0–1) | Predictor | Market share of the lowest-fare airline (low-fare competition) |
| `Leader_Type` | Categorical | Predictor | Legacy (AA, DL, UA, AS) or low-cost airline leads the route |
| `quarter` | Categorical | Predictor | Seasonality (Q1–Q4) |

## 3. Method

1. **Data quality:** checked missing values, duplicates, impossible values and IQR outliers. Dropped 34 rows (0.2%) with no airline data. Kept genuine high-fare outliers.
2. **Descriptive statistics and EDA:** a full statistics table and group summaries by leader type, quarter, market structure, distance band and airline.
3. **Visualisation:** 28 charts, each titled with its business message, including a correlation heatmap, interaction plots and a what-if contour.
4. **Regression:**
   - **Model 1:** multiple linear regression without interaction.
   - **Model 2:** the same model with two interactions (distance × leader type, market share × leader type), using centred variables.
5. **Model comparison:** R², adjusted R², AIC, BIC, F-test, RMSE and MAE, a nested F-test and a hold-out test on unseen data.
6. **SQL (SQLite):** 24 queries on the original dataset, covering filters, NULL handling, functions, aggregations, GROUP BY and HAVING, and INNER and LEFT JOINs (self-joins across quarters). One query result is loaded back into pandas and charted.

## 4. Main results

| Measure | Model 1 (no interaction) | Model 2 (with interactions) |
|---|---|---|
| R-squared | 0.553 | **0.575** |
| Adjusted R-squared | 0.553 | **0.575** |
| AIC | 190,550 | **189,679** |
| RMSE (USD) | 56.53 | **55.13** |
| Hold-out RMSE (USD) | 52.60 | **51.38** |

Nested F-test of Model 2 against Model 1: F = 448.3, p < 0.001. **Model 2 is preferred.**

**Key findings**
- **Distance alone explains about 40% of fare variation.** Adding competition, demand and season raises this to about 57%.
- **Legacy airlines charge more.** A route led by a legacy airline costs about **$60 more** than a route led by a low-cost airline (at average distance and market share). The gap grows with distance: about $43 at 300 miles and $86 at 2,500 miles.
- **Dominance works in opposite directions.** When a legacy leader gains 10 points of market share, fares are about **$6 higher**. When a low-cost leader gains the same share, fares are about **$6 lower**.
- **Seasonality:** fares are about $26 higher in Q2 than in Q1.

**Recommendations**
1. Airports should target low-cost entry on long routes that a legacy airline dominates.
2. Legacy airlines should protect market share on long, dominated routes and compete on product on short, contested routes.
3. Low-cost airlines should enter routes where a legacy leader holds a high share.
4. All airlines should plan promotions for Q1, the weakest quarter.

**Limits:** the results show correlation, not causation. Each row is a quarterly route average, not an individual ticket. About 43% of fare variation remains unexplained. The data covers 2022 Q1 to 2024 Q1 only.

## 5. SQL query register

All queries run on one table, `airline_fares`, which is the original CSV loaded into SQLite. The full queries are in `sql/airline_fares_queries.sql`, and each output is saved in `outputs/sql_outputs/Q1.csv` to `Q24.csv`.

| No. | SQL skill | Business question | Output and business meaning |
|---|---|---|---|
| Q1 | SELECT, LIMIT | What does the data look like? | 23 columns; one row is one route in one quarter |
| Q2 | DISTINCT | Which periods are covered? | 9 quarters, 2022 Q1 to 2024 Q1 |
| Q3 | Aliases, ORDER BY, LIMIT | Which routes are longest? | Fort Lauderdale/Miami to Seattle (2,724 mi) |
| Q4 | ORDER BY, LIMIT | Which route-quarters cost the most? | Top fare $1,069 (Los Angeles to Medford, Delta). 8 of the 9 top-10 rows with a known leader are legacy-led |
| Q5 | WHERE … AND | Which routes were above $500 in 2023? | 62 route-quarters, 53 of them legacy-led |
| Q6 | WHERE … OR | How many routes do Spirit and Frontier lead? | 256 and 253, each under 2% of the data |
| Q7 | IN | How do legacy airlines price? | American has the highest average fare ($291.66) |
| Q8 | NOT IN | How do low-cost airlines price? | All below American, Delta and United. Allegiant is cheapest ($128.05) |
| Q9 | BETWEEN | How big is the medium-haul market? | 9,355 route-quarters at $227.66 on average |
| Q10 | LIKE | What do routes from New York cost? | The priciest are from HPN and ISP, e.g. HPN–OAK at $644 |
| Q11 | IS NULL | Which records lack airline data? | 34 records, each with 0–2 passengers a day |
| Q12 | COALESCE | How should missing airlines be labelled? | Shown as "Unknown" with a share of 0 |
| Q13 | CASE WHEN, ROUND | How are fares distributed by band? | Under 5% of route-quarters are $400 or more |
| Q14 | Text functions | How do we label routes for reports? | Labels such as "ABQ - DAL" and "2022 Q1" |
| Q15 | COUNT, SUM, AVG, MIN, MAX | What is the overall fare picture? | 2,268 routes; average $250.61; range $53–$1,069 |
| Q16 | GROUP BY | Which quarter is most expensive? | Q2 ($262.57); Q1 is lowest ($240.91) |
| Q17 | GROUP BY, HAVING | Which airlines lead 500+ route-quarters? | Six airlines. Southwest leads the most at a lower fare |
| Q18 | INNER JOIN (self) | How did fares change from 2022 Q1 to 2024 Q1? | +$48.05 on legacy-led routes vs +$32.43 on low-cost-led routes |
| Q19 | INNER JOIN (self) | What happens when the leading airline changes? | The biggest jumps came when a legacy airline took over (MHT–BUR +$646) |
| Q20 | LEFT JOIN (self) | Which 2022 Q1 routes left the data by 2024 Q1? | 109 thin routes (47 passengers a day on average) |
| Q21 | INNER vs LEFT JOIN | Does an INNER JOIN drop routes? | INNER keeps 1,811 routes; LEFT keeps all 1,920 |
| Q22 | CASE WHEN, GROUP BY | Do legacy-led routes cost more? | $278.23 vs $219.68 at almost the same distance |
| Q23 | CASE WHEN, GROUP BY | Is the legacy premium there at every distance? | Yes: +$53.97 short, +$51.17 medium, +$65.37 long |
| Q24 | CASE WHEN, GROUP BY | Does dominance raise fares? | Raw SQL averages mix in the effect of distance; the regression separates it |
| Python link | `pd.read_sql` | Can SQL output feed Python? | The Q23 result is charted in pandas (`24_sql_legacy_premium_by_band.png`) |

## 6. Repository structure

```
├── README.md
├── requirements.txt
├── .gitignore
├── data/
│   ├── airline_fares_recent.csv        original dataset
│   └── data_dictionary.csv             what each column means
├── notebooks/
│   └── Airline_Fares_Analysis.ipynb    Python analysis + SQL (Part 10)
├── sql/
│   └── airline_fares_queries.sql       all 24 SQL queries
└── outputs/
    ├── airline_fares_clean.csv
    ├── charts/                         28 charts (PNG)
    ├── tables/                         statistics, model and comparison tables
    └── sql_outputs/                    output of every SQL query (Q1–Q24)
```

## 7. How to run

**Google Colab**
1. Open `notebooks/Airline_Fares_Analysis.ipynb` in Colab.
2. Upload `data/airline_fares_recent.csv` to `/content/`.
3. Choose **Runtime → Restart and run all**.

**Kaggle:** attach the dataset to the notebook. The code finds it under `/kaggle/input/` automatically.

**Locally**
```bash
pip install -r requirements.txt
jupyter notebook notebooks/Airline_Fares_Analysis.ipynb
```
The notebook looks for the CSV in `data/`, so run it from the repository root or the `notebooks/` folder.

## 8. Academic integrity and AI use

This is an individual assignment. AI assistance was used with faculty permission, and every number reported here was checked against the code outputs in the notebook.
