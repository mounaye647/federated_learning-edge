from pyspark.sql import SparkSession
from pyspark.sql.functions import from_json, col
from pyspark.sql.types import StructType, StructField, StringType, DoubleType, IntegerType

# Initialisation de Spark avec le connecteur Kafka
spark = SparkSession.builder \
    .appName("AnalyseIrrigationMauritanie") \
    .config("spark.jars.packages", "org.apache.spark:spark-sql-kafka-0-10_2.12:3.3.0") \
    .getOrCreate()

# Définition du schéma basé sur votre CSV
schema = StructType([
    StructField("zone", StringType(), True),
    StructField("humidity", IntegerType(), True),
    StructField("temperature", IntegerType(), True),
    StructField("ph", DoubleType(), True),
    StructField("evapotranspiration", DoubleType(), True),
    StructField("recommended_irrigation_time_min", IntegerType(), True)
])

# Lecture du flux Kafka
raw_stream = spark.readStream \
    .format("kafka") \
    .option("kafka.bootstrap.servers", "localhost:9092") \
    .option("subscribe", "irrigation-data") \
    .load()

# Conversion des données binaires en colonnes lisibles
irrigation_df = raw_stream.selectExpr("CAST(value AS STRING)") \
    .select(from_json(col("value"), schema).alias("data")) \
    .select("data.*")

# Exemple de traitement : Alerte si l'humidité est < 40%
alert_df = irrigation_df.filter(col("humidity") < 40)

# Affichage des résultats dans la console VS Code
query = alert_df.writeStream \
    .outputMode("append") \
    .format("console") \
    .start()

query.awaitTermination()