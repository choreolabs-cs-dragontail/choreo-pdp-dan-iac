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

module "hub-vpc" {
  source               = "./modules/aws-terraform-modules/modules/aws/VPC"
  project              = var.project
  environment          = var.shorthand_client_name
  region               = var.region
  application          = local.hub_application
  tags                 = var.default_tags
  enable_dns_hostnames = var.hub_vpc_enable_dns_hostnames
  vpc_cidr_block       = var.hub_vpc_cidr_block

  providers = {
    aws = aws.hub
  }
}

module "hub-gateway-edge-route-table" {
  source      = "./modules/aws-terraform-modules/modules/aws/Route-Table"
  vpc_id      = module.hub-vpc.vpc_id
  tags        = var.default_tags
  application = "hub-gateway-edge"
  project     = var.project
  environment = var.shorthand_client_name
  region      = var.region
  custom_routes = [
    {
      "cidr_block" = var.hub_transit_gateway_attachment_az1_subnet_cidr_block
      "ep_type"    = "vpc_endpoint_id"
      "ep_id"      = module.hub-firewall.firewall_endpoints_id[1]
    },
    {
      "cidr_block" = var.hub_transit_gateway_attachment_az2_subnet_cidr_block
      "ep_type"    = "vpc_endpoint_id"
      "ep_id"      = module.hub-firewall.firewall_endpoints_id[0]
    },
    {
      "cidr_block" = var.hub_az1_protected_subnet_cidr_block
      "ep_type"    = "vpc_endpoint_id"
      "ep_id"      = module.hub-firewall.firewall_endpoints_id[1]
    },
    {
      "cidr_block" = var.hub_az2_protected_subnet_cidr_block
      "ep_type"    = "vpc_endpoint_id"
      "ep_id"      = module.hub-firewall.firewall_endpoints_id[0]
    },
    {
      "cidr_block" = var.hub_firewall_endpoint_az1_subnet_cidr_block
      "ep_type"    = "vpc_endpoint_id"
      "ep_id"      = module.hub-firewall.firewall_endpoints_id[1]
    },
    {
      "cidr_block" = var.hub_firewall_endpoint_az2_subnet_cidr_block
      "ep_type"    = "vpc_endpoint_id"
      "ep_id"      = module.hub-firewall.firewall_endpoints_id[0]
    },
    {
      "cidr_block" = var.bastion_subnet_cidr_block
      "ep_type"    = "vpc_endpoint_id"
      "ep_id"      = module.hub-firewall.firewall_endpoints_id[0]
    },
    # PROD-DEFERRED: Prod bastion subnet
    # {
    # "cidr_block" = var.dp_e2_bastion_subnet_cidr_block
    # "ep_type"    = "vpc_endpoint_id"
    # "ep_id"      = module.hub-firewall.firewall_endpoints_id[1]
    # }
  ]
  depends_on = [
    module.bastion,
    module.hub-firewall,
    module.hub-az1-protected-subnet,
    module.hub-az2-protected-subnet,
    module.hub-transit-gateway-attachment-az1-subnet,
    module.hub-transit-gateway-attachment-az2-subnet
  ]

  providers = {
    aws = aws.hub
  }
}

module "hub-gateway" {
  source      = "./modules/aws-terraform-modules/modules/aws/Gateway"
  project     = var.project
  environment = var.shorthand_client_name
  region      = var.region
  application = local.hub_application
  tags        = var.default_tags
  vpc_ids     = [module.hub-vpc.vpc_id]

  depends_on = [
    module.hub-vpc
  ]

  providers = {
    aws = aws.hub
  }
}

module "hub-gateway-edge-route-table-association" {
  source         = "./modules/aws-terraform-modules/modules/aws/Route-Table-Association"
  gateway_id     = module.hub-gateway.gateway_id
  route_table_id = module.hub-gateway-edge-route-table.route_table_id
  depends_on = [
    module.hub-firewall,
    module.hub-gateway-edge-route-table
  ]

  providers = {
    aws = aws.hub
  }
}

module "bastion-security-group" {
  source      = "./modules/aws-terraform-modules/modules/aws/Security-Group"
  project     = var.project
  environment = var.shorthand_client_name
  region      = var.region
  application = local.bastion_application
  description = "Allow Traffic to Bastion"
  vpc_id      = module.hub-vpc.vpc_id
  rules       = var.bastion_access_security_group_rules
  tags        = var.default_tags
  depends_on = [
    module.hub-vpc
  ]

  providers = {
    aws = aws.hub
  }
}

