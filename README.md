# Example App Team Terraform Template

This folder provides a minimal template for application teams to deploy an ECS service into the shared platform VPC and ECS cluster.

- Platform repo (this repo) owns networking, state, and the shared ECS cluster.
- App teams use `terraform_remote_state` to read platform outputs and deploy their app resources.

## What this template creates

- **ECR repository** (`ecr.tf`)
- **IAM roles** for ECS task and execution (`iam.tf`)
- **CloudWatch Log Group** (`logs.tf`)
- **Security Groups** for ALB and app (`networking.tf`)
- **ALB** (HTTP), target group, and listener (`alb.tf`)
- **Secrets** (DB password) in Secrets Manager (default) or SSM Parameter (`secrets.tf`)
- **Database (toggle)** RDS Postgres (default) or DynamoDB (`db.tf`)
- **ECS Task Definition and Service** using Fargate and Fargate Spot (`ecs.tf`)

All resources are tagged with at least:
- `Name`
- `Project`

## Remote state linkage to platform

The template reads platform outputs via `terraform_remote_state` in `remote_state.tf`:

- `vpc_id`
- `private_subnet_ids`
- `public_subnet_ids`
- `ecs_cluster_name`

Configure the platform state bucket/key/region using variables (see Inputs below).

## Backend and providers

- `backend.tf` uses S3+DynamoDB for state and locking. Provide your own state prefix for this app (`apps/<team>/<service>/<env>/terraform.tfstate`).
- `providers.tf` configures the AWS provider using `aws_region` and optional `aws_profile`.

## Inputs (key variables)

General
- `aws_region` (string) – default `us-east-1`
- `aws_profile` (string) – optional
- `project_name` (string) – e.g., `ecs-application-landingzone`
- `project_name` (string) – your app/service identifier
- `environment` (string) – e.g., `dev`, `stage`, `prod`

State for this app repo
- `state_bucket` (string) – shared state bucket name
- `state_key` (string) – app-specific prefix, e.g., `apps/team-a/myapp/dev/terraform.tfstate`
- `state_region` (string) – region of state bucket
- `state_lock_table` (string) – default `terraform-state-lock`

Platform state to read
- `platform_state_bucket` (string)
- `platform_state_key` (string) – platform root state key (from this repo)
- `platform_state_region` (string)

Workload
- `container_image` (string) – e.g., an ECR image URL or public image
- `container_port` (number) – default `80`
- `desired_count` (number) – default `2`
- `cpu` (number) – default `256`
- `memory` (number) – default `512`

Database toggle
- `db_type` (string) – `rds` (default) | `dynamodb` | `none`
- `db_name` (string) – default `appdb` (RDS)
- `db_username` (string) – default `appuser` (RDS)

Secrets toggle
- `secrets_provider` (string) – `secretsmanager` (default) | `ssm`

## Outputs

- `ecr_repository_url` – push your container image here
- `ecs_project_name` – deployed ECS service name
- `task_role_arn`, `execution_role_arn`
- `alb_dns_name` – ALB public DNS name
- `target_group_arn`
- `db_endpoint` (RDS) or `dynamodb_table_name` (DynamoDB)

## Quick start

1. Create a `terraform.tfvars` with values like:

```hcl
aws_region            = "us-east-1"
aws_profile           = "430058392142_AWSAdministratorAccess"

project_name          = "ecs-application-landingzone"
project_name          = "sampleapp"
environment           = "dev"

state_bucket          = "terraform-state-ecs-landingzone"
state_key             = "apps/sample-team/sampleapp/dev/terraform.tfstate"
state_region          = "us-east-1"
state_lock_table      = "terraform-state-lock"

platform_state_bucket = "terraform-state-ecs-landingzone"
platform_state_key    = "ecs-application-landingzone/terraform.tfstate"
platform_state_region = "us-east-1"

container_image       = "public.ecr.aws/docker/library/nginx:1.25"
container_port        = 80

# DB and secrets (defaults shown)
db_type               = "rds"            # rds | dynamodb | none
secrets_provider      = "secretsmanager" # secretsmanager | ssm
```

2. Initialize and deploy:

```bash
terraform init
terraform plan
terraform apply
```

3. Push your image to the created ECR repo (see `ecr_repository_url` output) and update `container_image` to that URL + tag for subsequent deploys.

## Architecture notes

- The ECS service runs on the shared cluster (`ecs_cluster_name`) and private subnets from the platform VPC.
- A per-app internet-facing ALB terminates HTTP on port 80 and forwards to the ECS task’s container port.
- Security is enforced via per-app security groups; app ingress only from the app’s ALB SG.
- Secrets: a random DB password is generated and stored in the selected provider; ECS injects it via the container `secrets` field.
- Databases: by default an RDS Postgres instance is provisioned in private subnets; if `db_type = "dynamodb"`, a DynamoDB table is created instead; `none` creates neither.

## Permissions required (for CI or user)

- Read access to the platform state object (for `terraform_remote_state`).
- Read/Write to this app’s state prefix in the shared S3 bucket and lock table access in DynamoDB.
- CRUD permissions for the app resources: ECR, IAM roles/policies, CW Logs, ALB, SGs, ECS, RDS/DynamoDB, Secrets Manager/SSM Parameter.

## Conventions

- Naming: `${project_name}-${project_name}-${environment}` for most resources.
- Mandatory tags: `Name`, `Project` (the template sets these on all resources).

## Where to customize

- Scale settings: `desired_count`, `cpu`, `memory` in `variables.tf`.
- ALB behavior: `alb.tf` (add HTTPS, WAF, custom rules later).
- Database sizing and engine options in `db.tf`.
- IAM least-privilege policies in `iam.tf` (currently minimal for execution; add task role permissions per app needs).
