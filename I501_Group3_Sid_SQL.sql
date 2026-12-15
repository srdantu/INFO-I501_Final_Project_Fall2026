-- =====================================================================================
-- INFO I501 Fall 2026  |  Group 3  |  Explainable Machine Learning for Diabetes Risk Profiling
-- SQL script: database design, import verification, study population, sampling checks,
--             feature-discovery dataset and SQL analysis
-- Author:   Naga Jaya Nanda Sreekar Siddarushi (Sid)
-- Database: I501_Fall2026_rshirad_group03_db  (phpMyAdmin, MySQL-compatible server)
-- Data:     diabetes_binary_5050split_health_indicators_BRFSS2015.csv (Kaggle, derived from CDC BRFSS 2015)
--
-- HOW TO USE THIS SCRIPT
--   Run the sections in order, in the phpMyAdmin SQL tab with the group database selected.
--   Three steps run in Python (Jupyter notebook), not in SQL. The script marks each one with
--   ">>> PYTHON STEP"; complete that notebook cell before running the next SQL section:
--     Step 2.6  batch import of the 70,692 CSV records into brfss_staging
--     Step 5.4  stratified sampling of 2,000 records (seed 42) from v_cohort_45_64
--     Step 5.6  insertion of the 2,000 sample IDs into study_sample
--   Section numbers match the SQL log (Word document) and the notebook.
-- =====================================================================================


-- -------------------------------------------------------------------------------------
-- OPTIONAL CLEAN-UP (only to rebuild everything from scratch)
-- Removes the objects this script creates, in dependency order. It does NOT touch other
-- tables in the group database. Remove the comment markers only if a full rebuild is intended.
-- -------------------------------------------------------------------------------------
-- DROP VIEW  IF EXISTS v_analytic_sample;
-- DROP VIEW  IF EXISTS v_dataset_b;
-- DROP VIEW  IF EXISTS v_cohort_45_64;
-- DROP TABLE IF EXISTS study_sample;
-- DROP TABLE IF EXISTS brfss_clean;
-- DROP TABLE IF EXISTS brfss_staging;
-- DROP TABLE IF EXISTS lkp_genhlth;
-- DROP TABLE IF EXISTS lkp_age;


-- =====================================================================================
-- STEP 2. DATABASE DESIGN AND IMPORT
-- =====================================================================================

-- 2.1 Age Category Lookup Table -------------------------------------------------------
-- Translates the 13 BRFSS age codes into age bands and flags the study population (45-64).
CREATE TABLE lkp_age (
    age_code  TINYINT NOT NULL PRIMARY KEY,   -- code used in the dataset (1-13)
    age_band  VARCHAR(12) NOT NULL,           -- readable age band, e.g. '45-49'
    in_study  TINYINT NOT NULL DEFAULT 0      -- 1 = band belongs to the study population
);

INSERT INTO lkp_age (age_code, age_band, in_study) VALUES
 (1,'18-24',0), (2,'25-29',0), (3,'30-34',0), (4,'35-39',0), (5,'40-44',0),
 (6,'45-49',1), (7,'50-54',1), (8,'55-59',1), (9,'60-64',1),
 (10,'65-69',0), (11,'70-74',0), (12,'75-79',0), (13,'80+',0);

SELECT * FROM lkp_age;


-- 2.2 General Health Lookup Table -----------------------------------------------------
-- Decodes the 1-5 self-rated general health scale.
CREATE TABLE lkp_genhlth (
    genhlth_code  TINYINT NOT NULL PRIMARY KEY,   -- code used in the dataset (1-5)
    genhlth_label VARCHAR(12) NOT NULL            -- wording of the survey response
);

INSERT INTO lkp_genhlth (genhlth_code, genhlth_label) VALUES
 (1,'Excellent'), (2,'Very good'), (3,'Good'), (4,'Fair'), (5,'Poor');

SELECT * FROM lkp_genhlth;


-- 2.3 Staging Table for the Original Data ---------------------------------------------
-- Holds the CSV values exactly as received; DOUBLE because the CSV stores values as decimals.
CREATE TABLE brfss_staging (
    source_row_id INT NOT NULL PRIMARY KEY,   -- position of the record in the CSV (1 = first data row)
    Diabetes_binary DOUBLE, HighBP DOUBLE, HighChol DOUBLE, CholCheck DOUBLE,
    BMI DOUBLE, Smoker DOUBLE, Stroke DOUBLE, HeartDiseaseorAttack DOUBLE,
    PhysActivity DOUBLE, Fruits DOUBLE, Veggies DOUBLE, HvyAlcoholConsump DOUBLE,
    AnyHealthcare DOUBLE, NoDocbcCost DOUBLE, GenHlth DOUBLE, MentHlth DOUBLE,
    PhysHlth DOUBLE, DiffWalk DOUBLE, Sex DOUBLE, Age DOUBLE, Education DOUBLE,
    Income DOUBLE
);


