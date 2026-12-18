# INFO-I501: BRFSS Stroke Analysis

## Project Title
Factors Associated with Reported Stroke History:
A Comparative Machine-Learning Analysis Using BRFSS Data

## Project Overview
This project uses data derived from the 2015 Behavioral Risk Factor Surveillance System (BRFSS) to examine relationships between clinical, lifestyle, demographic, socioeconomic, and healthcare-access factors and self-reported stroke history.

The dataset contains 253,680 respondents and 14 selected variables, including 13 predictors and one outcome variable. Of these respondents, 10,292 reported a history of stroke (approximately 4.1%).

The study uses statistical analysis and machine-learning classification models to identify factors associated with reported stroke history and compare different approaches to classifying stroke status.

The project focuses on reported prior stroke history, not predicting future strokes.

## Research Objectives
1. Identify variables most strongly associated with reported stroke history.
2. Compare the classification performance of traditional clinical and lifestyle factors with demographic, socioeconomic, and healthcare-access factors.
3. Determine whether combining predictor groups improves classification performance.
4. Explore how the findings may inform population-level understanding of stroke and future prevention efforts.

## Research Hypotheses
The study proposes two hypotheses:

1. Clinical and lifestyle factors will have stronger associations with reported stroke history than demographic, socioeconomic, and healthcare-access factors.
2. Combining all selected predictor groups will improve classification performance compared with using either group independently.

These hypotheses were evaluated through statistical analysis and machine-learning comparisons.

## Dataset
- **Source:** 2015 BRFSS-derived dataset
- **Original survey:** Centers for Disease Control and Prevention (CDC)
- **Dataset provider:** Alex Teboul, Kaggle
- **Records:** 253,680
- **Selected variables:** 14
- **Dependent variable:** Stroke (0 = no reported history, 1 = reported history)

### Predictor Categories

**Clinical Factors**
- High blood pressure
- High cholesterol
- Body mass index (BMI)
- Heart disease or heart attack
- Diabetes

**Lifestyle Factors**
- Smoking history
- Physical activity

**Demographic Factors**
- Sex
- Age

**Socioeconomic Factors**
- Education
- Income

**Healthcare-Access Factors**
- Healthcare coverage
- Inability to see a doctor because of cost

### Dataset Source
https://www.kaggle.com/datasets/alexteboul/diabetes-health-indicators-dataset

## Research Methods
This project uses a quantitative, cross-sectional research design involving secondary analysis of an existing dataset.

### Data Cleaning and Preparation
The dataset is examined for missing values, duplicate records, inconsistent values, and potential outliers.

Selected variables are prepared for statistical analysis and machine-learning classification.

The team uses a common cleaned dataset to maintain consistency across analyses.

### Descriptive Statistics
Descriptive statistics and visualizations summarize the characteristics of the study population.

These analyses include:
- Frequency distributions
- Percentages
- Health and demographic characteristics
- Stroke-history prevalence
- Comparisons across variable categories

### Statistical and Association Analysis
Chi-square testing is used to examine associations between categorical variables and reported stroke history.

BMI is categorized for association analysis, while its original numerical values are preserved for machine-learning analysis.

These analyses help identify variables associated with the outcome.

### Machine-Learning Models
Three classification algorithms are included in the project:

1. Logistic Regression
2. Decision Tree
3. Random Forest

The Logistic Regression analysis compared three predictor sets:
- Seven clinical and lifestyle predictors
- Six demographic, socioeconomic, and healthcare-access predictors
- All 13 predictors combined

Decision Tree and Random Forest were also used as classification approaches. The models were evaluated using their reported performance metrics, with attention to class imbalance.

### Model Evaluation
Performance is evaluated using:
- Accuracy
- Precision
- Recall (sensitivity)
- F1-score
- Confusion matrices

Because reported stroke history represents approximately 4.1% of the dataset, class imbalance is an important consideration.

Class weighting, undersampling, and oversampling are investigated to improve the identification of respondents reporting stroke history.

## Data Cleansing and Validation

The data cleansing process was performed using Python, Pandas, and MySQL to ensure data quality and prepare a consistent dataset for the team's statistical and machine-learning analyses.

The original BRFSS-derived dataset contained 253,680 records and 22 variables. The raw dataset was uploaded to the team's MySQL database and retrieved into a Pandas DataFrame for further examination.

### Data Quality Assessment

The following steps were performed:

