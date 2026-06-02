from pyspark.sql import SparkSession
from pyspark.sql import Window

from pyspark.sql.functions import (
    input_file_name,
    regexp_extract,
    regexp_replace,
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
    .appName("MouseFeaturePipeline")
    .getOrCreate()
)

# Enter bucket name here
bucket = "minh-cs131-bucket"

# Enter paths here
gcs_train_path = f"gs://{bucket}/mouse/raw/Mouse-Dynamics-Challenge/training_files"
gcs_test_path = f"gs://{bucket}/mouse/raw/Mouse-Dynamics-Challenge/test_files"
gcs_labels_path = f"gs://{bucket}/mouse/raw/Mouse-Dynamics-Challenge/public_labels.csv"

gcs_train_out = f"gs://{bucket}/mouse/data/global_train_data.parquet"
gcs_test_out = f"gs://{bucket}/mouse/data/labelled_global_test_data.parquet"
gcs_featured_out = f"gs://{bucket}/mouse/data/global_train_with_features.parquet"

mouse_schema = StructType([
    StructField("record_timestamp", DoubleType(), True),
    StructField("client_timestamp", DoubleType(), True),
    StructField("button", StringType(), True),
    StructField("state", StringType(), True),
    StructField("x", IntegerType(), True),
    StructField("y", IntegerType(), True),
])

labels_schema = StructType([
    StructField("sessionID", StringType(), True),
    StructField("is_illegal", IntegerType(), True),
])


def load_sessions(path):
    return (
        spark.read
        .option("header", "true")
        .option("recursiveFileLookup", "true")
        .schema(mouse_schema)
        .csv(path)
        .withColumn("source_file", input_file_name())
        .withColumn(
            "normalized_path",
            regexp_replace(col("source_file"), r"\\", "/")
        )
        .withColumn(
            "userID",
            regexp_extract(col("normalized_path"), r".*/([^/]+)/[^/]+$", 1)
        )
        .withColumn(
            "sessionID",
            regexp_extract(col("normalized_path"), r".*/[^/]+/([^/]+)$", 1)
        )
    )


def clean_df(df):
    return (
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
    )


print("Building train parquet...")

train_df = (
    clean_df(load_sessions(gcs_train_path))
    .withColumn("is_illegal", lit(-1))
)

train_df.write.mode("overwrite").parquet(gcs_train_out)

print("Saved:", gcs_train_out)


print("Building labelled test parquet...")

test_df = clean_df(load_sessions(gcs_test_path))

labels_df = (
    spark.read
    .option("header", "true")
    .schema(labels_schema)
    .csv(gcs_labels_path)
)

labelled_test_df = (
    test_df
    .join(labels_df, on="sessionID", how="left")
)

labelled_test_df.write.mode("overwrite").parquet(gcs_test_out)

print("Saved:", gcs_test_out)


print("Adding features...")

df = spark.read.parquet(gcs_train_out)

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