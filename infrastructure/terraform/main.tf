locals {
  name_prefix = "${var.project_name}-${var.environment}"
}

module "network" {
  source = "./modules/network"

  name_prefix                  = local.name_prefix
  vpc_cidr                     = var.vpc_cidr
  public_subnet_cidrs          = var.public_subnet_cidrs
  private_app_subnet_cidrs     = var.private_app_subnet_cidrs
  private_service_subnet_cidrs = var.private_service_subnet_cidrs
  availability_zones           = slice(data.aws_availability_zones.available.names, 0, length(var.public_subnet_cidrs))
}

module "security" {
  source = "./modules/security"

  name_prefix      = local.name_prefix
  vpc_id           = module.network.vpc_id
  ssh_allowed_cidr = var.ssh_allowed_cidr
}

resource "aws_s3_bucket" "artifacts" {
  bucket = var.artifact_bucket_name
}

resource "aws_s3_bucket_versioning" "artifacts" {
  bucket = aws_s3_bucket.artifacts.id

  versioning_configuration {
    status = "Enabled"
  }
}

data "aws_iam_policy_document" "app_assume_role" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "app" {
  name               = "${local.name_prefix}-app-role"
  assume_role_policy = data.aws_iam_policy_document.app_assume_role.json
}

data "aws_iam_policy_document" "app" {
  statement {
    sid = "ReadArtifacts"
    actions = [
      "s3:GetObject",
      "s3:ListBucket"
    ]
    resources = [
      aws_s3_bucket.artifacts.arn,
      "${aws_s3_bucket.artifacts.arn}/*"
    ]
  }

  statement {
    sid = "AllowSSM"
    actions = [
      "ssm:UpdateInstanceInformation",
      "ssmmessages:CreateControlChannel",
      "ssmmessages:CreateDataChannel",
      "ssmmessages:OpenControlChannel",
      "ssmmessages:OpenDataChannel",
      "ec2messages:AcknowledgeMessage",
      "ec2messages:DeleteMessage",
      "ec2messages:FailMessage",
      "ec2messages:GetEndpoint",
      "ec2messages:GetMessages",
      "ec2messages:SendReply"
    ]
    resources = ["*"]
  }
}

resource "aws_iam_role_policy" "app" {
  name   = "${local.name_prefix}-app-inline"
  role   = aws_iam_role.app.id
  policy = data.aws_iam_policy_document.app.json
}

resource "aws_iam_instance_profile" "app" {
  name = "${local.name_prefix}-app-profile"
  role = aws_iam_role.app.name
}

resource "aws_instance" "db" {
  ami                    = data.aws_ami.amazon_linux_2.id
  instance_type          = var.backend_instance_type
  subnet_id              = module.network.private_service_subnet_ids[0]
  vpc_security_group_ids = [module.security.backend_sg_id]
  key_name               = var.key_pair_name

  user_data = templatefile("${path.module}/../ec2/user-data/mysql.sh.tftpl", {
    db_name        = var.db_name
    db_username    = var.db_username
    db_password    = var.db_password
    db_seed_s3_uri = var.db_seed_s3_uri
  })

  tags = {
    Name = "${local.name_prefix}-db"
    Role = "database"
  }
}

resource "aws_instance" "memcached" {
  ami                    = data.aws_ami.amazon_linux_2.id
  instance_type          = var.backend_instance_type
  subnet_id              = module.network.private_service_subnet_ids[1]
  vpc_security_group_ids = [module.security.backend_sg_id]
  key_name               = var.key_pair_name
  user_data              = templatefile("${path.module}/../ec2/user-data/memcached.sh.tftpl", {})

  tags = {
    Name = "${local.name_prefix}-memcached"
    Role = "cache"
  }
}

resource "aws_instance" "rabbitmq" {
  ami                    = data.aws_ami.amazon_linux_2.id
  instance_type          = var.backend_instance_type
  subnet_id              = module.network.private_service_subnet_ids[2]
  vpc_security_group_ids = [module.security.backend_sg_id]
  key_name               = var.key_pair_name
  user_data = templatefile("${path.module}/../ec2/user-data/rabbitmq.sh.tftpl", {
    rabbitmq_username = var.rabbitmq_username
    rabbitmq_password = var.rabbitmq_password
  })

  tags = {
    Name = "${local.name_prefix}-rabbitmq"
    Role = "messaging"
  }
}

resource "aws_lb" "app" {
  name               = substr(replace("${local.name_prefix}-alb", "/[^a-zA-Z0-9-]/", "-"), 0, 32)
  load_balancer_type = "application"
  internal           = false
  security_groups    = [module.security.alb_sg_id]
  subnets            = module.network.public_subnet_ids
}

resource "aws_lb_target_group" "app" {
  name     = substr(replace("${local.name_prefix}-tg", "/[^a-zA-Z0-9-]/", "-"), 0, 32)
  port     = 8080
  protocol = "HTTP"
  vpc_id   = module.network.vpc_id

  health_check {
    enabled             = true
    path                = "/login"
    matcher             = "200-399"
    healthy_threshold   = 3
    unhealthy_threshold = 3
    interval            = 30
    timeout             = 5
  }
}

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.app.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type = "forward"

    target_group_arn = aws_lb_target_group.app.arn
  }
}

resource "aws_launch_template" "app" {
  name_prefix   = "${local.name_prefix}-app-"
  image_id      = data.aws_ami.amazon_linux_2.id
  instance_type = var.instance_type
  key_name      = var.key_pair_name

  iam_instance_profile {
    name = aws_iam_instance_profile.app.name
  }

  vpc_security_group_ids = [module.security.app_sg_id]

  user_data = base64encode(templatefile("${path.module}/../ec2/user-data/app.sh.tftpl", {
    artifact_bucket   = var.artifact_bucket_name
    artifact_key      = var.artifact_key
    app_config_s3_uri = var.app_config_s3_uri
  }))

  tag_specifications {
    resource_type = "instance"

    tags = {
      Name = "${local.name_prefix}-app"
      Role = "application"
    }
  }
}

resource "aws_autoscaling_group" "app" {
  name                = "${local.name_prefix}-app-asg"
  min_size            = 2
  max_size            = 4
  desired_capacity    = 2
  vpc_zone_identifier = module.network.private_app_subnet_ids
  target_group_arns   = [aws_lb_target_group.app.arn]
  health_check_type   = "ELB"

  launch_template {
    id      = aws_launch_template.app.id
    version = "$Latest"
  }

  tag {
    key                 = "Name"
    value               = "${local.name_prefix}-app"
    propagate_at_launch = true
  }
}

resource "aws_autoscaling_policy" "cpu_target" {
  name                   = "${local.name_prefix}-cpu-target"
  autoscaling_group_name = aws_autoscaling_group.app.name
  policy_type            = "TargetTrackingScaling"

  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }

    target_value = 50
  }
}

resource "aws_route53_record" "app" {
  count   = var.create_route53_record ? 1 : 0
  zone_id = var.public_zone_id
  name    = var.domain_name
  type    = "A"

  alias {
    name                   = aws_lb.app.dns_name
    zone_id                = aws_lb.app.zone_id
    evaluate_target_health = true
  }
}