-- 2.4 Validated (Clean) Table ---------------------------------------------------------
-- Whole-number types, required values, primary key, and foreign keys to the lookup tables.
CREATE TABLE brfss_clean (
    source_row_id        INT NOT NULL PRIMARY KEY,   -- same ID as staging
    Diabetes_binary      TINYINT NOT NULL,           -- 0 = no diabetes, 1 = prediabetes or diabetes
    HighBP               TINYINT NOT NULL,
    HighChol             TINYINT NOT NULL,
    CholCheck            TINYINT NOT NULL,
    BMI                  SMALLINT NOT NULL,          -- measurement (12-98), not a small code
    Smoker               TINYINT NOT NULL,
    Stroke               TINYINT NOT NULL,
    HeartDiseaseorAttack TINYINT NOT NULL,
    PhysActivity         TINYINT NOT NULL,
    Fruits               TINYINT NOT NULL,
    Veggies              TINYINT NOT NULL,
    HvyAlcoholConsump    TINYINT NOT NULL,
    AnyHealthcare        TINYINT NOT NULL,
    NoDocbcCost          TINYINT NOT NULL,
    GenHlth              TINYINT NOT NULL,           -- must match lkp_genhlth
    MentHlth             TINYINT NOT NULL,           -- days of poor mental health (0-30)
    PhysHlth             TINYINT NOT NULL,           -- days of poor physical health (0-30)
    DiffWalk             TINYINT NOT NULL,
    Sex                  TINYINT NOT NULL,
    Age                  TINYINT NOT NULL,           -- must match lkp_age
    Education            TINYINT NOT NULL,
    Income               TINYINT NOT NULL,
    CONSTRAINT fk_age     FOREIGN KEY (Age)     REFERENCES lkp_age(age_code),
    CONSTRAINT fk_genhlth FOREIGN KEY (GenHlth) REFERENCES lkp_genhlth(genhlth_code)
);

-- Index on age and outcome, used by the age filtering and outcome grouping in Steps 4-8
CREATE INDEX idx_age_outcome ON brfss_clean (Age, Diabetes_binary);


-- 2.5 Confirming the Database Structure (expected 13, 5, 0, 0) ------------------------
SELECT 'lkp_age' AS table_name, COUNT(*) AS row_count FROM lkp_age
UNION ALL
SELECT 'lkp_genhlth', COUNT(*) FROM lkp_genhlth
UNION ALL
SELECT 'brfss_staging', COUNT(*) FROM brfss_staging
UNION ALL
SELECT 'brfss_clean', COUNT(*) FROM brfss_clean;


-- >>> PYTHON STEP 2.6: batch import of all 70,692 CSV records into brfss_staging
-- >>> (notebook, parameterized INSERT with %s, commit per 2,000-row batch, rollback on error).
-- >>> Step 2.7 (import count check) also runs in the notebook.


-- =====================================================================================
-- STEP 3. POST-IMPORT VERIFICATION AND PROMOTION
-- =====================================================================================

-- 3.1 Record Count, Record IDs and Outcome Classes ------------------------------------
SELECT COUNT(*)                      AS total_records,    -- expected 70,692
       COUNT(DISTINCT source_row_id) AS distinct_ids,     -- expected 70,692
       MIN(source_row_id)            AS first_id,         -- expected 1
       MAX(source_row_id)            AS last_id           -- expected 70,692
FROM brfss_staging;

SELECT Diabetes_binary                                    AS outcome_class,
       COUNT(*)                                           AS records,         -- expected 35,346 each
       ROUND(100 * COUNT(*) / (SELECT COUNT(*) FROM brfss_staging), 2) AS percent
FROM brfss_staging
GROUP BY Diabetes_binary
ORDER BY Diabetes_binary;


