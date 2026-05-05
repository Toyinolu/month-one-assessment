# TechCorp AWS Infrastructure (Terraform)

A complete Terraform configuration that provisions a high-availability web application on AWS. The stack includes a VPC across two availability zones, public/private subnets, NAT gateways, an Application Load Balancer, two web servers, a PostgreSQL database, and a bastion host.

---

## Architecture

```
                    Internet
                       │
              ┌────────┴────────┐
              │ Internet Gateway│
              └────────┬────────┘
                       │
            ┌──────────┴──────────┐
            │  Public Subnets     │  10.0.1.0/24 (AZ-a)
            │  ALB + Bastion +    │  10.0.2.0/24 (AZ-b)
            │  NAT Gateways       │
            └──────────┬──────────┘
                       │
            ┌──────────┴──────────┐
            │  Private Subnets    │  10.0.3.0/24 (AZ-a) — web-1, db
            │  Web Servers + DB   │  10.0.4.0/24 (AZ-b) — web-2
            └─────────────────────┘
```

---

## Prerequisites

| Tool        | Version |
|-------------|---------|
| Terraform   | 1.5+    |
| AWS CLI     | 2.x     |

You also need:
- An AWS account with credentials configured (`aws configure` or `~/.aws/credentials`)
- An SSH key pair (one is generated for you — `techcorp-key` / `techcorp-key.pub`)
- Your current public IP (`curl https://checkip.amazonaws.com/`)

---

## Setup

1. **Clone the repository**

   ```bash
   git clone https://github.com/<your-user>/month-one-assessment.git
   cd month-one-assessment
   ```

2. **Generate an SSH key pair** (if not already present)

   ```bash
   ssh-keygen -t rsa -b 4096 -f ./techcorp-key -N ""
   ```

3. **Create your `terraform.tfvars`**

   ```bash
   cp terraform.tfvars.example terraform.tfvars
   ```

   Then edit `terraform.tfvars` and fill in:
   - `my_ip_cidr` — your IP in CIDR form (e.g. `1.2.3.4/32`)
   - `ssh_password` — password for `ec2-user` on web/db servers
   - `db_password` — PostgreSQL admin password

4. **Initialize Terraform**

   ```bash
   terraform init
   ```

---

## Deploy

```bash
terraform plan -out=tfplan
terraform apply tfplan
```

When apply completes, Terraform prints these outputs:

| Output                  | Description                                |
|-------------------------|--------------------------------------------|
| `vpc_id`                | The VPC ID                                 |
| `alb_dns_name`          | Public DNS name of the ALB (open in browser) |
| `bastion_public_ip`     | Bastion host EIP                           |
| `web_server_private_ips`| Private IPs of the web servers             |
| `db_server_private_ip`  | Private IP of the database server          |

It can take 3–5 minutes for the web servers to install Apache and start responding to ALB health checks.

---

## Verify

### 1. Test the web app

```bash
curl http://<alb_dns_name>/
```

Refresh several times — you'll see the page rotate between web-1 and web-2 (different instance IDs).

### 2. SSH into the bastion

```bash
chmod 400 techcorp-key
ssh -i techcorp-key ec2-user@<bastion_public_ip>
```

### 3. SSH from bastion to a web/db server (password auth)

From inside the bastion:

```bash
ssh ec2-user@<web_server_private_ip>
# Enter the ssh_password set in terraform.tfvars
```

### 4. Connect to PostgreSQL

From inside the database server:

```bash
psql -h localhost -U techadmin -d techcorp
# Enter the db_password set in terraform.tfvars
```

Or from a web server (via private IP of the database):

```bash
psql -h <db_server_private_ip> -U techadmin -d techcorp
```

---

## Destroy

```bash
terraform destroy
```

**Important:** Always destroy when done. The two NAT Gateways accrue ~$1/day even when idle.

---

## File Structure

```
.
├── main.tf                      # All AWS resources
├── variables.tf                 # Variable declarations
├── outputs.tf                   # Output values
├── terraform.tfvars.example     # Example variable values
├── user_data/
│   ├── web_server_setup.sh      # Apache install + index page
│   └── db_server_setup.sh       # PostgreSQL install + DB creation
├── evidence/                    # Deployment screenshots
└── README.md
```
