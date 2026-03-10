## Terraform E‑Commerce Infrastructure (Production)

This project provisions a **3‑tier, production‑style e‑commerce stack on AWS** using Terraform.  
It includes networking, security, compute, database, cache, storage, CDN, and monitoring.

---

## High‑Level Architecture

- **VPC (`modules/vpc`)**
  - Single VPC with CIDR from `vpc_cidr`.
  - **Subnets**
    - Public subnets (per AZ) for the ALB and NAT gateways.
    - App private subnets for EC2 in the Auto Scaling Group.
    - Data private subnets for RDS and ElastiCache.
  - Internet Gateway, NAT gateways, route tables, and VPC Flow Logs to CloudWatch Logs.

- **Security Groups (`modules/sg`)**
  - ALB SG: inbound HTTP/HTTPS from `allowed_http_cidrs`, outbound to app SG.
  - App SG: inbound from ALB SG on HTTP/HTTPS, egress to RDS and Redis.
  - RDS SG: inbound MySQL from app SG only.
  - Redis SG: inbound Redis from app SG only.

- **S3 (`modules/s3`)**
  - Static assets bucket (`static_assets_bucket_name`) for:
    - Application bundle under `app/` (synced to EC2 at boot).
    - Static files served via CloudFront `/static/*`.
  - Logs bucket (`logs_bucket_name`) for:
    - ALB access logs.
    - CloudFront access logs.

- **Database & Secrets**
  - **Secrets Manager (`modules/db-secrets`)**
    - Random DB username/password and DB name secret.
  - **RDS MySQL (`modules/rds`)**
    - Multi‑AZ capable, storage autoscaling, secure in private data subnets.

- **Cache (`modules/elasticache`)**
  - Redis replication group in data subnets, secured by Redis SG.

- **IAM (`modules/iam`)**
  - EC2 role and instance profile that can:
    - Read static app bundle from S3.
    - Read DB credentials secret from Secrets Manager.
    - Write logs to CloudWatch Logs.

- **ALB (`modules/alb`)**
  - Application Load Balancer in public subnets.
  - Target group for EC2 instances in the ASG.
  - Access logging to S3 logs bucket.

- **Auto Scaling Group / EC2 (`modules/asg`)**
  - Launch template + ASG in app subnets.
  - User data (`user_data.sh.tpl`) on each instance:
    - Installs Apache, PHP, MySQL client, Redis client, `jq`, and AWS CLI.
    - Syncs application code from `s3://<static_assets_bucket_name>/app/` into `/var/www/html`.
    - Reads DB credentials from Secrets Manager.
    - Writes `config.php` with DB connection settings.
    - Creates `health.php` simple health endpoint.
    - Enables and restarts `httpd`.

- **CloudFront (`modules/cf`)**
  - Origin 1: ALB (dynamic traffic, default behavior).
  - Origin 2: S3 static bucket (path `/static/*`).
  - Uses **CloudFront default certificate** (no ACM required).
  - Logs to the logs S3 bucket.
  - `default_root_object` currently set to `health.php` (for quick validation).

- **CloudWatch Monitoring (`modules/cw`)**
  - CloudWatch Alarms and/or dashboards wired to:
    - ALB metrics.
    - Target group metrics.
    - ASG metrics.
    - RDS and ElastiCache metrics.

---


## Prerequisites

- **Tools**
  - Terraform >= 1.5 (tested with recent 1.x).
  - AWS CLI v2 (optional but recommended for verification).
- **AWS**
  - An AWS account.
  - Valid AWS credentials configured locally (e.g. via `aws configure` or environment variables).
  - Region: **`us-east-1`** (this is what the configuration assumes by default).

---

## Project Layout

- **`environments/production`**
  - `main.tf` – wires all modules together for the Production environment.
  - `variables.tf` – input variables for the environment (CIDRs, sizes, instance types, etc.).
  - `terraform.tfvars` – concrete values for the Production environment.
  - `outputs.tf` – exports key outputs (VPC ID, subnets, ALB, CloudFront, RDS, Redis).

- **`modules/`**
  - `vpc` – VPC, subnets, NAT, routes, flow logs.
  - `sg` – all security groups and rules.
  - `s3` – static assets bucket and logs bucket.
  - `db-secrets` – Secrets Manager secrets + random passwords.
  - `rds` – MySQL instance and subnet group.
  - `elasticache` – Redis replication group and subnet group.
  - `iam` – IAM roles/policies/instance profiles for EC2.
  - `alb` – Application Load Balancer and target group.
  - `asg` – launch template, Auto Scaling Group, and `user_data.sh.tpl`.
  - `cf` – CloudFront distribution, OAI, and S3 bucket policy.
  - `cw` – CloudWatch dashboards/alarms (monitoring).

---

## How to Deploy the Infrastructure

All commands below are run from:

```bash
cd environments/production
```

### 1. Review / Adjust Variables

Open and review:

