# Premissas
# 1 - Existir VPC com subnet em us-central1
# 2 - Private Service Connect habilitado na subnet
# 3 - Cloud NAT Gateway configurado na VPC 

provider "google" {
  project = var.project_id
  region  = var.region
}

variable "project_id" {
  description = "The ID of the Google Cloud Project."
  type        = string
  # Example: "halogen-valve-453416-n5"
}

variable "runtime_service_account" {
  description = "A SA usada pelo Runtime do Colab Enterprise"
  type        = string
  # Exemplo: "123456789-compute@developer.gserviceaccount.com"
}

variable "region" {
  description = "The Google Cloud region to use for resources."
  type        = string
  default     = "us-central1"
}

variable "user_email" {
  description = "The email address of the user needing permissions."
  type        = string
  # Example: "user@example.com"
}

# --- API Enablement ---
resource "google_project_service" "service_usage" {
  project = var.project_id
  service = "serviceusage.googleapis.com"
  disable_on_destroy = false
}

resource "google_project_service" "compute" {
  project = var.project_id
  service = "compute.googleapis.com"
  disable_on_destroy = false
  depends_on = [google_project_service.service_usage]
}

resource "google_project_service" "ai_platform" {
  project = var.project_id
  service = "aiplatform.googleapis.com"
  disable_on_destroy = false
  depends_on = [google_project_service.service_usage]
}

resource "google_project_service" "dataform" {
  project = var.project_id
  service = "dataform.googleapis.com"
  disable_on_destroy = false
  depends_on = [google_project_service.service_usage]
}

resource "google_project_service" "storage" {
  project = var.project_id
  service = "storage.googleapis.com"
  disable_on_destroy = false
  depends_on = [google_project_service.service_usage]
}

resource "google_project_service" "iam" {
  project = var.project_id
  service = "iam.googleapis.com"
  disable_on_destroy = false
  depends_on = [google_project_service.service_usage]
}

resource "google_project_service" "iamcredentials" {
  project = var.project_id
  service = "iamcredentials.googleapis.com"
  disable_on_destroy = false
  depends_on = [google_project_service.iam]
}

resource "google_project_service" "bigquery" {
  project = var.project_id
  service = "bigquery.googleapis.com"
  disable_on_destroy = false
  depends_on = [google_project_service.service_usage]
}

resource "google_project_service" "logging" {
  project = var.project_id
  service = "logging.googleapis.com"
  disable_on_destroy = false
  depends_on = [google_project_service.service_usage]
}

resource "google_project_service" "dataflow" {
  project = var.project_id
  service = "dataflow.googleapis.com"
  disable_on_destroy = false
  depends_on = [google_project_service.service_usage]
}

# --- IAM Permissions for the User ---
resource "google_project_iam_member" "user_aiplatform_user" {
  project = var.project_id
  role    = "roles/aiplatform.user"
  member  = "user:${var.user_email}"
}

resource "google_project_iam_member" "user_colab_admin" {
  project = var.project_id
  role    = "roles/aiplatform.colabEnterpriseAdmin"
  member  = "user:${var.user_email}"
}

resource "google_project_iam_member" "user_storage_admin" {
  project = var.project_id
  role    = "roles/storage.admin"
  member  = "user:${var.user_email}"
}

resource "google_project_iam_member" "user_service_account_user" {
  project = var.project_id
  role    = "roles/iam.serviceAccountUser"
  member  = "user:${var.user_email}"
}

resource "google_project_iam_member" "user_serviceusage_viewer" {
  project = var.project_id
  role    = "roles/serviceusage.serviceUsageViewer"
  member  = "user:${var.user_email}"
}

resource "google_project_iam_member" "user_dataform_creator" {
  project = var.project_id
  role    = "roles/dataform.codeCreator"
  member  = "user:${var.user_email}"
}

resource "google_project_iam_member" "user_compute_network_user" {
  project = var.project_id
  role    = "roles/compute.networkUser"
  member  = "user:${var.user_email}"
}

resource "google_project_iam_member" "user_bigquery_data_editor" {
  project = var.project_id
  role    = "roles/bigquery.dataEditor"
  member  = "user:${var.user_email}"
}

# To run BigQuery jobs, the user also needs bigquery.jobs.create permission
resource "google_project_iam_member" "user_bigquery_user" {
  project = var.project_id
  role    = "roles/bigquery.user"
  member  = "user:${var.user_email}"
}

resource "google_project_iam_member" "user_logging_viewer" {
  project = var.project_id
  role    = "roles/logging.viewer"
  member  = "user:${var.user_email}"
}

resource "google_project_iam_member" "sa_vertex_ai_service_agent" {
  project = var.project_id
  role    = "roles/aiplatform.serviceAgent"
  member  = "serviceAccount:${var.runtime_service_account}"
}

