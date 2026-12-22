# Tier 1: only the load balancer faces the internet
resource "aws_security_group" "alb" {
  name        = "secure-3tier-alb-sg"
  description = "I allow HTTP and HTTPS from the internet to the load balancer only"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "HTTP from the internet"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTPS from the internet"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "secure-3tier-alb-sg" }
}

# Tier 2: app servers accept traffic only from the load balancer
resource "aws_security_group" "app" {
  name        = "secure-3tier-app-sg"
  description = "I allow HTTP only from the load balancer security group"
  vpc_id      = aws_vpc.main.id

  ingress {
    description     = "HTTP from the load balancer only"
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "secure-3tier-app-sg" }
}

# Tier 3: database accepts connections only from the app tier
resource "aws_security_group" "db" {
  name        = "secure-3tier-db-sg"
  description = "I allow PostgreSQL only from the app security group"
  vpc_id      = aws_vpc.main.id

  ingress {
    description     = "PostgreSQL from the app tier only"
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [aws_security_group.app.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "secure-3tier-db-sg" }
}