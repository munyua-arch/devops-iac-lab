variable "project_id" {
  description = "GCP Project ID"
  type        = string
  default     = "devops-sre-501113"
}

variable "region" {
  description = "GCP Region"
  type        = string
  default     = "us-central1"
}

variable "zone" {
  description = "GCP Zone"
  type        = string
  default     = "us-central1-a"
}

variable "machine_type" {
  description = "VM machine type"
  type        = string
  default     = "e2-standard-2"
}

variable "ssh_user" {
  description = "SSH username"
  type        = string
  default     = "afronovaautomations"
}

variable "ssh_pub_key_path" {
  description = "Path to SSH public key"
  type        = string
  default     = "~/.ssh/id_ed25519.pub"
}

