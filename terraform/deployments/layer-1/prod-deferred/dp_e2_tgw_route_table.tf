# -------------------------------------------------------------------------------------
#
# Copyright (c) 2027, WSO2 LLC. (http://www.wso2.com). All Rights Reserved.
#
# This software is the property of WSO2 LLC. and its suppliers, if any.
# Dissemination of any information or reproduction of any material contained
# herein in any form is strictly forbidden, unless permitted by WSO2 expressly.
# You may not alter or remove any copyright or other notice from copies of this content.
#
# --------------------------------------------------------------------------------------

# Prod Transit Gateway route table (see tgw_route_tables.tf for Hub and Non-prod).

resource "aws_ec2_transit_gateway_route_table" "dp-e2" {
  transit_gateway_id = module.transit-gateway.transit_gateway_id
  tags               = merge(var.default_tags, { "Name" = join("-", [var.project, var.shorthand_client_name, var.dp_e2_environment_name, "tgw-rt"]) })

  provider = aws.hub
}

resource "aws_ec2_transit_gateway_route_table_association" "dp-e2" {
  transit_gateway_attachment_id  = module.dp-e2-transit-gateway-vpc-attachment.transit_gateway_vpc_attachment_ids
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.dp-e2.id

  provider = aws.hub
}

resource "aws_ec2_transit_gateway_route_table_propagation" "dp-e2-to-hub" {
  transit_gateway_attachment_id  = module.dp-e2-transit-gateway-vpc-attachment.transit_gateway_vpc_attachment_ids
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.hub.id

  provider = aws.hub
}

module "dp-e2-transit-gateway-internet-route" {
  source = "./modules/aws-terraform-modules/modules/aws/Transit-Gateway-Routes"
  routes = {
    "tointernet" : {
      destination_cidr_block        = "0.0.0.0/0"
      transit_gateway_attachment_id = module.hub-transit-gateway-vpc-attachment.transit_gateway_vpc_attachment_ids
    }
  }
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.dp-e2.id
  depends_on = [
    aws_ec2_transit_gateway_route_table_association.hub,
    aws_ec2_transit_gateway_route_table_association.dp-e2
  ]

  providers = {
    aws = aws.hub
  }
}

# Stop Prod and Non-prod reaching each other through the Hub's default route
resource "aws_ec2_transit_gateway_route" "dp-e2-blackhole-dp-e1" {
  for_each                       = toset([var.dp_e1_vpc_cidr_block, var.dp_e1_additional_vpc_cidr_block])
  destination_cidr_block         = each.value
  blackhole                      = true
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.dp-e2.id

  provider = aws.hub
}

resource "aws_ec2_transit_gateway_route" "dp-e1-blackhole-dp-e2" {
  destination_cidr_block         = var.dp_e2_vpc_cidr_block
  blackhole                      = true
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.dp-e1.id

  provider = aws.hub
}
