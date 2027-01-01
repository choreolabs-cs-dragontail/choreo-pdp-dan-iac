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

# DPE1 Variables
## Management Variables
variable "dp_e1_profile_name" {
  type        = string
  description = "Profile name for DPE1"
}
variable "dp_e1_account_id" {
  type        = string
  description = "AWS account ID of the Non-Production account. The dp-e1 providers refuse to run against any other account"
  validation {
    condition     = can(regex("^[0-9]{12}$", var.dp_e1_account_id))
    error_message = "dp_e1_account_id must be a 12-digit AWS account ID."
  }
}
variable "dp_e1_environment_name" {
  type        = string
  description = "Environment name for E1 resources"
  validation {
    condition     = can(regex("^[a-z]{1,9}$", var.dp_e1_environment_name))
    error_message = "Environment name should be lowercase and can have a maximum of 9 characters"
  }
}
variable "dp_e1_description" {
  type        = string
  description = "Description for the E1 resources"
}
variable "dp_e1_display_name" {
  type        = string
  description = "Display name for the E1 resources"
}
variable "dp_e1_criticality" {
  type        = bool
  description = "Critical Nature of the DP E1 resources"
}
variable "dp_e1_enable_observability" {
  type        = bool
  description = "Enable observability for the DP E1 resources"
}
variable "dp_e1_enable_observability_logs" {
  type        = bool
  description = "Enable observability logs for the DP E1 resources"
}

## VPC
variable "dp_e1_vpc_cidr_block" {
  type        = string
  description = "CIDR block to use for the DP E1 VPC"
  validation {
    condition     = can(cidrhost(var.dp_e1_vpc_cidr_block, 0))
    error_message = "VPC CIDR Block should be a valid CIDR Range"
  }
}

# Additional CIDR
variable "dp_e1_additional_vpc_cidr_block" {
  type        = string
  description = "Additional CIDR block to use for the DP E1 VPC"
  validation {
    condition     = can(cidrhost(var.dp_e1_additional_vpc_cidr_block, 0))
    error_message = "Additional VPC CIDR Block should be a valid CIDR Range"
  }
}

variable "dp_e1_eks_additional_az1_subnet_cidr_block" {}
variable "dp_e1_eks_additional_az2_subnet_cidr_block" {}

variable "dp_e1_vpc_enable_dns_hostnames" {
  type        = bool
  description = "Enable DNS Hostnames for DP E1 VPC"
}
variable "dp_e1_dns_internal_apis_dns_zone_name" {
  type        = string
  description = "DNS Zone for internal APIs for E1"
  validation {
    condition     = can(endswith(var.dp_e1_dns_internal_apis_dns_zone_name, "choreoapis.dev"))
    error_message = "Internal APIs domain should end with choreoapis.dev"
  }
}
variable "dp_e1_dns_external_apis_dns_zone_name" {
  type        = string
  description = "DNS Zone for external APIs for E1"
  validation {
    condition     = can(endswith(var.dp_e1_dns_external_apis_dns_zone_name, "choreoapis.dev"))
    error_message = "External APIs domain should end with choreoapis.dev"
  }
}
variable "dp_e1_webapps_dns_zone_name" {
  type        = string
  description = "DNS Zone for webapps for E1"
  validation {
    condition     = can(endswith(var.dp_e1_webapps_dns_zone_name, "choreoapps.dev"))
    error_message = "External APIs domain should end with choreoapps.dev"
  }
}

