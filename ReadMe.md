# Customer Segmentation, RFM Scoring & Campaign ROI Simulator

![Python](https://img.shields.io/badge/Python-3.x-3776AB?style=flat&logo=python&logoColor=white) ![SQL Server](https://img.shields.io/badge/SQL%20Server-T--SQL-CC2927?style=flat&logo=microsoftsqlserver&logoColor=white) ![Power BI](https://img.shields.io/badge/Power%20BI-Desktop-F2C811?style=flat&logo=powerbi&logoColor=black)

An end-to-end **Customer Analytics & Retention Strategy** project that transforms raw e-commerce transactional records into behavioral **RFM (Recency, Frequency, Monetary)** segments using **Python**, engineers multi-scenario campaign ROI simulations and ranked target lists in **SQL Server**, and delivers a two-page interactive **Power BI** decision dashboard.

---

## 📌 Executive Snapshot

| Metric | Baseline Value | Business Context |
| :--- | :---: | :--- |
| **Active Customers Analyzed** | **4,338** | Cleaned customer base from `Online Retail.xlsx` |
| **Total Historical Revenue** | **8.89M** | `1.80K` avg. monetary value • `3.85` avg. frequency |
| **Simulated Campaign Budget** | **52.06K** | Baseline retention spend across behavioral segments |
| **Expected Gross Revenue** | **710.98K** | Projected incremental revenue from retention actions |
| **Expected Net Gain** | **658.92K** | Net profit after deducting campaign spend |
| **Peak Segment Avg. ROI** | **3,967.95%** | Driven by the `Champions` cohort (`0.47M` net gain) |

---

## 🎯 Core Business Questions Addressed

1. **Customer Value Concentration (Pareto Dynamics):** How is the `8.89M` total revenue distributed across customer segments relative to headcount?
2. **RFM Behavioral Cohort Profiling:** How does the `4,338`-customer base break down across `Champions`, `Loyal Customers`, `Can't Lose Them`, `At Risk`, `Hibernating / Lost`, `Need Attention`, and `New / Promising`?
3. **Churn Vulnerability & Win-Back Sizing:** How large is the dormant/at-risk customer pool (`Hibernating / Lost` at `33%`, `At Risk` at `13%`, `Can't Lose Them` at `4%`), and where does high historical spend justify win-back offers?
4. **What-If Campaign Budget Simulation:** Under **Aggressive**, **Base**, and **Conservative** scenario assumptions, how do required budget (`52.06K`), expected revenue (`710.98K`), and net gain (`658.92K`) shift across segments?
5. **Segment-Level Return Efficiency (ROI %):** Which customer segments generate the highest average simulated ROI % per unit of spend?
6. **Priority CRM Target Execution:** Within each segment, which individual customers rank highest (`RFM_Rank` 1, 2, 3...) and what operational playbook (`Action_Priority`) should CRM teams execute first?

---

## 🏗️ End-to-End Architecture & Workflow

```text
Online Retail.xlsx ──▶ Python RFM Engine (.ipynb) ──▶ customer_rfm_segments.csv
                                                                │
Power BI (.pbix) ◀── SQL Server (vw_priority_targets & ROI) ◀───┘
```

1. **Data Cleaning & RFM Scoring (`01_customer_rfm_segmentation.ipynb`):**
   * Audited raw transactional logs (`Online Retail.xlsx`), removed missing `CustomerID` records, cancelled invoices, and invalid quantities/prices.
   * Engineered customer-level **Recency**, **Frequency**, and **Monetary** features, assigned quantile RFM scores, and mapped `4,338` customers into 7 actionable behavioral segments (`customer_rfm_segments.csv`).
2. **SQL Server Scenario Modeling & Target Prioritization (`02_customer_rfm_roi_analysis.sql`):**
   * Loaded segmented customer profiles into SQL Server and modeled **Aggressive**, **Base**, and **Conservative** campaign assumptions (`Simulated_Budget`, `Expected_Revenue`, `Expected_Net_Gain`, `Simulated_ROI_Pct`).
   * Built the `vw_priority_targets` analytical view using window ranking (`RFM_Rank` partitioned by `Segment`) paired with CRM execution tiers (`Action_Priority`).
3. **Two-Page Interactive Power BI Dashboard (`Customer-Segmentation-RFM-ROI-Simulator.pbix`):**
   * **Page 1 — `Executive Overview`:** Diagnostic baseline showing KPI cards, `Revenue Share % vs. Customer Share % by Segment`, and `Avg Recency (Days) vs. Avg Monetary by Segment`.
   * **Page 2 — `Campaign ROI Simulator`:** Interactive `Scenario Name` tile slicer (`Aggressive`, `Base`, `Conservative`), `Segment` filter, 4 campaign KPIs, segment Net Gain & Avg. ROI % comparison bars, and the ranked `High-Priority Target Customers` table (`vw_priority_targets`).

---

## 📊 Key Analytical Findings & Actionable Strategy

* **Severe Revenue Concentration in Champions:** `Champions` represent just **23%** of customers yet generate **68%** of total revenue (`~6.1K` avg. spend, `~12` days avg. recency) and deliver **0.47M** in expected net gain (**3,967.95%** avg. simulated ROI).
* **High-Leverage Win-Back Opportunity:** `Can't Lose Them` (**1,685.93%** avg. ROI; `0.04M` net gain) and `At Risk` (**542.78%** avg. ROI; `0.04M` net gain) warrant targeted retention offers (`P1 - High-Touch Win-Back Offer` & `P2 - Retention Reminder & Coupon`).
* **Reliable Upsell Scale in Loyal Customers:** `Loyal Customers` (`13%` of customers, `12%` of revenue) contribute **0.08M** in expected net gain at **1,156.73%** avg. ROI—ideal for `P2 - Upsell & Referral Program`.
* **Margin Protection on Low-Yield Cohorts:** `Hibernating / Lost` (`33%` of base, `161.16%` avg. ROI), `Need Attention` (`90.84%` avg. ROI), and `New / Promising` (`71.36%` avg. ROI) show low incremental net gain (`0.00M–0.03M`), making automated low-cost lifecycle emails preferable over heavy discounting.

---

## 🚀 How to Reproduce

1. **Python RFM Pipeline:** Open `01_customer_rfm_segmentation.ipynb` and run all cells against `Online Retail.xlsx` to generate `customer_rfm_segments.csv`.
2. **SQL Server Modeling:** Import `customer_rfm_segments.csv` into SQL Server and execute `02_customer_rfm_roi_analysis.sql` to build the ROI simulation logic and `vw_priority_targets` view.
3. **Power BI Report:** Open `Customer-Segmentation-RFM-ROI-Simulator.pbix` in Power BI Desktop, update the SQL Server connection string if needed, and refresh data.

---

Note:- To know more about this project open file 'Customer_Segmentation_RFM_ROI_Simulator_Case_Study'.

## 👤 Author

**Nishant Kapoor**\
*Data Analyst | Python • SQL Server • Power BI*\
LinkedIn - https://www.linkedin.com/in/nishant-kapoor-244903321/
