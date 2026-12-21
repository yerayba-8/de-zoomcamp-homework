terraform {
    required_providers {
        google = {
            source = "hashicorp/google"
            version = "4.51.0"
        }
    }
}

provider "google" {
    # Credenciales solo necesitan ser introducidas si no se tiene GOOGLE_APPLICATION_CREDENTIALS
    # credentials =
    project = "dtc-de-course-515715"
    region = "us-central1"
}

resource "google_storage_bucket" "data-lake-bucket" {
    name = "dtc-de-course-515715-data-lake"
    location = "US"
    # Opcional pero configuraciónes recomendadas
    storage_class = "STANDARD"
    uniform_bucket_level_access = true


    versioning {
        enabled = true
    }

    lifecycle_rule {
        action {
            type = "Delete"
        }
        condition {
            age = 30 //days
        }
    }


    force_destroy = true
}

resource "google_bigquery_dataset" "dataset" {
    dataset_id = "zoomcamp_dataset"
    project = "dtc-de-course-515715"
    location = "US"
}