-- 3.2 Missing Values and Value Ranges for All 22 Variables ----------------------------
-- missing = COUNT(*) - COUNT(column); non_whole = values with a fractional part
SELECT 'Diabetes_binary' AS variable, COUNT(*) - COUNT(Diabetes_binary) AS missing, SUM(Diabetes_binary <> FLOOR(Diabetes_binary)) AS non_whole, MIN(Diabetes_binary) AS min_value, MAX(Diabetes_binary) AS max_value FROM brfss_staging
UNION ALL SELECT 'HighBP', COUNT(*) - COUNT(HighBP), SUM(HighBP <> FLOOR(HighBP)), MIN(HighBP), MAX(HighBP) FROM brfss_staging
UNION ALL SELECT 'HighChol', COUNT(*) - COUNT(HighChol), SUM(HighChol <> FLOOR(HighChol)), MIN(HighChol), MAX(HighChol) FROM brfss_staging
UNION ALL SELECT 'CholCheck', COUNT(*) - COUNT(CholCheck), SUM(CholCheck <> FLOOR(CholCheck)), MIN(CholCheck), MAX(CholCheck) FROM brfss_staging
UNION ALL SELECT 'BMI', COUNT(*) - COUNT(BMI), SUM(BMI <> FLOOR(BMI)), MIN(BMI), MAX(BMI) FROM brfss_staging
UNION ALL SELECT 'Smoker', COUNT(*) - COUNT(Smoker), SUM(Smoker <> FLOOR(Smoker)), MIN(Smoker), MAX(Smoker) FROM brfss_staging
UNION ALL SELECT 'Stroke', COUNT(*) - COUNT(Stroke), SUM(Stroke <> FLOOR(Stroke)), MIN(Stroke), MAX(Stroke) FROM brfss_staging
UNION ALL SELECT 'HeartDiseaseorAttack', COUNT(*) - COUNT(HeartDiseaseorAttack), SUM(HeartDiseaseorAttack <> FLOOR(HeartDiseaseorAttack)), MIN(HeartDiseaseorAttack), MAX(HeartDiseaseorAttack) FROM brfss_staging
UNION ALL SELECT 'PhysActivity', COUNT(*) - COUNT(PhysActivity), SUM(PhysActivity <> FLOOR(PhysActivity)), MIN(PhysActivity), MAX(PhysActivity) FROM brfss_staging
UNION ALL SELECT 'Fruits', COUNT(*) - COUNT(Fruits), SUM(Fruits <> FLOOR(Fruits)), MIN(Fruits), MAX(Fruits) FROM brfss_staging
UNION ALL SELECT 'Veggies', COUNT(*) - COUNT(Veggies), SUM(Veggies <> FLOOR(Veggies)), MIN(Veggies), MAX(Veggies) FROM brfss_staging
UNION ALL SELECT 'HvyAlcoholConsump', COUNT(*) - COUNT(HvyAlcoholConsump), SUM(HvyAlcoholConsump <> FLOOR(HvyAlcoholConsump)), MIN(HvyAlcoholConsump), MAX(HvyAlcoholConsump) FROM brfss_staging
UNION ALL SELECT 'AnyHealthcare', COUNT(*) - COUNT(AnyHealthcare), SUM(AnyHealthcare <> FLOOR(AnyHealthcare)), MIN(AnyHealthcare), MAX(AnyHealthcare) FROM brfss_staging
UNION ALL SELECT 'NoDocbcCost', COUNT(*) - COUNT(NoDocbcCost), SUM(NoDocbcCost <> FLOOR(NoDocbcCost)), MIN(NoDocbcCost), MAX(NoDocbcCost) FROM brfss_staging
UNION ALL SELECT 'GenHlth', COUNT(*) - COUNT(GenHlth), SUM(GenHlth <> FLOOR(GenHlth)), MIN(GenHlth), MAX(GenHlth) FROM brfss_staging
UNION ALL SELECT 'MentHlth', COUNT(*) - COUNT(MentHlth), SUM(MentHlth <> FLOOR(MentHlth)), MIN(MentHlth), MAX(MentHlth) FROM brfss_staging
UNION ALL SELECT 'PhysHlth', COUNT(*) - COUNT(PhysHlth), SUM(PhysHlth <> FLOOR(PhysHlth)), MIN(PhysHlth), MAX(PhysHlth) FROM brfss_staging
UNION ALL SELECT 'DiffWalk', COUNT(*) - COUNT(DiffWalk), SUM(DiffWalk <> FLOOR(DiffWalk)), MIN(DiffWalk), MAX(DiffWalk) FROM brfss_staging
UNION ALL SELECT 'Sex', COUNT(*) - COUNT(Sex), SUM(Sex <> FLOOR(Sex)), MIN(Sex), MAX(Sex) FROM brfss_staging
UNION ALL SELECT 'Age', COUNT(*) - COUNT(Age), SUM(Age <> FLOOR(Age)), MIN(Age), MAX(Age) FROM brfss_staging
UNION ALL SELECT 'Education', COUNT(*) - COUNT(Education), SUM(Education <> FLOOR(Education)), MIN(Education), MAX(Education) FROM brfss_staging
UNION ALL SELECT 'Income', COUNT(*) - COUNT(Income), SUM(Income <> FLOOR(Income)), MIN(Income), MAX(Income) FROM brfss_staging;


-- 3.3 Exact Duplicate Rows (all 22 values identical; source_row_id excluded) ---------
SELECT COUNT(*)               AS duplicate_groups,   -- expected 1,168
       SUM(copies)            AS rows_involved,      -- expected 2,803
       SUM(copies) - COUNT(*) AS extra_copies        -- expected 1,635
