# -------------------------------------------------------------------------------------
#
# Copyright (c) 2025, WSO2 LLC. (http://www.wso2.com). All Rights Reserved.
#
# This software is the property of WSO2 LLC. and its suppliers, if any.
# Dissemination of any information or reproduction of any material contained
# herein in any form is strictly forbidden, unless permitted by WSO2 expressly.
# You may not alter or remove any copyright or other notice from copies of this content.
#
# --------------------------------------------------------------------------------------

data "aws_caller_identity" "dp-e2-account-id" {
  provider = aws.dp-e2
}

module "dp-e2-resource-share" {
  source = "./modules/aws-terraform-modules/modules/aws/Resource-Share"
  resource_arns = {
    "tg" : module.transit-gateway.transit_gateway_arn
  }
  project     = var.project
  application = join("-", [var.dp_e2_environment_name, "resource-share"])
  region      = var.region
  environment = var.shorthand_client_name
  account_id  = data.aws_caller_identity.dp-e2-account-id.account_id
  tags        = var.default_tags

  providers = {
    aws = aws.hub
  }
}

module "dp-e2-cloud-watch-iam-user" {
  source      = "./modules/aws-terraform-modules/modules/aws/CloudWatch-Reader-User"
  project     = var.project
  environment = var.shorthand_client_name
  region      = var.region
  application = var.dp_e2_environment_name
  tags        = var.default_tags

  providers = {
    aws = aws.dp-e2
  }
}

# Alerting
module "dp-e2-warning-alert-group" {
  source      = "./modules/aws-terraform-modules/modules/aws/Alerting-SNS-Topic"
  topic_name  = "warning-alert-group"
  subscribers = var.warning_alert_subscribers
  project     = var.project
  environment = var.shorthand_client_name
  region      = var.region
  application = var.dp_e2_environment_name
  tags        = var.default_tags

  providers = {
    aws = aws.dp-e2
  }
}

module "dp-e2-critical-alert-group" {
  source      = "./modules/aws-terraform-modules/modules/aws/Alerting-SNS-Topic"
  topic_name  = "critical-alert-group"
  subscribers = var.critical_alert_subscribers
  project     = var.project
  environment = var.shorthand_client_name
  region      = var.region
  application = var.dp_e2_environment_name
  tags        = var.default_tags

  providers = {
    aws = aws.dp-e2
  }
}

module "dp-e2-vpc" {
  source               = "./modules/aws-terraform-modules/modules/aws/VPC"
  project              = var.project
  environment          = var.shorthand_client_name
  region               = var.region
  application          = var.dp_e2_environment_name
  enable_dns_hostnames = var.dp_e2_vpc_enable_dns_hostnames
  vpc_cidr_block       = var.dp_e2_vpc_cidr_block
  tags                 = var.default_tags

  providers = {
    aws = aws.dp-e2
  }
}

module "dp-e2-az1-vpc-endpoint-subnet" {
  source            = "./modules/aws-terraform-modules/modules/aws/VPC-Subnet"
  project           = var.project
  environment       = var.shorthand_client_name
  region            = var.region
  application       = join("-", [local.dp_e2_eks_application, "vpc-endpoint"])
  availability_zone = data.aws_availability_zones.available.names[1]
  cidr_block        = var.dp_e2_az1_vpc_endpoint_subnet_cidr_block
  vpc_id            = module.dp-e2-vpc.vpc_id
  custom_routes     = []
  tags              = var.default_tags

  providers = {
    aws = aws.dp-e2
  }
}

module "dp-e2-az2-vpc-endpoint-subnet" {
  source            = "./modules/aws-terraform-modules/modules/aws/VPC-Subnet"
  project           = var.project
  environment       = var.shorthand_client_name
  region            = var.region
  application       = join("-", [local.dp_e2_eks_application, "vpc-endpoint"])
  availability_zone = data.aws_availability_zones.available.names[2]
  cidr_block        = var.dp_e2_az2_vpc_endpoint_subnet_cidr_block
  vpc_id            = module.dp-e2-vpc.vpc_id
  custom_routes     = []
  tags              = var.default_tags

  providers = {
    aws = aws.dp-e2
  }
}

