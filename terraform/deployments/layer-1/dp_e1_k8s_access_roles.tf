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

module "dp-e1-lb-controller-iam-role" {
  source      = "./modules/aws-terraform-modules/modules/aws/IAM-Role"
  project     = var.project
  environment = var.shorthand_client_name
  region      = var.region
  application = join("-", [local.dp_e1_eks_application, "lb-controller"])
  assume_role_policy = jsonencode({
    "Version" : "2012-10-17",
    "Statement" : [
      {
        "Effect" : "Allow",
        "Principal" : {
          "Federated" : "arn:aws:iam::${data.aws_caller_identity.hub.account_id}:oidc-provider/${module.dp-e1-eks-cluster.oidc_provider_url}"
        },
        "Action" : "sts:AssumeRoleWithWebIdentity",
        "Condition" : {
          "StringEquals" : {
            "${module.dp-e1-eks-cluster.oidc_provider_url}:aud" : "sts.amazonaws.com",
            "${module.dp-e1-eks-cluster.oidc_provider_url}:sub" : "system:serviceaccount:${local.kube_system_namespace}:aws-load-balancer-controller"
          }
        }
      }
    ]
  })
  tags = var.default_tags

  providers = {
    aws = aws.hub
  }
}

module "dp-e1-lb-policy" {
  source      = "./modules/aws-terraform-modules/modules/aws/IAM-Policy"
  project     = var.project
  application = join("-", [local.dp_e1_eks_application, "lb-controller"])
  environment = var.shorthand_client_name
  region      = var.region
  policy = jsonencode({
    Statement : [
      {
        Effect : "Allow",
        Action : [
          "iam:CreateServiceLinkedRole"
        ],
        Resource : "*",
        "Condition" : {
          "StringEquals" : {
            "iam:AWSServiceName" : "elasticloadbalancing.amazonaws.com"
          }
        }
      },
      {
        Effect : "Allow",
        Action : [
          "ec2:DescribeAccountAttributes",
          "ec2:DescribeAddresses",
          "ec2:DescribeAvailabilityZones",
          "ec2:DescribeInternetGateways",
          "ec2:DescribeVpcs",
          "ec2:DescribeVpcPeeringConnections",
          "ec2:DescribeSubnets",
          "ec2:DescribeSecurityGroups",
          "ec2:DescribeInstances",
          "ec2:DescribeNetworkInterfaces",
          "ec2:DescribeTags",
          "ec2:GetCoipPoolUsage",
          "ec2:DescribeCoipPools",
          "elasticloadbalancing:DescribeLoadBalancers",
          "elasticloadbalancing:DescribeLoadBalancerAttributes",
          "elasticloadbalancing:DescribeListeners",
          "elasticloadbalancing:DescribeListenerCertificates",
          "elasticloadbalancing:DescribeSSLPolicies",
          "elasticloadbalancing:DescribeRules",
          "elasticloadbalancing:DescribeTargetGroups",
          "elasticloadbalancing:DescribeTargetGroupAttributes",
          "elasticloadbalancing:DescribeTargetHealth",
          "elasticloadbalancing:DescribeTags"
        ],
        Resource : "*"
      },
      {
        Effect : "Allow",
        Action : [
          "cognito-idp:DescribeUserPoolClient",
          "acm:ListCertificates",
          "acm:DescribeCertificate",
          "iam:ListServerCertificates",
          "iam:GetServerCertificate",
          "waf-regional:GetWebACL",
          "waf-regional:GetWebACLForResource",
          "waf-regional:AssociateWebACL",
          "waf-regional:DisassociateWebACL",
          "wafv2:GetWebACL",
          "wafv2:GetWebACLForResource",
          "wafv2:AssociateWebACL",
          "wafv2:DisassociateWebACL",
          "shield:GetSubscriptionState",
          "shield:DescribeProtection",
          "shield:CreateProtection",
          "shield:DeleteProtection"
        ],
        Resource : "*"
      },
      {
        Effect : "Allow",
        Action : [
          "ec2:AuthorizeSecurityGroupIngress",
          "ec2:RevokeSecurityGroupIngress"
        ],
        Resource : "*"
      },
      {
        Effect : "Allow",
        Action : [
          "ec2:CreateSecurityGroup"
        ],
        Resource : "*"
      },
      {
        Effect : "Allow",
        Action : [
          "ec2:CreateTags"
        ],
        Resource : "arn:aws:ec2:*:*:security-group/*",
        "Condition" : {
          "StringEquals" : {
            "ec2:CreateAction" : "CreateSecurityGroup"
          },
          "Null" : {
            "aws:RequestTag/elbv2.k8s.aws/cluster" : "false"
          }
        }
      },
      {
        Effect : "Allow",
        Action : [
          "ec2:CreateTags",
          "ec2:DeleteTags"
        ],
        Resource : "arn:aws:ec2:*:*:security-group/*",
        "Condition" : {
          "Null" : {
            "aws:RequestTag/elbv2.k8s.aws/cluster" : "true",
            "aws:ResourceTag/elbv2.k8s.aws/cluster" : "false"
          }
        }
      },
      {
        Effect : "Allow",
        Action : [
          "ec2:AuthorizeSecurityGroupIngress",
          "ec2:RevokeSecurityGroupIngress",
          "ec2:DeleteSecurityGroup"
        ],
        Resource : "*",
        "Condition" : {
          "Null" : {
            "aws:ResourceTag/elbv2.k8s.aws/cluster" : "false"
          }
        }
      },
      {
        Effect : "Allow",
        Action : [
          "elasticloadbalancing:CreateLoadBalancer",
          "elasticloadbalancing:CreateTargetGroup"
        ],
        Resource : "*",
        "Condition" : {
          "Null" : {
            "aws:RequestTag/elbv2.k8s.aws/cluster" : "false"
          }
        }
      },
      {
        Effect : "Allow",
        Action : [
          "elasticloadbalancing:CreateListener",
          "elasticloadbalancing:DeleteListener",
          "elasticloadbalancing:CreateRule",
          "elasticloadbalancing:DeleteRule"
        ],
        Resource : "*"
      },
      {
        Effect : "Allow",
        Action : [
          "elasticloadbalancing:AddTags",
          "elasticloadbalancing:RemoveTags"
        ],
        Resource : [
          "arn:aws:elasticloadbalancing:*:*:targetgroup/*/*",
          "arn:aws:elasticloadbalancing:*:*:loadbalancer/net/*/*",
          "arn:aws:elasticloadbalancing:*:*:loadbalancer/app/*/*"
        ],
        "Condition" : {
          "Null" : {
            "aws:RequestTag/elbv2.k8s.aws/cluster" : "true",
            "aws:ResourceTag/elbv2.k8s.aws/cluster" : "false"
          }
        }
      },
      {
        Effect : "Allow",
        Action : [
          "elasticloadbalancing:AddTags",
          "elasticloadbalancing:RemoveTags"
        ],
        Resource : [
          "arn:aws:elasticloadbalancing:*:*:listener/net/*/*/*",
          "arn:aws:elasticloadbalancing:*:*:listener/app/*/*/*",
          "arn:aws:elasticloadbalancing:*:*:listener-rule/net/*/*/*",
          "arn:aws:elasticloadbalancing:*:*:listener-rule/app/*/*/*"
        ]
      },
      {
        Effect : "Allow",
        Action : [
          "elasticloadbalancing:ModifyLoadBalancerAttributes",
          "elasticloadbalancing:SetIpAddressType",
          "elasticloadbalancing:SetSecurityGroups",
          "elasticloadbalancing:SetSubnets",
          "elasticloadbalancing:DeleteLoadBalancer",
          "elasticloadbalancing:ModifyTargetGroup",
          "elasticloadbalancing:ModifyTargetGroupAttributes",
          "elasticloadbalancing:DeleteTargetGroup"
        ],
        Resource : "*",
        "Condition" : {
          "Null" : {
            "aws:ResourceTag/elbv2.k8s.aws/cluster" : "false"
          }
        }
      },
      {
        "Effect" : "Allow",
        "Action" : [
          "elasticloadbalancing:AddTags"
        ],
        "Resource" : [
          "arn:aws:elasticloadbalancing:*:*:targetgroup/*/*",
          "arn:aws:elasticloadbalancing:*:*:loadbalancer/net/*/*",
          "arn:aws:elasticloadbalancing:*:*:loadbalancer/app/*/*"
        ],
        "Condition" : {
          "StringEquals" : {
            "elasticloadbalancing:CreateAction" : [
              "CreateTargetGroup",
              "CreateLoadBalancer"
            ]
          },
          "Null" : {
            "aws:RequestTag/elbv2.k8s.aws/cluster" : "false"
          }
        }
      },
      {
        "Effect" : "Allow",
        "Action" : [
          "elasticloadbalancing:RegisterTargets",
          "elasticloadbalancing:DeregisterTargets"
        ],
        Resource : "arn:aws:elasticloadbalancing:*:*:targetgroup/*/*"
      },
      {
        Effect : "Allow",
        Action : [
          "elasticloadbalancing:SetWebAcl",
          "elasticloadbalancing:ModifyListener",
          "elasticloadbalancing:AddListenerCertificates",
          "elasticloadbalancing:RemoveListenerCertificates",
          "elasticloadbalancing:ModifyRule"
        ],
        Resource : "*"
      }
    ]
    Version = "2012-10-17"
  })