- `variables.tf` – definitions and documentation for all variables.
- `terraform.tfvars` – actual values. Key ones:
  - **Networking**: `vpc_cidr`, `azs`, `public_subnet_cidrs`, `app_subnet_cidrs`, `data_subnet_cidrs`.
  - **Project metadata**: `project_name`, `environment`.
  - **S3**: `static_assets_bucket_name`, `logs_bucket_name`.
  - **EC2/ASG**: `instance_type`, `asg_min_size`, `asg_max_size`, `asg_desired_capacity`, `key_name`.
  - **RDS**: `db_name`, `db_instance_class`, `db_allocated_storage`, `db_max_allocated_storage`, `db_backup_retention`, `db_multi_az`.
  - **ElastiCache**: `redis_node_type`, `redis_engine_version`.
  - **Security**: `allowed_http_cidrs`.

Make any changes needed for your account and naming conventions.

### 2. Initialize Terraform

```bash
terraform init
```

This:

- Downloads the AWS and random providers.
- Initializes the modules.

### 3. Preview the Plan

```bash
terraform plan
```

Check the output to confirm:

- VPC, subnets, IGW, NAT gateways.
- S3 buckets.
- RDS instance and subnet group.
- ElastiCache Redis.
- ALB and target group.
- ASG + launch template.
- CloudFront distribution.
- CloudWatch monitoring resources.

### 4. Apply (Create) the Infrastructure

```bash
terraform apply
```

Type `yes` when prompted.

Notes:

- RDS and CloudFront can take **several minutes** to create.
- Terraform will wait for the CloudFront distribution to deploy.

### 5. Upload Application Code and Static Assets

The ASG user data expects your application code under the **`app/` prefix** in the static bucket:

- Static bucket: value of `static_assets_bucket_name` (see `terraform.tfvars` or `terraform output`).
- Upload your app (for example with AWS CLI):

```bash
aws s3 sync ./app/ "s3://<static_assets_bucket_name>/app/"
```

At minimum you can:

- Add a `index.php` file in `./app/` so that it lands at `/var/www/html/index.php` on EC2.
- Or any PHP/HTML assets your app requires.

The user data already creates a `health.php` endpoint for health checks.

### 6. Get Key Outputs

```bash
terraform output
```

Important outputs:

- `alb_dns_name` – direct ALB URL for testing.
- `cloudfront_domain_name` – external HTTPS URL via CloudFront (main entry point).
- `rds_endpoint` – MySQL endpoint.
- `redis_primary_endpoint` – Redis primary endpoint.

---

## How to Test the Stack

After `terraform apply` completes and EC2 instances are in service:

### 1. Test via ALB

```bash
ALB=$(terraform output -raw alb_dns_name)
curl -I "http://$ALB/"
curl -I "http://$ALB/health.php"
```

- `health.php` should return **HTTP 200 OK**.
- Once you upload an `index.php` (as described above), `/` should also return **200**.

### 2. Test via CloudFront

```bash
CF=$(terraform output -raw cloudfront_domain_name)
curl -I "https://$CF/"
curl -I "https://$CF/health.php"
curl -I "https://$CF/static/<your-image-or-asset>"
```

- `health.php` validates the full path: CloudFront → ALB → EC2.
- `/static/...` validates CloudFront → S3 static origin.

You can also open `https://<cloudfront_domain_name>/` in a browser.

---

## Where to See Logs and Monitoring

- **CloudWatch**
  - Go to AWS Console → **CloudWatch**.
  - **Log groups**:
    - VPC Flow Logs (e.g. `/aws/vpc/ecom-flow-logs`).
    - Application logs if configured (Apache/PHP logs can be pushed via CloudWatch agent).
  - **Metrics**:
    - EC2, ALB (ApplicationELB), RDS, ElastiCache, ASG.
  - **Dashboards / Alarms**:
    - Created by the `cw` module and tagged with the same project/environment.

- **S3 Logs**
  - ALB access logs: `s3://<logs_bucket_name>/alb/`.
  - CloudFront logs: `s3://<logs_bucket_name>/cloudfront/`.

---

## How to Destroy the Infrastructure

When you are done and want to clean up:

```bash
cd environments/production
terraform destroy
```

Type `yes` when prompted.

> **Note**: You may need to manually empty the S3 buckets before `destroy` (AWS does not allow deleting non‑empty buckets by default). If Terraform fails on S3 bucket deletion:
>
> 1. Empty buckets `static_assets_bucket_name` and `logs_bucket_name` in S3 console or via CLI:
>    ```bash
>    aws s3 rm "s3://<bucket>" --recursive
>    ```
> 2. Re‑run `terraform destroy`.

---

## Troubleshooting Tips

- **CloudFront URL returns 404**
  - Check the ALB URL first (`alb_dns_name`) – if ALB returns 404, fix the app or S3 `app/` contents.
  - Ensure you uploaded an `index.php` (or your main file) to `s3://<static_assets_bucket_name>/app/`.
  - Confirm CloudFront distribution status is **Deployed** and **Enabled**.

- **Targets in ALB are unhealthy**
  - Check EC2 system and instance status checks.
  - SSH into an instance and verify:
    - `httpd` is running.
    - `/var/www/html` contains your app files.
    - `/var/log/user-data.log` for user‑data execution errors.

- **DB connection errors in app**
  - Verify `rds_endpoint` from `terraform output`.
  - Ensure the Secret created by `db-secrets` contains valid credentials.
  - Check that RDS SG allows MySQL from the app SG (managed by `modules/sg`).

This README should give you everything needed to understand, deploy, test, and tear down the stack. Adjust values in `terraform.tfvars` as needed for your environment.