- Verified the number of records and variables.
- Examined missing values and data types.
- Identified identical records.
- Reviewed unique values and variable ranges.
- Examined potential BMI outliers.
- Selected 13 predictors and one outcome variable.
- Validated the final dataset and stroke outcome distribution.

### Data Cleansing Results

| Quality Measure | Result |
|---|---:|
| Original records | 253,680 |
| Original variables | 22 |
| Missing values | 0 |
| Identical rows identified | 24,206 |
| Percentage of identical rows | 9.54% |
| Minimum BMI | 12 |
| Maximum BMI | 98 |
| Mean BMI | 28.38 |
| Final selected variables | 14 |
| Final records | 253,680 |

### Duplicate Assessment

A total of 24,206 identical rows were identified in the original dataset.

These records were retained because the dataset contains survey responses without unique respondent identifiers. Different respondents may have identical recorded health, lifestyle, and demographic characteristics.

Removing identical records without confirming respondent-level duplication could potentially exclude valid observations and introduce selection bias.

However, it was not possible to independently verify whether all identical records represented different respondents. This remains a limitation of the dataset.

### BMI and Outlier Assessment

BMI values were examined using descriptive statistics and range checks.

The dataset contained 68 observations with BMI values below 15 and 805 observations with BMI values above 60.

These observations were retained because extreme BMI values may represent genuine health characteristics. No independent evidence was available to establish that these values were recording errors.

The original numerical BMI values were preserved for machine-learning analysis.

### Final Dataset Preparation

The original dataset was reduced from 22 variables to 14 variables based on the project's research objectives.

The final dataset contained 253,680 records, 13 predictors, one outcome variable, and no missing values.

| Stroke Outcome | Records | Percentage |
|---|---:|---:|
| No reported stroke history (0) | 243,388 | 95.94% |
| Reported stroke history (1) | 10,292 | 4.06% |
| Total | 253,680 | 100% |

The final cleaned dataset was exported as a CSV file and stored in the team's MySQL database for use across the project.

The complete data cleansing analysis is available in:

`data_cleansing.ipynb`

## Logistic Regression Analysis
The Logistic Regression analysis evaluates the predictive contribution of different factor groups and examines methods for addressing class imbalance.

The initial model demonstrated that high overall accuracy can be misleading when the outcome is uncommon.

Class-weighted models improved the identification of positive stroke-history cases, although this improvement came at the cost of additional false positives and reduced precision.

The analysis compares clinical/lifestyle, demographic/socioeconomic/healthcare-access, and combined predictor groups.

It also examines how different class-balancing approaches affect model performance.

The complete analysis is available in:

`logistic_regression.ipynb`

Logistic Regression results were interpreted alongside the Decision Tree and Random Forest analyses when drawing overall conclusions.

## Decision Tree Analysis

Decision Tree was used as an additional classification approach for reported stroke history. Its development and evaluation are documented in `decision_tree.ipynb`. The results should be considered alongside Logistic Regression and Random Forest, particularly when comparing recall, precision, F1-score, and the effects of class imbalance.

## Random Forest Analysis

Random Forest is an ensemble machine-learning classification algorithm that combines multiple decision trees to improve classification performance (Breiman, 2001).

The Random Forest analysis was performed using all 13 selected predictors to classify respondents based on their reported stroke history.

The model uses random sampling of training observations and random subsets of predictors when constructing decision trees. The final classification is determined by combining the predictions of individual trees.

### Model Development

The cleaned dataset was divided into training and testing datasets using an 80:20 stratified split.

Stratification was used to maintain approximately the same stroke outcome distribution in both datasets.

| Dataset | Records | Percentage |
|---|---:|---:|
| Training dataset | 202,944 | 80% |
| Testing dataset | 50,736 | 20% |
| Total | 253,680 | 100% |

### Model Configuration

The final Random Forest model was developed using the following parameters:

- Number of decision trees: 100
- Maximum tree depth: 10
- Class weight: Balanced
- Random state: 42
- Test size: 20%
- Stratified sampling based on stroke status

Class weighting was applied to address the imbalance between stroke and non-stroke observations.

Maximum tree depth was limited to control model complexity and reduce the potential for overfitting.

### Random Forest Model Performance

The final model was evaluated using accuracy, precision, recall, F1-score, ROC-AUC, average precision, and a confusion matrix.

| Evaluation Metric | Result |
|---|---:|
| Accuracy | 72.38% |
| Precision | 10.07% |
| Recall (Sensitivity) | 73.27% |
| Specificity | 72.35% |
| F1-score | 0.18 |
| ROC-AUC | 0.8050 |
| Average Precision | 0.1564 |

Precision, recall, and F1-score refer to the positive stroke-history class.

The model demonstrated good discrimination between respondents with and without reported stroke history, as indicated by its ROC-AUC score.

However, low precision indicates that many respondents without reported stroke history were incorrectly classified as positive.

### Confusion Matrix

| Actual Outcome | Predicted No Stroke | Predicted Stroke |
|---|---:|---:|
| No reported stroke history | 35,217 | 13,461 |
| Reported stroke history | 550 | 1,508 |

The model correctly identified 1,508 of the 2,058 respondents with reported stroke history in the testing dataset.

Although the model identified approximately 73% of positive cases, it also produced a substantial number of false positives.

These findings demonstrate the importance of evaluating multiple performance metrics rather than relying solely on accuracy when working with imbalanced healthcare datasets.

### Feature Importance Analysis

Feature importance analysis was performed to identify the variables that contributed most to Random Forest classification.

| Predictor | Feature Importance |
|---|---:|
| Heart disease or heart attack | 25.97% |
| Age | 18.63% |
| High blood pressure | 17.24% |
| Income | 13.85% |
| High cholesterol | 6.05% |
| Diabetes | 4.89% |
| BMI | 3.94% |
| Education | 2.73% |
| Physical activity | 2.40% |
| Smoking history | 1.96% |
| Inability to see a doctor because of cost | 0.98% |
| Sex | 0.77% |
| Healthcare coverage | 0.59% |

Heart disease, age, and high blood pressure were the three most influential predictors, accounting for approximately 61.84% of the total model feature importance.

Income also contributed substantially to model classification, highlighting the potential relevance of socioeconomic characteristics alongside clinical factors.

Feature importance represents the contribution of variables to model decisions and does not establish causal relationships.

### Random Forest Key Findings

- The model achieved a recall of 73.27%, identifying a substantial proportion of respondents with reported stroke history.
- ROC-AUC of 0.8050 indicated good discrimination between the two outcome groups.
- Heart disease, age, and high blood pressure were the most influential predictors.
- Income was the fourth most influential predictor, suggesting that socioeconomic factors may also contribute to classification.
- Class imbalance, low precision, and false-positive classifications remained important challenges.
- Further model optimization and independent validation are required before considering practical clinical applications.

The Random Forest results should be interpreted alongside the Logistic Regression, Decision Tree, and statistical association analyses before drawing conclusions regarding the research hypotheses.

The complete Random Forest analysis is available in:

`random_forest.ipynb`

## Tools and Technologies
- Python
- Jupyter Notebook
- Pandas
- NumPy
- Matplotlib
- Scikit-learn
- SQL / phpMyAdmin for dataset storage and management

## Project Files
- `logistic_regression.ipynb` - Logistic Regression analysis using the team's cleaned dataset.
- `data_cleansing.ipynb` - Data quality assessment, duplicate examination, BMI assessment, feature selection, database storage, and final dataset validation.
- `random_forest.ipynb` - Random Forest classification, model evaluation, confusion matrix, ROC curve, precision-recall curve, and feature importance analysis.
- `decision_tree.ipynb` - Decision Tree model development and evaluation.
- `correlation_analysis.ipynb` - Spearman correlation analysis and chi-square testing for independence.
- `descriptive_stats_visualizations.ipynb` - Descriptive statistics, variable distributions, and exploratory data analysis.

## Running the Code

The analyses were developed using Python and Jupyter Notebook. The group used a shared MySQL database to store and retrieve the cleaned BRFSS-derived data. Access to the group's database is not required if a compatible cleaned CSV is available and the notebook data-loading cells are configured to use it.

### Setup and execution

1. Download the `.ipynb` notebooks from this repository.
2. Install Python and Jupyter Notebook and the Python packages required by the notebooks. For the core analysis packages, run:

   ```bash
   pip install jupyter pandas numpy matplotlib scikit-learn
   ```

   Some notebooks may need additional packages or a MySQL driver; review their import statements.
3. Obtain the source BRFSS-derived dataset from the Kaggle link in the **Dataset Source** section.
4. Use `data_cleansing.ipynb` to inspect the source data, select the 13 predictors and stroke-history outcome, and prepare the cleaned dataset. The cleaned dataset should contain 253,680 records and 14 selected variables, as described above.
5. Choose the appropriate data-access method below and update file paths or connection settings in the notebook data-loading cells.
6. Run the descriptive statistics and association notebooks, then the Logistic Regression, Decision Tree, and Random Forest notebooks. Run the cells in each notebook in order.

