from pyspark.sql import SparkSession
from pyspark.sql import Window

from pyspark.sql.functions import (
    col,
    trim,
    lit,
    lag,
    sqrt,
    atan2,
    when,
    sum as spark_sum,
    last
)

from pyspark.sql.types import (
    StructType,
    StructField,
    StringType,
    DoubleType,
    IntegerType
)

spark = (
    SparkSession.builder
    .appName("NewDataFeaturePipeline")
    .getOrCreate()
)

# Enter actual bucket name here

bucket = "sample-bucket"

# Enter actual new_data path here

gcs_new_csv = f"gs://{bucket}/mouse/new/new_data.csv"
gcs_featured_out = f"gs://{bucket}/mouse/new/new_data_featured.parquet"

new_data_schema = StructType([
    StructField("userID", StringType(), True),
    StructField("sessionID", StringType(), True),
    StructField("record_timestamp", DoubleType(), True),
    StructField("client_timestamp", DoubleType(), True),
    StructField("button", StringType(), True),
    StructField("state", StringType(), True),
    StructField("x", IntegerType(), True),
    StructField("y", IntegerType(), True),
])

print("Reading new_data.csv...")

df = (
    spark.read
    .option("header", "true")
    .schema(new_data_schema)
    .csv(gcs_new_csv)
)

df = (
    df
    .select(
        "userID",
        "sessionID",
        "record_timestamp",
        "client_timestamp",
        "button",
        "state",
        "x",
        "y"
    )
    .filter(col("userID").isNotNull())
    .filter(trim(col("userID")) != "")
    .filter(col("sessionID").isNotNull())
    .filter(trim(col("sessionID")) != "")
    .filter(col("record_timestamp").isNotNull())
    .filter(col("client_timestamp").isNotNull())
    .filter(col("x") >= 0)
    .filter(col("y") >= 0)
    .withColumn("is_illegal", lit(-1))
)

print("Adding features...")

session_window = Window.partitionBy(
    "userID",
    "sessionID"
).orderBy("record_timestamp")

group_window = Window.partitionBy(
    "userID",
    "sessionID"
)

running_window = session_window.rowsBetween(
    Window.unboundedPreceding,
    0
)

df = (
    df
    .withColumn("prev_x", lag("x").over(session_window))
    .withColumn("prev_y", lag("y").over(session_window))
    .withColumn("prev_t", lag("record_timestamp").over(session_window))
    .withColumn("dx", col("x") - col("prev_x"))
    .withColumn("dy", col("y") - col("prev_y"))
    .withColumn("dt", col("record_timestamp") - col("prev_t"))
)

df = df.withColumn(
    "speed",
    when(
        col("dt") > 0,
        sqrt(col("dx") * col("dx") + col("dy") * col("dy")) / col("dt")
    ).otherwise(0.0)
)

df = df.withColumn(
    "prev_speed",
    lag("speed").over(session_window)
)

df = df.withColumn(
    "acceleration",
    when(
        col("dt") > 0,
        (col("speed") - col("prev_speed")) / col("dt")
    ).otherwise(0.0)
)

df = df.withColumn(
    "angle",
    when(
        col("dx").isNotNull(),
        atan2(col("dy"), col("dx"))
    ).otherwise(0.0)
)

df = df.withColumn(
    "prev_angle",
    lag("angle").over(session_window)
)

df = df.withColumn(
    "delta_angle",
    when(
        col("prev_angle").isNotNull(),
        col("angle") - col("prev_angle")
    ).otherwise(0.0)
)

df = df.withColumn(
    "click_frequency",
    spark_sum(
        when(col("state") == "Pressed", 1).otherwise(0)
    ).over(group_window)
)

df = (
    df
    .withColumn(
        "pressed_ts",
        when(col("state") == "Pressed", col("record_timestamp"))
    )
    .withColumn(
        "active_pressed_ts",
        last("pressed_ts", ignorenulls=True).over(running_window)
    )
    .withColumn(
        "click_piece",
        when(
            (col("state") == "Released") &
            col("active_pressed_ts").isNotNull() &
            ((col("record_timestamp") - col("active_pressed_ts")) > 0),
            col("record_timestamp") - col("active_pressed_ts")
        ).otherwise(0.0)
    )
)

df = df.withColumn(
    "click_duration",
    spark_sum("click_piece").over(group_window)
)

df = df.withColumn(
    "idle_time",
    when(
        (col("dx") == 0) &
        (col("dy") == 0) &
        (col("dt") > 0),
        col("dt")
    ).otherwise(0.0)
)

df = df.drop(
    "prev_x",
    "prev_y",
    "prev_t",
    "dx",
    "dy",
    "dt",
    "prev_speed",
    "prev_angle",
    "pressed_ts",
    "active_pressed_ts",
    "click_piece"
)

df.write.mode("overwrite").parquet(gcs_featured_out)

print("Saved:", gcs_featured_out)

spark.stop()