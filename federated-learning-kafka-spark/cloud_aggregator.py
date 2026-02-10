from pyspark.sql import SparkSession
from pyspark.sql.functions import col, from_json, avg, to_json, struct
from pyspark.sql.types import StructType, DoubleType

spark = SparkSession.builder.appName("CloudAggregator").getOrCreate()

schema = StructType() \
    .add("temperature", DoubleType()) \
    .add("vibration", DoubleType()) \
    .add("anomaly_score", DoubleType())

df = spark.readStream \
    .format("kafka") \
    .option("kafka.bootstrap.servers", "localhost:9092") \
    .option("subscribe", "model-weights") \
    .load()

data = df.selectExpr("CAST(value AS STRING)") \
    .select(from_json(col("value"), schema).alias("data")) \
    .select("data.*")

global_model = data.groupBy().agg(
    avg("anomaly_score").alias("global_score")
)

output = global_model.select(
    to_json(struct("*")).alias("value")
)

query = output.writeStream \
    .format("kafka") \
    .option("kafka.bootstrap.servers", "localhost:9092") \
    .option("topic", "global-model") \
    .option("checkpointLocation", "checkpoint-cloud") \
    .outputMode("complete") \
    .start()

query.awaitTermination()
