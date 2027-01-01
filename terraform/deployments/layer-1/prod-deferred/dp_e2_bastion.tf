# -------------------------------------------------------------------------------------
#
# Copyright (c) 2026, WSO2 LLC. (http://www.wso2.com). All Rights Reserved.
#
# This software is the property of WSO2 LLC. and its suppliers, if any.
# Dissemination of any information or reproduction of any material contained
# herein in any form is strictly forbidden, unless permitted by WSO2 expressly.
# You may not alter or remove any copyright or other notice from copies of this content.
#
# --------------------------------------------------------------------------------------

# Prod bastion in the Hub, in its own subnet, routing only to the Prod VPC.
# The Non-prod bastion is module "bastion" in main.tf.
module "dp-e2-bastion" {
  source                       = "./modules/aws-terraform-modules/modules/aws/EC2-Instance"
  project                      = var.project
  environment                  = var.shorthand_client_name
  region                       = var.region
  application                  = join("-", [local.hub_application, var.dp_e2_environment_name, "bastion"])
  ec2_vpc_id                   = module.hub-vpc.vpc_id
  use_existing_subnet          = false
  availability_zone            = data.aws_availability_zones.available.names[2]
  tags                         = var.default_tags
  ec2_ami                      = local.bastion_ami
  ec2_instance_type            = var.bastion_instance_type
  ec2_subnet_vpc_cidr_block    = var.dp_e2_bastion_subnet_cidr_block
  ip_type                      = "Private"
  ip_address_allocation_method = "Static"
  private_ip                   = var.dp_e2_bastion_private_ip
  add_ssh_key                  = true
  ssh_public_key               = module.bastion-ssh-key-pair.public_key
  security_group_ids           = [module.bastion-security-group.security_group_id]
  root_volume_size             = 8
  custom_routes = [
    {
      "cidr_block" = "0.0.0.0/0"
      "ep_type"    = "nat_gateway_id"
      "ep_id"      = module.hub-nat-gateway-az2.nat_gateway_id
    },
    {
      "cidr_block" = var.dp_e2_vpc_cidr_block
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
