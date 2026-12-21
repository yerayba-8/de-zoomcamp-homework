# Módulo 2: orquestación de workflows con Kestra

## Contenido

- `docker-compose.yml`: Kestra v1.1 + Postgres (Kestra en `localhost:18080`, Postgres de datos en `5433`).
- `flows/`: flows del namespace `zoomcamp`.

| Flow | Qué hace |
|---|---|
| `03_getting_started_data_pipeline` | Pipeline de ejemplo: extracción, transformación con Python y consulta con DuckDB |
| `04_postgres_taxi` | Carga un mes de taxis (yellow/green) en Postgres: staging + `MERGE` con `unique_row_id` (idempotente) |
| `05_postgres_taxi_scheduled` | Igual que el 04, con triggers `Schedule` mensuales y `concurrency: limit: 1` para backfills |
| `06_gcp_kv` | Guarda en el KV Store la configuración de GCP (proyecto, región, bucket, dataset) |
| `07_gcp_setup` | Crea el bucket de GCS y el dataset de BigQuery |
| `08_gcp_taxi` | Carga un mes en GCS y BigQuery (tabla externa → tabla del mes → `MERGE`) |
| `09_gcp_taxi_scheduled` | Igual que el 08, programado y con `concurrency: limit: 1` |
| `10_chat_without_rag` / `11_chat_with_rag` | Comparación de respuestas de Gemini sin y con RAG |

## Credenciales

Ninguna clave está en el repositorio:

- Los flows leen la cuenta de servicio de GCP con `secret('GCP_CREDS')` y la API key de Gemini con `secret('GEMINI_API_KEY')`.
- Kestra recibe los secretos como variables de entorno `SECRET_*` (en base64) desde un archivo `.env_encoded` local, excluido de Git.
- El copiloto de IA lee `GEMINI_API_KEY` desde un archivo `.env` local, también excluido.

## Asignación: datos de 2021

Backfill del flow `05_postgres_taxi_scheduled` en los triggers `yellow_schedule` y `green_schedule`, de `2021-01-01` a `2021-07-31`:

| Mes | Yellow | Green |
|---|---|---|
| 2021-01 | 1,369,765 | 76,518 |
| 2021-02 | 1,371,708 | 64,572 |
| 2021-03 | 1,925,152 | 83,827 |
| 2021-04 | 2,171,187 | 86,941 |
| 2021-05 | 2,507,109 | 88,180 |
| 2021-06 | 2,834,264 | 86,737 |
| 2021-07 | 2,821,515 | 83,691 |

## Respuestas

| Pregunta | Respuesta |
|---|---|
| 1. Tamaño sin comprimir de `yellow_tripdata_2020-12.csv` | 128.3 MiB |
| 2. Valor renderizado de `file` (green, 2020, 04) | `green_tripdata_2020-04.csv` |
| 3. Filas de yellow en 2020 | 24,648,499 |
| 4. Filas de green en 2020 | 1,734,051 |
| 5. Filas de yellow en marzo de 2021 | 1,925,152 |
| 6. Zona horaria de Nueva York en un `Schedule` | `timezone: America/New_York` |

### Pregunta 1

El flow borra los archivos de la ejecución al terminar (`purge_files`). Para ver el tamaño, se ejecutó `04_postgres_taxi` (yellow, 2020, 12) con `disabled: true` en `purge_files`: **Outputs → `extract` → `outputFiles`**.

### Pregunta 2

La variable es `{{inputs.taxi}}_tripdata_{{inputs.year}}-{{inputs.month}}.csv`, que con esos inputs se renderiza como `green_tripdata_2020-04.csv`.

### Preguntas 3, 4 y 5

```sql
-- 3
SELECT COUNT(*) FROM public.yellow_tripdata
WHERE filename LIKE 'yellow_tripdata_2020-%';

-- 4
SELECT COUNT(*) FROM public.green_tripdata
WHERE filename LIKE 'green_tripdata_2020-%';

-- 5
SELECT COUNT(*) FROM public.yellow_tripdata
WHERE filename = 'yellow_tripdata_2021-03.csv';
```

### Pregunta 6

```yaml
triggers:
  - id: schedule
    type: io.kestra.plugin.core.trigger.Schedule
    cron: "0 9 1 * *"
    timezone: America/New_York
```

`America/New_York` (formato IANA) aplica el horario de verano automáticamente; `EST` o `UTC-5` son desfases fijos.