### Data access: MySQL or CSV

- **Shared MySQL database:** The group used MySQL for data storage and access. Only users with authorized access can connect to that database. Configure the host, database, username, password, and other necessary connection settings locally. Never include credentials or private connection details in this public repository.
- **Local CSV alternative:** Where a notebook supports CSV input, load the cleaned dataset exported from the data-cleansing process. Update the CSV path in that notebook. If a notebook currently loads data only from MySQL, its data-loading cell will need to be adapted to use the local CSV. The cleaned CSV is not listed among the notebook files above; verify that it is available or generate it from the source data before attempting to run the downstream analyses.

The goal is to use the same selected variables and stroke-history outcome regardless of the data-loading method. Changes to loading code may be required; the supplied notebooks are not guaranteed to run unchanged without the original database access or local dataset paths.

### Additional Execution Notes

- Perform data cleansing and validation before running the downstream analyses.
- The Random Forest notebook requires the cleaned dataset with all 14 selected variables (13 predictors plus the stroke outcome). Other notebooks may use subsets or differently prepared versions of these fields, as specified in their code.
- Do not repeatedly execute database insertion cells against existing populated tables, as this could create additional duplicate records. Verify table names and record counts first.
- Never commit credentials, passwords, connection strings containing secrets, or other private information to a public repository.

## Study Limitations
Several limitations should be considered when interpreting the findings:

- BRFSS data are self-reported and may contain recall or reporting bias.
- The dataset represents information collected in 2015.
- The cross-sectional design cannot establish causal relationships.
- The analysis cannot determine whether measured characteristics preceded a stroke.
- The outcome is reported stroke history rather than future stroke occurrence.
- The dataset is highly imbalanced, which may affect model performance.
- Findings may not generalize equally across all populations.
- Identical survey records could not be independently verified because unique respondent identifiers were unavailable.
- Identical predictor profiles may appear in both training and testing datasets, potentially affecting model evaluation.
- Random Forest feature importance does not establish the direction or causal nature of associations.
- Low precision and a substantial number of false positives limit the practical application of the Random Forest model.
- Independent external validation was not performed for the reported Random Forest model.

The models are intended for educational research and population-level analysis, not individual clinical diagnosis or prediction of future strokes.

## Project Deliverables
The final project includes:
- Research proposal
- Python analysis code and Jupyter notebooks
- Statistical analysis and visualizations
- Machine-learning model comparisons
- Written research report
- PowerPoint presentation

## Team Members
**INFO-I501 - Group 6**

- Triveni Annam
- Aniyah Gibson
- Samuel Marthakis
- Anna Thorp

Project development and analysis are collaborative, with individual members contributing to different research and analytical components.

## Course Information
Indiana University Indianapolis

INFO-I501 - Introduction to Informatics

Fall 2026

## References and Data Sources
Centers for Disease Control and Prevention. (2024).
About BRFSS.
https://www.cdc.gov/brfss/about/index.htm

Pickens, C. M., Pierannunzi, C., Garvin, W., & Town, M.
(2018). Surveillance for certain health behaviors and
conditions among states and selected local areas—
Behavioral Risk Factor Surveillance System, United States,
2015. MMWR Surveillance Summaries, 67(9), 1–90.
https://doi.org/10.15585/mmwr.ss6709a1

Teboul, A. (n.d.). Diabetes health indicators dataset
[Data set]. Kaggle.
https://www.kaggle.com/datasets/alexteboul/diabetes-health-indicators-dataset

Breiman, L. (2001). Random forests. *Machine Learning, 45*, 5–32.
https://doi.org/10.1023/A:1010933404324

Pedregosa, F., Varoquaux, G., Gramfort, A., Michel, V., Thirion, B., Grisel, O., Blondel, M., Prettenhofer, P., Weiss, R., Dubourg, V., Vanderplas, J., Passos, A., Cournapeau, D., Brucher, M., Perrot, M., & Duchesnay, É. (2011). Scikit-learn: Machine learning in Python. *Journal of Machine Learning Research, 12*, 2825–2830.
https://jmlr.org/papers/v12/pedregosa11a.html

Saito, T., & Rehmsmeier, M. (2015). The precision-recall plot is more informative than the ROC plot when evaluating binary classifiers on imbalanced datasets. *PLOS ONE, 10*(3), e0118432.
https://doi.org/10.1371/journal.pone.0118432
