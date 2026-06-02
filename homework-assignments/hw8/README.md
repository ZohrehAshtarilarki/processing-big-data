# HW8 -- PySpark Distributed Run on GCP

## 1. Analyses Description

### Analysis A: Hourly Activity by Borough

This analysis computes the number of taxi trips grouped by borough and pickup hour. It helps identify temporal patterns of taxi usage across different regions of New York City.

### Analysis B: Fare and Tip Summary by Borough

This analysis calculates aggregate statistics per borough, including total trips, average fare amount, average tip amount, and average tip percentage. It provides insight into tip behavior and fare distribution across locations.

## 2. Commands Used to Run the Job

### Submit Dataproc Serverless Batch

    gcloud dataproc batches submit pyspark "$CODE_URI" \
      --region="$REGION" \
      --deps-bucket="gs://$BUCKET" \
      --properties="spark.dynamicAllocation.enabled=false,spark.executor.instances=2,spark.executor.cores=4,spark.executor.memory=8g" \
      -- \
      "gs://$BUCKET/data/yellow_tripdata_2022-01.parquet" \
      "gs://$BUCKET/data/taxi_zone_lookup.csv" \
      "gs://$BUCKET/output"

### Run Job on Dataproc Cluster (for Spark UI)

    gcloud dataproc jobs submit pyspark "$CODE_URI" \
      --region="$REGION" \
      --cluster="hw8-history-server" \
      -- \
      "gs://$BUCKET/data/yellow_tripdata_2022-01.parquet" \
      "gs://$BUCKET/data/taxi_zone_lookup.csv" \
      "gs://$BUCKET/output"

## 3. GCS Output Path

gs://hw8-cs131-za/output

-   Hourly activity results: gs://hw8-cs131-za/output/hourly_activity

-   Fare/tip summary results: gs://hw8-cs131-za/output/fare_tip_summary

## 4. Local vs Distributed Execution

In local execution, data is processed on a single machine, which limits scalability and performance for large datasets. In contrast, distributed execution with Spark allows data to be processed across multiple executors in parallel. This significantly improves performance and enables handling large-scale data efficiently. Operations such as joins and aggregations are distributed across workers, but may require shuffle operations, which introduce overhead. Using techniques like broadcast joins helps reduce shuffle and improve efficiency in distributed
environments.

## 5. Spark History UI Analysis

- **Batch Description:** The Dataproc batch job with ID f91824fc8ff8421eacf8978268427749 was successfully executed in the us-west1 region. The job used a PySpark script stored in Google Cloud Storage and processed NYC taxi trip data along with a zone lookup table. The job was configured with 2 executors, each using 4 cores and 8 GB of memory, and a driver with 4 cores and approximately 9.6 GB of memory. Dynamic allocation was disabled to maintain a fixed number of executors.

- **Jobs:** The Spark UI shows multiple jobs triggered during execution, corresponding to actions such as reading input data, performing joins, and executing aggregations. Each job consists of one or more stages and tasks, and all jobs are completed successfully.

- **Stages:** Stage boundaries appear during execution when transformations require data movement or reorganization. These boundaries typically occur at shuffle operations, separating different phases of computation such as joins and aggregations.

- **SQL / DAG view:** The DAG visualization illustrates the lineage of transformations applied to the data. It shows how the input datasets are transformed step by step into the final output. The DAG also highlights dependencies between stages and identifies where shuffle operations occur.

- **Exchange:** Exchange nodes in the DAG indicate shuffle operations, where data is redistributed across executors. These operations are expensive and occur during joins and aggregations, when data must be reorganized by keys.

- **BroadcastHashJoin:** A BroadcastHashJoin is used in the job because the zone lookup table is small. It is broadcast to all executors, allowing the join to be performed locally on each worker without requiring a full shuffle of the larger dataset.

- **HashAggregate:** Aggregation operations such as groupBy are executed using HashAggregate stages. These stages compute aggregate values efficiently using hash-based grouping.



