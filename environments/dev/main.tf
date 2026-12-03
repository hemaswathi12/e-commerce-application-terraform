locals {
  common_tags = var.common_tags
}

# ---------------------------------------------------------------------------------------------------------------------
# 1. NETWORKING (VPC, Multi-AZ Subnets, Single NAT for cost-optimization in Dev)
# ---------------------------------------------------------------------------------------------------------------------
module "vpc" {
  source = "../../modules/vpc"

  project_name        = var.project_name
  environment         = var.environment
  aws_region          = var.aws_region
  vpc_cidr            = var.vpc_cidr
  availability_zones  = var.availability_zones
  public_subnet_cidrs = var.public_subnet_cidrs
  app_subnet_cidrs    = var.app_subnet_cidrs
  db_subnet_cidrs     = var.db_subnet_cidrs
  single_nat_gateway  = true # Cost effective for Dev


  tags = local.common_tags
}

# ---------------------------------------------------------------------------------------------------------------------
# 2. SECURITY GROUPS (Least privilege communication)
# ---------------------------------------------------------------------------------------------------------------------
module "security" {
  source = "../../modules/security"

  project_name = var.project_name
  environment  = var.environment
  vpc_id       = module.vpc.vpc_id

  tags = local.common_tags
}


# ---------------------------------------------------------------------------------------------------------------------
# 3. SECRETS MANAGER (Database credentials & Application tokens)
# ---------------------------------------------------------------------------------------------------------------------
module "secrets" {
  source = "../../modules/secrets"

  project_name = var.project_name
  environment  = var.environment
  db_username  = var.db_username

  tags = local.common_tags
}

# ---------------------------------------------------------------------------------------------------------------------
# 4. AURORA MYSQL DATABASE (In Private Database Subnets)
# ---------------------------------------------------------------------------------------------------------------------
module "aurora" {
  source = "../../modules/aurora"

  project_name                = var.project_name
  environment                 = var.environment
  database_name               = var.database_name
  master_username             = var.db_username
  master_password             = module.secrets.db_password
  database_subnet_ids         = module.vpc.db_subnet_ids
  security_group_id           = module.security.aurora_security_group_id
  instance_class              = "db.t4g.medium" # Cost-effective dev instance
  cluster_instance_count      = 1               # 1 instance in Dev, 2+ in Prod
  deletion_protection         = false           # Permissive in Dev
  skip_final_snapshot         = true
  backup_retention_period     = 1
  enable_performance_insights = false

  tags = local.common_tags
}

# ---------------------------------------------------------------------------------------------------------------------
# 5. ECR REPOSITORIES
# ---------------------------------------------------------------------------------------------------------------------
module "ecr" {
  source = "../../modules/ecr"

  repository_names = [
    "auth-service",
    "cart-service",
    "wishlist-service"
  ]
  max_image_count = 5

  tags = local.common_tags
}

# ---------------------------------------------------------------------------------------------------------------------
# 6. ROUTE 53 & ACM CERTIFICATE
# ---------------------------------------------------------------------------------------------------------------------
module "dns_acm" {
  source = "../../modules/dns-acm"

  project_name  = var.project_name
  environment   = var.environment
  domain_name   = var.domain_name
  api_subdomain = var.api_subdomain
  alb_dns_name  = module.alb.alb_dns_name
  alb_zone_id   = module.alb.alb_zone_id

  tags = local.common_tags
}

# ---------------------------------------------------------------------------------------------------------------------
# 7. APPLICATION LOAD BALANCER
# ---------------------------------------------------------------------------------------------------------------------
module "alb" {
  source = "../../modules/alb"

  project_name               = var.project_name
  environment                = var.environment
  vpc_id                     = module.vpc.vpc_id
  public_subnet_ids          = module.vpc.public_subnet_ids
  security_group_id          = module.security.alb_security_group_id
  certificate_arn            = module.dns_acm.certificate_arn
  enable_deletion_protection = false

  tags = local.common_tags
}

# ---------------------------------------------------------------------------------------------------------------------
# 8. ECS CLUSTER & SHARED ROLES
# ---------------------------------------------------------------------------------------------------------------------


module "ecs_cluster" {
  source = "../../modules/ecs-cluster"

  providers = {
    aws          = aws
    aws.untagged = aws.untagged
  }

  project_name = var.project_name
  environment  = var.environment

  tags = local.common_tags
}



# ---------------------------------------------------------------------------------------------------------------------
# 9. ECS SERVICES (Fargate in Private App Subnets)
# ---------------------------------------------------------------------------------------------------------------------
# Auth Service (Port 5001)
module "ecs_service_auth" {
  source = "../../modules/ecs-service"

  project_name            = var.project_name
  environment             = var.environment
  aws_region              = var.aws_region
  service_name            = "auth-service"
  cluster_id              = module.ecs_cluster.cluster_id
  cluster_name            = module.ecs_cluster.cluster_name
  container_image         = "${module.ecr.repository_urls["auth-service"]}:latest"
  container_port          = 5001
  cpu                     = 256
  memory                  = 512
  desired_count           = 1
  task_execution_role_arn = module.ecs_cluster.task_execution_role_arn
  task_role_arn           = module.ecs_cluster.task_role_arn
  private_subnet_ids      = module.vpc.app_subnet_ids
  security_group_id       = module.security.ecs_tasks_security_group_id
  target_group_arn        = module.alb.auth_target_group_arn

  environment_variables = [
    { name = "PORT", value = "5001" },
    { name = "NODE_ENV", value = var.environment },
    { name = "DB_HOST", value = module.aurora.cluster_endpoint },
    { name = "DB_NAME", value = var.database_name },
    { name = "DB_SSL", value = "true" }
  ]