## EKS
variable "dp_e1_eks_service_ipv4_cidr" {
  type        = string
  description = "Services CIDR Range used for the DP E1 EKS Cluster"
  validation {
    condition     = can(cidrhost(var.dp_e1_eks_service_ipv4_cidr, 0))
    error_message = "VPC CIDR Block should be a valid CIDR Range"
  }
}
variable "dp_e1_eks_az1_subnet_cidr_block" {
  type        = string
  description = "CIDR Block for the subnet which hosts the EKS Nodes/Pods in the Availability Zone 1 for the EKS used by DP E1"
  validation {
    condition     = can(cidrhost(var.dp_e1_eks_az1_subnet_cidr_block, 0))
    error_message = "Subnet CIDR Block should be a valid CIDR Range"
  }
}
variable "dp_e1_eks_az2_subnet_cidr_block" {
  type        = string
  description = "CIDR Block for the subnet which hosts the EKS Nodes/Pods in the Availability Zone 2 for the EKS used by DP E1"
  validation {
    condition     = can(cidrhost(var.dp_e1_eks_az2_subnet_cidr_block, 0))
    error_message = "Subnet CIDR Block should be a valid CIDR Range"
  }
}
variable "dp_e1_az1_vpc_endpoint_subnet_cidr_block" {
  type        = string
  description = "CIDR Range for subnet which hosts the VPC Endpoints in Availability Zone 1 for DP E1"
  validation {
    condition     = can(cidrhost(var.dp_e1_az1_vpc_endpoint_subnet_cidr_block, 0))
    error_message = "Subnet CIDR Block should be a valid CIDR Range"
  }
}
variable "dp_e1_az2_vpc_endpoint_subnet_cidr_block" {
  type        = string
  description = "CIDR Range for subnet which hosts the VPC Endpoints in Availability Zone 2 for DP E1"
  validation {
    condition     = can(cidrhost(var.dp_e1_az2_vpc_endpoint_subnet_cidr_block, 0))
    error_message = "Subnet CIDR Block should be a valid CIDR Range"
  }
}
variable "dp_e1_eks_default_nodepool_desired_size" {
  type        = number
  description = "Desired amount of nodes for the default nodepool in the EKS used for DP E1. Cluster will be created with said number of nodes"
}
variable "dp_e1_eks_default_nodepool_max_size" {
  type        = number
  description = "Maximum amount of nodes for the default nodepool in the EKS used for DP E1"
}
variable "dp_e1_eks_default_nodepool_min_size" {
  type        = number
  description = "Minimum amount of nodes for the default nodepool in the EKS used for DP E1"
}
variable "dp_e1_eks_default_nodepool_max_unavailable" {
  type        = number
  description = "Maximum amount of unavailable nodes for EKS used for DP E1. Should be less than the max size. Affects Kubernetes upgrade times"
}
variable "dp_e1_vpc_eks_internal_lb_az1_subnet_cidr" {
  type        = string
  description = "CIDR Range for subnet which hosts internal load balancers in Availability zone 1 for DP E1"
  validation {
    condition     = can(cidrhost(var.dp_e1_vpc_eks_internal_lb_az1_subnet_cidr, 0))
    error_message = "Subnet CIDR Block should be a valid CIDR Range"
  }
}
variable "dp_e1_vpc_eks_internal_lb_az2_subnet_cidr" {
  type        = string
  description = "CIDR range for subnet which hosts internal load balancers in Availability zone 2 for DP E1"
  validation {
    condition     = can(cidrhost(var.dp_e1_vpc_eks_internal_lb_az2_subnet_cidr, 0))
    error_message = "Subnet CIDR Block should be a valid CIDR Range"
  }
}
variable "dp_e1_instance_types" {
  type        = list(string)
  description = "Instance types for Kubernetes cluster used for DP E1"
}

## Gateways
variable "dp_e1_vpc_transit_gateway_attachment_az1_subnet_cidr" {
  type        = string
  description = "CIDR Block for the transit gateway attachment in the DP E1 VPC in Availability zone 1"
  validation {
    condition     = can(cidrhost(var.dp_e1_vpc_transit_gateway_attachment_az1_subnet_cidr, 0))
    error_message = "Subnet CIDR Block should be a valid CIDR Range"
  }
}
variable "dp_e1_vpc_transit_gateway_attachment_az2_subnet_cidr" {
  type        = string
  description = "CIDR Block for the transit gateway attachment in the DP E1 VPC in Availability zone 2"
  validation {
    condition     = can(cidrhost(var.dp_e1_vpc_transit_gateway_attachment_az2_subnet_cidr, 0))
    error_message = "Subnet CIDR Block should be a valid CIDR Range"
  }
}

## LoadBalancers
variable "dp_e1_eks_external_apis_lb_ip" {
  type = object({
    az1 = string
    az2 = string
  })
  description = "IP for the external APIs Load Balancer. Relevant to the 2 Availability zones allocated for the Load Balancer"
}
variable "dp_e1_eks_internal_apis_lb_ip" {
  type = object({
    az1 = string
    az2 = string
  })
  description = "IP for the internal APIs Load Balancer. Relevant to the 2 Availability zones allocated for the Load Balancer"
}
variable "dp_e1_eks_webapps_lb_ip" {
  type = object({
    az1 = string
    az2 = string
  })
  description = "IPs for the WebApps Load Balancer. Relevant to the 2 Availability zones allocated for the Load Balancer"
}