module "dp-e2-internal-apis-private-dns-zone" {
  source        = "./modules/aws-terraform-modules/modules/aws/Route-53-Private-DNS"
  dns_zone_name = var.dp_e2_dns_internal_apis_dns_zone_name
  tags          = var.default_tags
  vpc_id        = module.dp-e2-vpc.vpc_id

  providers = {
    aws = aws.dp-e2
  }
}

module "dp-e2-transit-gateway-attachment-az1-subnet" {
  source            = "./modules/aws-terraform-modules/modules/aws/VPC-Subnet"
  project           = var.project
  environment       = var.shorthand_client_name
  region            = var.region
  application       = join("-", [local.dp_e2_eks_application, "tgw-attachment"])
  availability_zone = data.aws_availability_zones.available.names[1]
  cidr_block        = var.dp_e2_vpc_transit_gateway_attachment_az1_subnet_cidr
  vpc_id            = module.dp-e2-vpc.vpc_id
  tags              = var.default_tags
  custom_routes     = []

  providers = {
    aws = aws.dp-e2
  }
}

module "dp-e2-transit-gateway-attachment-az2-subnet" {
  source            = "./modules/aws-terraform-modules/modules/aws/VPC-Subnet"
  project           = var.project
  environment       = var.shorthand_client_name
  region            = var.region
  application       = join("-", [local.dp_e2_eks_application, "tgw-attachment"])
  availability_zone = data.aws_availability_zones.available.names[2]
  cidr_block        = var.dp_e2_vpc_transit_gateway_attachment_az2_subnet_cidr
  vpc_id            = module.dp-e2-vpc.vpc_id
  tags              = var.default_tags
  custom_routes     = []

  providers = {
    aws = aws.dp-e2
  }
}

module "dp-e2-transit-gateway-vpc-attachment" {
  source             = "./modules/aws-terraform-modules/modules/aws/Transit-Gateway-VPC-Attatchment"
  vpc_id             = module.dp-e2-vpc.vpc_id
  subnet_ids         = [module.dp-e2-transit-gateway-attachment-az1-subnet.subnet_id, module.dp-e2-transit-gateway-attachment-az2-subnet.subnet_id]
  transit_gateway_id = module.transit-gateway.transit_gateway_id
  application        = local.dp_e2_eks_application
  environment        = var.shorthand_client_name
  project            = var.project
  region             = var.region
  tags               = var.default_tags
  depends_on = [
    module.dp-e2-transit-gateway-attachment-az1-subnet,
    module.dp-e2-transit-gateway-attachment-az2-subnet,
    module.transit-gateway
  ]

  providers = {
    aws = aws.dp-e2
  }
}

module "dp-e2-internal-load-balancer-subnet-az1" {
  source            = "./modules/aws-terraform-modules/modules/aws/VPC-Subnet"
  project           = var.project
  environment       = var.shorthand_client_name
  region            = var.region
  application       = join("-", [local.dp_e2_eks_application, "lb"])
  availability_zone = data.aws_availability_zones.available.names[1]
  tags = merge(var.default_tags, {
    "kubernetes.io/role/internal-elb" = 1
  })
  cidr_block = var.dp_e2_vpc_eks_internal_lb_az1_subnet_cidr
  vpc_id     = module.dp-e2-vpc.vpc_id
  custom_routes = [
    {
      "cidr_block" = "0.0.0.0/0"
      "ep_type"    = "transit_gateway_id"
      "ep_id"      = module.transit-gateway.transit_gateway_id
    }
  ]

  providers = {
    aws = aws.dp-e2
  }
  depends_on = [
    module.transit-gateway,
    module.dp-e2-transit-gateway-vpc-attachment
  ]
}

module "dp-e2-internal-load-balancer-subnet-az2" {
  source            = "./modules/aws-terraform-modules/modules/aws/VPC-Subnet"
  project           = var.project
  environment       = var.shorthand_client_name
  region            = var.region
  application       = join("-", [local.dp_e2_eks_application, "lb"])
  availability_zone = data.aws_availability_zones.available.names[2]
  tags = merge(var.default_tags, {
    "kubernetes.io/role/internal-elb" = 1
  })
  cidr_block = var.dp_e2_vpc_eks_internal_lb_az2_subnet_cidr
  vpc_id     = module.dp-e2-vpc.vpc_id
  custom_routes = [
    {
      "cidr_block" = "0.0.0.0/0"
      "ep_type"    = "transit_gateway_id"
      "ep_id"      = module.transit-gateway.transit_gateway_id
    }
  ]

