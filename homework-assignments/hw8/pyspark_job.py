import sys  # read command-line arguments

# Import Spark session
from pyspark.sql import SparkSession

# Import functions for transformations
from pyspark.sql.functions import col, hour, count, avg, broadcast

def main():

    # -----------------------------
    # Handle command-line arguments
    # -----------------------------
    # Expect exactly 3 arguments:
    # 1) trips parquet path
    # 2) zones csv path
    # 3) output base path
    if len(sys.argv) != 4:
        print("Usage: pyspark_job.py <trips_path> <zones_path> <output_base>")
        sys.exit(1)

    # Assign input arguments
    trips_path = sys.argv[1]
    zones_path = sys.argv[2]
    output_base = sys.argv[3]

    # -----------------------------
    # Create Spark session
    # -----------------------------
    spark = (
        SparkSession.builder
        .appName("HW8_NYC_Taxi_Analysis")  # name shown in Spark UI
        .getOrCreate()
    )

    # -----------------------------
    # Read input data
    # -----------------------------

    # Read taxi trips data (Parquet format)
    trips = spark.read.parquet(trips_path)

    # Read taxi zone lookup (CSV format)
    zones = (
        spark.read
        .option("header", "true")       # first row contains column names
        .option("inferSchema", "true")  # automatically infer column types
        .csv(zones_path)
    )

    # -----------------------------
    # Clean/filter invalid data
    # -----------------------------
    clean_trips = (
        trips
        # Select only needed columns
        .select(
            "tpep_pickup_datetime",
            "PULocationID",
            "passenger_count",
            "fare_amount",
            "tip_amount",
            "total_amount",
            "trip_distance"
        )

        # Remove rows with missing values
        .filter(col("tpep_pickup_datetime").isNotNull())
        .filter(col("PULocationID").isNotNull())

        # Keep only valid values
        .filter(col("passenger_count") >= 1)
        .filter(col("fare_amount") > 0)
        .filter(col("tip_amount") >= 0)
        .filter(col("total_amount") > 0)
        .filter(col("trip_distance") > 0)
    )

    # -----------------------------
    # Prepare lookup table
    # -----------------------------
    pickup_zones = zones.select(
        col("LocationID"),  # join key
        col("Borough"),     # location grouping
        col("Zone")         # detailed zone name
    )

    # -----------------------------
    # Join + feature engineering
    # -----------------------------
    joined_trips = (
        clean_trips

        # Join trips with zone lookup table
        .join(
            broadcast(pickup_zones),  # broadcast small table for efficiency
            clean_trips["PULocationID"] == pickup_zones["LocationID"],
            "left"  # keep all trips even if no match
        )

        # Extract hour from pickup timestamp
        .withColumn("pickup_hour", hour(col("tpep_pickup_datetime")))

        # Create tip percentage column
        .withColumn("tip_pct", col("tip_amount") / col("fare_amount"))
    )

    # -----------------------------
    # Analysis A: DataFrame API
    # Hourly activity by borough
    # -----------------------------
    hourly_activity = (
        joined_trips

        # Group by borough and hour
        .groupBy("Borough", "pickup_hour")

        # Count number of trips
        .agg(count("*").alias("trip_count"))

        # Sort results for readability
        .orderBy("Borough", "pickup_hour")
    )

    # Write result to GCS as Parquet
    hourly_activity.write.mode("overwrite").parquet(
        f"{output_base}/hourly_activity"
    )

    # -----------------------------
    # Analysis B: Spark SQL
    # Fare/tip summary by borough
    # -----------------------------

    # Register DataFrame as temporary SQL table
    joined_trips.createOrReplaceTempView("taxi_enriched")

    # Run SQL query
    fare_tip_summary = spark.sql("""
        SELECT
            Borough,
            COUNT(*) AS trip_count,              -- number of trips
            AVG(fare_amount) AS avg_fare_amount, -- average fare
            AVG(tip_amount) AS avg_tip_amount,   -- average tip
            AVG(tip_pct) AS avg_tip_pct          -- average tip percentage
        FROM taxi_enriched
        GROUP BY Borough
        ORDER BY trip_count DESC
    """)

    # Write SQL result to GCS as Parquet
    fare_tip_summary.write.mode("overwrite").parquet(
        f"{output_base}/fare_tip_summary"
    )

    # -----------------------------
    # Final logs
    # -----------------------------
    print("Job completed successfully.")
    print(f"Input trips path: {trips_path}")
    print(f"Input zones path: {zones_path}")
    print(f"Hourly activity output: {output_base}/hourly_activity")
    print(f"Fare/tip summary output: {output_base}/fare_tip_summary")

    # Stop Spark session
    spark.stop()


# Entry point of the script
if __name__ == "__main__":
    main()

