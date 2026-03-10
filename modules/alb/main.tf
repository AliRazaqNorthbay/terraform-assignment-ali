resource "aws_lb" "this" {
  name               = "ecomm-alb-ali"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [var.alb_sg_id]
  subnets            = var.public_subnet_ids

 access_logs {
  bucket  = var.access_logs_bucket_name
  # This strips any leading or trailing slashes automatically
  prefix  = trim(var.access_logs_prefix, "/") 
  enabled = true
}

  tags = merge(var.tags, {
    Name = "ecom-alb"
  })
}

resource "aws_lb_target_group" "app" {
  name        = "ecom-app-tg"
  port        = 80
  protocol    = "HTTP"
  target_type = "instance"
  vpc_id      = var.vpc_id

  health_check {
    path                = "/health.php"
    healthy_threshold   = 3
    unhealthy_threshold = 3
    timeout             = 5
    interval            = 30
    matcher             = "200-399"
  }

  tags = merge(var.tags, {
    Name = "ecom-app-tg"
  })
}

# HTTP listener - forward to target group
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.this.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app.arn
  }
}
resource "aws_s3_bucket_policy" "allow_alb_logging" {
  bucket = "my-ecommerce-logs-ali"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::127311923021:root" # This is the ELB account ID for us-east-1
        }
        Action   = "s3:PutObject"
        Resource = "arn:aws:s3:::my-ecommerce-logs-ali/*"
      }
    ]
  })
}