  providers = {
    aws = aws.dp-e2
  }
  depends_on = [
    module.transit-gateway,
    module.dp-e2-transit-gateway-vpc-attachment
  ]
}

module "dp-e2-eks-cluster" {
  source                      = "./modules/aws-terraform-modules/modules/aws/EKS-Cluster"
  project                     = var.project
  environment                 = var.shorthand_client_name
  region                      = var.region
  application                 = var.dp_e2_environment_name
  tags                        = var.default_tags
  eks_vpc_id                  = module.dp-e2-vpc.vpc_id
  public_access_cidrs         = ["0.0.0.0/0"]
  kubernetes_version          = var.kubernetes_version
  service_ipv4_cidr           = var.dp_e2_eks_service_ipv4_cidr
  enable_ebs_csi_driver       = true
  enabled_cluster_log_types   = ["audit", "controllerManager", "scheduler"]
  enable_autoscaler           = true
  enable_cloudwatch_agent     = true
  enable_cluster_loadbalancer = true
  enable_fluent_bit           = true
  cluster_iam_role_arn        = null
  oidc_thumbprint_override    = ["9e99a48a9960b14926bb7f3b02e22da2b0ab7280", "06b25927c42a721631c1efd9431e648fa62e1e39"]

  subnet_details = [
    {
      "availability_zone" : data.aws_availability_zones.available.names[1]
      "cidr_block" : var.dp_e2_eks_az2_subnet_cidr_block
      "custom_routes" : [
        {
          "cidr_block" = "0.0.0.0/0"
          "ep_type"    = "transit_gateway_id"
          "ep_id"      = module.transit-gateway.transit_gateway_id
        }
      ]
    },
    {
      "availability_zone" : data.aws_availability_zones.available.names[2]
      "cidr_block" : var.dp_e2_eks_az1_subnet_cidr_block
      "custom_routes" : [
        {
          "cidr_block" = "0.0.0.0/0"
          "ep_type"    = "transit_gateway_id"
          "ep_id"      = module.transit-gateway.transit_gateway_id
        }
      ]
    }
  ]

  providers = {
    aws = aws.dp-e2
  }

  depends_on = [
    module.hub-gateway,
    module.bastion,
    module.dp-e2-vpc,
    module.transit-gateway,
    module.hub-firewall,
    module.dp-e2-eks-cp-log-group,
    module.dp-e2-transit-gateway-vpc-attachment
  ]
}

module "dp-e2-hub-oidc-provider" {
  source          = "./modules/aws-terraform-modules/modules/aws/OpenID-Connect-Provider"
  thumbprint_list = ["9e99a48a9960b14926bb7f3b02e22da2b0ab7280", "06b25927c42a721631c1efd9431e648fa62e1e39"]
  url             = "https://${module.dp-e2-eks-cluster.oidc_provider_url}"
  tags            = var.default_tags
}

module "dp-e2-eks-bastion-access-sg-rule" {
  source            = "./modules/aws-terraform-modules/modules/aws/Security-Group-Rule"
  security_group_id = module.dp-e2-eks-cluster.eks_security_group_rule_id
  rules = [
    {
      "direction" : "ingress"
      "from_port" : 6443
      "to_port" : 6443
      "protocol" : "TCP"
      "cidr_blocks" : [var.hub_vpc_cidr_block]
      "security_groups" : []
      "prefix_list_ids" : []
    },
    {
      "direction" : "ingress"
      "from_port" : 443
      "to_port" : 443
      "protocol" : "TCP"
      "cidr_blocks" : [var.hub_vpc_cidr_block]
      "security_groups" : []
      "prefix_list_ids" : []
    }
  ]

  providers = {
    aws = aws.dp-e2
  }
}

module "dp-e2-eks-vpc-endpoint-access-security-group" {
  source      = "./modules/aws-terraform-modules/modules/aws/Security-Group"
  project     = var.project
  environment = var.shorthand_client_name
  region      = var.region
  application = local.dp_e2_eks_application
  vpc_id      = module.dp-e2-vpc.vpc_id
  description = "Security Group to access VPC EPs"
  tags        = var.default_tags
  rules = [
    {
      "direction" : "ingress"
      "from_port" : 443
      "to_port" : 443
      "protocol" : "TCP"
      "cidr_blocks" : [var.dp_e2_eks_az2_subnet_cidr_block, var.dp_e2_eks_az1_subnet_cidr_block]
      "security_groups" : []
    }
  ]