module "bastion" {
  source                       = "./modules/aws-terraform-modules/modules/aws/EC2-Instance"
  project                      = var.project
  environment                  = var.shorthand_client_name
  region                       = var.region
  application                  = local.bastion_application
  ec2_vpc_id                   = module.hub-vpc.vpc_id
  use_existing_subnet          = false
  availability_zone            = data.aws_availability_zones.available.names[1]
  tags                         = var.default_tags
  ec2_ami                      = local.bastion_ami
  ec2_instance_type            = var.bastion_instance_type
  ec2_subnet_vpc_cidr_block    = var.bastion_subnet_cidr_block
  ip_type                      = "Private"
  ip_address_allocation_method = "Static"
  private_ip                   = var.bastion_private_ip
  add_ssh_key                  = true
  ssh_public_key               = module.bastion-ssh-key-pair.public_key
  security_group_ids           = [module.bastion-security-group.security_group_id]
  root_volume_size             = 8
  # Non-prod bastion: routes only to the Non-prod VPC. Prod has its own bastion (prod-deferred/dp_e2_bastion.tf).
  custom_routes = [
    {
      "cidr_block" = "0.0.0.0/0"
      "ep_type"    = "nat_gateway_id"
      "ep_id"      = module.hub-nat-gateway-az1.nat_gateway_id
    },
    {
      "cidr_block" = var.dp_e1_vpc_cidr_block
      "ep_type"    = "transit_gateway_id"
      "ep_id"      = module.transit-gateway.transit_gateway_id
    },
    {
      "cidr_block" = var.dp_e1_additional_vpc_cidr_block
      "ep_type"    = "transit_gateway_id"
      "ep_id"      = module.transit-gateway.transit_gateway_id
    },
  ]

  depends_on = [
    module.bastion-security-group,
    module.hub-transit-gateway-attachment-az1-subnet,
    module.hub-transit-gateway-attachment-az2-subnet,
    module.hub-transit-gateway-vpc-attachment,
    module.hub-gateway,
    module.transit-gateway,
    module.hub-vpc
  ]

  providers = {
    aws = aws.hub
  }
}

module "bastion-vpc-ep-access-security-group" {
  source      = "./modules/aws-terraform-modules/modules/aws/Security-Group"
  project     = var.project
  environment = var.shorthand_client_name
  region      = var.region
  application = join("-", [local.bastion_application, "vpc-ep"])
  description = "Allow Traffic to Bastion"
  vpc_id      = module.hub-vpc.vpc_id
  rules = [
    {
      "direction" : "ingress"
      "from_port" : 443
      "to_port" : 443
      "protocol" : "-1"
      # PROD-DEFERRED: add "${var.dp_e2_bastion_private_ip}/32"
      "cidr_blocks" : ["${var.bastion_private_ip}/32"]
      "security_groups" : []
    }
  ]
  tags = var.default_tags
  depends_on = [
    module.hub-vpc
  ]

  providers = {
    aws = aws.hub
  }
}

module "hub-vpc-endpoint-az1-subnet" {
  source            = "./modules/aws-terraform-modules/modules/aws/VPC-Subnet"
  project           = var.project
  environment       = var.shorthand_client_name
  region            = var.region
  application       = join("-", [var.shared_application, "vpc-endpoint"])
  availability_zone = data.aws_availability_zones.available.names[1]
  cidr_block        = var.hub_vpc_endpoint_az1_subnet_cidr_block
  vpc_id            = module.hub-vpc.vpc_id
  custom_routes     = []
  tags              = var.default_tags

  providers = {
    aws = aws.hub
  }
}

module "hub-vpc-endpoint-az2-subnet" {
  source            = "./modules/aws-terraform-modules/modules/aws/VPC-Subnet"
  project           = var.project
  environment       = var.shorthand_client_name
  region            = var.region
  application       = join("-", [var.shared_application, "vpc-endpoint"])
  availability_zone = data.aws_availability_zones.available.names[2]
  cidr_block        = var.hub_vpc_endpoint_az2_subnet_cidr_block
  vpc_id            = module.hub-vpc.vpc_id
  custom_routes     = []
  tags              = var.default_tags

  providers = {
    aws = aws.hub
  }
}

module "ecr-iam-user" {
  source      = "./modules/aws-terraform-modules/modules/aws/ECR-IAM-User"
  project     = var.project
  environment = var.shorthand_client_name
  region      = var.region
  application = var.shared_application
  tags        = var.default_tags

