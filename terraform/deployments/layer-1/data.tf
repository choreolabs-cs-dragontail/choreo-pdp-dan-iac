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

data "aws_availability_zones" "available" {
  state = "available"
}
data "aws_caller_identity" "hub" {
  provider = aws.hub
}
data "aws_caller_identity" "dpe1" {
  provider = aws.dp-e1
}
# PROD-DEFERRED: Prod account identity
# data "aws_caller_identity" "dpe2" {
# provider = aws.dp-e2
# }

# Latest Ubuntu 24.04 LTS (Canonical) AMI in the Hub region, used when var.bastion_ami is null
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  provider = aws.hub
}
