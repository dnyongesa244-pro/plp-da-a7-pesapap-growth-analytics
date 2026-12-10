# PesaPap Growth & Experimentation Memo

**To:** Growth & Product Leadership

**From:** Data Analytics Team

**Date:** December 10, 2026

**Subject:** H1 2026 Transaction Performance, A/B Experiment Lift & Retention Findings

## 1. Result

* **Half-Year Baseline (`2026-01-15` to `2026-06-13`):** PesaPap recorded **12,000** transactions totaling **KES 15,979,309.00** in gross transaction value, with an overall Average Order Value (AOV) of **KES 1,331.61**. Monthly revenue grew steadily from January (**KES 1,733,121.00**) to a peak in May (**KES 3,365,002.00**) before dropping **-57.61%** in June (**KES 1,426,509.00**) due to partial-month data capture through June 13.

* **Channel Share & Value:** Among the **3,000** registered users, **Search** leads total transaction value (**KES 4,279,089.00**, **26.78%** share across **3,192** orders), while **Agent** generates the highest AOV (**KES 1,354.66**, **24.75%** value share), followed by **Social** (**24.57%**) and **Referral** (**23.90%**).

* **A/B Experiment Lift:** Group B converted at **13.81%** (**215 / 1,557** users) compared to **10.46%** in Group A (**151 / 1,443** users)—an absolute gain of **+3.34 percentage points** (**31.96%** relative lift). A chi-square test of independence confirms a statistically significant association between group assignment and conversion ($\chi^2 = 7.51$, $df = 1$, $p = 0.0061$).

* **Cohort Retention:** Across completed cohort months, active user counts decline steadily after the signup month (`cohort_index = 0`), showing moderate early engagement that tapers off over subsequent months.

## 2. Impact

* **Acquisition Efficiency:** Concentrating top-of-funnel spend on **Search** captures the highest overall volume and revenue share, while **Agent** acquisition yields higher-ticket transactions per order.

* **Conversion Upside:** Scaling the Group B treatment across the broader user base has the potential to lift user conversion by roughly **32%**, translating into \~**100 additional converted users** per 3,000 signups if the observed lift holds at scale.

* **Retention Drag:** Because repeat usage decays after Month 0, acquisition and conversion gains risk leaking value unless paired with post-signup reactivation across core payment products (`Send Money`, `Airtime`, `Bill Pay`, and `Merchant Pay`).

## 3. Recommendation

1. **Prioritize Search & Agent Acquisition First:** Allocate primary growth budget to **Search** to maximize total transaction volume, and pair **Agent** onboarding with high-value transaction incentives to protect AOV.

2. **Run a Controlled Pilot Before Full Rollout of Group B:** Do not roll out Group B unconditionally yet. Launch a time-bound, unit-economics pilot to measure net margin per converted user after accounting for treatment/subsidy costs.

3. **Target Month-1 Lifecycle Nudges:** Introduce automated Month-1 retention prompts (e.g., bill-pay reminders or airtime cashback) to flatten the drop-off observed after `cohort_index = 0`.

## 4. Caveats

* **No Delivery or Cost Fields in `pesapap.db`:** Although the experiment prompt frames Group B around "free delivery," the underlying schema (`users`, `transactions`, `experiment`) tracks digital payment products (`Send Money`, `Airtime`, `Bill Pay`, `Merchant Pay`) and contains no delivery columns or cost/margin data. Profitability cannot be verified from this database alone.

* **Signup-Date Data Validation & Cohort Filtering:** Transactions dated prior to a user's recorded `signup_date` (`txn_date < signup_date`) were audited and excluded from cohort retention (`cohort_index >= 0`) so post-signup retention metrics are not distorted by pre-signup anomalies, while remaining accounted for in gross half-year transaction totals.

* **Partial Calendar Coverage:** Transaction dates span `2026-01-15` to `2026-06-13`; June's **-57.61%** MoM decline and the latest cohort cells reflect incomplete month windows rather than a true collapse in demand.

* **Unit Assumption:** `transactions` has no quantity column, so `units_sold` assumes one unit per transaction record (`COUNT(txn_id)`).