  providers = {
    aws = aws.hub
  }
}

module "transit-gateway" {
  source      = "./modules/aws-terraform-modules/modules/aws/Transit-Gateway"
  project     = var.project
  environment = var.shorthand_client_name
  region      = var.region
  application = var.shared_application
  description = "Transit Gateway for the Choreo Private Data Plane"
  tags        = var.default_tags
  # Attachments are associated with per-environment route tables (tgw_route_tables.tf)
  default_route_table_association = "disable"
  default_route_table_propagation = "disable"

  providers = {
    aws = aws.hub
  }
}

module "hub-transit-gateway-attachment-az1-subnet" {
  source            = "./modules/aws-terraform-modules/modules/aws/VPC-Subnet"
  project           = var.project
  environment       = var.shorthand_client_name
  region            = var.region
  application       = join("-", [var.shared_application, "tgw-attachment"])
  availability_zone = data.aws_availability_zones.available.names[1]
  cidr_block        = var.hub_transit_gateway_attachment_az1_subnet_cidr_block
  vpc_id            = module.hub-vpc.vpc_id
  custom_routes     = []
  tags              = var.default_tags
  depends_on = [
    module.hub-nat-gateway-az1
  ]

  providers = {
    aws = aws.hub
  }
}

module "hub-transit-gateway-attachment-az1-subnet-routes" {
  source         = "./modules/aws-terraform-modules/modules/aws/VPC-Subnet-Routes"
  route_table_id = module.hub-transit-gateway-attachment-az1-subnet.route_table_id
  routes = [
    {
      "cidr_block" = "0.0.0.0/0"
      "ep_type"    = "nat_gateway_id"
      "ep_id"      = module.hub-nat-gateway-az1.nat_gateway_id
    }
  ]

  providers = {
    aws = aws.hub
  }
}

module "hub-transit-gateway-attachment-az2-subnet" {
  source            = "./modules/aws-terraform-modules/modules/aws/VPC-Subnet"
  project           = var.project
  environment       = var.shorthand_client_name
  region            = var.region
  application       = join("-", [var.shared_application, "tgw-attachment"])
  availability_zone = data.aws_availability_zones.available.names[2]
  cidr_block        = var.hub_transit_gateway_attachment_az2_subnet_cidr_block
  vpc_id            = module.hub-vpc.vpc_id
  custom_routes     = []
  tags              = var.default_tags
  depends_on = [
    module.hub-nat-gateway-az2
  ]

  providers = {
    aws = aws.hub
  }
}

module "hub-transit-gateway-attachment-az2-subnet-routes" {
  source         = "./modules/aws-terraform-modules/modules/aws/VPC-Subnet-Routes"
  route_table_id = module.hub-transit-gateway-attachment-az2-subnet.route_table_id
  routes = [
    {
      "cidr_block" = "0.0.0.0/0"
      "ep_type"    = "nat_gateway_id"
      "ep_id"      = module.hub-nat-gateway-az2.nat_gateway_id
    }
  ]

  providers = {
    aws = aws.hub
  }
}

module "hub-az1-protected-subnet" {
  source            = "./modules/aws-terraform-modules/modules/aws/VPC-Subnet"
  project           = var.project
  environment       = var.shorthand_client_name
  region            = var.region
  application       = join("-", [var.shared_application, "protected"])
  availability_zone = data.aws_availability_zones.available.names[1]
  cidr_block        = var.hub_az1_protected_subnet_cidr_block
  vpc_id            = module.hub-vpc.vpc_id
  custom_routes     = []
  tags = merge(var.default_tags, {
    "kubernetes.io/role/elb"          = 1,
    "kubernetes.io/role/internal-elb" = 1
  })
  providers = {
    aws = aws.hub
  }
}

module "hub-az1-protected-subnet-routes" {
  source         = "./modules/aws-terraform-modules/modules/aws/VPC-Subnet-Routes"
  route_table_id = module.hub-az1-protected-subnet.route_table_id
  routes = [
    {
      "cidr_block" = "0.0.0.0/0"
      "ep_type"    = "vpc_endpoint_id"
      "ep_id"      = module.hub-firewall.firewall_endpoints_id[1]
    },
    {
      "cidr_block" = var.dp_e1_vpc_cidr_block
      "ep_type"    = "transit_gateway_id"
      "ep_id"      = module.transit-gateway.transit_gateway_id
    },
    {
      "cidr_block" = var.dp_e1_additional_vpc_cidr_block
      "ep_type"    = "transit_gateway_id"
      "ep_id"      = module.transit-gateway.transit_gateway_id
    },
    # PROD-DEFERRED: route to the Prod VPC via the TGW
    # {
    # "cidr_block" = var.dp_e2_vpc_cidr_block
    # "ep_type"    = "transit_gateway_id"
    # "ep_id"      = module.transit-gateway.transit_gateway_id
    # }
  ]
  depends_on = [
    module.transit-gateway,
    module.hub-transit-gateway-attachment-az1-subnet,
    module.hub-transit-gateway-attachment-az2-subnet,
    module.hub-az1-protected-subnet,
    module.hub-transit-gateway-vpc-attachment
  ]

