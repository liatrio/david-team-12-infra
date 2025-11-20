# Database Restore Guide

This guide provides step-by-step instructions for restoring encrypted database backups to DocumentDB using AWS ECS.

## Prerequisite

- AWS CLI configured with appropriate credentials
- Access to the ECS cluster and task
- S3 bucket containing encrypted database dumps
- DocumentDB credentials
- IAM permissions configured for ECS Exec (see below)

## Required IAM Permissions for ECS Exec

Before you can use `aws ecs execute-command`, the ECS task role must have the necessary IAM permissions for SSM Session Manager. Add the following Terraform configuration to your infrastructure:

```hcl
# Policy to allow ECS Exec (SSM Session Manager)
data "aws_iam_policy_document" "ecs_exec" {
  statement {
    effect = "Allow"
    actions = [
      "ssmmessages:CreateControlChannel",
      "ssmmessages:CreateDataChannel",
      "ssmmessages:OpenControlChannel",
      "ssmmessages:OpenDataChannel"
    ]
    resources = ["*"]
  }
}

resource "aws_iam_policy" "ecs_exec" {
  name        = "${var.project_name}-${var.environment}-ecs-exec"
  description = "Allow ECS Exec to connect to containers via SSM"
  policy      = data.aws_iam_policy_document.ecs_exec.json
  tags = {
    Name    = "${var.project_name}-ecs-exec-policy"
    Project = var.project_name
  }
}

# Attach to ECS Task Role
resource "aws_iam_role_policy_attachment" "task_ecs_exec" {
  role       = aws_iam_role.task.name
  policy_arn = aws_iam_policy.ecs_exec.arn
}

# Attach to ECS Execution Role
resource "aws_iam_role_policy_attachment" "execution_ecs_exec" {
  role       = aws_iam_role.execution.name
  policy_arn = aws_iam_policy.ecs_exec.arn
}
```

**Important:** After applying these IAM changes, you must restart your ECS tasks for the new permissions to take effect.

## Environment Variables

Set these variables before running the commands:

```bash
# AWS Configuration
export AWS_REGION="us-east-1"
export AWS_ACCOUNT_ID="430058392142"
export ECS_CLUSTER="shared-ecs-cluster"
export CONTAINER_NAME="sentiment-tracker-api"

# S3 Configuration
export S3_BUCKET="temp-database-files"
export S3_PREFIX="sentiment-tracker/encrypted-dump"

# DocumentDB Configuration
export DOCDB_HOST="sentiment-tracker-dev-docdb-1.cmxo8842gkva.${AWS_REGION}.docdb.amazonaws.com"
export DOCDB_PORT="27017"
export DOCDB_USERNAME="appuser"
export DOCDB_PASSWORD="your-password-here"  # Replace with actual password
```

## Step 1: Access the ECS Task

### Finding Your ECS Task

First, list all running tasks in your cluster:

```bash
aws ecs list-tasks \
  --cluster ${ECS_CLUSTER} \
  --region ${AWS_REGION}
```

This will return task ARNs. Copy the full ARN of the task you want to access.

### Connecting to the ECS Task

Use AWS ECS Execute Command to get shell access to your running container:

```bash
# Set the task ID from the list-tasks output
export TASK_ID="your-task-id-here"  # e.g., 6a69935a48084c33b6e41dacad074608

# Connect to the container
aws ecs execute-command \
  --cluster ${ECS_CLUSTER} \
  --task arn:aws:ecs:${AWS_REGION}:${AWS_ACCOUNT_ID}:task/${ECS_CLUSTER}/${TASK_ID} \
  --container ${CONTAINER_NAME} \
  --command "/bin/sh" \
  --interactive \
  --region ${AWS_REGION}
```

**Note:** The ECS task must have `enableExecuteCommand` set to `true` in the task definition for this to work.

## Step 2: Install MongoDB Shell (mongosh)

Once inside the container, install the MongoDB shell:

```bash
curl -OL https://downloads.mongodb.com/compass/mongosh-2.2.5-linux-x64.tgz
tar -xzf mongosh-2.2.5-linux-x64.tgz
mv mongosh-2.2.5-linux-x64/bin/mongosh /usr/local/bin/
chmod +x /usr/local/bin/mongosh
mongosh --version
```

## Step 3: Download Encrypted Backup from S3

Download the encrypted database dump from S3:

```bash
aws s3 cp s3://${S3_BUCKET}/${S3_PREFIX} ./encrypted-dump --recursive
```

## Step 4: Download DocumentDB TLS Certificate

DocumentDB requires TLS connections. Download the certificate bundle:

```bash
curl https://truststore.pki.rds.amazonaws.com/global/global-bundle.pem \
  -o /tmp/rds-combined-ca-bundle.pem
```

## Step 5: Verify DocumentDB Connection (Optional)

Test the connection to DocumentDB before restoring:

```bash
mongosh ${DOCDB_HOST}:${DOCDB_PORT} \
  --tls \
  --tlsCAFile /tmp/rds-combined-ca-bundle.pem \
  --retryWrites=false \
  --username ${DOCDB_USERNAME} \
  --password ${DOCDB_PASSWORD}
```

Type `exit` to close the connection once verified.

## Step 6: Install MongoDB Database Tools

Install the MongoDB restore utility:

```bash
curl -OL https://fastdl.mongodb.org/tools/db/mongodb-database-tools-ubuntu2204-x86_64-100.9.4.tgz
tar -xzf mongodb-database-tools-ubuntu2204-x86_64-100.9.4.tgz
mv mongodb-database-tools-ubuntu2204-x86_64-100.9.4/bin/* /usr/local/bin/
chmod +x /usr/local/bin/mongo*
mongorestore --version
```

## Step 7: Restore the Database

Restore the encrypted backup to DocumentDB:

```bash
mongorestore \
  --host=${DOCDB_HOST}:${DOCDB_PORT} \
  --ssl \
  --sslCAFile=/tmp/rds-combined-ca-bundle.pem \
  --username=${DOCDB_USERNAME} \
  --password=${DOCDB_PASSWORD} \
  --authenticationDatabase=admin \
  --drop \
  encrypted-dump/
```

**Warning:** The `--drop` flag will delete existing collections before restoring. Remove this flag if you want to merge data instead.

## Troubleshooting

### ECS Execute Command Not Working

- **Missing IAM Permissions**: Verify the task role has the SSM Session Manager permissions listed above
- **Task Definition**: Ensure the task has `enableExecuteCommand: true` in the task definition
- **User Permissions**: Check that your IAM user/role has the `ecs:ExecuteCommand` permission
- **Task Restart**: If you just added the IAM permissions, restart the ECS task for them to take effect

### Connection Issues to DocumentDB

- Verify security group rules allow traffic from the ECS task to DocumentDB
- Confirm the DocumentDB endpoint and credentials are correct
- Check that the TLS certificate was downloaded successfully

### Restore Failures

- Ensure the backup directory path is correct (e.g., `encrypted-dump/` vs `encrypted-dump-fixed/`)
- Verify sufficient disk space in the container
- Check DocumentDB logs for specific error messages

## Cleanup

After successful restoration, clean up temporary files:

```bash
rm -rf encrypted-dump/
rm -f mongosh-*.tgz
rm -f mongodb-database-tools-*.tgz
```