  providers = {
    aws = aws.dp-e2
  }
}

module "dp-e2-secret-manager-iam-user" {
  source      = "./modules/aws-terraform-modules/modules/aws/Secret-Manager-IAM-User"
  project     = var.project
  environment = var.shorthand_client_name
  region      = var.region
  application = local.dp_e2_eks_application
  tags        = var.default_tags

  providers = {
    aws = aws.dp-e2
  }
}

module "dp-e2-eks-application-log-group" {
  source            = "./modules/aws-terraform-modules/modules/aws/Cloud-Watch-Log-Group"
  log_group_name    = "/aws/containerinsights/${module.dp-e2-eks-cluster.eks_cluster_name}/application"
  retention_in_days = 90

  providers = {
    aws = aws.dp-e2
  }
}

module "dp-e2-eks-performance-log-group" {
  source            = "./modules/aws-terraform-modules/modules/aws/Cloud-Watch-Log-Group"
  log_group_name    = "/aws/containerinsights/${module.dp-e2-eks-cluster.eks_cluster_name}/performance"
  retention_in_days = 90

  providers = {
    aws = aws.dp-e2
  }
}

module "dp-e2-eks-dataplane-log-group" {
  source            = "./modules/aws-terraform-modules/modules/aws/Cloud-Watch-Log-Group"
  log_group_name    = "/aws/containerinsights/${module.dp-e2-eks-cluster.eks_cluster_name}/dataplane"
  retention_in_days = 90

  providers = {
    aws = aws.dp-e2
  }
}

module "dp-e2-eks-host-log-group" {
  source            = "./modules/aws-terraform-modules/modules/aws/Cloud-Watch-Log-Group"
  log_group_name    = "/aws/containerinsights/${module.dp-e2-eks-cluster.eks_cluster_name}/host"
  retention_in_days = 90

  providers = {
    aws = aws.dp-e2
  }
}

module "dp-e2-eks-cp-log-group" {
  source            = "./modules/aws-terraform-modules/modules/aws/Cloud-Watch-Log-Group"
  log_group_name    = "/aws/eks/${join("-", [var.project, var.dp_e2_environment_name, var.shorthand_client_name, var.region, "eks"])}/cluster"
  retention_in_days = 90

  providers = {
    aws = aws.dp-e2
  }
}

module "dp-e2-rate-limiter-security-group" {
  source      = "./modules/aws-terraform-modules/modules/aws/Security-Group"
  project     = var.project
  environment = var.shorthand_client_name
  region      = var.region
  application = join("-", [var.dp_e2_environment_name, "rate-limiter-ec"])
  description = "Allow Traffic to Rate limiter EC"
  vpc_id      = module.dp-e2-vpc.vpc_id
  tags        = var.default_tags
  rules = [
    {
      "direction" : "ingress"
      "from_port" : 0
      "to_port" : var.rate_limiter_elastic_cache_port
      "protocol" : "TCP"
      "cidr_blocks" : [var.dp_e2_vpc_cidr_block]
      "security_groups" : []
    },
    {
      "direction" : "egress"
      "from_port" : 0
      "to_port" : 0
      "protocol" : "-1"
      "cidr_blocks" : ["0.0.0.0/0"]
      "security_groups" : []
    }
  ]

  providers = {
    aws = aws.dp-e2
  }

  depends_on = [
    module.dp-e2-vpc
  ]
}

module "dp-e2-rate-limiter-elasticache-az1-subnet" {
  source            = "./modules/aws-terraform-modules/modules/aws/VPC-Subnet"
  project           = var.project
  environment       = var.shorthand_client_name
  region            = var.region
  tags              = var.default_tags
  application       = join("-", [var.dp_e2_environment_name, "rate-limiter-ec"])
  availability_zone = data.aws_availability_zones.available.names[1]
  cidr_block        = var.dp_e2_rate_limiter_elastic_cache_az1_subnet_cidr_block
  vpc_id            = module.dp-e2-vpc.vpc_id
  custom_routes     = []

