# DevOps IaC Lab — Terraform + Ansible

A hands-on infrastructure automation project demonstrating the full provisioning-to-configuration pipeline: **Terraform** provisions cloud infrastructure on Google Cloud Platform, and **Ansible** configures it into a working server environment — with dynamic inventory tying the two together.

This project was built as a practical learning lab to solidify Infrastructure as Code (IaC) and configuration management fundamentals, simulating real-world DevOps workflows on a free-tier GCP account.

---

## Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                         Terraform                              │
│  Provisions 2x e2-micro VMs on GCP (Ubuntu 22.04 LTS Minimal) │
│  + Firewall rules (SSH, HTTP)                                 │
│  + Injects SSH public key via instance metadata               │
└───────────────────────────┬───────────────────────────────────┘
                              │ outputs instance IPs
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                          Ansible                               │
│  Dynamic inventory (google.cloud.gcp_compute) discovers       │
│  running instances directly from GCP — no manual IP tracking  │
│                                                                 │
│  Roles applied to each node:                                  │
│   ├── nginx     → web server, Jinja2 templated config         │
│   ├── fail2ban  → SSH brute-force protection                  │
│   ├── certbot   → TLS certificate tooling                      │
│   └── docker    → container runtime + user group setup        │
│                                                                 │
│  Secrets managed via Ansible Vault (encrypted at rest)         │
└─────────────────────────────────────────────────────────────┘
```

---

## Tech Stack

| Tool | Purpose |
|---|---|
| **Terraform** | Provisions GCP Compute Engine instances and firewall rules |
| **Ansible** | Configuration management — installs and configures services |
| **Ansible Vault** | Encrypts sensitive variables (passwords, API keys) |
| **Google Cloud Platform** | Infrastructure provider (Compute Engine, e2-micro) |
| **Dynamic Inventory** | `google.cloud.gcp_compute` plugin — auto-discovers live infrastructure |

---

## Project Structure

```
devops-iac-lab/
├── terraform/
│   ├── provider.tf       # GCP provider configuration
│   ├── variables.tf      # Project ID, region, zone, machine type
│   ├── main.tf            # VM instances + firewall rules
│   └── outputs.tf         # Exposes instance IPs and names
│
└── ansible/
    ├── site.yml            # Main playbook — applies all roles
    ├── ansible.cfg         # Vault password file config
    ├── gcp.yml.example     # Dynamic inventory template
    ├── group_vars/
    │   └── all/
    │       └── secrets.yml # Vault-encrypted secrets
    └── roles/
        ├── nginx/
        ├── fail2ban/
        ├── certbot/
        └── docker/
```

---

## How It Works

### 1. Provision Infrastructure
```bash
cd terraform
terraform init
terraform plan
terraform apply
```
This creates two `e2-micro` VMs (`tf-node-1`, `tf-node-2`) running Ubuntu 22.04 LTS Minimal, with firewall rules allowing SSH (22) and HTTP (80), and injects the operator's SSH public key via instance metadata.

### 2. Discover Infrastructure Dynamically
```bash
cd ../ansible
ansible-inventory -i gcp.yml --list
```
Instead of manually copying IP addresses, Ansible queries GCP directly and builds the inventory from whatever infrastructure currently exists.

### 3. Configure the Servers
```bash
ansible-playbook -i gcp.yml site.yml --vault-password-file ~/.vault_pass
```
This applies all roles — installing and configuring Nginx, Fail2ban, Certbot, and Docker — across both nodes idempotently.

### 4. Destroy and Rebuild
```bash
cd ../terraform
terraform destroy
terraform apply
```
Re-running the dynamic inventory query after this shows the new instances automatically — **no manual reconfiguration needed**. Infrastructure is disposable; configuration is repeatable.

---

## Key Concepts Demonstrated

- **Idempotency** — playbooks can run repeatedly with no unintended side effects; only changes are applied
- **Roles** — modular, reusable Ansible structure (tasks, handlers, templates, defaults, vars)
- **Handlers** — services restart only when their configuration actually changes
- **Templates (Jinja2)** — dynamic configuration files driven by variables
- **Ansible Vault** — secrets encrypted at rest, decrypted only at runtime
- **Conditionals & Loops** — environment-aware tasks and bulk operations
- **Dynamic Inventory** — infrastructure state is queried live from the cloud provider, closing the loop between Terraform and Ansible

---

## Setup Notes

This project was built and tested on:
- **Control node**: WSL2 (Ubuntu) on Windows
- **Managed nodes**: GCP Compute Engine `e2-micro` instances (free trial credits)
- **Authentication**: SSH key-based, GCP service account (JSON key) for Terraform

Sensitive files (`gcp-creds.json`, `.vault_pass`, populated `gcp.yml`, `inventory.ini`, Terraform state) are excluded via `.gitignore`. Use `gcp.yml.example` as a template for your own credentials and paths.

---

## Lessons Learned

- GCP image family naming conventions don't always match documentation examples (`ubuntu-minimal-2204-lts` vs `ubuntu-2204-lts-minimal`)
- IAM role propagation can cause transient permission errors immediately after creating a service account
- Dynamic inventory requires matching Python dependencies (`google-auth`) for the interpreter Ansible actually uses
- Handler naming must be unique across roles to avoid notification conflicts in multi-role playbooks

---

## Author

**Dennis Murimi** — DevOps Engineer | Infrastructure & Automation Specialist
[GitHub](https://github.com/munyua-arch)
