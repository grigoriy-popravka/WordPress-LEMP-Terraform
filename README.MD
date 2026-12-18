	# Multi-Environment WordPress Infrastructure on Yandex Cloud (Terraform + cloud-init)

A modular Infrastructure as Code (IaC) project that provisions a multi-tier **LEMP-based WordPress** architecture on **Yandex Cloud** with isolated `dev` and `prod` environments.

Designed to demonstrate production-oriented DevOps practices: reusable Terraform modules, isolated state per environment, network segmentation, Managed MySQL integration via internal DNS, and automated zero-touch VM bootstrapping via `cloud-init`.

---

## Architecture Overview

Each environment (`dev` and `prod`) runs in its own isolated VPC network with separated Compute and Database tiers:

```text
Internet
   │
   ▼  HTTP (80) / SSH (22)
┌─────────────────────────────────────────────────────────────────────────┐
│ Yandex Cloud VPC (Isolated per env: dev / prod)                         │
│                                                                         │
│  ┌────────────────────────────────┐                                     │
│  │ Compute Tier (wp_sg_vm)        │                                     │
│  │  • Ubuntu 22.04 VM (nat=true)  │   MySQL 3306 (SSL/TLS)              │
│  │  • Nginx ──► PHP 8.1-FPM       ├──────────────────────────┐          │
│  │    (Unix domain socket)        │                          │          │
│  │  • Bootstrapped via cloud-init │                          ▼          │
│  └────────────────────────────────┘  ┌───────────────────────┴────────┐ │
│                                      │ Database Tier (wp_sg_db)       │ │
│                                      │  • Managed MySQL (1 host,10GB) │ │
│                                      │  • c-<wp_cluster.id>.rw.mdb    │ │
│                                      │    .yandexcloud.net            │ │
│                                      └────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────────────────┘
```

### Key Architectural Decisions

* **Directory-per-Environment Isolation (`dev/` & `prod/`):** Each environment maintains its own independent Terraform state (`tfstate`), reducing blast radius during changes and mirroring real-world staging/production separation.
* **Modular Design (`modules/`):** Infrastructure is split into reusable local modules (`vpc`, `sg`, `vm`, `db`) for consistent provisioning and DRY configuration.
* **Least-Privilege Security Groups:**
  * `wp_sg_vm` allows inbound web traffic (`80`/`443`) and outbound traffic required for database connections, DNS, OS updates, and `cloud-init`.
  * `wp_sg_db` restricts inbound TCP `3306` **exclusively** to traffic originating from `wp_sg_vm` (using security group ID referencing).
* **Managed MySQL Integration (`c-${yandex_mdb_mysql_cluster.wp_cluster.id}.rw.mdb.yandexcloud.net`):** The cluster runs a **single host** to keep lab/portfolio costs low. Rather than hardcoding the individual host FQDN (`host[0].fqdn`), the `db` module exports the cluster-level read-write endpoint:
  ```hcl
  "c-${yandex_mdb_mysql_cluster.wp_cluster.id}.rw.mdb.yandexcloud.net"
  ```
  Resolved via **Yandex Cloud DNS**, this keeps the WordPress configuration decoupled from the underlying host.
* **Automated Bootstrapping with `cloud-init`:** On first boot, the VM installs `nginx`, `php-fpm`, and `php-mysql`, writes the Nginx virtual host, downloads WordPress, generates `wp-config.php`, locks down permissions, and restarts services.
* **1:1 Static NAT:** The public-facing WordPress VM uses `nat = true` to map a public IPv4 address directly to its private VPC interface.

---

## Project Structure

```text
.
├── .terraformrc            # Redirects Yandex Cloud rovider's downloading to Yandex Cloud's official mirror
├── authorized_key.json     # Service Account key
├── project/
│   ├── dev/                # Development environment root module
│   │   ├── main.tf
│   │   ├── outputs.tf
│   │   ├── providers.tf
│   │   └── variables.tf
│   ├── modules/            # Reusable Terraform modules
│   │   ├── db/             # Yandex Managed Service for MySQL cluster
│   │   │   ├── main.tf
│   │   │   ├── outputs.tf
│   │   │   ├── variables.tf
│   │   │   └── versions.tf
│   │   ├── sg/             # Security Groups (VM & DB tiers)
│   │   │   ├── main.tf
│   │   │   ├── outputs.tf
│   │   │   ├── variables.tf
│   │   │   └── versions.tf
│   │   ├── vm/             # Compute instance + inline cloud-init configuration
│   │   │   ├── main.tf
│   │   │   ├── outputs.tf
│   │   │   ├── variables.tf
│   │   │   └── versions.tf
│   │   └── vpc/            # VPC network and subnets
│   │       ├── main.tf
│   │       ├── outputs.tf
│   │       ├── variables.tf
│   │       └── versions.tf
│   └── prod/               # Production environment root module
│       ├── main.tf
│       ├── outputs.tf
│       ├── providers.tf
│       └── variables.tf
└── README.MD
```