  secrets = [
    { name = "DB_USER", valueFrom = "${module.secrets.db_secret_arn}:username::" },
    { name = "DB_PASSWORD", valueFrom = "${module.secrets.db_secret_arn}:password::" },
    { name = "JWT_SECRET", valueFrom = "${module.secrets.app_secrets_arn}:JWT_SECRET::" }
  ]

  enable_autoscaling = false # Disabled in dev to conserve costs

  tags = local.common_tags
}

# Cart Service (Port 5002)
module "ecs_service_cart" {
  source = "../../modules/ecs-service"

  project_name            = var.project_name
  environment             = var.environment
  aws_region              = var.aws_region
  service_name            = "cart-service"
  cluster_id              = module.ecs_cluster.cluster_id
  cluster_name            = module.ecs_cluster.cluster_name
  container_image         = "${module.ecr.repository_urls["cart-service"]}:latest"
  container_port          = 5002
  cpu                     = 256
  memory                  = 512
  desired_count           = 1
  task_execution_role_arn = module.ecs_cluster.task_execution_role_arn
  task_role_arn           = module.ecs_cluster.task_role_arn
  private_subnet_ids      = module.vpc.app_subnet_ids
  security_group_id       = module.security.ecs_tasks_security_group_id
  target_group_arn        = module.alb.cart_target_group_arn

  environment_variables = [
    { name = "PORT", value = "5002" },
    { name = "NODE_ENV", value = var.environment },
    { name = "DB_HOST", value = module.aurora.cluster_endpoint },
    { name = "DB_NAME", value = var.database_name },
    { name = "DB_SSL", value = "true" }
  ]

  secrets = [
    { name = "DB_USER", valueFrom = "${module.secrets.db_secret_arn}:username::" },
    { name = "DB_PASSWORD", valueFrom = "${module.secrets.db_secret_arn}:password::" },
    { name = "JWT_SECRET", valueFrom = "${module.secrets.app_secrets_arn}:JWT_SECRET::" }
  ]

  enable_autoscaling = false

  tags = local.common_tags
}

# Wishlist Service (Port 5003)
module "ecs_service_wishlist" {
  source = "../../modules/ecs-service"

  project_name            = var.project_name
  environment             = var.environment
  aws_region              = var.aws_region
  service_name            = "wishlist-service"
  cluster_id              = module.ecs_cluster.cluster_id
  cluster_name            = module.ecs_cluster.cluster_name
  container_image         = "${module.ecr.repository_urls["wishlist-service"]}:latest"
  container_port          = 5003
  cpu                     = 256
  memory                  = 512
  desired_count           = 1
  task_execution_role_arn = module.ecs_cluster.task_execution_role_arn
  task_role_arn           = module.ecs_cluster.task_role_arn
  private_subnet_ids      = module.vpc.app_subnet_ids
  security_group_id       = module.security.ecs_tasks_security_group_id
  target_group_arn        = module.alb.wishlist_target_group_arn

  environment_variables = [
    { name = "PORT", value = "5003" },
    { name = "NODE_ENV", value = var.environment },
    { name = "DB_HOST", value = module.aurora.cluster_endpoint },
    { name = "DB_NAME", value = var.database_name },
    { name = "DB_SSL", value = "true" }
  ]

  secrets = [
    { name = "DB_USER", valueFrom = "${module.secrets.db_secret_arn}:username::" },
    { name = "DB_PASSWORD", valueFrom = "${module.secrets.db_secret_arn}:password::" },
    { name = "JWT_SECRET", valueFrom = "${module.secrets.app_secrets_arn}:JWT_SECRET::" }
  ]

  enable_autoscaling = false

  tags = local.common_tags
}

# ---------------------------------------------------------------------------------------------------------------------
# 10. AWS AMPLIFY (Frontend React + Vite)
# ---------------------------------------------------------------------------------------------------------------------
module "amplify" {
  source = "../../modules/amplify"

  project_name         = var.project_name
  environment          = var.environment
  repository_url       = "https://github.com/hemaswathi12/e-commerce-application-modernization-Frontend"
  branch_name          = "develop"
  api_base_url         = "https://${var.api_subdomain}"
  domain_name          = var.domain_name
  enable_custom_domain = false

  github_access_token = var.github_access_token

  tags = local.common_tags
}

# ---------------------------------------------------------------------------------------------------------------------
# 11. GITHUB ACTIONS OIDC (IAM Role for zero-secret CI/CD)
# ---------------------------------------------------------------------------------------------------------------------
/*
module "oidc_github" {
  source = "../../modules/oidc-github"

  project_name                = var.project_name
  environment                 = var.environment
  github_backend_repo         = "hemaswathi12/e-commerce-application-modernization-Backend"
  github_frontend_repo        = "hemaswathi12/e-commerce-application-modernization-Frontend"
  create_oidc_provider        = var.create_oidc_provider
  existing_oidc_provider_arn  = var.existing_oidc_provider_arn
  ecr_repository_arns         = values(module.ecr.repository_arns)
  ecs_task_execution_role_arn = module.ecs_cluster.task_execution_role_arn
  ecs_task_role_arn           = module.ecs_cluster.task_role_arn

  tags = local.common_tags
}
*/
# ---------------------------------------------------------------------------------------------------------------------
# 12. CLOUDWATCH ALARMS & SNS
# ---------------------------------------------------------------------------------------------------------------------
module "cloudwatch" {
  source = "../../modules/cloudwatch"

  project_name      = var.project_name
  environment       = var.environment
  alb_arn_suffix    = module.alb.alb_arn_suffix
  aurora_cluster_id = module.aurora.cluster_id

  tags = local.common_tags
}
