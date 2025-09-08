# ADF End-to-End (Blob → SQL → Power BI) con trazabilidad
Proyecto de laboratorio de bajo coste con:
- Azure Data Factory (ingesta y orquestación)
- Azure Blob Storage (zona raw)
- Azure SQL Database (staging + curated)
- Log Analytics (trazabilidad)
- Power BI (consumo)

## Estructura
- `data/` → CSV de ejemplo
- `sql/` → Esquemas y SP de MERGE
- `docs/` → Diagramas y notas
- `infra/` → (Opcional) IaC
- `powerbi/` → Informes/Datasets (si aplican)
- `notebooks/` → (Opcional)

## Pasos rápidos
1. Subir `data/customers_raw.csv` a Blob (`raw/`).
2. Ejecutar `sql/01_schema.sql` en Azure SQL.
3. En ADF: Copy Activity (Blob→stg) + SP Activity (MERGE).
4. Log Analytics: consultas KQL de trazabilidad.
5. Power BI: conectar a Azure SQL y visualizar `dbo.customers`.

> Autor: puertanaliza
