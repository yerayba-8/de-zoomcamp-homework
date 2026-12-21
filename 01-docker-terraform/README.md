# Módulo 1: Docker, SQL y Terraform

## Contenido

- `pipeline/`: ingesta de datos de taxis en Postgres con Docker y Docker Compose.
  - `ingest_data.py`: ingesta de CSV por chunks (CLI con `click`).
  - `ingest_parquet.py`: ingesta del Parquet de green taxi de noviembre de 2025.
  - `docker-compose.yaml`: Postgres (`5433:5432`) + pgAdmin (`8085:80`).
  - `dockerfile`, `dockerfile.uv`: imagen del pipeline (con `pip` y con `uv`).
- `terraform/`: bucket de GCS y dataset de BigQuery (`basic/` con valores fijos y `variables/` con variables).

## Cómo ejecutarlo

```bash
cd pipeline
curl -O https://d37ci6vzurychx.cloudfront.net/trip-data/green_tripdata_2025-11.parquet
curl -LO https://github.com/DataTalksClub/nyc-tlc-data/releases/download/misc/taxi_zone_lookup.csv
docker compose up -d
uv run python ingest_parquet.py     # Inserted: 46912
```

## Respuestas

| Pregunta | Respuesta |
|---|---|
| 1. Versión de `pip` en `python:3.13` | 26.2.2 |
| 2. Host y puerto de pgAdmin hacia Postgres | `db:5432` y `postgres:5432` |
| 3. Viajes de 1 milla o menos (noviembre de 2025) | 8,007 |
| 4. Día con el viaje más largo (< 100 millas) | 2025-11-14 (88.03 millas) |
| 5. Zona de recogida con más importe el 18/11/2025 | East Harlem North (9,281.92) |
| 6. Destino con la mayor propina desde East Harlem North | Yorkville West (81.89) |
| 7. Flujo de Terraform | `terraform init`, `terraform apply -auto-approve`, `terraform destroy` |

### Pregunta 1

```bash
docker run -it --rm --entrypoint=bash python:3.13
pip --version
```

### Pregunta 2

pgAdmin se conecta desde dentro de la red de Compose, así que usa el puerto interno `5432` (el `5433` solo existe en el host). El host puede ser el nombre del servicio (`db`) o el `container_name` (`postgres`).

### Pregunta 3

```sql
SELECT count(*)
FROM green_taxi_trips
WHERE lpep_pickup_datetime >= '2025-11-01'
  AND lpep_pickup_datetime <  '2025-12-01'
  AND trip_distance <= 1;
```

### Pregunta 4

```sql
SELECT
    CAST(lpep_pickup_datetime AS DATE) AS dia,
    MAX(trip_distance) AS max_distancia
FROM green_taxi_trips
WHERE trip_distance < 100
  AND lpep_pickup_datetime >= '2025-11-01'
  AND lpep_pickup_datetime <  '2025-12-01'
GROUP BY dia
ORDER BY max_distancia DESC
LIMIT 1;
```

### Pregunta 5

```sql
SELECT
    z."Zone" AS zona,
    ROUND(SUM(gt.total_amount)::numeric, 2) AS total
FROM green_taxi_trips gt
JOIN zones z
  ON gt."PULocationID" = z."LocationID"
WHERE gt.lpep_pickup_datetime >= '2025-11-18'
  AND gt.lpep_pickup_datetime <  '2025-11-19'
GROUP BY zona
ORDER BY total DESC
LIMIT 1;
```

### Pregunta 6

```sql
SELECT
    z."Zone"  AS zona_recogida,
    zd."Zone" AS zona_destino,
    MAX(gt.tip_amount) AS max_propina
FROM green_taxi_trips gt
JOIN zones z
  ON gt."PULocationID" = z."LocationID"
JOIN zones zd
  ON gt."DOLocationID" = zd."LocationID"
WHERE z."Zone" = 'East Harlem North'
  AND gt.lpep_pickup_datetime >= '2025-11-01'
  AND gt.lpep_pickup_datetime <  '2025-12-01'
GROUP BY 1, 2
ORDER BY 3 DESC
LIMIT 1;
```

### Pregunta 7

`terraform init` descarga el provider, `terraform apply -auto-approve` crea los recursos sin pedir confirmación y `terraform destroy` los borra.