  providers = {
    aws = aws.dp-e2
  }

  depends_on = [
    module.hub-nat-gateway-az1,
  ]
}

module "dp-e2-rate-limiter-elasticache-az1-subnet-routes" {
  source         = "./modules/aws-terraform-modules/modules/aws/VPC-Subnet-Routes"
  route_table_id = module.dp-e2-rate-limiter-elasticache-az1-subnet.route_table_id
  routes = [
    {
      "cidr_block" = "0.0.0.0/0"
      "ep_type"    = "transit_gateway_id"
      "ep_id"      = module.transit-gateway.transit_gateway_id
    }
  ]

  providers = {
    aws = aws.dp-e2
  }
  depends_on = [
    module.transit-gateway,
    module.dp-e2-transit-gateway-attachment-az1-subnet,
    module.dp-e2-transit-gateway-attachment-az2-subnet
  ]
}

module "dp-e2-rate-limiter-elasticache-az2-subnet" {
  source            = "./modules/aws-terraform-modules/modules/aws/VPC-Subnet"
  project           = var.project
  environment       = var.shorthand_client_name
  region            = var.region
  application       = join("-", [var.dp_e2_environment_name, "rate-limiter-ec"])
  availability_zone = data.aws_availability_zones.available.names[2]
  cidr_block        = var.dp_e2_rate_limiter_elastic_cache_az2_subnet_cidr_block
  vpc_id            = module.dp-e2-vpc.vpc_id
  custom_routes     = []
  tags              = var.default_tags

  providers = {
    aws = aws.dp-e2
  }
  depends_on = [
    module.hub-nat-gateway-az2
  ]
}

module "dp-e2-rate-limiter-elasticache-az2-subnet-routes" {
  source         = "./modules/aws-terraform-modules/modules/aws/VPC-Subnet-Routes"
  route_table_id = module.dp-e2-rate-limiter-elasticache-az2-subnet.route_table_id
  routes = [
    {
      "cidr_block" = "0.0.0.0/0"
      "ep_type"    = "transit_gateway_id"
      "ep_id"      = module.transit-gateway.transit_gateway_id
    }
  ]

  providers = {
    aws = aws.dp-e2
  }
  depends_on = [
    module.transit-gateway,
    module.dp-e2-transit-gateway-attachment-az1-subnet,
    module.dp-e2-transit-gateway-attachment-az2-subnet
  ]
}

module "dp-e2-rate-limiter-elasticache-subnet-group" {
  source      = "./modules/aws-terraform-modules/modules/aws/Elasticache-Subnet-Group"
  project     = var.project
  environment = var.shorthand_client_name
  region      = var.region
  application = join("-", [var.dp_e2_environment_name, "rate-limiter-ec"])
  subnet_ids  = [module.dp-e2-rate-limiter-elasticache-az1-subnet.subnet_id, module.dp-e2-rate-limiter-elasticache-az2-subnet.subnet_id]
  tags        = var.default_tags

  providers = {
    aws = aws.dp-e2
  }
}

module "dp-e2-opensearch-efs-access-group" {
  source      = "./modules/aws-terraform-modules/modules/aws/Security-Group"
  project     = var.project
  environment = var.shorthand_client_name
  region      = var.region
  application = join("-", [var.dp_e2_environment_name, "opensearch"])
  description = "Allow Traffic to EFS"
  vpc_id      = module.dp-e2-vpc.vpc_id
  rules = [
    {
      "direction" : "ingress"
      "from_port" : 2049
      "to_port" : 2049
      "protocol" : "TCP"
      "cidr_blocks" : [var.dp_e2_eks_az2_subnet_cidr_block, var.dp_e2_eks_az1_subnet_cidr_block]
      "security_groups" : []
    },
    {
      "direction" : "ingress"
      "from_port" : 22
      "to_port" : 22
      "protocol" : "TCP"
      "cidr_blocks" : [var.dp_e2_eks_az2_subnet_cidr_block, var.dp_e2_eks_az1_subnet_cidr_block]
      "security_groups" : []
    }
  ]
  tags       = var.default_tags
  depends_on = []

  providers = {
    aws = aws.dp-e2
  }
}