---

## Prerequisites

* [Terraform](https://developer.hashicorp.com/terraform/downloads) `>= 1.5`
* [Yandex Cloud CLI (`yc`)](https://yandex.cloud/docs/cli/quickstart) configured with an authorized profile
* An existing Yandex Cloud **Cloud ID** and **Folder ID**
* An SSH key pair on your local machine (e.g., `~/WordPress-LEMP-Terraform/project/.ssh/wp_vm_key.pub`)

---

## Usage

### 1. Clone the Repository

```bash
git clone https://github.com/grigoriy-popravka/WordPress-LEMP-Terraform.git
cd WordPress-LEMP-Terraform
```

### 2. Configure Environment Variables

Place your Yandex Cloud service account key at the root of the repository (`./authorized_key.json`).

Navigate to the target environment (`project/dev` or `project/prod`):

```bash
cd project/dev
```

1. **Configure the provider (`providers.tf`):** Open `providers.tf` and set your Yandex Cloud values:
   * `zone` — target availability zone (e.g., `ru-central1-a`)
   * `folder_id` — your Yandex Cloud Folder ID
   * `service_account_key_file` — path to your service account key (e.g., `../../authorized_key.json`)

2. **Configure module inputs (`main.tf` / `variables.tf`):** Review `main.tf` (where environment-specific values are passed directly into each module) and `variables.tf`. Update the required inputs—such as `ssh_public_key_path` and database credentials—before initializing Terraform.


### 3. Deploy Infrastructure

Because each environment maintains its own isolated Terraform state, run the commands separately inside each environment directory:

**Deploy `dev`:**

```bash
cd project/dev
terraform init
terraform validate
terraform plan
terraform apply
```

**Deploy `prod`:**

```bash
cd project/prod
terraform init
terraform validate
terraform plan
terraform apply
```


### 4. Verify Deployment

1. Check the outputs:
   ```bash
   terraform output
   ```
2. Open `http://<wp_vm_external_ip>/` in your browser to complete the WordPress initial setup wizard.
3. *(Optional)* SSH into the VM to inspect `cloud-init` logs and service status:
   ```bash
   ssh -i ~/WordPress-LEMP-Terraform/project/.ssh/wp_vm_key ubuntu@<wp_vm_external_ip>
   sudo cat /var/log/cloud-init-output.log
   sudo nginx -t
   ls -l /var/www/wordpress/wp-config.php
   ```

### 5. Clean Up

To avoid ongoing cloud charges, destroy the resources in each environment when finished:

```bash
terraform destroy
```

---


## Security Considerations & Known Limitations

This project is designed as a portfolio/lab environment. Before using it for production workloads, consider the following hardening steps:

* **Service Account Key Protection:** Ensure `authorized_key.json` is listed in `.gitignore` and **never** pushed to GitHub. In CI/CD pipelines, inject credentials via masked variables
* **High Availability (Database Tier):** The MySQL cluster currently provisions a single host (no redundancy). For production workloads, add 1–2 additional `host` blocks across separate availability zones (`ru-central1-a`, `ru-central1-b`, `ru-central1-c`) to enable automatic failover and zero-downtime maintenance.
* **Secrets Management:** `db_password` is passed via `cloud-init` `user-data` (which is stored in plaintext in instance metadata and Terraform state). In production, fetch credentials dynamically from **Yandex Lockbox** or **HashiCorp Vault**.
* **Remote State Backend:** Store `terraform.tfstate` in an encrypted **Yandex Object Storage** (S3-compatible) bucket with state locking rather than local disk.
* **SSH Restriction:** Restrict port `22` ingress in `wp_sg_vm` to a trusted management IP (`<your-ip>/32`) instead of `0.0.0.0/0`, or place the VM behind a bastion host.
* **TLS / HTTPS:** Add an Application Load Balancer or Let's Encrypt (`certbot`) to terminate HTTPS on port `443`.

---

## Tech Stack

* **Cloud Provider:** Yandex Cloud (Compute, VPC, Security Groups, Managed Service for MySQL, Cloud DNS)
* **IaC:** Terraform (HCL, reusable modules, `versions.tf` constraints, `providers.tf`)
* **Provisioning:** `cloud-init` (`package_update`, `write_files`, `runcmd`)
* **Application Stack:** Ubuntu 22.04 LTS, Nginx, PHP 8.1-FPM, MySQL (SSL/TLS), WordPress