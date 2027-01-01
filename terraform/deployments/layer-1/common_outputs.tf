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

# Generic Outputs
output "provider" {
  value = "aws"
}
output "project" {
  value = var.project
}
output "region" {
  value = var.region
}
output "client_name" {
  value = var.shorthand_client_name
}

## Org Information
output "org_uuid" {
  value = var.org_uuid
}
output "org_handle" {
  value = var.org_handle
}

## Container Information
output "container_registry_url" {
  value = local.ecr_registry_url
}
output "container_registry_connection_client" {
  value = local.ecr_registry_user
}
output "container_registry_connection_client_secret_access_key" {
  value     = module.ecr-iam-user-access-key.secret_access_key
  sensitive = true
}

## Account and Deployment Information
output "kubernetes_version" {
  value = length(split(var.kubernetes_version, ".")) == 3 ? "v${var.kubernetes_version}" : "v${var.kubernetes_version}.0"
}
output "hub_aws_account_id" {
  value = data.aws_caller_identity.hub.account_id
}
output "global_adapter_certificate" {
  value = module.global-adapter-certs.public_cert
}
output "global_adapter_private_key" {
  value     = module.global-adapter-certs.private_key
  sensitive = true
}
output "global_adapter_password" {
  value     = module.global-adapter-password.password
  sensitive = true
}

## Registeration and Setup Files
output "register_pdp_yaml_file_content" {
  value = yamlencode({
    "orgUUID"      = var.org_uuid
    "orgHandle"    = var.org_handle
    "environments" = local.environment_information
    "containerRegistry" : {
      "registry" : local.ecr_registry_url
      "registryUser" : module.ecr-iam-user-access-key.access_key_id
      "registryPassword" : module.ecr-iam-user-access-key.secret_access_key
      "type" : "ECR"
      "region" : var.region
    }
  })
  sensitive = true
}
output "private_dataplane_setup_yaml" {
  value = yamlencode({
    "region" : var.region
    "kubernetes_version" : length(split(var.kubernetes_version, ".")) == 3 ? "v${var.kubernetes_version}" : "v${var.kubernetes_version}.0"
    "environments" : local.private_dataplane_setup_yaml_environment_information
    "helm_chart_version" : var.private_dataplane_helm_chart_version
    "client_name" : var.shorthand_client_name
    "hub_vpc_id" : module.hub-vpc.vpc_id
    "org" : {
      "uuid" : var.org_uuid
      "handle" : var.org_handle
    }
  })
}

## Flux Outputs
output "flux_ssh_public_key" {
  value      = module.flux-ssh-key-pair.public_key
  depends_on = [module.flux-ssh-key-pair]
  sensitive  = true
}
output "flux_configs_git_repo_url" {
  value = var.flux_configs_git_repo_url
}
output "private_dataplane_helm_chart_version" {
  value = var.private_dataplane_helm_chart_version
}
output "hub_vpc_id" {
  value      = module.hub-vpc.vpc_id
  depends_on = [module.hub-vpc]
}
