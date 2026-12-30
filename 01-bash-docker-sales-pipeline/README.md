# Containerized Sales Processing Pipeline

## Overview

A containerized batch data pipeline that processes sales CSV
files from multiple Moroccan cities, performs basic validation,
calculates total sales revenue and generates a consolidated report.

## Technologies

- Bash
- AWK
- Linux
- Docker
- Docker Compose
- HTML

## Pipeline Architecture

```mermaid
flowchart TD
    A["Incoming CSV files"] --> B

    subgraph Docker Compose
        subgraph Processor Container
            B["Bash script"]
            C["Header validation"]
            D["AWK aggregation"]
            E["Sleep 10 seconds"]
            B --> C
            C -->|Valid| D
            D --> E
            E --> B
        end

        subgraph Viewer Container
            F["Nginx Alpine"]
            G["HTML Dashboard"]
            F --> G
        end
    end

    C -->|Invalid| H["errors/"]
    D --> I["result/report.csv"]
    D --> J["archive/"]
    B --> K["logs/"]
    I -->|Read-only mount| F
    G --> L["localhost:8080"]
```

## Features

- Automated CSV ingestion
- Basic header validation
- Revenue aggregation using AWK
- Temporary file management
- File archiving
- Timestamped execution logs
- Containerized execution

## Getting Started

### Prerequisites

- Docker
- Docker Compose

### Prepare sample data

```bash
mkdir -p incoming
cp sample-data/*.csv incoming/
```

### Start the pipeline

```bash
docker compose up --build
```

### Inspect the results

```bash
cat result/report.csv
```

## Example Output

Illustrative sales report:

| ID | Date | City | Sum |
|----|------|------|-----|
| 1 | 2026-12-30 | Agadir | 12500.00 |
| 2 | 2026-12-30 | Casablanca | 18750.00 |
| 3 | 2026-12-30 | Tanger | 14200.00 |

## Current Limitations

- Assumes one city per input file.
- Supports simple comma-separated CSV files.
- Duplicate file ingestion is not yet prevented.

## Future Improvements

- Implement idempotent processing.
- Add schema and data type validation.
- Introduce automated tests.
- Store aggregated results in PostgreSQL.
- Schedule pipeline execution.

## Learning Objectives

This lab explores Linux automation, batch data processing,
file lifecycle management and containerized workloads.