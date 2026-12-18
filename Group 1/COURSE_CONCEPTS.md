# INFO-I 501 Group 1 | Concepts, evidence and demonstration

## Research outcome
CMS added 319 candidate local physician–building pairs to the 152 found in NPPES and Humana. Independent evidence corroborated 0/30 sampled CMS-only and 14/30 multisource pairs; no pair was confirmed incorrect. Therefore coverage increased, but true address validity remains unknown.

## Concept-to-evidence map

| Course concept | What we actually implemented | Where to show it |
|---|---|---|
| REST APIs, FHIR, JSON and data extraction | Retrieve NPPES provider records, CMS roles/locations and Humana practitioner/role/location information; record request success and archive raw JSON. | Slides 3, 4, 16; original collectors; dashboard workflow and API table |
| Structured relational data | One provider can have multiple location rows; NPI is the join key; provider, location and request-log tables, including source. | Slides 3, 15; MySQL 8 snapshot; queries.sql |
| SQL | Filter usable streets, group by source, distinct physician counts, match records and calculate denominators. | Slides 4, 6, 15; six result tables; SQL snapshot |
| Python fundamentals | Variables, loops, conditionals and functions for data acquisition, validation, repeated analysis. | audit.py, original scripts; executed notebook |
| Regex, tuples, sets and dictionaries | Normalize address tokens, strip suite markers, form NPI/street/city/state/ZIP5 keys; store a set of sources per key. | Slides 7, 13, 14; audit.py |
| Sampling | Seed 42; 200 from eligible 1,531; eligible primary specialties and MD/DO; stratified 30/30 one-site-per-person review; selected 12 for double review. | Slides 3, 9, 13 |
| Descriptive statistics | Coverage counts, percentages, mean 1.595, median 1, maximum 11, distribution plot. | Slides 4–8; dashboard |
| Conditional probability | CMS street availability conditional on Humana street present (90/99) or absent (53/101). | Notebook; dashboard paired source counts |
| Bootstrap and statistical inference | 10,000 paired physician bootstrap samples; 95% interval +15–29 pp; exact McNemar p=1.05e-8 for matched physician coverage. | Slide 5 and speaker notes; dashboard |
| Reliability | Independent review; 7/12 raw agreement; Cohen's kappa 0.286; reconcile evidence using strict practice-site linkage. | Slides 9, 19; dashboard |
| Supervised ML | Logistic regression (C=1), depth-2 tree (min leaf 10), majority baseline; four pre-CMS predictors, one binary lookup-yield target; 5-fold stratified CV with seed 42. | Slides 11, 18; notebook and dashboard |
| Classification metrics | Accuracy, precision, recall, F1, confusion matrix, mean-fold ROC AUC; supplemental pooled ROC curves and threshold experiment. | Slides 11, 18; dashboard |
| Active learning | Proposed uncertainty, random and fewest-sources policies; independently confirmed label feasibility check. No claim of review savings or validity performance. | Slide 10; learning_curve.py |
| Reproducibility | Frozen input, preserved raw records, corrected queries, pinned packages, main.py, executed notebook, regenerable results and dashboard. | Slide 17, README, run main.py |

## Libraries to name aloud

- requests, json, csv: retrieve and parse APIs, archive data, create tabular extracts.
- re, random, collections, sqlite3: normalization, deterministic sampling, source-membership data structures and SQL verification.
- pandas, numpy: feature construction, tabulation, numeric operations and bootstrap.
- scipy: exact binomial test implementing paired McNemar.
- matplotlib: coverage, site gain distribution and ROC curve plots.
- scikit-learn: baseline, logistic regression, decision tree, stratified CV, probabilities and metrics.
- MySQL 8: original/revised relational analysis; the frozen offline results are checked using SQLite.

## Direct reproduction
1. Extract the package, enter its top-level project folder, install requirements.
2. Run python main.py. Frozen audit, SQL snapshot, statistics, ML, reconciliation, feasibility check and dashboard generation should finish offline.
3. Open I501_Directory_Audit_Dashboard.html in a browser. It uses saved held-out predictions, not a deployed model. Adjust the decision threshold and return to 0.50 for the values reported in the deck.
4. Open Directory_Audit_Demo.ipynb for the executed programming demonstration. Install notebook separately if you want to rerun it.
5. Use an empty MySQL 8 database and the supplied snapshot to reproduce the original six SQL measures.

## Key limitations
- This is a cross-sectional local audit, not a national estimate or longitudinal study.
- NPPES is a reference, not an independently confirmed gold standard; successful API requests do not ensure complete records.
- Matching creates potential leads, not verified clinical sites. Exact versus practical matching can split/merge locations.
- Stratified verification does not estimate directory-wide accuracy.
- No independently confirmed negative validity examples: active-learning metrics cannot be estimated.
- Lookup-yield prediction is exploratory internal validation and not site validity or proof of time savings.
