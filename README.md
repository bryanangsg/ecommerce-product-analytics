# E-commerce Product Analytics

An end-to-end e-commerce analytics project using **Google BigQuery (SQL), Python and Tableau** to investigate customer purchasing behaviour, conversion funnels and revenue performance using Google's public GA4 sample dataset.

**[View Interactive Tableau Dashboard](https://public.tableau.com/views/ecommerce_performance_dashboard/E-commercePerformanceDashboard?:language=en-US&:sid=&:redirect=auth&:display_count=n&:origin=viz_share_link)**

**[View Analytical Report](E-commerce%20Product%20Analytics%20Report.pdf)**

## Project Overview

This project demonstrates a complete data analytics workflow:

- **SQL (BigQuery):** Data exploration, cleaning, session-level aggregation, chronological conversion funnel construction and revenue analysis.
- **Python:** Exploratory data analysis, visualisation and statistical inference using logistic regression with user-clustered standard errors.
- **Tableau:** Interactive visualisation of business KPIs, revenue trends, conversion funnels, device performance and acquisition-source analysis.

## Project Structure

```text
Project/
├── data/                          # Processed CSV datasets
├── sql/                           # SQL analysis scripts (01–05)
├── 06_statistical_analysis.ipynb  # Python statistical analysis
├── ecommerce_performance_dashboard.twb
├── E-commerce Product Analytics Report.pdf
├── requirements.txt               # Python dependencies
└── README.md
```

## Setup & Reproduction

**1. Download the project**

Click **Code → Download ZIP** on GitHub and extract the files.

**2. Install Python dependencies**

```bash
python3 -m pip install -r requirements.txt
```

**3. Prepare the data**

The project uses the public BigQuery dataset:

`bigquery-public-data.ga4_obfuscated_sample_ecommerce`

Execute the SQL scripts in the `sql/` directory in order (01–05), updating Google Cloud project references where necessary. Export the processed datasets into `data/`, or use the provided CSV files.

**4. Run the Python analysis**

Open `06_statistical_analysis.ipynb` in VS Code, verify the CSV file path and run all cells.

## Data Source

[Google Analytics 4 Obfuscated Sample E-commerce Dataset](https://developers.google.com/analytics/bigquery/web-ecommerce-demo-dataset)

The analysis covers November 2020 to January 2021. Statistical results are observational and do not establish causality. The A/B testing component is a proposed experiment rather than a completed experiment.
