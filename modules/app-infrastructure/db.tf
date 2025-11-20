# DocumentDB cluster in private data subnet

resource "aws_docdb_subnet_group" "this" {
  name       = "${var.project_name}-docdb-${var.environment}"
  subnet_ids = local.data_subnet_ids
  tags = {
    Name        = "${var.project_name}-docdb-subnets-${var.environment}"
    Project     = var.project_name
    Environment = var.environment
  }
}

resource "aws_security_group" "docdb" {
  name   = "${var.project_name}-docdb-${var.environment}"
  vpc_id = local.vpc_id

  # Allow API to access DocumentDB
  ingress {
    from_port       = 27017
    to_port         = 27017
    protocol        = "tcp"
    security_groups = [aws_security_group.api.id]
  }

  # Allow Slackbot to access DocumentDB
  ingress {
    from_port       = 27017
    to_port         = 27017
    protocol        = "tcp"
    security_groups = [aws_security_group.slackbot.id]
  }

  tags = {
    Name        = "${var.project_name}-docdb-sg-${var.environment}"
    Project     = var.project_name
    Environment = var.environment
  }
}

resource "aws_docdb_cluster" "this" {
  cluster_identifier        = "${var.project_name}-docdb-${var.environment}"
  engine                    = "docdb"
  master_username           = var.db_username
  master_password           = random_password.db.result
  db_subnet_group_name      = aws_docdb_subnet_group.this.name
  vpc_security_group_ids    = [aws_security_group.docdb.id]
  backup_retention_period   = 1
  deletion_protection       = var.deletion_protection
  skip_final_snapshot       = false
  final_snapshot_identifier = "${var.project_name}-docdb-final-snapshot-${var.environment}"
  storage_encrypted         = true
  apply_immediately         = true
  port                      = 27017
  tags = {
    Name        = "${var.project_name}-docdb-${var.environment}"
    Project     = var.project_name
    Environment = var.environment
  }
}

resource "aws_docdb_cluster_instance" "this" {
  identifier         = "${var.project_name}-docdb-instance-${var.environment}"
  cluster_identifier = aws_docdb_cluster.this.id
  instance_class     = "db.t4g.medium"
  engine             = "docdb"
  apply_immediately  = true
  tags = {
    Name        = "${var.project_name}-docdb-instance-${var.environment}"
    Project     = var.project_name
    Environment = var.environment
  }
}
