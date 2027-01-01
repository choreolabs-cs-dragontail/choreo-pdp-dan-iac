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

# Profile info
hub_profile_name   = "CHANGE-ME-hub-profile"
dp_e1_profile_name = "CHANGE-ME-nonprod-profile"
# PROD-DEFERRED: dp_e2_profile_name = "CHANGE-ME-prod-profile"
# Account guard: each provider refuses to run if its profile resolves to a different account
hub_account_id   = "CHANGE-ME-hub-account-id"
dp_e1_account_id = "CHANGE-ME-nonprod-account-id"
# PROD-DEFERRED: dp_e2_account_id = "CHANGE-ME-prod-account-id"

# Management Variables
shared_application    = "shr"
shorthand_client_name = "dan"
region                = "eu-west-1"
secondary_region      = "eu-central-1"
project               = "cr"
# DAN tags. Name is set per resource; Environment is set per account on the AWS providers (versions.tf).
default_tags = {
  "Terraform" : true,
  "Managed-By" : "Choreo-PDP-Terraform-Bot",
  "Project" : "Choreo PDP",
  "Customer" : "DAN",
  "Billing" : "CHANGE-ME-billing"
}

# Customer Information
org_uuid   = "CHANGE-ME-org-uuid"
org_handle = "CHANGE-ME-org-handle"

# Hub
## VPC
hub_vpc_cidr_block                                   = "172.26.0.0/23"
hub_vpc_enable_dns_hostnames                         = true
hub_transit_gateway_attachment_az1_subnet_cidr_block = "172.26.0.0/28"
hub_transit_gateway_attachment_az2_subnet_cidr_block = "172.26.0.16/28"
hub_firewall_endpoint_az1_subnet_cidr_block          = "172.26.0.32/28"
hub_firewall_endpoint_az2_subnet_cidr_block          = "172.26.0.64/28"
hub_az1_protected_subnet_cidr_block                  = "172.26.0.128/26"
hub_az2_protected_subnet_cidr_block                  = "172.26.0.192/26"
hub_vpc_endpoint_az1_subnet_cidr_block               = "172.26.1.0/27"
hub_vpc_endpoint_az2_subnet_cidr_block               = "172.26.1.32/27"