  providers = {
    aws = aws.hub
  }
}

module "hub-az2-protected-subnet" {
  source            = "./modules/aws-terraform-modules/modules/aws/VPC-Subnet"
  project           = var.project
  environment       = var.shorthand_client_name
  region            = var.region
  application       = join("-", [var.shared_application, "protected"])
  availability_zone = data.aws_availability_zones.available.names[2]
  cidr_block        = var.hub_az2_protected_subnet_cidr_block
  vpc_id            = module.hub-vpc.vpc_id
  custom_routes     = []
  tags = merge(var.default_tags, {
    "kubernetes.io/role/elb"          = 1,
    "kubernetes.io/role/internal-elb" = 1
  })

  providers = {
    aws = aws.hub
  }
}

module "hub-az2-protected-subnet-routes" {
  source         = "./modules/aws-terraform-modules/modules/aws/VPC-Subnet-Routes"
  route_table_id = module.hub-az2-protected-subnet.route_table_id
  routes = [
    {
      "cidr_block" = "0.0.0.0/0"
      "ep_type"    = "vpc_endpoint_id"
      "ep_id"      = module.hub-firewall.firewall_endpoints_id[0]
    },
    {
      "cidr_block" = var.dp_e1_vpc_cidr_block
      "ep_type"    = "transit_gateway_id"
      "ep_id"      = module.transit-gateway.transit_gateway_id
    },
    {
      "cidr_block" = var.dp_e1_additional_vpc_cidr_block
      "ep_type"    = "transit_gateway_id"
      "ep_id"      = module.transit-gateway.transit_gateway_id
    },
    # PROD-DEFERRED: route to the Prod VPC via the TGW
    # {
    # "cidr_block" = var.dp_e2_vpc_cidr_block
    # "ep_type"    = "transit_gateway_id"
    # "ep_id"      = module.transit-gateway.transit_gateway_id
    # }
  ]
  depends_on = [
    module.transit-gateway,
    module.hub-transit-gateway-attachment-az1-subnet,
    module.hub-transit-gateway-attachment-az2-subnet,
    module.hub-az2-protected-subnet,
    module.hub-transit-gateway-vpc-attachment
  ]

  providers = {
    aws = aws.hub
  }
}

module "hub-nat-gateway-az1" {
  source      = "./modules/aws-terraform-modules/modules/aws/NAT-Gateway"
  project     = var.project
  environment = var.shorthand_client_name
  region      = var.region
  application = var.shared_application
  tags        = var.default_tags
  subnet_id   = module.hub-az1-protected-subnet.subnet_id

  depends_on = [
    module.hub-vpc #, module.hub-transit-gateway-vpc-attachment
  ]

  providers = {
    aws = aws.hub
  }
}

module "hub-nat-gateway-az2" {
  source      = "./modules/aws-terraform-modules/modules/aws/NAT-Gateway"
  project     = var.project
  environment = var.shorthand_client_name
  region      = var.region
  application = var.shared_application
  tags        = var.default_tags
  subnet_id   = module.hub-az2-protected-subnet.subnet_id

  depends_on = [
    module.hub-vpc #,
  ]

  providers = {
    aws = aws.hub
  }
}

module "hub-transit-gateway-vpc-attachment" {
  source                 = "./modules/aws-terraform-modules/modules/aws/Transit-Gateway-VPC-Attatchment"
  vpc_id                 = module.hub-vpc.vpc_id
  subnet_ids             = [module.hub-transit-gateway-attachment-az1-subnet.subnet_id, module.hub-transit-gateway-attachment-az2-subnet.subnet_id]
  transit_gateway_id     = module.transit-gateway.transit_gateway_id
  appliance_mode_support = "enable"
  application            = local.hub_application
  environment            = var.shorthand_client_name
  project                = var.project
  region                 = var.region
  tags                   = var.default_tags
  depends_on = [
    module.hub-transit-gateway-attachment-az1-subnet,
    module.hub-transit-gateway-attachment-az2-subnet
  ]

