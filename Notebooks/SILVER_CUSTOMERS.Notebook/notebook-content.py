# Fabric notebook source

# METADATA ********************

# META {
# META   "kernel_info": {
# META     "name": "synapse_pyspark"
# META   },
# META   "dependencies": {
# META     "lakehouse": {
# META       "default_lakehouse": "f48c698a-60c3-4e0f-b5a0-f03c634e2f99",
# META       "default_lakehouse_name": "Lakehouse",
# META       "default_lakehouse_workspace_id": "eb3264e2-1695-45a1-abf1-34566e5c27f7",
# META       "known_lakehouses": [
# META         {
# META           "id": "f48c698a-60c3-4e0f-b5a0-f03c634e2f99"
# META         }
# META       ]
# META     }
# META   }
# META }

# CELL ********************

customer_df = spark.read.format("csv").option("header", True).option("inferSchema", True).load("Files/adls/bronze/sql/customers/customers_2026-11-16T16:58:12.1352635Z.csv")

# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }

# CELL ********************

display(customer_df)

# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }
