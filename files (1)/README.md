# 🏗️ Terraform AWS 3-Tier Infrastructure

> A production-ready, Infrastructure-as-Code (IaC) project that deploys a secure, scalable **3-tier AWS architecture** using **Terraform** in the `ap-south-1` (Mumbai) region.

[![Terraform](https://img.shields.io/badge/Terraform-≥1.5.0-7B42BC?logo=terraform)](https://www.terraform.io/)
[![AWS](https://img.shields.io/badge/AWS-ap--south--1-FF9900?logo=amazon-aws)](https://aws.amazon.com/)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

---

## 📋 Table of Contents

- [Overview](#-overview)
- [Architecture](#-architecture)
- [Infrastructure Components](#-infrastructure-components)
- [Repository Structure](#-repository-structure)
- [Prerequisites](#-prerequisites)
- [Quick Start](#-quick-start)
- [Terraform Workflow](#-terraform-workflow)
- [Configuration Variables](#-configuration-variables)
- [Outputs](#-outputs)
- [Security Design](#-security-design)
- [Technologies Used](#-technologies-used)
- [Future Enhancements](#-future-enhancements)

---

## 🎯 Overview

This project provisions a **3-tier AWS infrastructure** using Terraform, demonstrating real-world DevOps practices:

- **Networking layer** — VPC with public and private subnets across multiple Availability Zones
- **Load balancing layer** — Internet-facing Application Load Balancer in public subnets
- **Application layer** — EC2 instances secured in private subnets, accessible only via the ALB

Traffic from the internet never reaches EC2 instances directly — it always flows through the ALB, enforcing a clean security boundary.

---

## 🏛️ Architecture

```
                         ┌─────────────────────────────────────────────┐
                         │              AWS Cloud (ap-south-1)          │
                         │                                              │
                         │  ┌──────────────────────────────────────┐   │
                         │  │           VPC (10.0.0.0/16)          │   │
                         │  │                                      │   │
  ┌──────────┐           │  │  ┌────────────┐  ┌────────────┐     │   │
  │          │  HTTP:80  │  │  │Public Sub 1│  │Public Sub 2│     │   │
  │ Internet │──────────►│  │  │10.0.1.0/24 │  │10.0.3.0/24│     │   │
  │  Users   │           │  │  │  (AZ: 1a)  │  │  (AZ: 1b) │     │   │
  └──────────┘           │  │  └─────┬──────┘  └─────┬──────┘     │   │
                         │  │        │                │            │   │
                         │  │        └────────┬───────┘            │   │
                         │  │                 │                    │   │
                         │  │         ┌───────▼──────┐            │   │
                         │  │         │     ALB      │            │   │
                         │  │         │ (port 80)    │            │   │
                         │  │         └───────┬──────┘            │   │
                         │  │                 │ HTTP forward       │   │
                         │  │  ┌──────────────▼──────────────┐   │   │
                         │  │  │     Private Subnet           │   │   │
                         │  │  │     10.0.2.0/24 (AZ: 1b)    │   │   │
                         │  │  │                              │   │   │
                         │  │  │  ┌────────────────────────┐ │   │   │
                         │  │  │  │   EC2 App Server        │ │   │   │
                         │  │  │  │   (Apache / port 80)   │ │   │   │
                         │  │  │  └────────────────────────┘ │   │   │
                         │  │  └──────────────────────────────┘   │   │
                         │  └──────────────────────────────────────┘   │
                         └─────────────────────────────────────────────┘
```

**Traffic flow:** `User → Internet Gateway → ALB (public subnet) → EC2 (private subnet)`

---

## 🧩 Infrastructure Components

| Resource | Description |
|---|---|
| **VPC** | Isolated network with CIDR `10.0.0.0/16` and DNS enabled |
| **Public Subnet 1** | `10.0.1.0/24` in `ap-south-1a` — ALB primary |
| **Public Subnet 2** | `10.0.3.0/24` in `ap-south-1b` — ALB secondary (HA) |
| **Private Subnet** | `10.0.2.0/24` in `ap-south-1b` — EC2 app server |
| **Internet Gateway** | Allows the ALB to receive/send internet traffic |
| **Public Route Table** | Routes `0.0.0.0/0` to the IGW for public subnets |
| **ALB Security Group** | Allows HTTP/HTTPS inbound from internet |
| **EC2 Security Group** | Allows HTTP inbound **only from ALB SG** |
| **SSH Security Group** | Optional; allows port 22 for debugging |
| **Application Load Balancer** | Internet-facing, spans 2 AZs |
| **ALB Target Group** | Routes traffic to EC2 with health checks |
| **ALB Listener** | Listens on port 80, forwards to target group |
| **EC2 Instance** | Amazon Linux 2023 with Apache pre-installed via user data |

---

## 📁 Repository Structure

```
terraform-aws-3tier-infrastructure/
│
├── README.md                  # Project documentation (this file)
├── .gitignore                 # Excludes state files, secrets, .terraform/
│
├── provider.tf                # AWS provider + Terraform version constraints
├── main.tf                    # Entry point; shared data sources
├── variables.tf               # All input variable declarations with descriptions
├── outputs.tf                 # Values printed after apply (ALB URL, IDs, etc.)
│
├── vpc.tf                     # VPC resource
├── subnet.tf                  # Public (x2) and private subnets
├── igw.tf                     # Internet Gateway
├── route_table.tf             # Route tables and subnet associations
├── security_groups.tf         # ALB, EC2, and SSH security groups
├── alb.tf                     # ALB, Target Group, Listener, TG Attachment
├── ec2.tf                     # EC2 instance with user-data bootstrap
│
└── terraform.tfvars.example   # Template — copy to terraform.tfvars
```

---

## ✅ Prerequisites

Before deploying, ensure you have:

| Tool | Version | Install |
|---|---|---|
| [Terraform](https://developer.hashicorp.com/terraform/install) | ≥ 1.5.0 | `brew install terraform` |
| [AWS CLI](https://docs.aws.amazon.com/cli/latest/userguide/install-cliv2.html) | v2 | `brew install awscli` |
| AWS IAM User | With programmatic access | AWS Console |

**AWS IAM permissions required:**
- `AmazonVPCFullAccess`
- `AmazonEC2FullAccess`
- `ElasticLoadBalancingFullAccess`

**Configure AWS credentials:**
```bash
aws configure
# AWS Access Key ID: <your-key>
# AWS Secret Access Key: <your-secret>
# Default region: ap-south-1
# Default output format: json
```

---

## 🚀 Quick Start

```bash
# 1. Clone the repository
git clone https://github.com/your-username/terraform-aws-3tier-infrastructure.git
cd terraform-aws-3tier-infrastructure

# 2. Create your variable file
cp terraform.tfvars.example terraform.tfvars

# 3. Edit variables (set your owner name, key pair, etc.)
nano terraform.tfvars

# 4. Initialize Terraform
terraform init

# 5. Preview the plan
terraform plan

# 6. Deploy the infrastructure
terraform apply

# 7. Access the application (URL shown in outputs)
# Open: http://<alb_dns_name>
```

---

## 🔄 Terraform Workflow

### Step 1 — Initialize
Downloads the AWS provider plugin and sets up the working directory.

```bash
terraform init
```

Expected output:
```
Initializing the backend...
Initializing provider plugins...
- Finding hashicorp/aws versions matching "~> 5.0"...
- Installing hashicorp/aws v5.x.x...
Terraform has been successfully initialized!
```

---

### Step 2 — Plan
Generates an execution plan. Shows exactly what will be created, modified, or destroyed — **no changes are made**.

```bash
terraform plan
```

Expected output summary:
```
Plan: 14 to add, 0 to change, 0 to destroy.
```

Resources that will be created:
```
+ aws_vpc.main
+ aws_subnet.public_1
+ aws_subnet.public_2
+ aws_subnet.private
+ aws_internet_gateway.main
+ aws_route_table.public
+ aws_route_table_association.public_1
+ aws_route_table_association.public_2
+ aws_security_group.alb_sg
+ aws_security_group.ec2_sg
+ aws_security_group.ssh_sg
+ aws_lb.main
+ aws_lb_target_group.app
+ aws_lb_listener.http
+ aws_lb_target_group_attachment.app
+ aws_instance.app_server
```

---

### Step 3 — Apply
Deploys the infrastructure to AWS. You will be prompted to type `yes` to confirm.

```bash
terraform apply
```

Or skip the confirmation prompt:
```bash
terraform apply -auto-approve
```

Deployment typically takes **2–4 minutes**. After completion:

```
Apply complete! Resources: 16 added, 0 changed, 0 destroyed.

Outputs:

alb_dns_name    = "3tier-app-alb-xxxxxxxxxx.ap-south-1.elb.amazonaws.com"
app_url         = "http://3tier-app-alb-xxxxxxxxxx.ap-south-1.elb.amazonaws.com"
ec2_instance_id = "i-0xxxxxxxxxxxxxxxxx"
ec2_private_ip  = "10.0.2.xxx"
vpc_id          = "vpc-xxxxxxxxxxxxxxxxx"
```

Open the `app_url` in your browser to verify the deployment.

---

### Step 4 — Destroy (Cleanup)
Tears down all AWS resources created by this project to avoid charges.

```bash
terraform destroy
```

---

## ⚙️ Configuration Variables

All variables are declared in `variables.tf`. Set values in `terraform.tfvars`.

| Variable | Default | Description |
|---|---|---|
| `aws_region` | `ap-south-1` | AWS deployment region |
| `project_name` | `3tier-app` | Prefix for all resource names |
| `environment` | `dev` | Deployment environment (dev/staging/prod) |
| `owner` | `devops-team` | Resource owner tag |
| `vpc_cidr` | `10.0.0.0/16` | VPC IP range |
| `public_subnet_cidr` | `10.0.1.0/24` | Public subnet 1 CIDR |
| `public_subnet_cidr_2` | `10.0.3.0/24` | Public subnet 2 CIDR (ALB HA) |
| `private_subnet_cidr` | `10.0.2.0/24` | Private subnet CIDR |
| `ami_id` | `ami-0f58b397bc5c1f2e8` | Amazon Linux 2023 (ap-south-1) |
| `instance_type` | `t2.micro` | EC2 instance size |
| `key_pair_name` | `""` | EC2 key pair for SSH (optional) |
| `alb_name` | `3tier-app-alb` | Name of the Load Balancer |
| `health_check_path` | `/` | ALB health check HTTP path |

---

## 📤 Outputs

After `terraform apply`, the following values are displayed:

| Output | Description |
|---|---|
| `vpc_id` | ID of the created VPC |
| `app_url` | **HTTP URL to access the application** |
| `alb_dns_name` | Raw DNS name of the ALB |
| `ec2_instance_id` | ID of the EC2 app server |
| `ec2_private_ip` | Private IP (not publicly routable) |
| `alb_security_group_id` | SG attached to the ALB |
| `ec2_security_group_id` | SG attached to EC2 |

---

## 🔒 Security Design

| Layer | Rule | Reason |
|---|---|---|
| ALB | Accepts HTTP/HTTPS from `0.0.0.0/0` | Internet-facing entry point |
| EC2 | Accepts HTTP **only from ALB SG** | No direct internet access |
| EC2 | No public IP address | Resides in private subnet |
| SSH SG | Port 22 open (attach manually) | Debug only; restrict to your IP in production |
| Private subnet | No route to IGW | Network-level isolation |

**Principle applied:** *Defence in depth* — even if the ALB SG were misconfigured, the EC2 SG would still block direct internet traffic.

---

## 🛠️ Technologies Used

| Technology | Purpose |
|---|---|
| **Terraform** `≥ 1.5` | Infrastructure as Code |
| **AWS VPC** | Isolated virtual network |
| **AWS EC2** | Application server compute |
| **AWS ALB** | Layer-7 load balancing |
| **AWS Security Groups** | Stateful firewall rules |
| **Amazon Linux 2023** | EC2 operating system |
| **Apache HTTP Server** | Web server (bootstrapped via user data) |

---

## 🔮 Future Enhancements

This project is intentionally scoped for clarity. Production-ready additions would include:

- [ ] **Auto Scaling Group** — replace single EC2 with ASG for elasticity
- [ ] **NAT Gateway** — allow EC2 in private subnet to download packages
- [ ] **HTTPS / ACM** — SSL certificate on the ALB listener (port 443)
- [ ] **RDS (Database tier)** — add a true 3rd tier with a managed database
- [ ] **Remote State (S3 + DynamoDB)** — store state remotely with locking
- [ ] **Multiple Environments** — Terraform workspaces or separate `.tfvars` files
- [ ] **WAF** — AWS Web Application Firewall on the ALB
- [ ] **CloudWatch** — monitoring and alerting for EC2 and ALB metrics

---

## 👤 Author

Built as a DevOps portfolio project to demonstrate AWS infrastructure design, Terraform IaC, and networking best practices.

---

## 📄 License

This project is licensed under the [MIT License](LICENSE).

---

## 🌍 Multi-Environment Structure

The `environments/` folder separates infrastructure per environment, each with its own state file, CIDR ranges, and instance sizes.

```
environments/
├── dev/
│   ├── main.tf            # Calls root module
│   ├── variables.tf       # Variable declarations
│   ├── backend.tf         # S3 remote state (dev key)
│   └── terraform.tfvars   # dev values: t2.micro, 10.0.0.0/16
│
├── staging/
│   ├── main.tf
│   ├── variables.tf
│   ├── backend.tf         # S3 remote state (staging key)
│   └── terraform.tfvars   # staging values: t3.small, 10.1.0.0/16
│
└── prod/
    ├── main.tf
    ├── variables.tf
    ├── backend.tf         # S3 remote state (prod key)
    └── terraform.tfvars   # prod values: t3.medium, 10.2.0.0/16
```

### Environment Comparison

| Setting | dev | staging | prod |
|---|---|---|---|
| Instance type | `t2.micro` | `t3.small` | `t3.medium` |
| VPC CIDR | `10.0.0.0/16` | `10.1.0.0/16` | `10.2.0.0/16` |
| Purpose | Local testing | QA / UAT | Live traffic |
| State file | `dev/terraform.tfstate` | `staging/terraform.tfstate` | `prod/terraform.tfstate` |

### Deploy a specific environment

```bash
# Deploy dev
cd environments/dev
terraform init
terraform apply

# Deploy staging
cd environments/staging
terraform init
terraform apply

# Deploy prod
cd environments/prod
terraform init
terraform apply
```

Each environment is **fully isolated** — destroying dev never affects staging or prod.
