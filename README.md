# Data Engineering Zoomcamp: mis soluciones

Soluciones de los homeworks del [Data Engineering Zoomcamp](https://github.com/DataTalksClub/data-engineering-zoomcamp) de DataTalks.Club, en modo autoguiado.

| Módulo | Tema | Carpeta |
|---|---|---|
| 1 | Docker, Postgres, SQL y Terraform | [01-docker-terraform](01-docker-terraform/) |
| 2 | Orquestación de workflows con Kestra | [02-workflow-orchestration](02-workflow-orchestration/) |

Las credenciales (clave de la cuenta de servicio de GCP, API key de Gemini) **no** están en el repositorio: los flows las leen con `secret()` y la configuración no sensible con `kv()`.
