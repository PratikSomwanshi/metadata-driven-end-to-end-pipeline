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

metadata_array = {
    1: "fact_order_performance.sql",
    2: "dim_customer_360.sql",
    3: "agg_restaurant_menu_performance.sql"
}

# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }

# CELL ********************


for sql_file_id, sql_file_name in metadata_array.items():
    sql_base_path = f"./builtin/{sql_file_name}"

    with open(sql_base_path, "r", encoding="utf-8") as file:
        raw_sql = file.read()

    for stmt in raw_sql.split(";"):
        stmt = stmt.strip()

        if stmt and (
            line.stript() and not line.strip().startswith("--")
            for line in stmt.splitlines()
        ):
            spark.sql(stmt)

    print(f"Completed validation and MERGE for {sql_base_path}")

# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }
