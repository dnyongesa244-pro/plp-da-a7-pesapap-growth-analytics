# PesaPap Growth Memo

**To:** Growth & Product Leadership  
**From:** Data Analytics Team  
**Date:** December 10, 2026  
**Subject:** H1 transaction performance and experiment results

## Result

From January 15 to June 13, 2026, PesaPap recorded **12,000 transactions** and **KES 15,979,309** in transaction value, with **KES 1,331.61 AOV**. Search contributed the largest channel value share (**26.78%**); Agent had the highest AOV (**KES 1,354.66**). Group B converted **215/1,557 users (13.81%)**, versus **151/1,443 (10.46%)** for Group A: a **3.34 percentage-point** increase and **31.96% relative lift**. The 95% confidence interval for the conversion-rate difference is **1.01 to 5.67 percentage points**. A chi-square test found an association between assignment and conversion (**χ² = 7.51, df = 1, p = 0.0061**).

## Impact

If the observed conversion difference generalizes, it represents about **100 additional conversions per 3,000 users**. Search is the strongest candidate for volume-focused acquisition; Agent is a candidate when prioritizing average transaction value. Cohort activity declines after signup, so acquisition gains should be paired with retention work.

## Recommendation

Prioritize measured acquisition tests in Search and Agent. Do **not** roll out Group B unconditionally: run a controlled pilot that measures incremental margin and treatment cost, and monitor repeat transactions after signup. Confirm the conversion effect in a balanced, adequately powered follow-up experiment before scaling.

## Caveats

The experiment groups are imbalanced (**1,443 A; 1,557 B**); a 50/50 balance test gives **p = 0.0374**, warranting caution about allocation and interpretation. The synthetic dataset contains no treatment description, delivery, cost, or margin fields, so the treatment mechanism and profitability cannot be verified. **3,737 transactions (KES 5,022,531)** predate the associated users' signup dates; they are included in gross transaction totals but excluded from post-signup cohort activity. The data begins January 15 and ends June 13, so boundary-month retention cells and June month-over-month revenue are incomplete.