## Alerts
variable "dp_e1_enable_monitoring_global_flag" {
  type        = bool
  description = "Global flag to enable/disable alerts for resources used for DP E1"
}
variable "dp_e1_eks_node_cpu_utilization_warning_threshold" {
  type        = number
  description = "Node CPU utilization% to generate a warning alert in the DP E1 Kubernetes Cluster"
  validation {
    error_message = "Should be between 0 and 100"
    condition     = can((var.dp_e1_eks_node_cpu_utilization_warning_threshold >= 0) && (var.dp_e1_eks_node_cpu_utilization_warning_threshold <= 100))
  }
}
variable "dp_e1_eks_node_cpu_utilization_critical_threshold" {
  type        = number
  description = "Node CPU utilization% to generate a critical alert in the DP E1 Kubernetes Cluster"
  validation {
    error_message = "Should be between 0 and 100"
    condition     = can((var.dp_e1_eks_node_cpu_utilization_critical_threshold >= 0) && (var.dp_e1_eks_node_cpu_utilization_critical_threshold <= 100))
  }
}
variable "dp_e1_eks_node_memory_utilization_warning_threshold" {
  type        = number
  description = "Node Memory utilization% to generate a warning alert in the DP E1 Kubernetes Cluster"
  validation {
    error_message = "Should be between 0 and 100"
    condition     = can((var.dp_e1_eks_node_memory_utilization_warning_threshold >= 0) && (var.dp_e1_eks_node_memory_utilization_warning_threshold <= 100))
  }
}
variable "dp_e1_eks_node_memory_utilization_critical_threshold" {
  type        = number
  description = "Node Memory utilization% to generate a critical alert in the DP E1 Kubernetes Cluster"
  validation {
    error_message = "Should be between 0 and 100"
    condition     = can((var.dp_e1_eks_node_memory_utilization_critical_threshold >= 0) && (var.dp_e1_eks_node_memory_utilization_critical_threshold <= 100))
  }
}
variable "dp_e1_eks_node_fs_utilization_warning_threshold" {
  type        = number
  description = "File System utilization% to generate a warning alert in the DP E1 Kubernetes Cluster"
  validation {
    error_message = "Should be between 0 and 100"
    condition     = can((var.dp_e1_eks_node_fs_utilization_warning_threshold >= 0) && (var.dp_e1_eks_node_fs_utilization_warning_threshold <= 100))
  }
}
variable "dp_e1_eks_node_fs_utilization_critical_threshold" {
  type        = number
  description = "File System utilization% to generate a critical alert in the DP E1 Kubernetes Cluster"
  validation {
    error_message = "Should be between 0 and 100"
    condition     = can((var.dp_e1_eks_node_fs_utilization_critical_threshold >= 0) && (var.dp_e1_eks_node_fs_utilization_critical_threshold <= 100))
  }
}
variable "dp_e1_eks_node_failed_count_warning_threshold" {
  type        = number
  description = "Number of nodes in failed state to generate a warning alert in the DP E1 Kubernetes Cluster"
}
variable "dp_e1_eks_node_failed_count_critical_threshold" {
  type        = number
  description = "Number of nodes in failed state to generate a critical alert in the DP E1 Kubernetes Cluster"
}
variable "dp_e1_generic_pod_cpu_utilization_warning_threshold" {
  type        = number
  description = "CPU utilization% to generate a warning alert in the DP E1 Kubernetes Cluster"
  validation {
    error_message = "Should be between 0 and 100"
    condition     = can((var.dp_e1_generic_pod_cpu_utilization_warning_threshold >= 0) && (var.dp_e1_generic_pod_cpu_utilization_warning_threshold <= 100))
  }
}
variable "dp_e1_generic_pod_cpu_utilization_critical_threshold" {
  type        = number
  description = "CPU utilization% to generate a critical alert in the DP E1 Kubernetes Cluster"
  validation {
    error_message = "Should be between 0 and 100"
    condition     = can((var.dp_e1_generic_pod_cpu_utilization_critical_threshold >= 0) && (var.dp_e1_generic_pod_cpu_utilization_critical_threshold <= 100))
  }
}
variable "dp_e1_generic_pod_memory_utilization_warning_threshold" {
  type        = number
  description = "Memory utilization% to generate a warning alert in the DP E1 Kubernetes Cluster"
  validation {
    error_message = "Should be between 0 and 100"
    condition     = can((var.dp_e1_generic_pod_memory_utilization_warning_threshold >= 0) && (var.dp_e1_generic_pod_memory_utilization_warning_threshold <= 100))
  }
}
variable "dp_e1_generic_pod_memory_utilization_critical_threshold" {
  type        = number
  description = "The Memory utilization% to generate a critical alert in the DP E1 Kubernetes Cluster"
  validation {
    error_message = "Should be between 0 and 100"
    condition     = can((var.dp_e1_generic_pod_memory_utilization_critical_threshold >= 0) && (var.dp_e1_generic_pod_memory_utilization_critical_threshold <= 100))
  }
}
variable "dp_e1_generic_pod_restarts_warning_threshold" {
  type        = number
  description = "Number of Pod Restart to generate a warning alert in the DP E1 Kubernetes Cluster"
}
variable "dp_e1_generic_pod_restarts_critical_threshold" {
  type        = number
  description = "Number of Pod Restart to generate a critical alert in the DP E1 Kubernetes Cluster"
}
variable "dp_e1_flux_kustomization_configs_path" {
  type        = string
  description = "Path which stores the Kustomization configs for DP E1. File Path should contain a valid kustomization.yaml"
}
variable "dp_e1_flux_configs_branch" {
  type        = string
  description = "Branch which stores the flux configs for DP E1 PDP Helm deployment"
}
variable "dp_e1_external_apis_custom_domain_usage_flag" {
  type        = bool
  description = "Flag to enable/disable custom domain usage for External Gateway in DP E1"
}
variable "dp_e1_internal_apis_custom_domain_usage_flag" {
  type        = string
  description = "Custom domain to be used for the internal APIs in DP E1"
}
variable "dp_e1_webapps_custom_domain_usage_flag" {
  type        = bool
  description = "Flag to enable/disable custom domain usage in DP E1"
}
variable "dp_e1_analytics_auth_token" {
  type        = string
  description = "Auth token for analytics in DP E1"
  sensitive   = true
}
variable "dp_e1_observability_logs_sidecar_enabled" {
  type        = bool
  description = "Observability Sidecar Information for DP E1"
}
# Rate limiter
variable "dp_e1_rate_limiter_elastic_cache_az1_subnet_cidr_block" {
  type        = string
  description = "CIDR block to use for the Rate limiter Elastic Cache in AZ1"
}
variable "dp_e1_rate_limiter_elastic_cache_az2_subnet_cidr_block" {
  type        = string
  description = "CIDR block to use for the Rate limiter Elastic Cache in AZ2"
}
variable "dp_e1_cp_system_apis_client_secret" {
  type        = string
  description = "Client secret for the system APIs in DP E1"
  sensitive   = true
}
# Choreo API Manager internal intermediate CA asymmetric key pair
variable "choreo_apim_internal_pki_certificate_issuer_certificate" {
  type        = string
  description = "Choreo API Manager internal intermediate CA certificate for DP E1"
}