module "dp-e2-opensearch-pv-efs" {
  source                          = "./modules/aws-terraform-modules/modules/aws/EFS"
  project                         = var.project
  environment                     = var.shorthand_client_name
  region                          = var.region
  application                     = join("-", [var.dp_e2_environment_name, "opensearch"])
  creation_token                  = module.dp-e2-opensearch-efs-password.password
  throughput_mode                 = "provisioned"
  provisioned_throughput_in_mibps = 10
  efs_mount_targets = {
    "eks_az1_subnet" : {
      subnet_id : module.dp-e2-eks-cluster.eks_subnet_ids[0]
      security_groups : [module.dp-e2-opensearch-efs-access-group.security_group_id]
    }
    "eks_az2_subnet" : {
      subnet_id : module.dp-e2-eks-cluster.eks_subnet_ids[1]
      security_groups : [module.dp-e2-opensearch-efs-access-group.security_group_id]
    }
  }
  efs_access_points = {}
  providers = {
    aws = aws.dp-e2
  }
}


module "dp-e2-opensearch-s3-bucket" {
  source                  = "./modules/aws-terraform-modules/modules/aws/S3-Account"
  project                 = var.project
  environment             = var.shorthand_client_name
  region                  = var.secondary_region
  application             = join("-", [var.dp_e2_environment_name, "opensearch"])
  tags                    = var.default_tags
  block_public_acls       = true
  restrict_public_buckets = true
  server_side_encryption = {
    algorithm = "AES256"
  }
  versioning_enabled = true

  providers = {
    aws = aws.dp-e2-region2
  }
}

module "dp-e2-s3-vpc-endpoint" {
  source                       = "./modules/aws-terraform-modules/modules/aws/Gateway-VPC-Endpoint"
  project                      = var.project
  environment                  = var.shorthand_client_name
  region                       = var.region
  application                  = join("-", [var.dp_e2_environment_name, "s3"])
  tags                         = var.default_tags
  vpc_id                       = module.dp-e2-vpc.vpc_id
  route_table_ids              = module.dp-e2-eks-cluster.eks_route_table_ids
  endpoint_private_dns_enabled = false
  service_short_hand_name      = "s3"
  gateway_service_name         = "com.amazonaws.${var.region}.s3"

  providers = {
    aws = aws.dp-e2
  }
}

module "dp-e2-s3-vpc-endpoint-policy" {
  source          = "./modules/aws-terraform-modules/modules/aws/VPC-Endpoint-Policy"
  vpc_endpoint_id = module.dp-e2-s3-vpc-endpoint.vpc_endpoint_id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect    = "Allow"
        Principal = "*"
        Action = [
          "s3:*"
        ]
        Resource = [
          "*"
        ]
      }
    ]
  })

  providers = {
    aws = aws.dp-e2
  }
}

module "dp-e2-opensearch-s3-sg" {
  source      = "./modules/aws-terraform-modules/modules/aws/Security-Group"
  project     = var.project
  environment = var.shorthand_client_name
  region      = var.region
  tags        = var.default_tags
  application = join("-", [var.dp_e2_environment_name, "opensearch-s3"])
  description = "Seurity Group that allows traffic to/from the Open Search S3 Bucket service through the VPC endpoint"
  vpc_id      = module.dp-e2-vpc.vpc_id
  rules = [
    {
      "direction" : "ingress"
      "from_port" : 443
      "to_port" : 443
      "protocol" : "TCP"
      "cidr_blocks" : [var.dp_e2_eks_az2_subnet_cidr_block, var.dp_e2_eks_az1_subnet_cidr_block]
      "security_groups" : []
    }
  ]

  providers = {
    aws = aws.dp-e2
  }
}

module "dp-e2-opensearch-s3-iam-policy" {
  source      = "./modules/aws-terraform-modules/modules/aws/IAM-Policy"
  project     = var.project
  environment = var.shorthand_client_name
  region      = var.secondary_region
  application = join("-", [var.dp_e2_environment_name, "opensearch-s3"])
  policy = jsonencode({
    "Version" : "2012-10-17",
    "Statement" : [
      {
        "Action" : [
          "s3:ListBucket",
          "s3:GetBucketLocation",
          "s3:ListBucketMultipartUploads",
          "s3:ListBucketVersions"
        ],
        "Effect" : "Allow",
        "Resource" : [
          module.dp-e2-opensearch-s3-bucket.s3_account_arn
        ]
      },
      {
        "Action" : [
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject",
          "s3:AbortMultipartUpload",
          "s3:ListMultipartUploadParts"
        ],
        "Effect" : "Allow",
        "Resource" : [
          "${module.dp-e2-opensearch-s3-bucket.s3_account_arn}/*"
        ]
      }
    ],
  })
  tags = var.default_tags

