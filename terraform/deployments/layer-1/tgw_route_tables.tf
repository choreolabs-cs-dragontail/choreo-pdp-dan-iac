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

# Per-environment Transit Gateway route tables. Each environment's attachment only knows a default
# route to the Hub, so environments (and later the DB VPCs) cannot reach each other directly.
# The Hub route table learns every environment's CIDRs, for return traffic.
# Prod's route table is in prod-deferred/dp_e2_tgw_route_table.tf.

resource "aws_ec2_transit_gateway_route_table" "hub" {
  transit_gateway_id = module.transit-gateway.transit_gateway_id
  tags               = merge(var.default_tags, { "Name" = join("-", [var.project, var.shorthand_client_name, local.hub_application, "tgw-rt"]) })

  provider = aws.hub
}

resource "aws_ec2_transit_gateway_route_table_association" "hub" {
  transit_gateway_attachment_id  = module.hub-transit-gateway-vpc-attachment.transit_gateway_vpc_attachment_ids
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.hub.id

  provider = aws.hub
}

resource "aws_ec2_transit_gateway_route_table" "dp-e1" {
  transit_gateway_id = module.transit-gateway.transit_gateway_id
  tags               = merge(var.default_tags, { "Name" = join("-", [var.project, var.shorthand_client_name, var.dp_e1_environment_name, "tgw-rt"]) })

  provider = aws.hub
}

resource "aws_ec2_transit_gateway_route_table_association" "dp-e1" {
  transit_gateway_attachment_id  = module.dp-e1-transit-gateway-vpc-attachment.transit_gateway_vpc_attachment_ids
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.dp-e1.id

  provider = aws.hub
}

# Hub learns the Non-prod VPC CIDRs (primary and additional)
resource "aws_ec2_transit_gateway_route_table_propagation" "dp-e1-to-hub" {
  transit_gateway_attachment_id  = module.dp-e1-transit-gateway-vpc-attachment.transit_gateway_vpc_attachment_ids
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.hub.id

  provider = aws.hub
}

# Non-prod sends everything to the Hub (firewall, NAT, internet)
module "dp-e1-transit-gateway-internet-route" {
  source = "./modules/aws-terraform-modules/modules/aws/Transit-Gateway-Routes"
  routes = {
    "tointernet" : {
      destination_cidr_block        = "0.0.0.0/0"
      transit_gateway_attachment_id = module.hub-transit-gateway-vpc-attachment.transit_gateway_vpc_attachment_ids
    }
  }
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.dp-e1.id
  depends_on = [
    aws_ec2_transit_gateway_route_table_association.hub,
    aws_ec2_transit_gateway_route_table_association.dp-e1
  ]

  providers = {
    aws = aws.hub
  }
}

# DAN Database account (later): associate the Non-prod DB VPC attachment with its own route table
# (default route to the Hub or to Non-prod only), propagate it into aws_ec2_transit_gateway_route_table.dp-e1
# and the Hub table, and share the TGW with the Database account (RAM).