FROM (
    SELECT COUNT(*) AS copies
    FROM brfss_staging
    GROUP BY Diabetes_binary, HighBP, HighChol, CholCheck, BMI, Smoker, Stroke,
             HeartDiseaseorAttack, PhysActivity, Fruits, Veggies, HvyAlcoholConsump,
             AnyHealthcare, NoDocbcCost, GenHlth, MentHlth, PhysHlth, DiffWalk,
             Sex, Age, Education, Income
    HAVING COUNT(*) > 1
) AS duplicate_groups_table;

SELECT COUNT(*) AS copies, Diabetes_binary, HighBP, HighChol, BMI, GenHlth, Age, Sex, PhysActivity, Smoker
FROM brfss_staging
GROUP BY Diabetes_binary, HighBP, HighChol, CholCheck, BMI, Smoker, Stroke,
         HeartDiseaseorAttack, PhysActivity, Fruits, Veggies, HvyAlcoholConsump,
         AnyHealthcare, NoDocbcCost, GenHlth, MentHlth, PhysHlth, DiffWalk,
         Sex, Age, Education, Income
HAVING COUNT(*) > 1
ORDER BY copies DESC
LIMIT 5;


-- 3.4 Copying the Verified Records into the Clean Table (run once) -------------------
-- Decimal values are stored as whole numbers; 3.2 confirmed none has a fractional part.
INSERT INTO brfss_clean
    (source_row_id, Diabetes_binary, HighBP, HighChol, CholCheck, BMI, Smoker, Stroke,
     HeartDiseaseorAttack, PhysActivity, Fruits, Veggies, HvyAlcoholConsump, AnyHealthcare,
     NoDocbcCost, GenHlth, MentHlth, PhysHlth, DiffWalk, Sex, Age, Education, Income)
SELECT source_row_id, Diabetes_binary, HighBP, HighChol, CholCheck, BMI, Smoker, Stroke,
       HeartDiseaseorAttack, PhysActivity, Fruits, Veggies, HvyAlcoholConsump, AnyHealthcare,
       NoDocbcCost, GenHlth, MentHlth, PhysHlth, DiffWalk, Sex, Age, Education, Income
FROM brfss_staging;

SELECT COUNT(*) AS clean_records FROM brfss_clean;   -- expected 70,692


-- 3.5 Record-Count Reconciliation: CSV vs Staging vs Clean ----------------------------
-- Part 1: counts per stage (CSV figures are the verified Step 1 reference values)
SELECT 'Total records' AS measure,
       70692 AS csv_step1,
       (SELECT COUNT(*) FROM brfss_staging) AS staging,
       (SELECT COUNT(*) FROM brfss_clean)   AS clean
UNION ALL
SELECT 'Outcome 0 (no diabetes)', 35346,
       (SELECT COUNT(*) FROM brfss_staging WHERE Diabetes_binary = 0),
       (SELECT COUNT(*) FROM brfss_clean   WHERE Diabetes_binary = 0)
UNION ALL
SELECT 'Outcome 1 (prediabetes/diabetes)', 35346,
       (SELECT COUNT(*) FROM brfss_staging WHERE Diabetes_binary = 1),
       (SELECT COUNT(*) FROM brfss_clean   WHERE Diabetes_binary = 1);

-- Part 2: staging records missing from clean (expected 0)
SELECT COUNT(*) AS staging_records_missing_from_clean
FROM brfss_staging s
LEFT JOIN brfss_clean c ON c.source_row_id = s.source_row_id
WHERE c.source_row_id IS NULL;

-- Part 3: records where any of the 22 variables differs between staging and clean (expected 0)
SELECT COUNT(*) AS records_with_changed_values
FROM brfss_staging s
JOIN brfss_clean c ON c.source_row_id = s.source_row_id
WHERE s.Diabetes_binary <> c.Diabetes_binary
   OR s.HighBP <> c.HighBP               OR s.HighChol <> c.HighChol
   OR s.CholCheck <> c.CholCheck         OR s.BMI <> c.BMI
   OR s.Smoker <> c.Smoker               OR s.Stroke <> c.Stroke
   OR s.HeartDiseaseorAttack <> c.HeartDiseaseorAttack
   OR s.PhysActivity <> c.PhysActivity   OR s.Fruits <> c.Fruits
   OR s.Veggies <> c.Veggies             OR s.HvyAlcoholConsump <> c.HvyAlcoholConsump
   OR s.AnyHealthcare <> c.AnyHealthcare OR s.NoDocbcCost <> c.NoDocbcCost
   OR s.GenHlth <> c.GenHlth             OR s.MentHlth <> c.MentHlth
   OR s.PhysHlth <> c.PhysHlth           OR s.DiffWalk <> c.DiffWalk
   OR s.Sex <> c.Sex                     OR s.Age <> c.Age
   OR s.Education <> c.Education         OR s.Income <> c.Income;


-- =====================================================================================
-- STEP 4. DEFINE THE STUDY POPULATION (ADULTS AGED 45-64)
-- =====================================================================================

-- 4.1 Record Counts by Age Band -------------------------------------------------------
SELECT a.age_code,
       a.age_band,
       a.in_study,
       COUNT(*) AS records,
       ROUND(100 * COUNT(*) / (SELECT COUNT(*) FROM brfss_clean), 2) AS percent_of_total
FROM brfss_clean c
JOIN lkp_age a ON a.age_code = c.Age
GROUP BY a.age_code, a.age_band, a.in_study
ORDER BY a.age_code;


-- 4.2 Eligible vs Excluded Records by Diabetes Status ---------------------------------
SELECT 'All records' AS population,
       COUNT(*)                   AS records,
       SUM(c.Diabetes_binary = 0) AS no_diabetes,
       SUM(c.Diabetes_binary = 1) AS prediabetes_or_diabetes
FROM brfss_clean c
UNION ALL
SELECT 'Excluded (outside ages 45-64)', COUNT(*), SUM(c.Diabetes_binary = 0), SUM(c.Diabetes_binary = 1)
FROM brfss_clean c
JOIN lkp_age a ON a.age_code = c.Age
WHERE a.in_study = 0
UNION ALL
SELECT 'Eligible (ages 45-64)', COUNT(*), SUM(c.Diabetes_binary = 0), SUM(c.Diabetes_binary = 1)
FROM brfss_clean c
JOIN lkp_age a ON a.age_code = c.Age
WHERE a.in_study = 1;


-- 4.3 Outcome Distribution in the Eligible Cohort -------------------------------------
SELECT c.Diabetes_binary AS outcome_class,
       COUNT(*)          AS records,
       ROUND(100 * COUNT(*) / (SELECT COUNT(*)
                               FROM brfss_clean c2
                               JOIN lkp_age a2 ON a2.age_code = c2.Age
                               WHERE a2.in_study = 1), 2) AS percent_of_cohort
FROM brfss_clean c
JOIN lkp_age a ON a.age_code = c.Age
WHERE a.in_study = 1
GROUP BY c.Diabetes_binary
ORDER BY c.Diabetes_binary;


-- 4.4 Diabetes Share by Age Band within the Cohort ------------------------------------
SELECT a.age_band,
       COUNT(*)                               AS records,
       SUM(c.Diabetes_binary = 0)             AS no_diabetes,
       SUM(c.Diabetes_binary = 1)             AS prediabetes_or_diabetes,
       ROUND(100 * AVG(c.Diabetes_binary), 2) AS percent_with_diabetes
FROM brfss_clean c
JOIN lkp_age a ON a.age_code = c.Age
WHERE a.in_study = 1
GROUP BY a.age_code, a.age_band
ORDER BY a.age_code;


-- 4.5 Cohort View for Steps 5-8 -------------------------------------------------------
CREATE OR REPLACE VIEW v_cohort_45_64 AS
SELECT c.*
FROM brfss_clean c
JOIN lkp_age a ON a.age_code = c.Age
WHERE a.in_study = 1;

SELECT COUNT(*)                 AS cohort_records,          -- expected 30,235
       SUM(Diabetes_binary = 0) AS no_diabetes,             -- expected 15,409
       SUM(Diabetes_binary = 1) AS prediabetes_or_diabetes, -- expected 14,826
       MIN(Age)                 AS lowest_age_code,
       MAX(Age)                 AS highest_age_code
FROM v_cohort_45_64;


-- 4.6 Final Cohort Size in the Record-Count Reconciliation Table ----------------------
SELECT '1. Original CSV (Step 1)' AS stage, 70692 AS records, 35346 AS no_diabetes, 35346 AS prediabetes_or_diabetes
UNION ALL
SELECT '2. Staging table (Step 2)', COUNT(*), SUM(Diabetes_binary = 0), SUM(Diabetes_binary = 1)
FROM brfss_staging
UNION ALL
SELECT '3. Clean table (Step 3)', COUNT(*), SUM(Diabetes_binary = 0), SUM(Diabetes_binary = 1)
FROM brfss_clean
UNION ALL
SELECT '4a. Excluded: outside ages 45-64', COUNT(*), SUM(c.Diabetes_binary = 0), SUM(c.Diabetes_binary = 1)
FROM brfss_clean c
JOIN lkp_age a ON a.age_code = c.Age
WHERE a.in_study = 0
UNION ALL
SELECT '4b. Eligible cohort: ages 45-64 (Step 4)', COUNT(*), SUM(Diabetes_binary = 0), SUM(Diabetes_binary = 1)
FROM v_cohort_45_64
UNION ALL
SELECT 'Check: clean - (eligible + excluded)',
       (SELECT COUNT(*) FROM brfss_clean)
         - (SELECT COUNT(*) FROM v_cohort_45_64)
         - (SELECT COUNT(*) FROM brfss_clean c JOIN lkp_age a ON a.age_code = c.Age WHERE a.in_study = 0),
       (SELECT SUM(Diabetes_binary = 0) FROM brfss_clean)
         - (SELECT SUM(Diabetes_binary = 0) FROM v_cohort_45_64)
         - (SELECT SUM(c.Diabetes_binary = 0) FROM brfss_clean c JOIN lkp_age a ON a.age_code = c.Age WHERE a.in_study = 0),
       (SELECT SUM(Diabetes_binary = 1) FROM brfss_clean)
         - (SELECT SUM(Diabetes_binary = 1) FROM v_cohort_45_64)
         - (SELECT SUM(c.Diabetes_binary = 1) FROM brfss_clean c JOIN lkp_age a ON a.age_code = c.Age WHERE a.in_study = 0);


-- =====================================================================================
-- STEP 5. STRATIFIED SAMPLING OF 2,000 RECORDS
-- =====================================================================================

-- >>> PYTHON STEPS 5.1-5.5: read v_cohort_45_64, calculate proportional allocation
-- >>> (1,019 / 981), draw the stratified sample with seed 42, save Dataset A and Dataset B.

-- 5.6 Storing the Sample IDs in the Database (Part 1: table) --------------------------
CREATE TABLE study_sample (
    source_row_id INT NOT NULL PRIMARY KEY,          -- record ID of a sampled record
    CONSTRAINT fk_sample_record FOREIGN KEY (source_row_id)
        REFERENCES brfss_clean(source_row_id)        -- every sampled ID must exist in the clean table
);

SELECT COUNT(*) AS sample_ids_stored FROM study_sample;   -- expected 0 before the Python insert

-- >>> PYTHON STEP 5.6 (Part 2): insert the 2,000 sample IDs into study_sample (commit / rollback).


-- 5.7 Verifying the Sample in SQL -----------------------------------------------------
-- Part 1: sample size and class split (expected 2,000 = 1,019 + 981)
SELECT COUNT(*)                   AS sample_records,
       SUM(c.Diabetes_binary = 0) AS no_diabetes,
       SUM(c.Diabetes_binary = 1) AS prediabetes_or_diabetes
FROM study_sample s
JOIN brfss_clean c ON c.source_row_id = s.source_row_id;

-- Part 2: sampled records outside the eligible cohort (expected 0)
SELECT COUNT(*) AS sampled_records_outside_cohort
FROM study_sample s
LEFT JOIN v_cohort_45_64 v ON v.source_row_id = s.source_row_id
WHERE v.source_row_id IS NULL;

-- Part 3: Dataset A + Dataset B = cohort, by class
SELECT 'Eligible cohort' AS dataset, COUNT(*) AS records,
       SUM(Diabetes_binary = 0) AS no_diabetes, SUM(Diabetes_binary = 1) AS prediabetes_or_diabetes
FROM v_cohort_45_64
UNION ALL
SELECT 'Dataset A (sample)', COUNT(*), SUM(Diabetes_binary = 0), SUM(Diabetes_binary = 1)
FROM v_cohort_45_64
WHERE source_row_id IN (SELECT source_row_id FROM study_sample)
UNION ALL
SELECT 'Dataset B (remaining)', COUNT(*), SUM(Diabetes_binary = 0), SUM(Diabetes_binary = 1)
FROM v_cohort_45_64
WHERE source_row_id NOT IN (SELECT source_row_id FROM study_sample);


