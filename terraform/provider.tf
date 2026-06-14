terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }
}

provider "google" {
  credentials = file("gcp-creds.json")
  project     = var.project_id
  region      = var.region
  zone        = var.zone
}
