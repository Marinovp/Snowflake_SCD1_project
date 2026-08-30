# ETL SCD1 using Snowflake Tasks, Streams and Stored Procedures

A pipeline that handles full data loads and change data (CDC) files from a Python process, stores the data in AWS S3, and uses Snowflake's native features — Snowpipe, Streams, Tasks, and Stored Procedures — to automatically load and update a `CUSTOMER` table with SCD Type 1 logic.

## Contents

- [What is a Slowly Changing Dimension (SCD) Type 1?](#what-is-a-slowly-changing-dimension-scd-type-1)
- [Scenario](#scenario)
- [Architecture](#architecture)
- [How It Works](#how-it-works)
- [Benefits](#benefits)

## What is a Slowly Changing Dimension (SCD) Type 1?

Slowly Changing Dimensions are dimensions (like Customer, Product, Employee) whose attributes change slowly over time, not every day like transactions. For example:

- A customer changes their email address.
- A product gets a new description.
- An employee updates their job title.

**SCD Type 1 simply overwrites the old data with the new data.** No history is kept and only the latest value is stored, so when something changes the old value is lost forever.

## Scenario

John Doe already exists in both source and target with the same email:

**Source — `CUSTOMER`**

| Customer_id | Name     | Email            |
| ----------- | -------- | ---------------- |
| 1           | John Doe | john@example.com |

**Target — `CUSTOMER`**

| Customer_id | Name     | Email            |
| ----------- | -------- | ---------------- |
| 1           | John Doe | john@example.com |

John then updates his email to `john.new@example.com`. The change arrives in the source, and SCD Type 1 overwrites the target in place — the old address is gone:

**Source — `CUSTOMER`**

| Customer_id | Name     | Email                |
| ----------- | -------- | -------------------- |
| 1           | John Doe | john.new@example.com |

**Target — `CUSTOMER`**

| Customer_id | Name     | Email                |
| ----------- | -------- | -------------------- |
| 1           | John Doe | john.new@example.com |

## Architecture

<!-- Architecture diagram to be added. -->

## How It Works

### 1. Data Upload

A Python script (running in an Anaconda Cloud notebook) takes the downloaded full extracts and incremental change files from your local machine and uploads them to a designated S3 bucket. The dataset is already shared as part of the project.

### 2. Storage Integration

AWS S3 and Snowflake are connected via:

- **Storage Integration** — a secure way for Snowflake to read files from S3. IAM role creation is not part of this project as it was created on a different one and remain on my account since its in use for my snowflake account
- **External Stage** — defines the S3 location inside Snowflake.

### 3. Automated Data Load with Snowpipe

Snowpipe continuously monitors the S3 stage. When new files arrive (full or CDC), it automatically copies the data into a customer source table (`CUSTOMER_SOURCE`).

> ✅ **Benefit:** Fully automated, near real-time ingestion without manual loading.

### 4. Change Processing with Streams

A Stream is defined on the `CUSTOMER_SOURCE` table and tracks new or changed rows that were loaded by Snowpipe.

> ✅ **Benefit:** Snowflake knows exactly which rows are new or updated, making incremental processing simple.

### 5. Automated Processing with Tasks & Stored Procedures

A Task runs on a schedule (or continuously) and calls a Stored Procedure. The Stored Procedure:

1. Reads the change data from the Stream.
2. Merges it into the target `CUSTOMER` table using SCD Type 1 logic, typically with a `MERGE` statement:
   - If the customer ID exists → update the changed attributes (e.g. overwrite address or email).
   - If the customer ID is new → insert it.

> ✅ **Benefit:** The entire SCD1 flow is automated — no manual steps to merge data.

## Benefits

- Automated full & incremental loads.
- Zero manual file handling — everything runs on the Snowflake side once data lands in S3.
- No duplicate work — the Stream ensures only new/changed rows are processed.
- SCD1 logic guarantees the `CUSTOMER` table always has the latest values; old data is overwritten as required.