  providers = {
    aws = aws.hub
  }
}

module "dp-e1-lb-controller-policy-attachment" {
  source         = "./modules/aws-terraform-modules/modules/aws/IAM-Role-Policy-Attatchment"
  iam_policy_arn = module.dp-e1-lb-policy.iam_policy_arn
  iam_role_name  = module.dp-e1-lb-controller-iam-role.iam_role_name

  providers = {
    aws = aws.hub
  }
}

module "dp-e1-logging-api-iam-role" {
  source      = "./modules/aws-terraform-modules/modules/aws/IAM-Role"
  project     = var.project
  environment = var.shorthand_client_name
  region      = var.region
  application = join("-", [local.dp_e1_eks_application, "logging-api"])
  assume_role_policy = jsonencode({
    "Version" : "2012-10-17",
    "Statement" : [
      {
        "Effect" : "Allow",
        "Principal" : {
          "Federated" : "arn:aws:iam::${data.aws_caller_identity.dpe1.account_id}:oidc-provider/${module.dp-e1-eks-cluster.oidc_provider_url}"
        },
        "Action" : "sts:AssumeRoleWithWebIdentity",
        "Condition" : {
          "StringEquals" : {
            "${module.dp-e1-eks-cluster.oidc_provider_url}:aud" : "sts.amazonaws.com",
            "${module.dp-e1-eks-cluster.oidc_provider_url}:sub" : "system:serviceaccount:${local.choreo_obs_namespace}:loggingapi"
          }
        }
      }
    ]
  })
  tags = var.default_tags

  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-opensearch-iam-role" {
  source      = "./modules/aws-terraform-modules/modules/aws/IAM-Role"
  project     = var.project
  environment = var.shorthand_client_name
  region      = var.region
  application = join("-", [local.dp_e1_eks_application, "opensearch"])
  assume_role_policy = jsonencode({
    "Version" : "2012-10-17",
    "Statement" : [
      {
        "Effect" : "Allow",
        "Principal" : {
          "Federated" : "arn:aws:iam::${data.aws_caller_identity.dpe1.account_id}:oidc-provider/${module.dp-e1-eks-cluster.oidc_provider_url}"
        },
        "Action" : "sts:AssumeRoleWithWebIdentity",
        "Condition" : {
          "StringEquals" : {
            "${module.dp-e1-eks-cluster.oidc_provider_url}:aud" : "sts.amazonaws.com",
            "${module.dp-e1-eks-cluster.oidc_provider_url}:sub" : "system:serviceaccount:${local.choreo_obs_namespace}:opensearch"
          }
        }
      }
    ]
  })
  tags = var.default_tags

  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-fluentbit-iam-role" {
  source      = "./modules/aws-terraform-modules/modules/aws/IAM-Role"
  project     = var.project
  environment = var.shorthand_client_name
  region      = var.region
  application = join("-", [local.dp_e1_eks_application, "fluent-bit"])
  assume_role_policy = jsonencode({
    "Version" : "2012-10-17",
    "Statement" : [
      {
        "Effect" : "Allow",
        "Principal" : {
          "Federated" : "arn:aws:iam::${data.aws_caller_identity.dpe1.account_id}:oidc-provider/${module.dp-e1-eks-cluster.oidc_provider_url}"
        },
        "Action" : "sts:AssumeRoleWithWebIdentity",
        "Condition" : {
          "StringEquals" : {
            "${module.dp-e1-eks-cluster.oidc_provider_url}:aud" : "sts.amazonaws.com",
            "${module.dp-e1-eks-cluster.oidc_provider_url}:sub" : "system:serviceaccount:${local.choreo_obs_namespace}:fluent-bit"
          }
        }
      }
    ]
  })
  tags = var.default_tags

  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-kv-resolver-iam-role" {
  source      = "./modules/aws-terraform-modules/modules/aws/IAM-Role"
  project     = var.project
  environment = var.shorthand_client_name
  region      = var.region
  application = join("-", [local.dp_e1_eks_application, "kv-resolver"])
  assume_role_policy = jsonencode({
    "Version" : "2012-10-17",
    "Statement" : [
      {
        "Effect" : "Allow",
        "Principal" : {
          "Federated" : "arn:aws:iam::${data.aws_caller_identity.dpe1.account_id}:oidc-provider/${module.dp-e1-eks-cluster.oidc_provider_url}"
        },
        "Action" : "sts:AssumeRoleWithWebIdentity",
        "Condition" : {
          "StringEquals" : {
            "${module.dp-e1-eks-cluster.oidc_provider_url}:aud" : "sts.amazonaws.com",
            "${module.dp-e1-eks-cluster.oidc_provider_url}:sub" : "system:serviceaccount:${local.choreodp_system_namespace}:dp-kv-resolver-controller-manager"
          }
        }
      }
    ]
  })
  tags = var.default_tags

  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-mizzen-agent-iam-role" {
  source      = "./modules/aws-terraform-modules/modules/aws/IAM-Role"
  project     = var.project
  environment = var.shorthand_client_name
  region      = var.region
  application = join("-", [local.dp_e1_eks_application, "mizzen-agent"])
  assume_role_policy = jsonencode({
    "Version" : "2012-10-17",
    "Statement" : [
      {
        "Effect" : "Allow",
        "Principal" : {
          "Federated" : "arn:aws:iam::${data.aws_caller_identity.dpe1.account_id}:oidc-provider/${module.dp-e1-eks-cluster.oidc_provider_url}"
        },
        "Action" : "sts:AssumeRoleWithWebIdentity",
        "Condition" : {
          "StringEquals" : {
            "${module.dp-e1-eks-cluster.oidc_provider_url}:aud" : "sts.amazonaws.com",
            "${module.dp-e1-eks-cluster.oidc_provider_url}:sub" : "system:serviceaccount:${local.choreodp_system_namespace}:dp-mizzen-agent-sa"
          }
        }
      }
    ]
  })
  tags = var.default_tags

  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-choreo-nginx-iam-role" {
  source      = "./modules/aws-terraform-modules/modules/aws/IAM-Role"
  project     = var.project
  environment = var.shorthand_client_name
  region      = var.region
  application = join("-", [local.dp_e1_eks_application, "choreo-nginx"])
  assume_role_policy = jsonencode({
    "Version" : "2012-10-17",
    "Statement" : [
      {
        "Effect" : "Allow",
        "Principal" : {
          "Federated" : "arn:aws:iam::${data.aws_caller_identity.dpe1.account_id}:oidc-provider/${module.dp-e1-eks-cluster.oidc_provider_url}"
        },
        "Action" : "sts:AssumeRoleWithWebIdentity",
        "Condition" : {
          "StringEquals" : {
            "${module.dp-e1-eks-cluster.oidc_provider_url}:aud" : "sts.amazonaws.com",
            "${module.dp-e1-eks-cluster.oidc_provider_url}:sub" : "system:serviceaccount:${local.choreo_apim_namespace}:choreo-nginx"
          }
        }
      }
    ]
  })
  tags = var.default_tags

  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-flux-source-controller-iam-role" {
  source      = "./modules/aws-terraform-modules/modules/aws/IAM-Role"
  project     = var.project
  environment = var.shorthand_client_name
  region      = var.region
  application = join("-", [local.dp_e1_eks_application, "flux-source-controller"])
  assume_role_policy = jsonencode({
    "Version" : "2012-10-17",
    "Statement" : [
      {
        "Effect" : "Allow",
        "Principal" : {
          "Federated" : "arn:aws:iam::${data.aws_caller_identity.dpe1.account_id}:oidc-provider/${module.dp-e1-eks-cluster.oidc_provider_url}"
        },
        "Action" : "sts:AssumeRoleWithWebIdentity",
        "Condition" : {
          "StringEquals" : {
            "${module.dp-e1-eks-cluster.oidc_provider_url}:aud" : "sts.amazonaws.com",
            "${module.dp-e1-eks-cluster.oidc_provider_url}:sub" : "system:serviceaccount:${local.flux_system_namespace}:source-controller"
          }
        }
      }
    ]
  })
  tags = var.default_tags

  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-flux-notif-controller-iam-role" {
  source      = "./modules/aws-terraform-modules/modules/aws/IAM-Role"
  project     = var.project
  environment = var.shorthand_client_name
  region      = var.region
  application = join("-", [local.dp_e1_eks_application, "flux-notif-controller"])
  assume_role_policy = jsonencode({
    "Version" : "2012-10-17",
    "Statement" : [
      {
        "Effect" : "Allow",
        "Principal" : {
          "Federated" : "arn:aws:iam::${data.aws_caller_identity.dpe1.account_id}:oidc-provider/${module.dp-e1-eks-cluster.oidc_provider_url}"
        },
        "Action" : "sts:AssumeRoleWithWebIdentity",
        "Condition" : {
          "StringEquals" : {
            "${module.dp-e1-eks-cluster.oidc_provider_url}:aud" : "sts.amazonaws.com",
            "${module.dp-e1-eks-cluster.oidc_provider_url}:sub" : "system:serviceaccount:${local.flux_system_namespace}:notification-controller"
          }
        }
      }
    ]
  })
  tags = var.default_tags

  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-choreo-apim-iam-role" {
  source      = "./modules/aws-terraform-modules/modules/aws/IAM-Role"
  project     = var.project
  environment = var.shorthand_client_name
  region      = var.region
  application = join("-", [local.dp_e1_eks_application, "choreo-apim"])
  assume_role_policy = jsonencode({
    "Version" : "2012-10-17",
    "Statement" : [
      {
        "Effect" : "Allow",
        "Principal" : {
          "Federated" : "arn:aws:iam::${data.aws_caller_identity.dpe1.account_id}:oidc-provider/${module.dp-e1-eks-cluster.oidc_provider_url}"
        },
        "Action" : "sts:AssumeRoleWithWebIdentity",
        "Condition" : {
          "StringEquals" : {
            "${module.dp-e1-eks-cluster.oidc_provider_url}:aud" : "sts.amazonaws.com",
            "${module.dp-e1-eks-cluster.oidc_provider_url}:sub" : "system:serviceaccount:${local.choreo_apim_namespace}:aws-secret-manager-sa"
          }
        }
      }
    ]
  })
  tags = var.default_tags

  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-app-gateway-oauth-agent-iam-role" {
  source      = "./modules/aws-terraform-modules/modules/aws/IAM-Role"
  project     = var.project
  environment = var.shorthand_client_name
  region      = var.region
  application = join("-", [local.dp_e1_eks_application, "app-gateway-oauth-agent"])
  assume_role_policy = jsonencode({
    "Version" : "2012-10-17",
    "Statement" : [
      {
        "Effect" : "Allow",
        "Principal" : {
          "Federated" : "arn:aws:iam::${data.aws_caller_identity.dpe1.account_id}:oidc-provider/${module.dp-e1-eks-cluster.oidc_provider_url}"
        },
        "Action" : "sts:AssumeRoleWithWebIdentity",
        "Condition" : {
          "StringEquals" : {
            "${module.dp-e1-eks-cluster.oidc_provider_url}:aud" : "sts.amazonaws.com",
            "${module.dp-e1-eks-cluster.oidc_provider_url}:sub" : "system:serviceaccount:${local.choreodp_system_namespace}:app-gateway-oauth-agent"
          }
        }
      }
    ]
  })
  tags = var.default_tags

  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-opensearch-operator-controller-manager-iam-role" {
  source      = "./modules/aws-terraform-modules/modules/aws/IAM-Role"
  project     = var.project
  environment = var.shorthand_client_name
  region      = var.region
  application = join("-", [local.dp_e1_eks_application, "oso-controller-manager"])
  assume_role_policy = jsonencode({
    "Version" : "2012-10-17",
    "Statement" : [
      {
        "Effect" : "Allow",
        "Principal" : {
          "Federated" : "arn:aws:iam::${data.aws_caller_identity.dpe1.account_id}:oidc-provider/${module.dp-e1-eks-cluster.oidc_provider_url}"
        },
        "Action" : "sts:AssumeRoleWithWebIdentity",
        "Condition" : {
          "StringEquals" : {
            "${module.dp-e1-eks-cluster.oidc_provider_url}:aud" : "sts.amazonaws.com",
            "${module.dp-e1-eks-cluster.oidc_provider_url}:sub" : "system:serviceaccount:${local.choreo_obs_namespace}:opensearch-operator"
          }
        }
      }
    ]
  })
  tags = var.default_tags

  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-velero-iam-role" {
  source      = "./modules/aws-terraform-modules/modules/aws/IAM-Role"
  project     = var.project
  environment = var.shorthand_client_name
  region      = var.region
  application = join("-", [local.dp_e1_eks_application, "velero"])
  assume_role_policy = jsonencode({
    "Version" : "2012-10-17",
    "Statement" : [
      {
        "Effect" : "Allow",
        "Principal" : {
          "Federated" : "arn:aws:iam::${data.aws_caller_identity.dpe1.account_id}:oidc-provider/${module.dp-e1-eks-cluster.oidc_provider_url}"
        },
        "Action" : "sts:AssumeRoleWithWebIdentity",
        "Condition" : {
          "StringEquals" : {
            "${module.dp-e1-eks-cluster.oidc_provider_url}:aud" : "sts.amazonaws.com",
            "${module.dp-e1-eks-cluster.oidc_provider_url}:sub" : "system:serviceaccount:velero:velero-server"
          }
        }
      }
    ]
  })
  tags = var.default_tags

  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-cost-optimizer-iam-role" {
  source      = "./modules/aws-terraform-modules/modules/aws/IAM-Role"
  project     = var.project
  environment = var.shorthand_client_name
  region      = var.region
  application = join("-", [local.dp_e1_eks_application, "cost-optimizer"])
  assume_role_policy = jsonencode({
    "Version" : "2012-10-17",
    "Statement" : [
      {
        "Effect" : "Allow",
        "Principal" : {
          "Federated" : "arn:aws:iam::${data.aws_caller_identity.dpe1.account_id}:oidc-provider/${module.dp-e1-eks-cluster.oidc_provider_url}"
        },
        "Action" : "sts:AssumeRoleWithWebIdentity",
        "Condition" : {
          "StringEquals" : {
            "${module.dp-e1-eks-cluster.oidc_provider_url}:aud" : "sts.amazonaws.com",
            "${module.dp-e1-eks-cluster.oidc_provider_url}:sub" : "system:serviceaccount:choreo-ai:choreo-cost-optimizer"
          }
        }
      }
    ]
  })
  tags = var.default_tags

  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-apk-rate-limiter-iam-role" {
  source      = "./modules/aws-terraform-modules/modules/aws/IAM-Role"
  project     = var.project
  environment = var.shorthand_client_name
  region      = var.region
  application = join("-", [local.dp_e1_eks_application, "apk-rate-limiter"])
  assume_role_policy = jsonencode({
    "Version" : "2012-10-17",
    "Statement" : [
      {
        "Effect" : "Allow",
        "Principal" : {
          "Federated" : "arn:aws:iam::${data.aws_caller_identity.dpe1.account_id}:oidc-provider/${module.dp-e1-eks-cluster.oidc_provider_url}"
        },
        "Action" : "sts:AssumeRoleWithWebIdentity",
        "Condition" : {
          "StringEquals" : {
            "${module.dp-e1-eks-cluster.oidc_provider_url}:aud" : "sts.amazonaws.com",
            "${module.dp-e1-eks-cluster.oidc_provider_url}:sub" : "system:serviceaccount:apk-egress-gateway:choreo-apk"
          }
        }
      }
    ]
  })
  tags = var.default_tags

  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-argo-workflows-iam-role" {
  source      = "./modules/aws-terraform-modules/modules/aws/IAM-Role"
  project     = var.project
  environment = var.shorthand_client_name
  region      = var.region
  application = join("-", [local.dp_e1_eks_application, "argo-workflows"])
  assume_role_policy = jsonencode({
    "Version" : "2012-10-17",
    "Statement" : [
      {
        "Effect" : "Allow",
        "Principal" : {
          "Federated" : "arn:aws:iam::${data.aws_caller_identity.dpe1.account_id}:oidc-provider/${module.dp-e1-eks-cluster.oidc_provider_url}"
        },
        "Action" : "sts:AssumeRoleWithWebIdentity",
        "Condition" : {
          "StringEquals" : {
            "${module.dp-e1-eks-cluster.oidc_provider_url}:aud" : "sts.amazonaws.com",
            "${module.dp-e1-eks-cluster.oidc_provider_url}:sub" : "system:serviceaccount:${local.choreodp_build_namespace}:dp-builds-${var.org_uuid}-sa"
          }
        }
      }
    ]
  })
  tags = var.default_tags

  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-alerting-api-iam-role" {
  source      = "./modules/aws-terraform-modules/modules/aws/IAM-Role"
  project     = var.project
  environment = var.shorthand_client_name
  region      = var.region
  application = join("-", [local.dp_e1_eks_application, "alerting-api"])
  assume_role_policy = jsonencode({
    "Version" : "2012-10-17",
    "Statement" : [
      {
        "Effect" : "Allow",
        "Principal" : {
          "Federated" : "arn:aws:iam::${data.aws_caller_identity.dpe1.account_id}:oidc-provider/${module.dp-e1-eks-cluster.oidc_provider_url}"
        },
        "Action" : "sts:AssumeRoleWithWebIdentity",
        "Condition" : {
          "StringEquals" : {
            "${module.dp-e1-eks-cluster.oidc_provider_url}:aud" : "sts.amazonaws.com",
            "${module.dp-e1-eks-cluster.oidc_provider_url}:sub" : "system:serviceaccount:choreo-observability:choreo-alerting-api"
          }
        }
      }
    ]
  })
  tags = var.default_tags

  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-rca-service-iam-role" {
  source      = "./modules/aws-terraform-modules/modules/aws/IAM-Role"
  project     = var.project
  environment = var.shorthand_client_name
  region      = var.region
  application = join("-", [local.dp_e1_eks_application, "rca-service"])
  assume_role_policy = jsonencode({
    "Version" : "2012-10-17",
    "Statement" : [
      {
        "Effect" : "Allow",
        "Principal" : {
          "Federated" : "arn:aws:iam::${data.aws_caller_identity.dpe1.account_id}:oidc-provider/${module.dp-e1-eks-cluster.oidc_provider_url}"
        },
        "Action" : "sts:AssumeRoleWithWebIdentity",
        "Condition" : {
          "StringEquals" : {
            "${module.dp-e1-eks-cluster.oidc_provider_url}:aud" : "sts.amazonaws.com",
            "${module.dp-e1-eks-cluster.oidc_provider_url}:sub" : "system:serviceaccount:choreo-observability:rca-service"
          }
        }
      }
    ]
  })
  tags = var.default_tags

  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-grafana-iam-role" {
  source      = "./modules/aws-terraform-modules/modules/aws/IAM-Role"
  project     = var.project
  environment = var.shorthand_client_name
  region      = var.region
  application = join("-", [local.dp_e1_eks_application, "grafana"])
  assume_role_policy = jsonencode({
    "Version" : "2012-10-17",
    "Statement" : [
      {
        "Effect" : "Allow",
        "Principal" : {
          "Federated" : "arn:aws:iam::${data.aws_caller_identity.dpe1.account_id}:oidc-provider/${module.dp-e1-eks-cluster.oidc_provider_url}"
        },
        "Action" : "sts:AssumeRoleWithWebIdentity",
        "Condition" : {
          "StringEquals" : {
            "${module.dp-e1-eks-cluster.oidc_provider_url}:aud" : "sts.amazonaws.com",
            "${module.dp-e1-eks-cluster.oidc_provider_url}:sub" : "system:serviceaccount:choreo-observability:prometheus-grafana"
          }
        }
      }
    ]
  })
  tags = var.default_tags

  providers = {
    aws = aws.dp-e1
  }
}

module "dp-e1-insights-query-api-iam-role" {
  source      = "./modules/aws-terraform-modules/modules/aws/IAM-Role"
  project     = var.project
  environment = var.shorthand_client_name
  region      = var.region
  application = join("-", [local.dp_e1_eks_application, "insights-query-api"])
  assume_role_policy = jsonencode({
    "Version" : "2012-10-17",
    "Statement" : [
      {
        "Effect" : "Allow",
        "Principal" : {
          "Federated" : "arn:aws:iam::${data.aws_caller_identity.dpe1.account_id}:oidc-provider/${module.dp-e1-eks-cluster.oidc_provider_url}"
        },
        "Action" : "sts:AssumeRoleWithWebIdentity",
        "Condition" : {
          "StringEquals" : {
            "${module.dp-e1-eks-cluster.oidc_provider_url}:aud" : "sts.amazonaws.com",
            "${module.dp-e1-eks-cluster.oidc_provider_url}:sub" : "system:serviceaccount:${local.choreo_obs_namespace}:insights-query-api"
          }
        }
      }
    ]
  })
  tags = var.default_tags

  providers = {
    aws = aws.dp-e1
  }
}
