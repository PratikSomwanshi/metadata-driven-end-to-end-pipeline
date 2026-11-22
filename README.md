# Modern Data Engineering Pipeline | Microsoft Fabric

## Project Overview

An end-to-end data engineering solution built using **Microsoft Fabric** to ingest, transform, validate, and serve data from multiple sources. The project follows a **Medallion Lakehouse Architecture (Bronze, Silver, and Gold)** to deliver reliable, analytics-ready datasets for business reporting.

## Data Architecture

<!-- Replace the placeholder below with your architecture diagram -->

![Data Architecture Diagram](./Architecture/Project_Architecture.png)

_End-to-end architecture illustrating data ingestion, orchestration, transformation, monitoring, and reporting._

## Data Sources

- **Azure SQL Database** – Structured relational data.
- **Azure Data Lake Storage (ADLS)** – File-based data sources.
- **REST APIs** – External data ingestion.

## Architecture & Implementation

| Component             | Implementation                                                                                                                                                                               |
| --------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Orchestration         | Microsoft Fabric Data Factory                                                                                                                                                                |
| Landing Layer         | Centralized raw data ingestion into Lakehouse                                                                                                                                                |
| Bronze Layer          | Raw ingested data                                                                                                                                                                            |
| Silver Layer          | Data cleansing, validation, and transformation using table-specific SQL scripts. Implemented SQL MERGE statements for incremental loading to insert new records and update existing records. |
| Gold Layer            | Business-level transformations and analytics-ready datasets                                                                                                                                  |
| Processing Engine     | Apache Spark (PySpark & Spark SQL)                                                                                                                                                           |
| Incremental Ingestion | Timestamp-based filtering in Data Factory to retrieve only records modified after the last successful load, avoiding unnecessary full data extraction.                                       |
| Monitoring            | Azure Logic Apps for email failure notifications                                                                                                                                             |
| Reporting             | Power BI dashboards                                                                                                                                                                          |

## Key Features

- Integrated data ingestion from Azure SQL, ADLS, and REST APIs.
- Implemented centralized Landing Layer for raw data storage.
- Designed a Medallion Architecture with Bronze, Silver, and Gold layers.
- Implemented **timestamp-based incremental data extraction** in Data Factory to process only newly added or modified records.
- Used **SQL MERGE statements** in the Silver Layer to perform incremental inserts and updates, avoiding full table reloads.
- Developed table-specific SQL scripts to handle individual validation and transformation requirements.
- Executed SQL transformation scripts using Spark for Silver and Gold processing.
- Integrated Logic Apps for automated pipeline failure notifications through email.
- Built Power BI dashboards for business insights and reporting. |

## Technology Stack

**Microsoft Fabric | Data Factory | Lakehouse | Apache Spark | PySpark | Spark SQL | SQL | Azure SQL | ADLS Gen2 | REST APIs | Azure Logic Apps | Power BI**

## Project Outcome

Delivered a centralized and scalable data pipeline that integrates multiple data sources, applies structured data quality and transformation processes, and provides analytics-ready data for business intelligence and reporting.