-- 5.8 Sampling Summary in the Record-Count Reconciliation Table -----------------------
-- Part 1: full reconciliation, original file to Dataset A and B
SELECT '1. Original CSV (Step 1)' AS stage, 70692 AS records, 35346 AS no_diabetes, 35346 AS prediabetes_or_diabetes
UNION ALL
SELECT '2. Staging table (Step 2)', COUNT(*), SUM(Diabetes_binary = 0), SUM(Diabetes_binary = 1) FROM brfss_staging
UNION ALL
SELECT '3. Clean table (Step 3)', COUNT(*), SUM(Diabetes_binary = 0), SUM(Diabetes_binary = 1) FROM brfss_clean
UNION ALL
SELECT '4. Eligible cohort, ages 45-64 (Step 4)', COUNT(*), SUM(Diabetes_binary = 0), SUM(Diabetes_binary = 1) FROM v_cohort_45_64
UNION ALL
SELECT '5a. Dataset A: stratified sample (Step 5)', COUNT(*), SUM(Diabetes_binary = 0), SUM(Diabetes_binary = 1)
FROM v_cohort_45_64 WHERE source_row_id IN (SELECT source_row_id FROM study_sample)
UNION ALL
SELECT '5b. Dataset B: remaining records (Step 5)', COUNT(*), SUM(Diabetes_binary = 0), SUM(Diabetes_binary = 1)
FROM v_cohort_45_64 WHERE source_row_id NOT IN (SELECT source_row_id FROM study_sample)
UNION ALL
SELECT 'Check: cohort - (A + B)',
       (SELECT COUNT(*) FROM v_cohort_45_64) - (SELECT COUNT(*) FROM study_sample)
         - (SELECT COUNT(*) FROM v_cohort_45_64 WHERE source_row_id NOT IN (SELECT source_row_id FROM study_sample)),
       (SELECT SUM(Diabetes_binary = 0) FROM v_cohort_45_64)
         - (SELECT SUM(Diabetes_binary = 0) FROM v_cohort_45_64 WHERE source_row_id IN (SELECT source_row_id FROM study_sample))
         - (SELECT SUM(Diabetes_binary = 0) FROM v_cohort_45_64 WHERE source_row_id NOT IN (SELECT source_row_id FROM study_sample)),
       (SELECT SUM(Diabetes_binary = 1) FROM v_cohort_45_64)
         - (SELECT SUM(Diabetes_binary = 1) FROM v_cohort_45_64 WHERE source_row_id IN (SELECT source_row_id FROM study_sample))
         - (SELECT SUM(Diabetes_binary = 1) FROM v_cohort_45_64 WHERE source_row_id NOT IN (SELECT source_row_id FROM study_sample));

-- Part 2: sampling fraction per class (equal fractions = proportional allocation)
SELECT v.Diabetes_binary                                           AS outcome_class,
       COUNT(*)                                                    AS cohort_records,
       SUM(s.source_row_id IS NOT NULL)                            AS sampled_records,
       ROUND(100 * SUM(s.source_row_id IS NOT NULL) / COUNT(*), 3) AS sampling_fraction_percent
FROM v_cohort_45_64 v
LEFT JOIN study_sample s ON s.source_row_id = v.source_row_id
GROUP BY v.Diabetes_binary
ORDER BY v.Diabetes_binary;


-- =====================================================================================
-- STEP 6. STATISTICAL FEATURE DISCOVERY ON DATASET B
-- =====================================================================================

-- 6.1 Dataset B View (Part 1) ---------------------------------------------------------
-- Eligible cohort records NOT in the 2,000-record sample (used only for feature discovery)
CREATE OR REPLACE VIEW v_dataset_b AS
SELECT v.*
FROM v_cohort_45_64 v
WHERE v.source_row_id NOT IN (SELECT source_row_id FROM study_sample);

SELECT COUNT(*)                 AS dataset_b_records,         -- expected 28,235
       SUM(Diabetes_binary = 0) AS no_diabetes,               -- expected 14,390
       SUM(Diabetes_binary = 1) AS prediabetes_or_diabetes    -- expected 13,845
FROM v_dataset_b;

-- >>> PYTHON STEPS 6.1 (Part 2) - 6.8 and 7.1 - 7.2: chi-square tests, Cramer V, Mann-Whitney U,
-- >>> Bonferroni correction, overlap check and predictor selection (notebook).


-- =====================================================================================
-- STEP 8. SQL ANALYSIS AND VERIFICATION
-- =====================================================================================

-- 8.1 Analytic View: Dataset A with the 8 Selected Predictors -------------------------
CREATE OR REPLACE VIEW v_analytic_sample AS
SELECT c.source_row_id,
       c.GenHlth, c.HighBP, c.BMI, c.HighChol,      -- clinical predictors
       c.PhysActivity, c.Smoker,                    -- behavioural predictors
       c.Age, c.Sex,                                -- demographic predictors
       c.Diabetes_binary                            -- outcome
FROM study_sample s
JOIN brfss_clean c ON c.source_row_id = s.source_row_id;

SELECT COUNT(*)                 AS records,                   -- expected 2,000
       SUM(Diabetes_binary = 0) AS no_diabetes,               -- expected 1,019
       SUM(Diabetes_binary = 1) AS prediabetes_or_diabetes    -- expected 981
FROM v_analytic_sample;


-- 8.2 Profile of the Selected Predictors by Diabetes Status ---------------------------
SELECT Diabetes_binary                   AS outcome_class,
       COUNT(*)                          AS records,
       ROUND(AVG(BMI), 2)                AS mean_bmi,
       ROUND(STDDEV_SAMP(BMI), 2)        AS sd_bmi,
       MIN(BMI)                          AS min_bmi,
       MAX(BMI)                          AS max_bmi,
       ROUND(100 * AVG(HighBP), 1)       AS pct_high_bp,
       ROUND(100 * AVG(HighChol), 1)     AS pct_high_chol,
       ROUND(100 * AVG(PhysActivity), 1) AS pct_physically_active,
       ROUND(100 * AVG(Smoker), 1)       AS pct_smoker,
       ROUND(100 * AVG(Sex), 1)          AS pct_male,
       ROUND(100 * AVG(GenHlth >= 4), 1) AS pct_fair_or_poor_health,
       ROUND(100 * AVG(Age >= 8), 1)     AS pct_aged_55_64