## Bastion
bastion_access_security_group_rules = [
  {
    "direction" : "ingress"
    "from_port" : 22
    "to_port" : 22
    "protocol" : "TCP"
    # TODO: replace with the Choreo Labs SSH source CIDR(s) before applying
    "cidr_blocks" : ["CHANGE-ME-ssh-source-cidr"]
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
# bastion_ami: leave unset to use the latest Ubuntu 24.04 LTS AMI in the region.
# Pin it to that AMI ID after the first apply, so new Ubuntu releases do not replace the bastion.
# bastion_ami             = "ami-..."
bastion_instance_type     = "t3.micro"
bastion_subnet_cidr_block = "172.26.1.64/28"
bastion_private_ip        = "172.26.1.70"
# PROD-DEFERRED: dp_e2_bastion_subnet_cidr_block = "172.26.1.80/28"
# PROD-DEFERRED: dp_e2_bastion_private_ip        = "172.26.1.86"

## Flux configs
flux_configs_git_repo_url            = "CHANGE-ME-flux-configs-repo-url"
private_dataplane_helm_chart_version = "6.76.1"

## Alerting
# Alert recipients (email). Replace with the recipients agreed with the customer before applying.
critical_alert_subscribers = [
  {
    "protocol" : "email"
    "endpoint" : "CHANGE-ME-alert-email"
  }
]
warning_alert_subscribers = [
  {
    "protocol" : "email"
    "endpoint" : "CHANGE-ME-alert-email"
  }
]

## Rate limiter EC
rate_limiter_elastic_cache_port               = 6379
# REVIEW BEFORE APPLYING: Redis OSS 6.x. Confirm this engine version is still on ElastiCache standard support;
# if not, move to a current version (Redis OSS 7.x or Valkey) and the matching parameter group.
rate_limiter_elasticache_parameter_group_name = "default.redis6.x"
rate_limiter_elasticache_node_type            = "cache.m6g.large"
rate_limiter_elasticache_engine_version       = "6.x"
# Maintenance window: weekdays 03:00-05:00 KSA (UTC+3). ElastiCache takes one weekly window in UTC.
rate_limiter_elasticache_maintenance_window = "sun:00:00-sun:02:00"

## Common Alerts
common_resources_enable_monitoring_global_flag                   = true
rate_limiter_elasticache_capacity_utilisation_critical_threshold = 90
rate_limiter_elasticache_capacity_utilisation_warning_threshold  = 80
rate_limiter_elasticache_cpu_utilisation_critical_threshold      = 90
rate_limiter_elasticache_cpu_utilisation_warning_threshold       = 80
rate_limiter_elasticache_memory_utilisation_critical_threshold   = 90
rate_limiter_elasticache_memory_utilisation_warning_threshold    = 80
rate_limiter_elasticache_cache_misses_critical_threshold         = 20
rate_limiter_elasticache_cache_misses_warning_threshold          = 10

## Dataplane Common Variables
### EKS
# REVIEW BEFORE APPLYING: control plane set to 1.36 with node groups on 1.34 (set 2027-01-01).
# Confirm 1.36 is available on EKS in the target region, and that the add-ons and PDP charts support it.
# Nodes must not be newer than the control plane and may be at most 3 minor versions older.
kubernetes_version      = "1.36"
node_kubernetes_version = "1.34"

# DPE1 Variables

## Management variables
dp_e1_environment_name                   = "dev"
dp_e1_display_name                       = "Development"
dp_e1_description                        = "Hosts the Development environment"
dp_e1_criticality                        = "false"
dp_e1_enable_observability               = true
dp_e1_enable_observability_logs          = true
dp_e1_observability_logs_sidecar_enabled = true

## VPC
dp_e1_vpc_cidr_block                                   = "172.27.0.0/22"
dp_e1_vpc_enable_dns_hostnames                         = true
dp_e1_az1_vpc_endpoint_subnet_cidr_block               = "172.27.0.0/26"
dp_e1_az2_vpc_endpoint_subnet_cidr_block               = "172.27.0.64/26"
dp_e1_vpc_transit_gateway_attachment_az1_subnet_cidr   = "172.27.0.128/28"
dp_e1_vpc_transit_gateway_attachment_az2_subnet_cidr   = "172.27.0.144/28"
dp_e1_rate_limiter_elastic_cache_az1_subnet_cidr_block = "172.27.0.160/28"
dp_e1_rate_limiter_elastic_cache_az2_subnet_cidr_block = "172.27.0.176/28"

dp_e1_dns_internal_apis_dns_zone_name = "dv-internal.dan.choreoapis.dev"
dp_e1_webapps_dns_zone_name           = "dv.dan.choreoapps.dev"
dp_e1_dns_external_apis_dns_zone_name = "dv.dan.choreoapis.dev"

dp_e1_external_apis_custom_domain_usage_flag = false
dp_e1_internal_apis_custom_domain_usage_flag = false
dp_e1_webapps_custom_domain_usage_flag       = false

## Flux
dp_e1_flux_configs_branch             = "CHANGE-ME-flux-configs-branch"
dp_e1_flux_kustomization_configs_path = "CHANGE-ME-flux-configs-path"


## EKS Cluster
dp_e1_eks_service_ipv4_cidr                = "10.0.0.0/16"
dp_e1_eks_az1_subnet_cidr_block            = "172.27.1.0/24"
dp_e1_eks_az2_subnet_cidr_block            = "172.27.2.0/24"
dp_e1_vpc_eks_internal_lb_az1_subnet_cidr  = "172.27.3.0/26"
dp_e1_vpc_eks_internal_lb_az2_subnet_cidr  = "172.27.3.64/26"
dp_e1_eks_default_nodepool_desired_size    = 3
dp_e1_eks_default_nodepool_max_size        = 5
dp_e1_eks_default_nodepool_min_size        = 0
dp_e1_eks_default_nodepool_max_unavailable = 1
dp_e1_eks_node_disk_size                   = 128
# REVIEW BEFORE APPLYING: Non-prod nodes run all the time (schedule disabled, decided 2027-01-01).
# Check whether scheduled scaling is wanted. The pricing estimate assumed Sun-Thu 04:00-22:00 KSA only;
# set enabled = true to scale the node groups to 0 outside these hours.
dp_e1_eks_node_schedule = {
  enabled               = false
  time_zone             = "Asia/Riyadh"
  scale_up_recurrence   = "0 4 * * 0-4"
  scale_down_recurrence = "0 22 * * 0-4"
}
dp_e1_instance_types                       = ["t3.xlarge"]

## LoadBalancing
dp_e1_eks_external_apis_lb_ip = { "az1" : "172.27.3.10", "az2" : "172.27.3.70" }
dp_e1_eks_internal_apis_lb_ip = { "az1" : "172.27.3.11", "az2" : "172.27.3.71" }
dp_e1_eks_webapps_lb_ip       = { "az1" : "172.27.3.12", "az2" : "172.27.3.72" }

## Alerting
dp_e1_enable_monitoring_global_flag                     = true
dp_e1_eks_node_cpu_utilization_warning_threshold        = 70
dp_e1_eks_node_cpu_utilization_critical_threshold       = 90
dp_e1_eks_node_memory_utilization_warning_threshold     = 70
dp_e1_eks_node_memory_utilization_critical_threshold    = 90
dp_e1_eks_node_fs_utilization_warning_threshold         = 70
dp_e1_eks_node_fs_utilization_critical_threshold        = 90
dp_e1_eks_node_failed_count_warning_threshold           = 1
dp_e1_eks_node_failed_count_critical_threshold          = 2
dp_e1_generic_pod_cpu_utilization_warning_threshold     = 70
dp_e1_generic_pod_cpu_utilization_critical_threshold    = 90
dp_e1_generic_pod_memory_utilization_warning_threshold  = 70
dp_e1_generic_pod_memory_utilization_critical_threshold = 90
dp_e1_generic_pod_restarts_warning_threshold            = 3
dp_e1_generic_pod_restarts_critical_threshold           = 5

# DP E2 Variables

## Management variables
# PROD-DEFERRED: dp_e2_environment_name                   = "prod"
# PROD-DEFERRED: dp_e2_display_name                       = "Production"
# PROD-DEFERRED: dp_e2_description                        = "Hosts the Production environment"
# PROD-DEFERRED: dp_e2_criticality                        = "true"
# PROD-DEFERRED: dp_e2_observability_logs_sidecar_enabled = true

## VPC
# PROD-DEFERRED: dp_e2_vpc_cidr_block                         = "172.28.0.0/22"
# PROD-DEFERRED: dp_e2_vpc_enable_dns_hostnames               = true
# PROD-DEFERRED: dp_e2_dns_internal_apis_dns_zone_name        = "prod-internal.dan.choreoapis.dev"
# PROD-DEFERRED: dp_e2_webapps_dns_zone_name                  = "prod-webapps.dan.choreoapis.dev"
# PROD-DEFERRED: dp_e2_dns_external_apis_dns_zone_name        = "prod.dan.choreoapis.dev"
# PROD-DEFERRED: dp_e2_enable_observability                   = true
# PROD-DEFERRED: dp_e2_enable_observability_logs              = true
# PROD-DEFERRED: dp_e2_external_apis_custom_domain_usage_flag = false
# PROD-DEFERRED: dp_e2_internal_apis_custom_domain_usage_flag = false
# PROD-DEFERRED: dp_e2_webapps_custom_domain_usage_flag       = false

## Gateways
# PROD-DEFERRED: dp_e2_az1_vpc_endpoint_subnet_cidr_block               = "172.28.0.0/26"
# PROD-DEFERRED: dp_e2_az2_vpc_endpoint_subnet_cidr_block               = "172.28.0.64/26"
# PROD-DEFERRED: dp_e2_vpc_transit_gateway_attachment_az1_subnet_cidr   = "172.28.0.128/28"
# PROD-DEFERRED: dp_e2_vpc_transit_gateway_attachment_az2_subnet_cidr   = "172.28.0.144/28"
# PROD-DEFERRED: dp_e2_rate_limiter_elastic_cache_az1_subnet_cidr_block = "172.28.0.160/28"
# PROD-DEFERRED: dp_e2_rate_limiter_elastic_cache_az2_subnet_cidr_block = "172.28.0.176/28"

## EKS Cluster
# PROD-DEFERRED: dp_e2_eks_service_ipv4_cidr               = "10.0.0.0/16"
# PROD-DEFERRED: dp_e2_eks_az1_subnet_cidr_block           = "172.28.1.0/24"
# PROD-DEFERRED: dp_e2_eks_az2_subnet_cidr_block           = "172.28.2.0/24"
# PROD-DEFERRED: dp_e2_vpc_eks_internal_lb_az1_subnet_cidr = "172.28.3.0/26"
# PROD-DEFERRED: dp_e2_vpc_eks_internal_lb_az2_subnet_cidr = "172.28.3.64/26"
# PROD-DEFERRED: dp_e2_eks_default_nodepool_max_size       = 5

## LoadBalancing
# PROD-DEFERRED: dp_e2_eks_external_apis_lb_ip = { "az1" : "172.28.3.10", "az2" : "172.28.3.70" }
# PROD-DEFERRED: dp_e2_eks_internal_apis_lb_ip = { "az1" : "172.28.3.11", "az2" : "172.28.3.71" }
# PROD-DEFERRED: dp_e2_eks_webapps_lb_ip       = { "az1" : "172.28.3.12", "az2" : "172.28.3.72" }

## Alerting
# PROD-DEFERRED: dp_e2_enable_monitoring_global_flag                     = true
# PROD-DEFERRED: dp_e2_eks_node_cpu_utilization_warning_threshold        = 70
# PROD-DEFERRED: dp_e2_eks_node_cpu_utilization_critical_threshold       = 90
# PROD-DEFERRED: dp_e2_eks_node_memory_utilization_warning_threshold     = 70
# PROD-DEFERRED: dp_e2_eks_node_memory_utilization_critical_threshold    = 90
# PROD-DEFERRED: dp_e2_eks_node_fs_utilization_warning_threshold         = 70
# PROD-DEFERRED: dp_e2_eks_node_fs_utilization_critical_threshold        = 90
# PROD-DEFERRED: dp_e2_eks_node_failed_count_warning_threshold           = 1
# PROD-DEFERRED: dp_e2_eks_node_failed_count_critical_threshold          = 2
# PROD-DEFERRED: dp_e2_generic_pod_cpu_utilization_warning_threshold     = 70
# PROD-DEFERRED: dp_e2_generic_pod_cpu_utilization_critical_threshold    = 90
# PROD-DEFERRED: dp_e2_generic_pod_memory_utilization_warning_threshold  = 70
# PROD-DEFERRED: dp_e2_generic_pod_memory_utilization_critical_threshold = 90
# PROD-DEFERRED: dp_e2_generic_pod_restarts_warning_threshold            = 3
# PROD-DEFERRED: dp_e2_generic_pod_restarts_critical_threshold           = 5

## Flux
# PROD-DEFERRED: dp_e2_flux_configs_branch             = "CHANGE-ME-flux-configs-branch"
# PROD-DEFERRED: dp_e2_flux_kustomization_configs_path = "CHANGE-ME-flux-configs-path"

#Additional VPC
dp_e1_additional_vpc_cidr_block            = "172.29.0.0/22"
dp_e1_eks_additional_az1_subnet_cidr_block = "172.29.1.0/24"
dp_e1_eks_additional_az2_subnet_cidr_block = "172.29.2.0/24"
