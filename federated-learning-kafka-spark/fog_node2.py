from pyspark.sql import SparkSession
from pyspark.sql.functions import col, from_json, to_json, struct
from pyspark.sql.types import StructType, DoubleType

spark = SparkSession.builder.appName("FogNode2").getOrCreate()

schema = StructType() \
    .add("temperature", DoubleType()) \
    .add("vibration", DoubleType())

df = spark.readStream \
    .format("kafka") \
    .option("kafka.bootstrap.servers", "localhost:9092") \
    .option("subscribe", "sensor-data-node-2") \
    .load()

data = df.selectExpr("CAST(value AS STRING)") \
    .select(from_json(col("value"), schema).alias("data")) \
    .select("data.*")

result = data.withColumn(
    "anomaly_score",
    col("temperature") * 0.4 + col("vibration") * 0.6
)

output = result.select(to_json(struct("*")).alias("value"))

query = output.writeStream \
    .format("kafka") \
    .option("kafka.bootstrap.servers", "localhost:9092") \
    .option("topic", "model-weights") \
    .option("checkpointLocation", "checkpoint-node2") \
    .start()

query.awaitTermination()
