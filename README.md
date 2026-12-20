# Retail Sales Analysis

Retail store sales case study: cleaning and analysing daily sales of a single product in **Databricks SQL** to measure pricing, profitability and the impact of promotions, with recommendations for the business.

## Overview
- **Objective:** Develop pricing and profit metrics (unit price, gross profit %, gross profit per unit), measure the price elasticity of demand during promotions, and recommend how to improve performance.
- **Timeline:** 15 Aug 2026 – 27 Sep 2026
- **Role:** Data Analyst (end-to-end: planning, cleaning, analysis, insights)

## Data
- **Source:** Retail Store Sales Case Study 1 dataset (daily trading for one product at a large retail store)
- **Location:** Databricks catalog `june_intake.retail_sales_casestudy`
- **Grain:** One row per trading day: 1,053 days from 30 Dec 2013 to 16 Nov 2016
- **Columns:** Date, Sales (R), Cost of Sales (R), Quantity Sold

## Tools
| Stage | Tool |
|---|---|
| Planning | Miro (process plan), Canva (Gantt chart) |
| Data cleaning & analysis | Databricks SQL |
| Visualisation & reporting | Power BI, Excel, Looker Studio (Data Studio), Lovable, PowerPoint |
| Version control | GitHub |

## Approach
1. **Plan:** Map the process in Miro and set milestones in a Canva Gantt chart
2. **Explore:** Profile the data: row counts, date range, blanks, negative values, data types
3. **Clean:** Fix date formats, add date parts (month, day name, weekday/weekend), keep complete rows only
4. **Analyse:** Daily price per unit, gross profit and margin, promo vs regular days (promo = price at least 5% below the 8-week high), price elasticity of demand (arc method) for three promotions
5. **Present:** Dashboards in Power BI, Excel, Looker Studio and Lovable, plus a final presentation

## Key Insights
- **Sales of R186.9m but a gross loss of R7.1m** (-3.8% margin). Cost of sales was R194.0m, and 58% of trading days (607 of 1,053) lost money.
- **Promotions drive the loss.** The product was on promotion on 57% of days (604). Promo days averaged R34.63 per unit (9% below the R38.23 regular price) and sold 2.7x more units per day, but ran at a -5.9% margin versus +3.3% on regular days.
- **Promo days lost R8.5m in total**, while regular days made R1.4m. The promo price sits below the cost per unit, so every extra unit sold adds to the loss.
- **Demand is highly price-elastic** (average PED of -8.5), yet all three promotions measured lost money:

  | Promotion | Price change | Units per day | PED | Gross profit per day vs baseline |
  |---|---|---|---|---|
  | May–Jun 2014 | -8.4% | +71% | -8.46 | -R15,330 |
  | Aug–Sep 2015 | -12.1% | +124% | -10.22 | -R24,221 |
  | May–Jun 2016 | -20.3% | +141% | -6.91 | -R24,074 |

- **Fridays and Saturdays carry the week**, averaging about 7,400 units a day versus about 4,100 from Monday to Thursday.
- **2015 was the worst year**, losing R3.9m (-6.1% margin), more than half of the three-year loss.

## Recommendations
1. **Fix the cost base first.** Cost of sales is above the selling price on most days. Renegotiate supplier cost or raise the regular price before running more promotions.
2. **Set a floor price for promotions.** No promotion below unit cost. Customers are very price-sensitive, so smaller, shorter discounts will still move volume.
3. **Run fewer, shorter promotions.** At 57% of days, the discount price has become the normal price. Target promotions at quieter weekdays, not Fridays and Saturdays.
4. **Measure promotions on profit, not units.** Track gross profit per day against the pre-promo baseline for every campaign, using the PED view in the Power BI dashboard.

## Repository Structure
```
Retail_Sales_Analysis/
├── README.md
├── 1.Project Description & Raw Data/   # Case study brief and raw dataset
├── 2.Project Planning/                 # Miro process plan, Canva Gantt chart
├── 3.Data Processing/                  # Databricks SQL code + Excel output
└── 4.Project Presentation/             # Final presentation + Power BI, Excel, Looker Studio and Lovable dashboards
```

## Author
**Zanele Nondo**, CIMA-qualified Senior Financial Analyst (FP&A) and Data Analyst
