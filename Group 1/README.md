# Assessing the added value of the CMS National Provider Directory
INFO-I 501, Group 1. December 2026 Indianapolis pilot.

## Reproduce the frozen results
Download or clone this repository. The complete source tree, archived public-directory data, and analysis results are included in **[project_source.zip](project_source.zip)**. Either extract this archive or run the root launcher, which extracts the bundled source tree automatically when needed. From the project root (Python 3.12 recommended), run:

```sh
python -m pip install -r requirements.txt
python main.py
```

`main.py` runs the archived-data audit, MySQL snapshot generator, statistical and ML analysis, independent-review reconciliation, active-learning feasibility check, offline dashboard generator, and patient-facing research prototype generator in order. It uses the frozen public-directory data included in `originals/` rather than making new network calls. You may also run each script individually as described below. Open **I501_Directory_Audit_Dashboard.html** locally in a browser for a no-server, interactive demonstration. The dashboard reports frozen results, compares held-out predictions at different thresholds, includes pooled out-of-fold ROC curves (different from mean-fold AUC), and maps methods to course concepts. It contains no provider identifiers in the interactive prediction data. Read **[COURSE_CONCEPTS.md](COURSE_CONCEPTS.md)** for the concept-to-code map.

### Interactive demonstrations

- **[Directory_Explorer.html](Directory_Explorer.html)**: Patient-facing research prototype; download and open it locally to search the frozen directory snapshot by physician name, specialty, or ZIP code and see which sources list each building. It distinguishes supported, unresolved, and not-reviewed pairs. Not a live directory or medical recommendation; always confirm directly with the practice.
- **[I501_Directory_Audit_Dashboard.html](I501_Directory_Audit_Dashboard.html)**: Analysis dashboard with cohort coverage, paired statistics, lookup-yield models, and verification limitations. Download and open locally.
- **[Directory_Audit_Demo.ipynb](Directory_Audit_Demo.ipynb)**: Executed notebook demonstrating the analytical workflow.


The audit, snapshot, and reconciliation scripts use only the Python standard library. The learning-curve script reports insufficient confirmed classes. The first pass identified 13 supported pairs, 47 unresolved and zero confirmed incorrect pairs; the combined screen after independent review identifies 14 supported pairs, 46 unresolved and zero confirmed incorrect. The site-validity model cannot be evaluated; the separate lookup-yield models can.

## Project files
- `originals/Intro Data/` contains the original collectors, CSVs and archived JSON. The frozen pilot and 50-person availability exercise are different runs.
- `originals/Provider Directory Analysis.sql` preserves the original MySQL script (portable example path). Its import paths and column order refer to an earlier export. Use the corrected queries and named-field import for the frozen data.
- `data/mysql8_snapshot.sql` contains complete schema, data and six queries for MySQL 8. Select an empty project database in Workbench, then run the script. An existing table produces an error. Use a new empty schema for a retry. Never import it over tables containing work. No global setting changes or LOCAL INFILE access required. The offline reproduction exercised the six analytical queries through SQLite with a REGEXP_REPLACE adapter. A group member reported completing all six MySQL queries; the frozen offline output remains the reference for numerical reproduction.
- `analysis/audit.py` reconstructs the exact NPI sample from raw search responses, checks taxonomy, credentials, raw log links and row relationships, and regenerates matching and review tables. It does not make network calls.
- `results/` contains one CSV per analytic query plus candidate-site inventories and the fixed 60-physician sample. The two site inventories retain all source combinations.
- `data/verification.csv` is the AI-assisted first-pass evidence log. Positive rows have practice-site URLs. Unresolved rows include a search lead where available; these leads do not establish a match.
- `data/independent_review.csv` preserves the original blank worksheet. The unchanged completed reviewer CSVs are in `data/reviews/`; the separate adjudication decisions document the strict practice-source rule.
- `results/independent_review_comparison.csv` compares all 12 cases, preserving each reviewer response. `results/independent_review_summary.json` contains the 2×2 agreement table, raw agreement (7/12 = 58.3%), Cohen’s kappa (0.286) and stratum totals. `data/verification_reconciled.csv` carries the two corroborated cases and ten unresolved double-reviewed cases forward into the complete 60-case screen (other 48 retain first-pass labels). No unverified case is coded incorrect.
- Presentation and private course-preparation materials are kept outside this public repository package.

