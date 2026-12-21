variable "credentials" {
    description = "Mis credenciales"
    default = "/Users/yeraybueno/.gcp/zoomcamp-key.json"
}

variable "project" {
    description = "Project"
    default = "dtc-de-course-515715"
}

variable "region" {
    description = "Region"
    default = "us-central1"
}

variable "location" {
    description = "Project Location"
    default = "US"
}

variable "bq_dataset_name" {
    description = "My BigQuery Dataset Name"
    default = "zoomcamp_dataset"
}

variable "gcs_bucket_name" {
  description = "My Storage Bucket Name"
  #Update the below to a unique bucket name
  default     = "dtc-de-course-515715-data-lake"
}

variable "gcs_storage_class" {
  description = "Bucket Storage Class"
  default     = "STANDARD"
}