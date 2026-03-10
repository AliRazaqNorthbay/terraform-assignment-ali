data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

locals {
 # modules/asg/main.tf
  user_data = templatefile("${path.module}/user_data.sh.tpl", {
    STATIC_BUCKET = var.static_assets_bucket_name
    APP_PREFIX    = var.app_s3_key_prefix  # WAS app_s3_key_prefix
    DB_SECRET_ARN = var.db_secret_arn      # WAS db_secret_arn
    AWS_REGION    = var.aws_region         # WAS aws_region
    DB_HOST       = var.db_host
    DB_PORT       = var.db_port
  })
}

resource "aws_launch_template" "app" {
  name_prefix   = "ecom-app-lt-"
  image_id      = data.aws_ami.amazon_linux.id
  instance_type = var.instance_type
  key_name      = var.key_name != "" ? var.key_name : null

  iam_instance_profile {
    name = var.iam_instance_profile_name
  }

  vpc_security_group_ids = [var.app_sg_id]

  user_data = base64encode(local.user_data)

  tag_specifications {
    resource_type = "instance"

    tags = merge(var.tags, {
      Name = "ecom-app-instance"
      Role = "app"
    })
  }

  tag_specifications {
    resource_type = "volume"

    tags = merge(var.tags, {
      Name = "ecom-app-volume"
    })
  }

  tags = merge(var.tags, {
    Name = "ecom-app-lt"
  })
}

resource "aws_autoscaling_group" "app" {
  name                      = "ecom-app-asg"
  min_size                  = var.min_size
  max_size                  = var.max_size
  desired_capacity          = var.desired_capacity
  vpc_zone_identifier       = var.app_subnet_ids
  health_check_type         = "ELB"
  health_check_grace_period = 300

  target_group_arns = [var.alb_target_group_arn]

  launch_template {
    id      = aws_launch_template.app.id
    version = "$Latest"
  }

  tag {
    key                 = "Name"
    value               = "ecom-app-instance"
    propagate_at_launch = true
  }

  dynamic "tag" {
    for_each = var.tags
    content {
      key                 = tag.key
      value               = tag.value
      propagate_at_launch = true
    }
  }

  lifecycle {
    create_before_destroy = true
  }
}

