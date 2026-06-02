# SilentAuth Application Pipeline

## Overview

This project uses mouse dynamics behavioral data to support user identity recognition and downstream security analysis. The pipeline is split between **cloud processing** for computationally heavy feature engineering and **local notebooks** for faster user profiling, model suggestion, and model inference.

---

## Important Setup Note

Before running any notebook or script, review and update all file paths, bucket names, input locations, and output locations to match your local machine or cloud environment.

Examples include:

    data/
    gs://your-bucket-name/
    C:\Users\YourName\...

Failure to update paths may cause missing-file or read/write errors.

---

# Pipeline Structure

## Cloud Work (Feature Engineering)

### Purpose

Raw mouse-event logs must be transformed into meaningful behavioral features such as:

- speed
- acceleration
- angle
- delta_angle
- click_frequency
- click_duration
- idle_time

These operations require sorting, window functions, aggregations, and repartitioned processing across many rows, making feature addition the heaviest stage of the pipeline.

### Why Cloud?

Feature engineering was executed in a distributed cloud environment because it is the most resource-intensive task. It benefits from:

- parallelized Spark execution
- distributed memory usage
- faster processing of large datasets
- scalable handling of future production-sized workloads

Model inference is comparatively lightweight, so it is handled locally.

### Cloud Script

    sprint6/feature_addition_job.py

### Cloud Workflow

1. Upload raw `new_data.csv` to cloud storage
2. Edit bucket name / input-output paths if needed
3. Run distributed Spark job
4. Generate:

    new_data_featured.parquet

5. Download featured parquet locally

---

# Local Work

After cloud feature generation, the featured dataset is used locally for analysis and model decisions.

---

## 1. User Profiles

Creates historical user behavior summaries and profile comparisons.

### Notebook

    sprint6/04_user_illegal_summary.ipynb

### Purpose

- summarize known user behavior
- compare new sessions to historical norms
- support downstream model selection

---

## 2. Model Suggestion

Uses profile similarity / heuristics to recommend which ML model should be used.

### Notebook

    sprint6/05_model_selection.ipynb

### Purpose

- determine confidence level of new session
- recommend stronger or standard model
- adapt to user behavior patterns

---

## 3. ML Model Usage

Runs the selected machine learning model on the featured data.

### Primary Notebooks / Scripts

    sprint6/03_feature_addition.ipynb
    Feature_Addition_Demo.ipynb
    feature_addition_demo.py

### Purpose

- classify user behavior
- support identity recognition
- produce security insights

---

# Full End-to-End Workflow

## Step 1 — Prepare New Data

Provide:

    new_data.csv

with expected schema.

---

## Step 2 — Cloud Feature Addition

Run:

    feature_addition_job.py

Output:

    new_data_featured.parquet

---

## Step 3 — Download Output Locally

Retrieve featured parquet from cloud storage.

---

## Step 4 — Run Local User Profiling

Use:

    04_user_illegal_summary.ipynb

---

## Step 5 — Run Model Suggestion

Use:

    05_model_selection.ipynb

---

## Step 6 — Run Final ML Model

Feed featured historical dataset and new featured data into:

    06_general_ml_model.ipynb

---

# Design Rationale

This hybrid architecture balances performance and practicality.

## Cloud Handles

- expensive Spark transforms
- joins
- feature creation
- scalable data engineering

## Local Handles

- lightweight inference
- experimentation
- user-facing analysis
- rapid iteration

---

# Result

The pipeline provides a scalable way to process raw mouse dynamics data into actionable identity and security insights while minimizing unnecessary cloud compute costs.
