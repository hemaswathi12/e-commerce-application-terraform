# Production Migration & Safe Import Playbook
## E-Commerce Application Modernization

This playbook guides you through adopting your manually created AWS resources into Terraform state safely without causing downtime or resource replacement.

---

### Step 1: Bootstrap Remote State & Locks (One-time)

Run from PowerShell inside `bootstrap/`:

```powershell
cd C:\Users\CJP\.gemini\antigravity\scratch\ecommerce-terraform\bootstrap
terraform init
terraform apply -auto-approve
```

This creates:
- `hemaswathi-ecommerce-tfstate` S3 bucket (versioned, AES256 encrypted, public blocked)
- `hemaswathi-ecommerce-tflocks` DynamoDB table (LockID hash key, point-in-time recovery)

---

### Step 2: Safe Adoption of Existing AWS Infrastructure

If resources already exist in your AWS account (`us-east-1`), **do not** run `terraform apply` immediately. Instead, import them into your environment's state.

Navigate to `environments/dev`:
```powershell
cd C:\Users\CJP\.gemini\antigravity\scratch\ecommerce-terraform\environments\dev
terraform init
```

#### 2.1 Route 53 Hosted Zone
Verify your existing hosted zone ID:
```powershell
aws route53 list-hosted-zones-by-name --dns-name hemaswathi.xyz
```
Import the zone (if managed by Terraform) or keep it read-only via data source (already configured in `dns-acm` module).

#### 2.2 ACM Certificate
Find the existing ACM Certificate ARN:
```powershell
aws acm list-certificates --region us-east-1
```
Import into state:
```powershell
terraform import module.dns_acm.aws_acm_certificate.cert <CERTIFICATE_ARN>
```

#### 2.3 VPC & Subnets
Retrieve existing VPC and subnet IDs:
```powershell
aws ec2 describe-vpcs --filters "Name=tag:Name,Values=*vpc*"
aws ec2 describe-subnets --filters "Name=vpc-id,Values=<YOUR_VPC_ID>"
```
Import commands:
```powershell
terraform import module.vpc.aws_vpc.main <VPC_ID>
terraform import module.vpc.aws_internet_gateway.main <IGW_ID>
terraform import 'module.vpc.aws_subnet.public[0]' <SUBNET_PUB_1_ID>
terraform import 'module.vpc.aws_subnet.public[1]' <SUBNET_PUB_2_ID>
terraform import 'module.vpc.aws_subnet.app_private[0]' <SUBNET_APP_1_ID>
terraform import 'module.vpc.aws_subnet.app_private[1]' <SUBNET_APP_2_ID>
terraform import 'module.vpc.aws_subnet.db_private[0]' <SUBNET_DB_1_ID>
terraform import 'module.vpc.aws_subnet.db_private[1]' <SUBNET_DB_2_ID>
```

#### 2.4 Amazon Aurora MySQL Cluster & Instances
**CRITICAL:** Aurora holds your customer data. Protect against deletion and snapshots.
Check current cluster identifier:
```powershell
aws rds describe-db-clusters --db-cluster-identifier ecommerce-dev-aurora-cluster
```
Import commands:
```powershell
terraform import module.aurora.aws_rds_cluster.aurora ecommerce-dev-aurora-cluster
terraform import 'module.aurora.aws_rds_cluster_instance.aurora_instances[0]' ecommerce-dev-aurora-node-1
```

#### 2.5 Application Load Balancer & Target Groups
```powershell
terraform import module.alb.aws_lb.main <ALB_ARN>
terraform import module.alb.aws_lb_target_group.auth <TG_AUTH_ARN>
terraform import module.alb.aws_lb_target_group.cart <TG_CART_ARN>
terraform import module.alb.aws_lb_target_group.wishlist <TG_WISH_ARN>
terraform import module.alb.aws_lb_listener.https <HTTPS_LISTENER_ARN>
terraform import module.alb.aws_lb_listener.http <HTTP_LISTENER_ARN>
```

#### 2.6 Amazon ECS Cluster & Services
```powershell
terraform import module.ecs_cluster.aws_ecs_cluster.main ecommerce-dev-cluster
terraform import module.ecs_service_auth.aws_ecs_service.service ecommerce-dev-cluster/ecommerce-dev-auth-service
terraform import module.ecs_service_cart.aws_ecs_service.service ecommerce-dev-cluster/ecommerce-dev-cart-service
terraform import module.ecs_service_wishlist.aws_ecs_service.service ecommerce-dev-cluster/ecommerce-dev-wishlist-service
```

#### 2.7 AWS Amplify App
```powershell
aws amplify list-apps
terraform import module.amplify.aws_amplify_app.frontend <AMPLIFY_APP_ID>
terraform import module.amplify.aws_amplify_branch.branch <AMPLIFY_APP_ID>/develop
```

---

### Step 3: Drift Detection & Plan Validation

After importing, run:
```powershell
terraform plan -out=tfplan
```
Inspect the output thoroughly:
- Look for `~ update in-place` (safe adjustments such as missing tags).
- **Ensure there are NO `+/- replace` or `- destroy` actions on Aurora, ALB, or subnets.**
- Once reconciled:
```powershell
terraform apply tfplan
```
