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

module "flux-ssh-key-pair" {
  source   = "./modules/common-terraform-modules/modules/tls/SSH-Key-Pair/"
  rsa_bits = 2048
}

module "bastion-ssh-key-pair" {
  source   = "./modules/common-terraform-modules/modules/tls/SSH-Key-Pair/"
  rsa_bits = 2048
}

module "global-adapter-certs" {
  source               = "./modules/common-terraform-modules/modules/tls/Self-Signed-Cert-Key-Pair-RSA"
  private_key_rsa_bits = 2048
  subject = {
    common_name         = "localhost"
    country             = "US"
    province            = "CA"
    locality            = "Mountain View"
    organization        = "WSO2"
    organizational_unit = "WSO2 Inc"
  }
  dns_names             = ["global-adapter"]
  validity_period_hours = 262800
  early_renewal_hours   = 720
}

module "global-adapter-password" {
  source           = "./modules/common-terraform-modules/modules/random/Random-Password"
  password_length  = 15
  override_special = ":/?#[]@!$&'()*+,;="
}

module "ecr-iam-user-access-key" {
  source        = "./modules/aws-terraform-modules/modules/aws/IAM-User-Access-Key"
  iam_user_name = module.ecr-iam-user.ecr_user_iam_user_name

  providers = {
    aws = aws.hub
  }
}
