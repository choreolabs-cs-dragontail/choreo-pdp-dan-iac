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

# Management variables
variable "hub_profile_name" {
  type        = string
  description = "Profile name for the hub account"
}
variable "hub_account_id" {
  type        = string
  description = "AWS account ID of the Hub account. The Hub providers refuse to run against any other account"
  validation {
    condition     = can(regex("^[0-9]{12}$", var.hub_account_id))
    error_message = "hub_account_id must be a 12-digit AWS account ID."
  }
}
variable "shorthand_client_name" {
  type        = string
  description = "3 letter code for client name"
}
variable "project" {
  type        = string
  description = "Project name"
}
variable "shared_application" {
  type        = string
  description = "Primary application identifier for common resources"
}
variable "region" {
  type        = string
  description = "Region to deploy resources in"
}
variable "secondary_region" {
  type        = string
  description = "Secondary region to deploy resources in"
}

variable "default_tags" {
  type        = map(string)
  description = "Default tags to be added with all resources"
}
variable "org_uuid" {
  type        = string
  description = "UUID of the organization"
}
variable "org_handle" {
  type        = string
  description = "Handle of the organization"
}

# Hub Variables
## VPC
variable "hub_vpc_cidr_block" {
  type        = string
  description = "CIDR block to use for the Bastion VPC"
}
variable "hub_vpc_enable_dns_hostnames" {
  type        = bool
  description = "Enable DNS Hostnames for Bastion VPC"
}

## Bastion
variable "bastion_access_security_group_rules" {
  type = list(object({
    direction       = string
    to_port         = number
    from_port       = number
    protocol        = string
    cidr_blocks     = list(string)
    security_groups = list(string)
  }))
}
variable "bastion_ami" {
  type        = string
  description = "AMI to be used in the Bastion. Leave null to use the latest Ubuntu 24.04 LTS AMI in the region"
  default     = null
}
variable "bastion_instance_type" {
  type        = string
  description = "Instance type of the Bastion"
}
variable "bastion_subnet_cidr_block" {
  type        = string
  description = "CIDR Block to be used for the Bastion subnet"
}
variable "bastion_private_ip" {
  type        = string
  description = "Private IP to be used for the Bastion"
}
variable "hub_vpc_endpoint_az1_subnet_cidr_block" {
  type        = string
  description = "CIDR block to use for the VPC Endpoint in AZ1"
}
variable "hub_vpc_endpoint_az2_subnet_cidr_block" {
  type        = string
  description = "CIDR block to use for the VPC Endpoint in AZ2"
}

# Dataplane Common Variables
## EKS
variable "kubernetes_version" {
  type        = string
  description = "Kubernetes version of the EKS control plane"
}
variable "node_kubernetes_version" {
  type        = string
  description = "Kubernetes version of the EKS node groups. Must not be newer than kubernetes_version, and at most 3 minor versions older. Defaults to kubernetes_version"
  default     = null
}

# Variables for alerting
variable "warning_alert_subscribers" {
  description = "List of email addresses/endpoints to be subscribed to warning alerts"
  type = list(object({
    protocol               = string
    endpoint               = string
    raw_message_delivery   = optional(bool, false)
    filter_policy          = optional(string)
    filter_policy_scope    = optional(string, "MessageAttributes")
    endpoint_auto_confirms = optional(bool, false)
  }))
}
variable "critical_alert_subscribers" {
  description = "List of email addresses/endpoints to be subscribed to critical alerts"
  type = list(object({
    protocol               = string
    endpoint               = string
    raw_message_delivery   = optional(bool, false)
    filter_policy          = optional(string)
    filter_policy_scope    = optional(string, "MessageAttributes")
    endpoint_auto_confirms = optional(bool, false)
  }))
}

variable "hub_az1_protected_subnet_cidr_block" {
  type        = string
  description = "CIDR block to use for the Protected Subnet in AZ1"
}
variable "hub_az2_protected_subnet_cidr_block" {
  type        = string
  description = "CIDR block to use for the Protected Subnet in AZ2"
}
variable "hub_transit_gateway_attachment_az1_subnet_cidr_block" {
  type        = string
  description = "CIDR block to use for the Transit Gateway attachment in AZ1"
}
variable "hub_transit_gateway_attachment_az2_subnet_cidr_block" {
  type        = string
  description = "CIDR block to use for the Transit Gateway attachment in AZ2"
}
variable "hub_firewall_endpoint_az1_subnet_cidr_block" {
  type        = string
  description = "CIDR block to use for the Firewall Endpoint in AZ1"
}
variable "hub_firewall_endpoint_az2_subnet_cidr_block" {
  type        = string
  description = "CIDR block to use for the Firewall Endpoint in AZ2"
}
variable "rate_limiter_elastic_cache_port" {
  type        = number
  description = "Port for the rate limiter EC"
}
variable "rate_limiter_elasticache_parameter_group_name" {
  type        = string
  description = "Parameter group name for the Rate limiter Elastic Cache"
}
variable "rate_limiter_elasticache_node_type" {
  type        = string
  description = "Node type for the Rate limiter Elastic Cache"
}
variable "rate_limiter_elasticache_engine_version" {
  type        = string
  description = "Engine version for the Rate limiter Rate limiter Elastic Cache"
}
variable "rate_limiter_elasticache_maintenance_window" {
  type        = string
  description = "Weekly maintenance window of the rate limiter ElastiCache cluster, in UTC (ddd:hh24:mi-ddd:hh24:mi, at least 60 minutes). Null lets AWS choose"
  default     = null
}
variable "common_resources_enable_monitoring_global_flag" {
  type        = bool
  description = "Enable monitoring for common resources"
}
variable "rate_limiter_elasticache_capacity_utilisation_critical_threshold" {
  type        = number
  description = "Critical threshold for rate limiter elasticache capacity utilisation"
}
variable "rate_limiter_elasticache_capacity_utilisation_warning_threshold" {
  type        = number
  description = "Warning threshold for rate limiter elasticache capacity utilisation"
}
variable "rate_limiter_elasticache_cpu_utilisation_critical_threshold" {
  type        = number
  description = "Critical threshold for rate limiter elasticache cpu utilisation"
}
variable "rate_limiter_elasticache_cpu_utilisation_warning_threshold" {
  type        = number
  description = "Warning threshold for rate limiter elasticache cpu utilisation"
}
variable "rate_limiter_elasticache_memory_utilisation_critical_threshold" {
  type        = number
  description = "Critical threshold for rate limiter elasticache memory utilisation"
}
variable "rate_limiter_elasticache_memory_utilisation_warning_threshold" {
  type        = number
  description = "Warning threshold for rate limiter elasticache memory utilisation"
}
variable "rate_limiter_elasticache_cache_misses_critical_threshold" {
  type        = number
  description = "Critical threshold for rate limiter elasticache cache misses"
}
variable "rate_limiter_elasticache_cache_misses_warning_threshold" {
  type        = number
  description = "Warning threshold for rate limiter elasticache cache misses"
}
variable "flux_known_hosts" {
  type        = string
  description = "Known hosts to be used by Flux"
  sensitive   = true
}
variable "flux_google_chat_notification_group_webhook" {
  type        = string
  description = "Google Chat notification group wehhook to be used by Flux"
  sensitive   = true
}
variable "flux_configs_git_repo_url" {
  type        = string
  description = "Flux configs repo to be used by Flux"
}
variable "private_dataplane_helm_chart_version" {
  type        = string
  description = "Private Dataplane Helm chart version to be used by the PDP deployment"
}
variable "global_adapter_password_secret" {
  type        = string
  description = "Global Adapter Secret"
  sensitive   = true
}