  providers = {
    aws = aws.dp-e2-region2
  }
}

module "dp-e2-opensearch-iam-user" {
  source      = "./modules/aws-terraform-modules/modules/aws/IAM-User"
  project     = var.project
  environment = var.shorthand_client_name
  region      = var.region
  application = join("-", [var.dp_e2_environment_name, "opensearch"])
  tags        = var.default_tags

  providers = {
    aws = aws.dp-e2-region2
  }
}

module "dp-e2-opensearch-iam-user-policy-attachment" {
  source         = "./modules/aws-terraform-modules/modules/aws/IAM-User-Policy-Attatchment"
  iam_policy_arn = module.dp-e2-opensearch-s3-iam-policy.iam_policy_arn
  iam_user_name  = module.dp-e2-opensearch-iam-user.iam_user_name

  providers = {
    aws = aws.dp-e2-region2
  }
}

module "dp-e2-redis-s3-bucket" {
  source                  = "./modules/aws-terraform-modules/modules/aws/S3-Account"
  project                 = var.project
  environment             = var.shorthand_client_name
  region                  = var.region
  application             = join("-", [var.dp_e2_environment_name, "redis"])
  tags                    = var.default_tags
  block_public_acls       = true
  restrict_public_buckets = true
  server_side_encryption = {
    algorithm = "AES256"
  }
  versioning_enabled = true

  providers = {
    aws = aws.dp-e2
  }
}

module "dp-e2-redis-s3-sg" {
  source      = "./modules/aws-terraform-modules/modules/aws/Security-Group"
  project     = var.project
  environment = var.shorthand_client_name
  region      = var.region
  tags        = var.default_tags
  application = join("-", [var.dp_e2_environment_name, "redis"])
  description = "Seurity Group that allows traffic to/from the Redis S3 Bucket service through the VPC endpoint"
  vpc_id      = module.dp-e2-vpc.vpc_id
  rules = [
    {
      "direction" : "ingress"
      "from_port" : 443
      "to_port" : 443
      "protocol" : "TCP"
      "cidr_blocks" : [var.dp_e2_eks_az2_subnet_cidr_block, var.dp_e2_eks_az1_subnet_cidr_block]
      "security_groups" : []
    }
  ]

  providers = {
    aws = aws.dp-e2
  }
}

module "dp-e2-redis-s3-iam-policy" {
  source      = "./modules/aws-terraform-modules/modules/aws/IAM-Policy"
  project     = var.project
  environment = var.shorthand_client_name
  region      = var.region
  application = join("-", [var.dp_e2_environment_name, "redis-s3"])
  policy = jsonencode({
    "Version" : "2012-10-17",
    "Statement" : [
      {
        "Action" : [
          "s3:ListBucket",
          "s3:GetBucketLocation",
          "s3:ListBucketMultipartUploads",
          "s3:ListBucketVersions"
        ],
        "Effect" : "Allow",
        "Resource" : [
          module.dp-e2-redis-s3-bucket.s3_account_arn
        ]
      },
      {
        "Action" : [
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject",
          "s3:AbortMultipartUpload",
          "s3:ListMultipartUploadParts"
        ],
        "Effect" : "Allow",
        "Resource" : [
          "${module.dp-e2-redis-s3-bucket.s3_account_arn}/*"
        ]
      }
    ],
  })
  tags = var.default_tags

  providers = {
    aws = aws.dp-e2
  }
}

module "dp-e2-redis-s3-iam-role-policy-attachment" {
  source         = "./modules/aws-terraform-modules/modules/aws/IAM-Role-Policy-Attatchment"
  iam_policy_arn = module.dp-e2-redis-s3-iam-policy.iam_policy_arn
  iam_role_name  = module.dp-e2-redis-iam-role.iam_role_name

  providers = {
    aws = aws.dp-e2
  }
}