  providers = {
    aws = aws.hub
  }
}

module "hub-firewall-az1-subnet" {
  source            = "./modules/aws-terraform-modules/modules/aws/VPC-Subnet"
  project           = var.project
  environment       = var.shorthand_client_name
  region            = var.region
  tags              = var.default_tags
  application       = join("-", [var.shared_application, "nfw"])
  availability_zone = data.aws_availability_zones.available.names[1]
  cidr_block        = var.hub_firewall_endpoint_az1_subnet_cidr_block
  vpc_id            = module.hub-vpc.vpc_id
  custom_routes     = []
  depends_on = [
    module.hub-nat-gateway-az1
  ]

  providers = {
    aws = aws.hub
  }
}

module "hub-firewall-az1-subnet-routes" {
  source         = "./modules/aws-terraform-modules/modules/aws/VPC-Subnet-Routes"
  route_table_id = module.hub-firewall-az1-subnet.route_table_id
  routes = [
    {
      "cidr_block" = "0.0.0.0/0"
      "ep_type"    = "gateway_id"
      "ep_id"      = module.hub-gateway.gateway_id
    },
    {
      "cidr_block" = var.dp_e1_vpc_cidr_block
      "ep_type"    = "transit_gateway_id"
      "ep_id"      = module.transit-gateway.transit_gateway_id
    },
    {
      "cidr_block" = var.dp_e1_additional_vpc_cidr_block
      "ep_type"    = "transit_gateway_id"
      "ep_id"      = module.transit-gateway.transit_gateway_id
    },
    # PROD-DEFERRED: route to the Prod VPC via the TGW
    # {
    # "cidr_block" = var.dp_e2_vpc_cidr_block
    # "ep_type"    = "transit_gateway_id"
    # "ep_id"      = module.transit-gateway.transit_gateway_id
    # }
  ]
  depends_on = [
    module.transit-gateway,
    module.hub-transit-gateway-attachment-az1-subnet,
    module.hub-transit-gateway-attachment-az2-subnet,
    module.hub-transit-gateway-vpc-attachment
  ]

  providers = {
    aws = aws.hub
  }
}

module "hub-firewall-az2-subnet" {
  source            = "./modules/aws-terraform-modules/modules/aws/VPC-Subnet"
  project           = var.project
  environment       = var.shorthand_client_name
  region            = var.region
  application       = join("-", [var.shared_application, "nfw"])
  availability_zone = data.aws_availability_zones.available.names[2]
  cidr_block        = var.hub_firewall_endpoint_az2_subnet_cidr_block
  vpc_id            = module.hub-vpc.vpc_id
  custom_routes     = []
  tags              = var.default_tags
  depends_on = [
    module.hub-nat-gateway-az2
  ]

  providers = {
    aws = aws.hub
  }
}

module "hub-firewall-az2-subnet-routes" {
  source         = "./modules/aws-terraform-modules/modules/aws/VPC-Subnet-Routes"
  route_table_id = module.hub-firewall-az2-subnet.route_table_id
  routes = [
    {
      "cidr_block" = "0.0.0.0/0"
      "ep_type"    = "gateway_id"
      "ep_id"      = module.hub-gateway.gateway_id
    },
    {
      "cidr_block" = var.dp_e1_vpc_cidr_block
      "ep_type"    = "transit_gateway_id"
      "ep_id"      = module.transit-gateway.transit_gateway_id
    },
    {
      "cidr_block" = var.dp_e1_additional_vpc_cidr_block
      "ep_type"    = "transit_gateway_id"
      "ep_id"      = module.transit-gateway.transit_gateway_id
    },
    # PROD-DEFERRED: route to the Prod VPC via the TGW
    # {
    # "cidr_block" = var.dp_e2_vpc_cidr_block
    # "ep_type"    = "transit_gateway_id"
    # "ep_id"      = module.transit-gateway.transit_gateway_id
    # }
  ]
  depends_on = [
    module.transit-gateway,
    module.hub-transit-gateway-attachment-az1-subnet,
    module.hub-transit-gateway-attachment-az2-subnet,
    module.hub-transit-gateway-vpc-attachment
  ]

  providers = {
    aws = aws.hub
  }
}

module "hub-firewall" {
  source      = "./modules/aws-terraform-modules/modules/aws/Network-Firewall"
  vpc_id      = module.hub-vpc.vpc_id
  project     = var.project
  environment = var.shorthand_client_name
  region      = var.region
  application = var.shared_application
  tags        = var.default_tags
  description = "Firewall for the Choreo Private Data Plane"
  subnet_mapping = [
    module.hub-firewall-az1-subnet.subnet_id, module.hub-firewall-az2-subnet.subnet_id
  ]
  stateless_rule_group = []
  # REVIEW BEFORE APPLYING: these default rules pass ALL traffic (TCP, UDP, IP, TLS, DNS) in every direction.
  # Restrict egress to the agreed outbound destinations (see the Outbound Destinations document) before applying.
  fivetuple_stateful_rule_group = [
    {
      capacity    = 100
      name        = "DefaultRuleGroup"
      description = "Default Rules"
      rule_config = [
        {
          description           = "Pass All TCP Rule"
          destination_ipaddress = "ANY"
          destination_port      = "ANY"
          source_port           = "ANY"
          source_ipaddress      = "ANY"
          protocol              = "TCP"
          direction             = "ANY"
          sid                   = 1
          actions = {
            type = "pass"
          }
        },
        {
          description           = "Pass All DNS Rule"
          destination_ipaddress = "ANY"
          destination_port      = "ANY"
          source_port           = "ANY"
          source_ipaddress      = "ANY"
          protocol              = "DNS"
          direction             = "ANY"
          sid                   = 2
          actions = {
            type = "pass"
          }
        },
        {
          description           = "Pass All IP Rule"
          destination_ipaddress = "ANY"
          destination_port      = "ANY"
          source_port           = "ANY"
          source_ipaddress      = "ANY"
          protocol              = "IP"
          direction             = "ANY"
          sid                   = 3
          actions = {
            type = "pass"
          }
        },
        {
          description           = "Pass All TLS Rule"
          destination_ipaddress = "ANY"
          destination_port      = "ANY"
          source_port           = "ANY"
          source_ipaddress      = "ANY"
          protocol              = "TLS"
          direction             = "ANY"
          sid                   = 4
          actions = {
            type = "pass"
          }
        },
        {
          description           = "Pass All UDP Rule"
          destination_ipaddress = "ANY"
          destination_port      = "ANY"
          source_port           = "ANY"
          source_ipaddress      = "ANY"
          protocol              = "UDP"
          direction             = "ANY"
          sid                   = 5
          actions = {
            type = "pass"
          }
        },
        {
          description           = "Pass All ICMP Rule"
          destination_ipaddress = "ANY"
          destination_port      = "ANY"
          source_port           = "ANY"
          source_ipaddress      = "ANY"
          protocol              = "ICMP"
          direction             = "ANY"
          sid                   = 6
          actions = {
            type = "pass"
          }
        },
        {
          description           = "Pass All HTTP Rule"
          destination_ipaddress = "ANY"
          destination_port      = "ANY"
          source_port           = "ANY"
          source_ipaddress      = "ANY"
          protocol              = "HTTP"
          direction             = "ANY"
          sid                   = 7
          actions = {
            type = "pass"
          }
        }
      ]
    }
  ]

  providers = {
    aws = aws.hub
  }
}

module "hub-firewall-network-logs-log-group" {
  source            = "./modules/aws-terraform-modules/modules/aws/Cloud-Watch-Log-Group"
  log_group_name    = "/aws/networkfirewall/${module.hub-firewall.firewall_name}/network"
  retention_in_days = 90

  providers = {
    aws = aws.hub
  }
}

module "userapps-images-ecr" {
  source          = "./modules/aws-terraform-modules/modules/aws/ECR"
  generate_name   = false
  image_repo_name = var.org_uuid
  tags            = var.default_tags
  application     = ""
  environment     = ""
  project         = ""
  region          = var.region
  # PROD-DEFERRED: add data.aws_caller_identity.dpe2.account_id to both lists
  external_pull_only_account_ids = [data.aws_caller_identity.dpe1.account_id]
  external_admin_account_ids     = [data.aws_caller_identity.dpe1.account_id]
}

# Replicate the shared image repository to the backup region (secondary_region)
resource "aws_ecr_replication_configuration" "userapps-images-ecr-replication" {
  replication_configuration {
    rule {
      destination {
        region      = var.secondary_region
        registry_id = data.aws_caller_identity.hub.account_id
      }
      repository_filter {
        filter      = var.org_uuid
        filter_type = "PREFIX_MATCH"
      }
    }
  }

  depends_on = [
    module.userapps-images-ecr
  ]

  provider = aws.hub
}
