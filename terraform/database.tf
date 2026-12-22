# I generate the database password, I never write it in code
resource "random_password" "db" {
  length  = 24
  special = false
}

# My password lives in Secrets Manager, not in GitHub
resource "aws_secretsmanager_secret" "db" {
  name                    = "secure-3tier-db-password"
  recovery_window_in_days = 0

  tags = { Name = "secure-3tier-db-password" }
}

resource "aws_secretsmanager_secret_version" "db" {
  secret_id     = aws_secretsmanager_secret.db.id
  secret_string = random_password.db.result
}

# Only my app role can read this one secret
resource "aws_iam_policy" "db_secret_read" {
  name = "secure-3tier-db-secret-read"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["secretsmanager:GetSecretValue"]
      Resource = [aws_secretsmanager_secret.db.arn]
    }]
  })
}

resource "aws_iam_role_policy_attachment" "db_secret_read" {
  role       = aws_iam_role.app.name
  policy_arn = aws_iam_policy.db_secret_read.arn
}

resource "aws_db_subnet_group" "main" {
  name       = "secure-3tier-db-subnets"
  subnet_ids = [aws_subnet.db_a.id, aws_subnet.db_b.id]

  tags = { Name = "secure-3tier-db-subnets" }
}

# My database: private, encrypted, reachable only from the app tier
resource "aws_db_instance" "main" {
  identifier             = "secure-3tier-db"
  engine                 = "postgres"
  engine_version         = "16"
  instance_class         = "db.t3.micro"
  allocated_storage      = 20
  storage_type           = "gp3"
  storage_encrypted      = true
  db_name                = "appdb"
  username               = "appadmin"
  password               = random_password.db.result
  db_subnet_group_name   = aws_db_subnet_group.main.name
  vpc_security_group_ids = [aws_security_group.db.id]
  publicly_accessible    = false
  multi_az               = false
  skip_final_snapshot    = true

  tags = { Name = "secure-3tier-db" }
}

output "db_endpoint" {
  value = aws_db_instance.main.endpoint
}