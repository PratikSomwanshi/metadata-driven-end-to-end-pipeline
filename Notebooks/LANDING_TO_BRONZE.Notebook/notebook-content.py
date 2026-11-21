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

# PARAMETERS CELL ********************

input_array = """[
		{
			"control_id": 1,
			"source_name": "ADLS",
			"schema_name": "uber",
			"table_name": "deliveries",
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

bronze_timestamp = "2026-11-18-05:09:32"
source_file_format = "parquet"

# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }

# CELL ********************

from pyspark.sql.functions import lit, current_timestamp
from notebookutils import mssparkutils
import json

metadata_array = json.loads(input_array)

# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }

# CELL ********************

def save_to_bronze_table(bronze_df, mode="append"):
    updated_df = bronze_df.withColumn("bronze_timestamp", lit(bronze_timestamp)).withColumn("insert_timestamp", current_timestamp())

    updated_df.write.mode(mode).saveAsTable(f"bronze.{table_name}")


# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }

# CELL ********************

for i in metadata_array:
    table_name = i["table_name"]
    source_name = i["source_name"].lower()

    if source_name == 'sql':

        file_path = (
        f"Files/landing/"
        f"{source_name}/{table_name}/{table_name}_{bronze_timestamp}.{source_file_format}"
        )


        try:
            if not mssparkutils.fs.exists(file_path):
                print(f"No files found at: {file_path}")
                notebookutils.notebook.exit("SUCCESS: No files to process")

            bronze_df = (
                spark.read.format("parquet").load(file_path)
            )

            save_to_bronze_table(bronze_df)


        except Exception as e:
            print(f"Error processing landing files: {e}")
            
    
    elif source_name == "adls":
        
        try:
            file_path = (
                f"Files/landing/"
                f"{source_name}/{table_name}/{table_name}_{bronze_timestamp}.{source_file_format}"
            )

            bronze_df = (
                spark.read.format(source_file_format).load(file_path)
            )

            save_to_bronze_table(bronze_df, "overwrite")
            
        except Exception as e:
            print(f"Error processing landing files: {e}")
            


# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }
