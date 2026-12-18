# INFO I501 Group 3 Project

## Project information

**Topic:** Interpretable Machine Learning for Self-Reported Diabetes Status Classification Among Adults Aged 45-64

**Team members:**

- Most Tajmary Mahfuz
- Mofeoluwa Adekanye
- Naga Jaya Nanda Sreekar Siddarushi
- Sampada Bhatnagar

### Introduction

Diabetes is a major public health concern, and identifying people who may benefit from screening can support prevention and care. The Centers for Disease Control and Prevention (CDC) estimated that 34.2 million people in the United States had diabetes in 2018. Among adults with diabetes, 21.4% were unaware of their condition or did not report it (CDC, 2020). Previous research has examined demographic, behavioral, and health-related factors, including age, BMI, high blood pressure, high cholesterol, physical activity, and smoking, in relation to diabetes status (Ismail et al., 2021). Our project used the publicly available BRFSS 2015 diabetes health indicators dataset to study a sample of 2,000 adults aged 45-64. We compared Logistic Regression and Random Forest in classifying self-reported diabetes status. The outcome classes were no diabetes and prediabetes/diabetes. We also examined the Logistic Regression coefficients and Random Forest feature importance to interpret how the selected predictors contributed to each model's predictions. Other studies have applied explainable machine learning to diabetes prediction (Pang, 2025; Majyambere et al., 2026).

### Research Question

Which model, Logistic Regression or Random Forest, performed better at classifying self-reported diabetes status among adults aged 45-64 using selected demographic, behavioral, and health-related indicators?

### Purpose

The purpose of this project was to apply concepts covered in INFO I501 to a healthcare dataset. We used SQL to store, organize, query, and extract the data. We used Python to check and prepare the data, conduct exploratory analysis and descriptive statistics, create visualizations, develop the models, and evaluate their performance. We compared Logistic Regression and Random Forest using the same eight predictors and the same stratified train-test split. We also examined model coefficients and feature importance to understand which predictors contributed to the models' classifications.

### References cited above

- Centers for Disease Control and Prevention. (2020). *National diabetes statistics report, 2020*. U.S. Department of Health and Human Services. https://stacks.cdc.gov/view/cdc/85309
- Ismail, L., Materwala, H., & Al Kaabi, J. (2021). Association of risk factors with type 2 diabetes: A systematic review. *Computational and Structural Biotechnology Journal, 19*, 1759-1785. https://doi.org/10.1016/j.csbj.2021.03.003
- Majyambere, S., Lindgren, T., Twizere, C., & Ntakirutimana, I. (2026). Early type 2 diabetes risk prediction using explainable machine learning in a two-stage approach. *Frontiers in Digital Health, 8*, Article 1743619. https://doi.org/10.3389/fdgth.2026.1743619
- Pang, K. (2025). A comparative study of explainable machine learning models with Shapley values for diabetes prediction. *Healthcare Analytics, 7*, Article 100390. https://doi.org/10.1016/j.health.2025.100390
- Teboul, A. (n.d.). *Diabetes health indicators dataset* [Data set]. Kaggle. https://www.kaggle.com/datasets/alexteboul/diabetes-health-indicators-dataset

## Project files

| File | What it contains |
| --- | --- |
| `Group3_INFO_I501_Machine_Learning.ipynb` | Our machine-learning workflow, for Logistic Regression and Random Forest models, and test-set comparison. |
| `I501_Group3_Mo_Matplotlib_Visualizations.ipynb` | Visualizations of the diabetes dataset and our selected sample. |
| `I501_Group3_Sid_Python_notebook.ipynb` | Python steps for importing, sampling, checking, and analyzing the data alongside the SQL workflow. |
| `I501_Group3_Sid_SQL.sql` | SQL statements for setting up tables, preparing the study population, and checking and analyzing the data. Run the sections in order. |
| `I501_Group3_Sid_SQL_Logbook.docx` | Entire logbook for the SQL and Sampling Python work. |
| `INFO 501 Group 3 Presentation.pptx` | Project presentation. |
| `Literature_Review_Group_3.docx` | Literature review for the project. |

## Data files

Our source is Alex Teboul's **Diabetes Health Indicators Dataset** on Kaggle, based on the CDC's 2015 Behavioral Risk Factor Surveillance System (BRFSS) data. Download the [`diabetes_binary_5050split_health_indicators_BRFSS2015.csv` file from Kaggle](https://www.kaggle.com/datasets/alexteboul/diabetes-health-indicators-dataset/data?select=diabetes_binary_5050split_health_indicators_BRFSS2015.csv) and place it in the project folder. This is the balanced version of the dataset used in our sampling workflow.

After completing Step 8.1 in SQL, export the `v_analytic_sample` view as a CSV file named `I501_Group3_2000_records_8_predictors.csv` and save it in the project folder before running the visualization `I501_Group3_Mo_Matplotlib_Visualizations.ipynb` and machine-learning notebooks `Group3_INFO_I501_Machine_Learning.ipynb`.

## Set up Python

Use Python 3. Install JupyterLab and the Python libraries used in the notebooks:

```bash
python -m pip install jupyterlab pandas numpy matplotlib scipy scikit-learn mysqlclient
```

We used **JupyterLab 4.4.5** for the notebooks. Check the installed version with:

```bash
jupyter lab --version
```

From the project folder, start JupyterLab:

```bash
jupyter lab
```

Open the notebooks in JupyterLab and run their cells in order.

## Run the SQL and sampling workflow

The SQL script uses the group’s MySQL-compatible course database. In phpMyAdmin, select the Group 3 database and run the SQL sections in order. When the script indicates, complete the matching steps in `I501_Group3_Sid_Python_notebook.ipynb` before continuing. Connect using your own database credentials.

## Suggested order

1. Download the source CSV and install the Python libraries.
2. Follow the SQL script and Python notebook to import, check, and sample the data.
3. Place the prepared 2,000-record, eight-predictor CSV in the project folder.
4. Run the visualization notebook and then the machine-learning notebook.
5. Read the literature review, SQL logbook, and presentation as informative documents to know more about the project.