FROM v_analytic_sample
GROUP BY Diabetes_binary
ORDER BY Diabetes_binary;


-- 8.3 Proportion with Prediabetes or Diabetes ------------------------------------------
-- Part 1: by general-health level (JOIN with the lookup table)
SELECT g.genhlth_code,
       g.genhlth_label                        AS general_health,
       COUNT(*)                               AS records,
       SUM(v.Diabetes_binary = 1)             AS prediabetes_or_diabetes,
       ROUND(100 * AVG(v.Diabetes_binary), 1) AS pct_prediabetes_or_diabetes
FROM v_analytic_sample v
JOIN lkp_genhlth g ON g.genhlth_code = v.GenHlth
GROUP BY g.genhlth_code, g.genhlth_label
ORDER BY g.genhlth_code;

-- Part 2: by combination of high BP, high cholesterol and obesity (groups of 30+ records only)
SELECT HighBP                                AS high_bp,
       HighChol                              AS high_chol,
       CASE WHEN BMI >= 30 THEN 1 ELSE 0 END AS obese_bmi_30_plus,
       (HighBP + HighChol + CASE WHEN BMI >= 30 THEN 1 ELSE 0 END) AS risk_factors_present,
       COUNT(*)                              AS records,
       ROUND(100 * AVG(Diabetes_binary), 1)  AS pct_prediabetes_or_diabetes
FROM v_analytic_sample
GROUP BY high_bp, high_chol, obese_bmi_30_plus
HAVING COUNT(*) >= 30
ORDER BY risk_factors_present, pct_prediabetes_or_diabetes;


-- 8.4 Representativeness: Dataset A vs Dataset B ---------------------------------------
-- Part 1: overall
SELECT CASE WHEN s.source_row_id IS NOT NULL THEN 'Dataset A (sample)'
            ELSE 'Dataset B (remaining)' END  AS dataset,
       COUNT(*)                               AS records,
       ROUND(100 * AVG(v.Diabetes_binary), 1) AS pct_prediabetes_or_diabetes,
       ROUND(AVG(v.BMI), 2)                   AS mean_bmi,
       ROUND(100 * AVG(v.HighBP), 1)          AS pct_high_bp,
       ROUND(100 * AVG(v.HighChol), 1)        AS pct_high_chol,
       ROUND(100 * AVG(v.PhysActivity), 1)    AS pct_physically_active,
       ROUND(100 * AVG(v.Smoker), 1)          AS pct_smoker,
       ROUND(100 * AVG(v.Sex), 1)             AS pct_male,
       ROUND(100 * AVG(v.GenHlth >= 4), 1)    AS pct_fair_or_poor_health,
       ROUND(100 * AVG(v.Age >= 8), 1)        AS pct_aged_55_64
FROM v_cohort_45_64 v
LEFT JOIN study_sample s ON s.source_row_id = v.source_row_id
GROUP BY dataset
ORDER BY dataset;

-- Part 2: within each outcome group
SELECT v.Diabetes_binary                      AS outcome_class,
       CASE WHEN s.source_row_id IS NOT NULL THEN 'Dataset A (sample)'
            ELSE 'Dataset B (remaining)' END  AS dataset,
       COUNT(*)                               AS records,
       ROUND(AVG(v.BMI), 2)                   AS mean_bmi,
       ROUND(100 * AVG(v.HighBP), 1)          AS pct_high_bp,
       ROUND(100 * AVG(v.HighChol), 1)        AS pct_high_chol,
       ROUND(100 * AVG(v.PhysActivity), 1)    AS pct_physically_active,
       ROUND(100 * AVG(v.Smoker), 1)          AS pct_smoker,
       ROUND(100 * AVG(v.Sex), 1)             AS pct_male,
       ROUND(100 * AVG(v.GenHlth >= 4), 1)    AS pct_fair_or_poor_health,
       ROUND(100 * AVG(v.Age >= 8), 1)        AS pct_aged_55_64
FROM v_cohort_45_64 v
LEFT JOIN study_sample s ON s.source_row_id = v.source_row_id
GROUP BY outcome_class, dataset
ORDER BY outcome_class, dataset;

-- >>> PYTHON STEP 8.5: reproduce 8.2 and 8.4 in Python and confirm agreement with SQL.

-- ================================== END OF SCRIPT ====================================
