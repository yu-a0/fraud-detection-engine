# SQL Fraud Detection & Risk Scoring Engine

### Project Overview
A multi-layered fraud detection system built in SQL to identify high-risk banking transactions. The engine combines geospatial "Impossible Travel" logic with statistical "Spending Outliers" to generate a weighted risk score for every transaction.

---

### Project Roadmap
This project was executed in five distinct phases to move from raw data to actionable insights:

1.  **Phase 1: Data Architecture & Ingestion**
    * Designed the base `transactions` table with geospatial (lat/long) and temporal (timestamp) attributes.
    * Populated the environment with synthetic transaction data including legitimate activity and "poisoned" fraud samples.

2.  **Phase 2: Geospatial Velocity Engine**
    * Implemented `LAG()` window functions to calculate the distance and time elapsed between consecutive user swipes.
    * Developed the "Impossible Travel" logic to flag transactions moving faster than a commercial jet (15 km/min).

3.  **Phase 3: Behavioral Statistical Profiling**
    * Established per-user spending baselines (Mean and Standard Deviation) using window functions.
    * Applied Z-Score analysis to identify spending spikes that are statistically significant deviations from a user's normal habits.

4.  **Phase 4: Risk Heuristics & Scoring**
    * Developed a weighted scoring engine to assign points (50, 40, or 20) based on alert confidence and severity.
    * Aggregated multiple flags into a `fraud_risk` master view to prioritize high-confidence threats (90+ points).

5.  **Phase 5: Analytical Dashboarding**
    * Created a Python-based reporting layer using `Pandas` and `Seaborn`.
    * Generated visual distribution charts and risk scatter plots to differentiate "Soft Flags" from critical fraud clusters.

---

### The Detection Logic

#### 1. Velocity Analysis (Impossible Travel)
* **Method:** Used `LAG()` window functions to compare the distance and time between consecutive swipes for a single user.
* **Threshold:** Flags any transaction where the required travel speed exceeds 15 km/minute (the speed of a commercial jet).

#### 2. Behavioral Outliers (Z-Score)
* **Method:** Calculated the historical Mean ($\mu$) and Standard Deviation ($\sigma$) for each user's spending.
* **Threshold:** Transactions exceeding a Z-score of 2 or a "Spike Factor" of 3x the user's average are flagged.

#### 3. Weighted Risk Scoring
Points are assigned based on alert severity:
* **Impossible Travel:** 50 pts
* **High Z-Score (>3):** 40 pts
* **Standard Outlier:** 20 pts

### Visualizing the Results
The project includes a Python dashboard (`risk_dashboard.py`) that uses **Seaborn** to visualize the risk clusters. The most dangerous transactions are easily identified as high-score/high-amount outliers.

### Graphs

![Fraud Alert Frequency](chart_1_user_breakdown.png)

![Fraud Analysis](chart_2_risk_scatter.png)