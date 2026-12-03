
# AWS Amplify App (React + Vite)

resource "aws_amplify_app" "frontend" {
  name         = "${var.project_name}-${var.environment}-frontend"
  repository   = var.repository_url
  access_token = var.github_access_token


  # GitHub authorization is handled separately.
  # Do not add a second Amplify app resource.

  build_spec = <<-EOT
    version: 1
    frontend:
      phases:
        preBuild:
          commands:
            - npm install
        build:
          commands:
            - npm run build
      artifacts:
        baseDirectory: dist
        files:
          - '**/*'
      cache:
        paths:
          - node_modules/**/*
  EOT

  environment_variables = {
    VITE_API_BASE_URL = var.api_base_url
    ENV               = var.environment
  }

  custom_rule {
    source = "/<*>"
    status = "404-200"
    target = "/index.html"
  }

  tags = merge(var.tags, {
    Name = "${var.project_name}-${var.environment}-amplify"
  })
}

# Amplify branch
resource "aws_amplify_branch" "branch" {
  app_id      = aws_amplify_app.frontend.id
  branch_name = var.branch_name

  enable_auto_build = true

  tags = var.tags
}

# Keep your existing custom-domain association below this section.


# ---------------------------------------------------------------------------------------------------------------------
# AMPLIFY CUSTOM DOMAIN ASSOCIATION (Apex hemaswathi.xyz)
# ---------------------------------------------------------------------------------------------------------------------
resource "aws_amplify_domain_association" "domain" {
  count       = var.enable_custom_domain ? 1 : 0
  app_id      = aws_amplify_app.frontend.id
  domain_name = var.domain_name

  sub_domain {
    branch_name = aws_amplify_branch.branch.branch_name
    prefix      = ""
  }

  sub_domain {
    branch_name = aws_amplify_branch.branch.branch_name
    prefix      = "www"
  }
}
