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

terraform {

  backend "s3" {
    bucket       = "CHANGE-ME-tfstate-bucket" # State bucket in the Hub account (create manually, replicate to the secondary region)
    region       = "eu-west-1"
    key          = "cr.dan.layer1.terraform.tfstate"
    use_lockfile = true
    # Keep the state in the Hub account: use the Hub profile and refuse any other account.
    # Backend blocks cannot read variables, so these are set directly (same values as the config file).
    profile             = "CHANGE-ME-hub-profile"
    allowed_account_ids = ["CHANGE-ME-hub-account-id"]
  }

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "= 5.97.0"
    }
    tls = {
      source  = "hashicorp/tls"
      version = "= 4.0.4"
    }
    random = {
      source  = "hashicorp/random"
      version = "= 3.7.2"
    }
  }

  required_version = ">= 1.11.0"
}


provider "aws" {
  region              = var.region
  profile             = var.hub_profile_name
  allowed_account_ids = [var.hub_account_id]
  default_tags {
    tags = { "Environment" = "Shared" }
  }
}

provider "aws" {
  region              = var.region
  profile             = var.hub_profile_name
  alias               = "hub"
  allowed_account_ids = [var.hub_account_id]
  default_tags {
    tags = { "Environment" = "Shared" }
  }
}

provider "aws" {
  region              = var.region
  profile             = var.dp_e1_profile_name
  alias               = "dp-e1"
  allowed_account_ids = [var.dp_e1_account_id]
  default_tags {
    tags = { "Environment" = "Non-Production" }
  }
}

provider "aws" {
  region              = var.secondary_region
  profile             = var.dp_e1_profile_name
  alias               = "dp-e1-region2"
  allowed_account_ids = [var.dp_e1_account_id]
  default_tags {
    tags = { "Environment" = "Non-Production" }
  }
}

# PROD-DEFERRED: Prod provider (dp-e2)
# provider "aws" {
# region  = var.region
# profile = var.dp_e2_profile_name
# alias   = "dp-e2"
# allowed_account_ids = [var.dp_e2_account_id]
# default_tags {
#   tags = { "Environment" = "Production" }
# }
# }

# PROD-DEFERRED: Prod provider (dp-e2-region2)
# provider "aws" {
# region  = var.secondary_region
# profile = var.dp_e2_profile_name
# alias   = "dp-e2-region2"
# allowed_account_ids = [var.dp_e2_account_id]
# default_tags {
#   tags = { "Environment" = "Production" }
# }
# }

provider "tls" {}

provider "random" {}