## Outcome definitions
| Variable | Unit and interpretation |
|---|---|
| npi | Ten-digit physician identifier, kept as text |
| primary_taxonomy_code | Eligible only for 207Q00000X (family medicine), 207R00000X (internal medicine), 208000000X (pediatrics), 207V00000X (OB-GYN) |
| source | NPPES, CMS or Humana for a location row; source endpoint for requests |
| listed | Positive source-specific role or practitioner lookup; cohort denominator 200 |
| providers_with_street | Distinct NPIs with a nonblank street in the directory |
| source_status | Collector classification for found with address, listed without address, not found or request error |
| physician–building pair | NPI, normalized street line 1, city, state and ZIP5. Suite-level individuality is outside this definition |
| CMS only | A pair present in CMS and absent from both other sources under the same key |
| comparable / matched | Physicians with usable fields on both sides / physicians with at least one matching NPPES record |
| outside_indiana_rows | Location rows with a nonblank state outside IN, divided by rows with a known state |
| label | Confirmed correct requires a source linking physician to sampled building. Confirmed incorrect needs affirmative contrary evidence. Unverified stays out of model fitting |
| second_review | Systematic one-in-five selection within the two strata, for 12 blind reviews |

## Interpretation and scope
Practical matching found 471 local physician–building pairs, including 319 CMS-only pairs from 111 physicians. The NPPES and Humana union contained 152 pairs. Suite removal can merge different offices. Spelling variants can split one site. Requiring city = INDIANAPOLIS and state = IN excludes suburbs. The 30/30 review design samples one site per person and does not estimate population accuracy. One of the supported practice pages belongs to CenterWell, which is affiliated with Humana.

The collection script clears its own output directory before a new live pull. To preserve the archived snapshot, use a separate copy for live collection. The historical collector docstring mentions subspecialties; the executed eligibility code and archived sample use four exact primary taxonomy codes.

## Course analysis and demonstration
Install the pinned dependencies using `python -m pip install -r requirements.txt`, then run `python analysis/audit.py` and `python analysis/course_analysis.py`. Open **Directory_Audit_Demo.ipynb** from the project root for an executed walkthrough. If needed, install Jupyter separately with **python -m pip install notebook**. The notebook includes executed cells; **python main.py** does not require Jupyter. The optional live collectors require requests (install separately); do not run them over frozen data. To rebuild just the dashboard after generating the results, run **python analysis/build_dashboard.py**. The report and slides use the corresponding CSV, statistics JSON, and figure in `results/course_analysis/`.

| INFO-I 501 material | Application in the audit |
|---|---|
| Weeks 1–2, relational data and SQL | Link physician and location tables by NPI and count distinct physicians with usable fields |
| Weeks 3–8, Python and data structures | Functions normalize addresses, a tuple identifies each physician–building pair, and a dictionary of sets preserves source membership |
| Weeks 9–10, plotting | Paired coverage chart and grouped frequency plot of incremental addresses |
| Weeks 11–13, sampling, conditional probability and hypothesis testing | Seeded physician sampling, Monte Carlo bootstrap interval, conditional coverage and exact paired McNemar test |
| Weeks 14–15, supervised learning | Logistic regression and a shallow decision tree compared with a majority baseline using held-out physicians, ROC AUC, precision, recall, F1 and a confusion matrix |

The new classifier predicts a lookup outcome derived from directory records. The proposed active-learning classifier predicts site validity and still needs independently confirmed negative labels. Keep these goals separate. For the paired test see [statsmodels McNemar test documentation](https://www.statsmodels.org/stable/generated/statsmodels.stats.contingency_tables.mcnemar.html).

## Independent-review interpretation
Reviewer A reported 8/12 verified and Reviewer B 3/12. Both reported verified for three cases and unverified for four; five were verified by Reviewer A alone. Reconciliation uses official practice/health-system evidence rather than majority voting: two cases corroborated, ten unresolved. One previously corroborated pair was retained and one new multisource pair was added. A current appointment at the address is not guaranteed. The selected cases do not establish population accuracy; the absence of website evidence is not a confirmed error.

## Group contributions (for team confirmation)
Pavani Kaki supplied the collection scripts, archived directory data and independent review. Imaan Ali supplied the original SQL analysis and independent review and reported executing the six corrected MySQL queries. Abdul Muqeeth coordinated the integrated snapshot, analysis, reconciliation, presentation and report. The integrated draft contains AI-assisted evidence screening and drafting; the team should confirm the final evidence decisions and contribution statement before submission.

## Public repository review
This package contains archived public provider-directory records, the analysis code and scholarly verification decisions. The reviewer identities were replaced with A/B identifiers for the public copy, and a personal local file path in the historical SQL script was removed. It excludes the slides, report, viva notes and private group messages. The public package does not include private group messages or course submissions. The independent review remains a small pilot; the data are not a live clinical directory.
