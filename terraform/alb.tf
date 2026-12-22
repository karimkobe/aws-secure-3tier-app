# My only public door: the load balancer lives in the public subnets
resource "aws_lb" "main" {
  name               = "secure-3tier-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb.id]
  subnets            = [aws_subnet.public_a.id, aws_subnet.public_b.id]

  # I drop invalid HTTP headers instead of passing them to my app
  drop_invalid_header_fields = true

  # I keep deletion protection off so terraform destroy can clean up
  # my costly resources the same day after testing
  enable_deletion_protection = false

  tags = { Name = "secure-3tier-alb" }
}

# My app servers will register here later; they stay in private subnets
resource "aws_lb_target_group" "app" {
  name     = "secure-3tier-app-tg"
  port     = 80
  protocol = "HTTP"
  vpc_id   = aws_vpc.main.id

  health_check {
    path                = "/"
    protocol            = "HTTP"
    matcher             = "200"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }

  tags = { Name = "secure-3tier-app-tg" }
}

# I start with HTTP because I have no custom domain or certificate yet.
# My ALB security group already allows 443 for when I add HTTPS with ACM.
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.main.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app.arn
  }
}

output "alb_dns_name" {
  value = aws_lb.main.dns_name
}