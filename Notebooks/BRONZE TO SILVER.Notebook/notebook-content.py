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

# input_array = """[
# 		{
# 			"control_id": 1,
# 			"source_name": "SQL",
# 			"schema_name": "uber",
# 			"table_name": "customers",
# 			"load_type": "INCREMENTAL",
# 			"watermark_column": "updated_at",
# 			"last_watermark_value": "2026-08-28T10:15:00Z",
# 			"batch_size": 10000,
# 			"target_table": "bronze_customers",
# 			"is_active": true,
# 			"last_run_start": "2026-08-28T10:20:00Z",
# 			"last_run_end": "2026-08-28T10:21:00Z",
# 			"last_run_status": "SUCCESS",
# 			"created_at": "2026-08-28T10:00:00Z",
# 			"updated_at": "2026-08-28T10:21:00Z"
# 		}
# 	]"""

# silver_timestamp = "2026-11-18-05:09:32"
# source_file_format = "parquet"

# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }

# CELL ********************

# from pyspark.sql.functions import lit, current_timestamp
# from notebookutils import mssparkutils
# import json

# metadata_array = json.loads(input_array)


# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }

# CELL ********************

# for table in metadata_array:
#     table_name = table['table_name']

#     try:
#         silver_df = (
#             spark.read.table(f"bronze.{table_name}")
#         )

#     except Exception as e:
#         print(f"Error processing bronze table: {e}")
#         notebookutils.notebook.exit(
#                         f"FAILED: Unable to process bronze table. Error: {str(e)}"
#         )
    
#     updated_df = silver_df.withColumn("silver_timestamp", lit(silver_timestamp)).withColumn("insert_timestamp", current_timestamp())

#     updated_df.write.mode("append").saveAsTable(f"silver.{table_name}")

# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }

# PARAMETERS CELL ********************

input_array = """[
		{
			"control_id": 1,
			"source_name": "SQL",
			"schema_name": "uber",
			"table_name": "customers",
			"load_type": "INCREMENTAL",
			"watermark_column": "updated_at",
			"last_watermark_value": "2026-08-28T10:15:00Z",
			"batch_size": 10000,
			"target_table": "bronze_customers",
			"is_active": true,
			"last_run_start": "2026-08-28T10:20:00Z",
			"last_run_end": "2026-08-28T10:21:00Z",
			"last_run_status": "SUCCESS",
			"created_at": "2026-08-28T10:00:00Z",
			"updated_at": "2026-08-28T10:21:00Z"
		}
	]"""

# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }

# CELL ********************

import json
metadata_array = json.loads(input_array)

# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }

# CELL ********************


for table in metadata_array:
    table_name = table['table_name']
    source_table = f"bronze.{table_name}"
    target_schema = "silver"
    sql_base_path = f"./builtin/{table_name}.sql"

    with open(sql_base_path, "r", encoding="utf-8") as file:
        raw_sql = file.read()

    rendered_sql = (
        raw_sql.replace("{source_view}", source_table)
        .replace("{target_schema}", target_schema)
    )

    for stmt in rendered_sql.split(";"):
        stmt = stmt.strip()

        if stmt and (
            line.stript() and not line.strip().startswith("--")
            for line in stmt.splitlines()
        ):
            spark.sql(stmt)

    print(f"Completed validation and MERGE for {table_name}")

# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }
