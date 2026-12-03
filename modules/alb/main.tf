# ---------------------------------------------------------------------------------------------------------------------
# APPLICATION LOAD BALANCER
# ---------------------------------------------------------------------------------------------------------------------
resource "aws_lb" "main" {
  name               = "${var.project_name}-${var.environment}-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [var.security_group_id]
  subnets            = var.public_subnet_ids

  enable_deletion_protection = var.enable_deletion_protection

  tags = merge(var.tags, {
    Name = "${var.project_name}-${var.environment}-alb"
  })
}

# ---------------------------------------------------------------------------------------------------------------------
# TARGET GROUPS
# ---------------------------------------------------------------------------------------------------------------------
# Auth Service Target Group (Port 5001)
resource "aws_lb_target_group" "auth" {
  name                 = "${var.project_name}-${var.environment}-tg-auth"
  port                 = 5001
  protocol             = "HTTP"
  vpc_id               = var.vpc_id
  target_type          = "ip"
  deregistration_delay = 30

  health_check {
    enabled             = true
    path                = "/health"
    protocol            = "HTTP"
    port                = "traffic-port"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 3
    matcher             = "200-299"
  }

  tags = merge(var.tags, {
    Service = "auth-service"
  })
}

# Cart Service Target Group (Port 5002)
resource "aws_lb_target_group" "cart" {
  name                 = "${var.project_name}-${var.environment}-tg-cart"
  port                 = 5002
  protocol             = "HTTP"
  vpc_id               = var.vpc_id
  target_type          = "ip"
  deregistration_delay = 30

  health_check {
    enabled             = true
    path                = "/health"
    protocol            = "HTTP"
    port                = "traffic-port"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 3
    matcher             = "200-299"
  }

  tags = merge(var.tags, {
    Service = "cart-service"
  })
}

# Wishlist Service Target Group (Port 5003)
resource "aws_lb_target_group" "wishlist" {
  name                 = "${var.project_name}-${var.environment}-tg-wish"
  port                 = 5003
  protocol             = "HTTP"
  vpc_id               = var.vpc_id
  target_type          = "ip"
  deregistration_delay = 30

  health_check {
    enabled             = true
    path                = "/health"
    protocol            = "HTTP"
    port                = "traffic-port"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 3
    matcher             = "200-299"
  }

  tags = merge(var.tags, {
    Service = "wishlist-service"
  })
}

# ---------------------------------------------------------------------------------------------------------------------
# HTTP LISTENER (PORT 80) -> REDIRECT TO HTTPS
# ---------------------------------------------------------------------------------------------------------------------
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.main.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type = "redirect"

    redirect {
      port        = "443"
      protocol    = "HTTPS"
      status_code = "HTTP_301"
    }
  }

  tags = merge(var.tags, {
    Name = "${var.project_name}-${var.environment}-http-listener"
  })
}

# ---------------------------------------------------------------------------------------------------------------------
# HTTPS LISTENER (PORT 443) -> DEFAULT 404 OR FIXED ACTION
# ---------------------------------------------------------------------------------------------------------------------
resource "aws_lb_listener" "https" {
  load_balancer_arn = aws_lb.main.arn
  port              = 443
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-TLS13-1-2-2021-06"
  certificate_arn   = var.certificate_arn

  default_action {
    type = "fixed-response"

    fixed_response {
      content_type = "application/json"
      message_body = "{\"error\": \"Not Found\", \"message\": \"Path does not match any registered microservice API endpoint\"}"
      status_code  = "404"
    }
  }

  tags = merge(var.tags, {
    Name = "${var.project_name}-${var.environment}-https-listener"
  })
}

# ---------------------------------------------------------------------------------------------------------------------
# PATH-BASED LISTENER RULES
# /api/auth/* -> Auth Service
# /api/cart/* -> Cart Service
# /api/wishlist/* -> Wishlist Service
# ---------------------------------------------------------------------------------------------------------------------
resource "aws_lb_listener_rule" "auth" {
  listener_arn = aws_lb_listener.https.arn
  priority     = 10

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.auth.arn
  }

  condition {
    path_pattern {
      values = ["/api/auth*", "/api/users*"]
    }
  }

  tags = merge(var.tags, {
    Service = "auth-service"
  })
}

resource "aws_lb_listener_rule" "cart" {
  listener_arn = aws_lb_listener.https.arn
  priority     = 20

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.cart.arn
  }

  condition {
    path_pattern {
      values = ["/api/cart*"]
    }
  }

  tags = merge(var.tags, {
    Service = "cart-service"
  })
}

resource "aws_lb_listener_rule" "wishlist" {
  listener_arn = aws_lb_listener.https.arn
  priority     = 30

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.wishlist.arn
  }

  condition {
    path_pattern {
      values = ["/api/wishlist*"]
    }
  }

  tags = merge(var.tags, {
    Service = "wishlist-service"
  })
}