# APK
variable "dp_e1_apk_server_key_store_pvt_key" {
  type        = string
  description = "APK Server TLS asymmetric key pair's private key in DP E1"
}

variable "dp_e1_apk_server_key_store_certificate" {
  type        = string
  description = "APK Server TLS asymmetric key pair's signed certificate in DP E1"
}

variable "dp_e1_apk_enforcer_jwks_key_store_pvt_key" {
  type        = string
  description = "APK Enforcer JWKS asymmetric key pair's private key in DP E1"
}

variable "dp_e1_apk_enforcer_jwks_key_store_certificate" {
  type        = string
  description = "APK Enforcer JWKS asymmetric key pair's signed certificate in DP E1"
}

variable "dp_e1_apk_system_api_listener_key_store_pvt_key" {
  type        = string
  description = "APK System API listener key pair's private key in DP E1"
}

variable "dp_e1_apk_system_api_listener_key_store_certificate" {
  type        = string
  description = "APK System API listener key pair's signed certificate in DP E1"
}

variable "dp_e1_eks_node_disk_size" {
  type        = number
  description = "Root disk size (GB) of the EKS nodes used for DP E1"
  default     = 20
}
variable "dp_e1_eks_node_schedule" {
  type = object({
    enabled               = bool
    time_zone             = string
    scale_up_recurrence   = string
    scale_down_recurrence = string
  })
  description = "Run the DP E1 node groups only during working hours: scale up (to the default nodepool sizes) and down (to 0) on cron schedules in the given time zone"
  default = {
    enabled               = false
    time_zone             = "UTC"
    scale_up_recurrence   = "0 8 * * 1-5"
    scale_down_recurrence = "0 18 * * 1-5"
  }
}
